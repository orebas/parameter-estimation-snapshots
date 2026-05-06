#!/usr/bin/env bash
# Mode B: regenerate data + run estimation under the snapshot's pinned
# environment, using a user-provided systems.json that may include new
# ODE systems. Output goes under a user-chosen results directory.
#
# Usage: ./expand_with_new_system.sh path/to/new_systems.json [output_dir]

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JULIA_VERSION="1.11.5"

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    echo "Usage: $0 path/to/new_systems.json [output_dir]" >&2
    exit 2
fi

SYSTEMS_JSON="$(realpath "$1")"
[ -f "$SYSTEMS_JSON" ] || { echo "ERROR: $SYSTEMS_JSON not found" >&2; exit 1; }

OUT_DIR="${2:-$REPO_ROOT/_expansion_$(date +%Y%m%d_%H%M%S)}"
OUT_DIR="$(realpath -m "$OUT_DIR")"
mkdir -p "$OUT_DIR"

# Stage a working copy of the pipeline directory and swap in the user's systems.json
WORK_PIPELINE="$(mktemp -d -t snapshot-expand-XXXXXX)"
trap 'echo "expansion working tree retained at $WORK_PIPELINE for inspection"' EXIT
cp -r "$REPO_ROOT/pipeline/." "$WORK_PIPELINE/"
cp "$SYSTEMS_JSON" "$WORK_PIPELINE/config/systems.json"

# Activate the Python venv
PYTHON_BIN="$REPO_ROOT/python/.venv/bin/python"
[ -x "$PYTHON_BIN" ] || { echo "ERROR: python venv not found at $PYTHON_BIN. Run ./setup.sh first." >&2; exit 1; }

# Make sure julia is on PATH for the data-gen step (uses 'julia' bare name)
PATH="$HOME/.juliaup/bin:$PATH"
export PATH

# Override: the data-generation Julia step is invoked as `julia ...`, which
# under juliaup resolves to whichever channel is default. We need 1.11.5.
# juliaup channel is set per-process via JULIA_VERSION env var in newer juliaup,
# but the safest portable way is to symlink julia -> julia +1.11.5 in a tmpdir.
SHIM_DIR="$(mktemp -d -t snapshot-julia-shim-XXXXXX)"
cat > "$SHIM_DIR/julia" <<EOF
#!/usr/bin/env bash
exec "$HOME/.juliaup/bin/julia" "+$JULIA_VERSION" "\$@"
EOF
chmod +x "$SHIM_DIR/julia"
PATH="$SHIM_DIR:$PATH"
export PATH

cd "$WORK_PIPELINE"
echo "==> Step 1/3: generate_data.py -> $OUT_DIR"
"$PYTHON_BIN" src/generate_data.py -d "$OUT_DIR" config/config.json config/systems.json

echo "==> Step 2/3: generate_scripts.py (odepe)"
"$PYTHON_BIN" src/generate_scripts.py "$OUT_DIR" -s odepe -c config/config.json -r tmp

echo "==> Step 3/3: estimate.py (full array)"
"$PYTHON_BIN" src/estimate.py "$OUT_DIR" tmp odepe all

echo "==> expansion complete. Results under $OUT_DIR"
echo "    fold per-experiment dirs into data/per_experiment/odepe/ before tagging."
