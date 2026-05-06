#!/usr/bin/env bash
# Reproduce a single paper experiment and verify its result.csv against
# the paper-era preserved result.csv.
#
# Usage:
#   ./reproduce_one.sh <experiment_id>
#   ./reproduce_one.sh -v <variant> <experiment_id>
#
# Variants: odepe (default), odepe_polish, amigo2_0_10, amigo2_0_100.
# (Equivalent: SNAPSHOT_REPRODUCE_VARIANT=<variant>.)

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JULIA_VERSION="1.11.5"

VARIANT="${SNAPSHOT_REPRODUCE_VARIANT:-odepe}"

# Tolerance for max abs diff. Per-variant default since AMIGO2 is stochastic.
DEFAULT_TOL_ODEPE="${SNAPSHOT_REPRODUCE_TOL:-1e-6}"
DEFAULT_TOL_AMIGO2="${SNAPSHOT_REPRODUCE_TOL:-1e-2}"

while getopts "v:t:h" opt; do
    case "$opt" in
        v) VARIANT="$OPTARG" ;;
        t) SNAPSHOT_REPRODUCE_TOL="$OPTARG" ;;
        h)
            echo "Usage: $0 [-v variant] [-t tol] <experiment_id>" >&2
            echo "Variants: odepe (default), odepe_polish, amigo2_0_10, amigo2_0_100" >&2
            exit 0 ;;
        *) exit 2 ;;
    esac
done
shift $((OPTIND - 1))

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 [-v variant] [-t tol] <experiment_id>" >&2
    exit 2
fi
ID="$1"

SRC_DIR="$REPO_ROOT/data/per_experiment/$VARIANT/$ID"
if [ ! -d "$SRC_DIR" ]; then
    echo "ERROR: experiment dir not found: $SRC_DIR" >&2
    echo "  available variants: $(ls "$REPO_ROOT/data/per_experiment/" 2>/dev/null | tr '\n' ' ')" >&2
    exit 1
fi
if [ -f "$SRC_DIR/no_result_in_paper.txt" ]; then
    echo "==> $VARIANT/$ID was a paper-era failure (see no_result_in_paper.txt)."
    cat "$SRC_DIR/no_result_in_paper.txt" | sed 's/^/    /'
    echo
    echo "    Re-running fresh to see what AMIGO2 produces today (no diff target)."
fi

WORK_DIR="$(mktemp -d -t snapshot-reproduce-XXXXXX)"
trap 'rm -rf "$WORK_DIR"' EXIT
echo "==> reproducing $VARIANT/$ID under $WORK_DIR"

PYTHON_BIN="$REPO_ROOT/python/.venv/bin/python"
[ -x "$PYTHON_BIN" ] || PYTHON_BIN="$(command -v python3)"

run_julia_variant() {
    # ODEPE / odepe_polish path: paper-era Julia script, vendored env.
    if [ ! -f "$SRC_DIR/script.jl" ] || [ ! -f "$SRC_DIR/data.csv" ]; then
        echo "ERROR: $SRC_DIR is missing script.jl or data.csv" >&2
        exit 1
    fi

    cp "$SRC_DIR/data.csv" "$WORK_DIR/data.csv"
    local env_path="$REPO_ROOT/julia/env"
    sed -E "s|^using Pkg;[[:space:]]*Pkg\\.activate\\(.*\\)\$|using Pkg; Pkg.activate(\"$env_path\")|" \
        "$SRC_DIR/script.jl" > "$WORK_DIR/script.jl"

    echo "==> running julia +$JULIA_VERSION script.jl (this may take 5-30 minutes)"
    local start_ts end_ts
    start_ts=$(date +%s)
    ~/.juliaup/bin/julia "+$JULIA_VERSION" --startup-file=no \
        "$WORK_DIR/script.jl" > "$WORK_DIR/run.log" 2>&1
    end_ts=$(date +%s)
    echo "    finished in $((end_ts - start_ts)) seconds"

    if [ ! -f "$WORK_DIR/result.csv" ]; then
        echo "ERROR: run did not produce result.csv. Log tail:" >&2
        tail -30 "$WORK_DIR/run.log" >&2
        exit 1
    fi

    diff_csvs "$WORK_DIR/result.csv" "$SRC_DIR/result.csv" "${SNAPSHOT_REPRODUCE_TOL:-$DEFAULT_TOL_ODEPE}"
}

