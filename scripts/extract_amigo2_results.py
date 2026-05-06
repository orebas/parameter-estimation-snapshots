#!/usr/bin/env python3
"""
For every AMIGO2 cell under data/per_experiment/amigo2_*/<id>/:
  - Read script.m to get parameter names and state names.
  - Read stdout.txt for the named "Estimated global parameters" and
    "Estimated global initial conditions" sections (always present
    when AMIGO2 succeeds).
  - Write a tight result.csv with columns matching the ODEPE convention
    (state names with (t), then parameter names).
  - Optionally drop stdout.txt to save ~1 GB.

Usage:
    python extract_amigo2_results.py [--keep-stdout]

Idempotent: cells that already have result.csv and no stdout.txt are
skipped.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
PER_EXP_ROOT = REPO_ROOT / "data" / "per_experiment"
VARIANTS = ["amigo2_0_10", "amigo2_0_100"]

NAMES_RE = re.compile(
    r"inputs\.model\.(par_names|st_names)\s*=\s*char\(([^)]+)\)\s*;",
    flags=re.IGNORECASE,
)
NAME_TOKEN_RE = re.compile(r"'([^']+)'")

# AMIGO2 prints sections like:
#   >>> Estimated global parameters:
#   \ta  : 5.3500e-01
#   \tb  : 3.2600e-01
# Capture lines of the form `\s+name<sp>:<sp>value`.
PARAM_HEADER_RE = re.compile(
    r">>>\s*Estimated\s+global\s+parameters\s*:", flags=re.IGNORECASE,
)
IC_HEADER_RE = re.compile(
    r">>>\s*Estimated\s+global\s+initial\s+conditions\s*:", flags=re.IGNORECASE,
)
NAMED_VALUE_RE = re.compile(
    r"^\s+(\w+)\s*:\s*([-+]?\d+\.?\d*(?:[eE][-+]?\d+)?)\s*$",
    flags=re.MULTILINE,
)


def parse_script_names(script_path: Path) -> tuple[list[str], list[str]]:
    text = script_path.read_text(errors="replace")
    par_names: list[str] = []
    st_names: list[str] = []
    for kind, body in NAMES_RE.findall(text):
        names = NAME_TOKEN_RE.findall(body)
        if kind.lower() == "par_names":
            par_names = names
        else:
            st_names = names
    return par_names, st_names


def _section_lines(text: str, header_re: re.Pattern) -> str | None:
    m = header_re.search(text)
    if not m:
        return None
    # Scan forward from header to the next ">>>" or to the next blank-line break
    # followed by a non-indented line (which is the end of the indented block).
    start = m.end()
    # Cap the scan to avoid pathological long blocks.
    next_block = re.search(r"\n>>>", text[start:])
    end = start + (next_block.start() if next_block else min(len(text) - start, 4000))
    return text[start:end]


def parse_named_values(section: str) -> dict[str, float]:
    return {name: float(val) for name, val in NAMED_VALUE_RE.findall(section)}


def write_result_csv(
    cell_dir: Path,
    par_names: list[str],
    st_names: list[str],
    par_vals: dict[str, float],
    st_vals: dict[str, float],
) -> None:
    """Write result.csv in the order: <state>(t)..., <param>...
    Missing names produce a clear error rather than silent zeros.
    """
    missing_par = [p for p in par_names if p not in par_vals]
    missing_st = [s for s in st_names if s not in st_vals]
    if missing_par or missing_st:
        raise ValueError(
            f"missing values in {cell_dir.name}: par {missing_par}, st {missing_st}"
        )
    state_cols = [(f"{s}(t)", st_vals[s]) for s in st_names]
    param_cols = [(p, par_vals[p]) for p in par_names]
    cols = state_cols + param_cols
    header = ",".join(name for name, _ in cols)
    row = ",".join(repr(v) for _, v in cols)
    (cell_dir / "result.csv").write_text(header + "\n" + row + "\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--keep-stdout", action="store_true",
                    help="don't delete stdout.txt files after extracting")
    args = ap.parse_args()

    n_ok = 0
    n_already = 0
    n_skip = 0
    n_fail = 0

    for variant in VARIANTS:
        variant_dir = PER_EXP_ROOT / variant
        if not variant_dir.is_dir():
            print(f"  skipping {variant}: dir not present", file=sys.stderr)
            continue
        for cell_dir in sorted(variant_dir.iterdir()):
            if not cell_dir.is_dir():
                continue
            script = cell_dir / "script.m"
            stdout = cell_dir / "stdout.txt"
            result = cell_dir / "result.csv"

            if result.is_file():
                # If both result.csv and stdout.txt exist, drop stdout.txt
                # (probably from an earlier --keep-stdout run).
                if stdout.is_file() and not args.keep_stdout:
                    stdout.unlink()
                n_already += 1
                continue
            if not script.is_file() or not stdout.is_file():
                n_skip += 1
                continue
            try:
                par_names, st_names = parse_script_names(script)
                if not par_names or not st_names:
                    print(f"  WARN: name parse failed in {cell_dir.relative_to(REPO_ROOT)}",
                          file=sys.stderr)
                    n_fail += 1
                    continue
                text = stdout.read_text(errors="replace")
                param_section = _section_lines(text, PARAM_HEADER_RE)
                ic_section = _section_lines(text, IC_HEADER_RE)
                if param_section is None or ic_section is None:
                    # AMIGO2 didn't print the named estimate section. In the
                    # paper data these cells have has_result=False; preserve
                    # them as "failed in paper run" with a marker file. Don't
                    # fake a result.csv.
                    marker = cell_dir / "no_result_in_paper.txt"
                    marker.write_text(
                        "AMIGO2 did not complete normally in the paper run.\n"
                        "The full stdout.txt has been removed to save space.\n"
                        "The corresponding row in the paper's "
                        "combined_results_filtered.csv has has_result=False.\n"
                        "Re-running this cell from script.m may or may not\n"
                        "produce a result, depending on environment specifics\n"
                        "(MATLAB version, mklJac availability, etc.).\n"
                    )
                    if not args.keep_stdout:
                        stdout.unlink()
                    n_fail += 1
                    continue
                par_vals = parse_named_values(param_section)
                st_vals = parse_named_values(ic_section)
                write_result_csv(cell_dir, par_names, st_names, par_vals, st_vals)
                if not args.keep_stdout:
                    stdout.unlink()
                n_ok += 1
            except Exception as e:
                # Likely a partial/truncated estimate section — paper-era
                # cell didn't complete. Treat the same as the no-section
                # case: write a marker, drop stdout, count as failure.
                print(f"  ERROR on {cell_dir.relative_to(REPO_ROOT)}: {e}", file=sys.stderr)
                marker = cell_dir / "no_result_in_paper.txt"
                marker.write_text(
                    "AMIGO2 did not produce a complete result section in the paper run.\n"
                    f"Reason: {e}\n"
                    "The full stdout.txt has been removed to save space.\n"
                    "The corresponding row in the paper's "
                    "combined_results_filtered.csv may have has_result=False.\n"
                )
                if stdout.is_file() and not args.keep_stdout:
                    stdout.unlink()
                n_fail += 1

    print(f"\nextracted: {n_ok}   already-done: {n_already}   "
          f"skipped: {n_skip}   failed: {n_fail}")
    return 0 if n_fail == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