run_amigo2_variant() {
    # AMIGO2 path: paper-era MATLAB script, vendored env, gcc wrapper for GCC 14+.
    if [ ! -f "$SRC_DIR/script.m" ] || [ ! -f "$SRC_DIR/data.csv" ]; then
        echo "ERROR: $SRC_DIR is missing script.m or data.csv" >&2
        exit 1
    fi
    if [ -z "${AMIGO2_PATH:-}" ]; then
        echo "ERROR: AMIGO2_PATH env var is required for amigo2_* cells. See docs/AMIGO2_SETUP.md." >&2
        exit 1
    fi
    if ! command -v matlab >/dev/null 2>&1; then
        echo "ERROR: 'matlab' not on PATH. Install MATLAB and re-run." >&2
        exit 1
    fi

    cp "$SRC_DIR/script.m" "$WORK_DIR/script.m"
    cp "$SRC_DIR/data.csv" "$WORK_DIR/data.csv"
    [ -f "$SRC_DIR/objf_nl2sol.m" ] && cp "$SRC_DIR/objf_nl2sol.m" "$WORK_DIR/objf_nl2sol.m"

    # Two substitutions in the paper-era script.m:
    #   - replace the cluster path '/scratch/ad7760/src' with $AMIGO2_PATH parent
    #   - prepend the gcc wrapper PATH setenv at the very top so MEX uses it
    local amigo2_parent
    amigo2_parent="$(dirname "$AMIGO2_PATH")"
    sed -i "s|'/scratch/ad7760/src'|'$amigo2_parent'|g" "$WORK_DIR/script.m"
    {
        echo "% Inserted by reproduce_one.sh: prepend gcc wrapper for GCC 14+ MEX compatibility"
        echo "setenv('PATH', ['$REPO_ROOT/bin:' getenv('PATH')]);"
        cat "$WORK_DIR/script.m"
    } > "$WORK_DIR/script.m.tmp"
    mv "$WORK_DIR/script.m.tmp" "$WORK_DIR/script.m"

    echo "==> running matlab on script.m (this may take 5-30 minutes; eSS optimization)"
    local start_ts end_ts
    start_ts=$(date +%s)
    ( cd "$WORK_DIR" && matlab -singleCompThread -nodisplay -nosplash -nodesktop \
        -r "run script.m; exit" > "$WORK_DIR/run.log" 2>&1 )
    end_ts=$(date +%s)
    echo "    finished in $((end_ts - start_ts)) seconds"

    # Extract recovered params from the fresh run.log into a result.csv
    # next to the working dir, using the parser from scripts/.
    SCRIPTS_DIR="$REPO_ROOT/scripts" \
    SCRIPT_M="$SRC_DIR/script.m" \
    LOG_FILE="$WORK_DIR/run.log" \
    OUT_CSV="$WORK_DIR/result.csv" \
    "$PYTHON_BIN" - <<'PY'
import os, sys
from pathlib import Path
sys.path.insert(0, os.environ["SCRIPTS_DIR"])
from extract_amigo2_results import (
    parse_script_names, _section_lines, parse_named_values,
    PARAM_HEADER_RE, IC_HEADER_RE,
)
par_names, st_names = parse_script_names(Path(os.environ["SCRIPT_M"]))
text = Path(os.environ["LOG_FILE"]).read_text(errors="replace")
param_section = _section_lines(text, PARAM_HEADER_RE)
ic_section = _section_lines(text, IC_HEADER_RE)
if param_section is None or ic_section is None:
    print("FAIL: fresh run did not produce a complete Estimated section.")
    sys.exit(1)
par_vals = parse_named_values(param_section)
st_vals = parse_named_values(ic_section)
state_cols = [(f"{s}(t)", st_vals[s]) for s in st_names if s in st_vals]
param_cols = [(p, par_vals[p]) for p in par_names if p in par_vals]
if len(state_cols) != len(st_names) or len(param_cols) != len(par_names):
    print(f"FAIL: incomplete fresh result. par missing {set(par_names)-set(par_vals)}, "
          f"st missing {set(st_names)-set(st_vals)}.")
    sys.exit(1)
cols = state_cols + param_cols
header = ",".join(name for name, _ in cols)
row = ",".join(repr(v) for _, v in cols)
Path(os.environ["OUT_CSV"]).write_text(header + "\n" + row + "\n")
print("fresh result.csv:", os.environ["OUT_CSV"])
PY

    if [ ! -f "$SRC_DIR/result.csv" ]; then
        echo "==> paper-era cell had no result; reporting fresh values only:"
        cat "$WORK_DIR/result.csv"
        return 0
    fi

    diff_csvs "$WORK_DIR/result.csv" "$SRC_DIR/result.csv" "${SNAPSHOT_REPRODUCE_TOL:-$DEFAULT_TOL_AMIGO2}"
}

diff_csvs() {
    local new_csv="$1" old_csv="$2" tol="$3"
    echo "==> diffing result.csv against paper-era preserved (tolerance $tol)"
    "$PYTHON_BIN" - "$new_csv" "$old_csv" "$tol" <<'PY'
import sys, csv
new_path, old_path, tol = sys.argv[1], sys.argv[2], float(sys.argv[3])

def load(p):
    with open(p) as f:
        rdr = csv.reader(f)
        header = next(rdr)
        rows = [list(map(float, r)) for r in rdr]
    return header, rows

new_h, new_rows = load(new_path)
old_h, old_rows = load(old_path)
if new_h != old_h:
    print(f"FAIL: header mismatch\n  new: {new_h}\n  old: {old_h}")
    sys.exit(1)
if len(new_rows) != len(old_rows):
    print(f"FAIL: row count mismatch new={len(new_rows)} old={len(old_rows)}")
    sys.exit(1)
new_sorted = sorted([tuple(r) for r in new_rows])
old_sorted = sorted([tuple(r) for r in old_rows])
max_diff = 0.0
for a, b in zip(new_sorted, old_sorted):
    for x, y in zip(a, b):
        max_diff = max(max_diff, abs(x - y))
print(f"max abs diff over {len(new_rows)} rows × {len(new_h)} cols: {max_diff:.3e}")
if max_diff > tol:
    print(f"FAIL: max diff {max_diff:.3e} > tolerance {tol:.3e}")
    sys.exit(1)
print(f"PASS: within tolerance {tol:.3e}")
PY
}

case "$VARIANT" in
    odepe|odepe_polish) run_julia_variant ;;
    amigo2_*) run_amigo2_variant ;;
    *) echo "ERROR: unknown variant: $VARIANT" >&2; exit 1 ;;
esac

echo "==> reproduce_one OK"
