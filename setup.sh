#!/usr/bin/env bash
# Set up the paper-snapshot environment.
# Idempotent: rerunning is safe and only repeats steps that need it.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JULIA_VERSION="1.11.5"

say() { printf "\n\e[1;34m==>\e[0m %s\n" "$*"; }
warn() { printf "\n\e[1;33m!!\e[0m %s\n" "$*" >&2; }
die() { printf "\n\e[1;31mERROR:\e[0m %s\n" "$*" >&2; exit 1; }

# 1. juliaup + Julia 1.11.5
say "Checking juliaup and Julia $JULIA_VERSION"
if ! command -v juliaup >/dev/null 2>&1; then
    die "juliaup not on PATH. Install from https://github.com/JuliaLang/juliaup and re-run."
fi
if ! ~/.juliaup/bin/julia "+$JULIA_VERSION" --version >/dev/null 2>&1; then
    say "Installing Julia $JULIA_VERSION via juliaup"
    juliaup add "$JULIA_VERSION"
fi
~/.juliaup/bin/julia "+$JULIA_VERSION" --version

# 2. Python venv via uv
say "Setting up Python venv (uv)"
if ! command -v uv >/dev/null 2>&1; then
    die "uv not on PATH. Install from https://github.com/astral-sh/uv and re-run."
fi
if [ ! -d "$REPO_ROOT/python/.venv" ]; then
    uv venv --python 3.10 "$REPO_ROOT/python/.venv"
fi
# shellcheck disable=SC1091
source "$REPO_ROOT/python/.venv/bin/activate"
UV_HTTP_TIMEOUT=600 uv pip install -r "$REPO_ROOT/python/requirements.txt"
deactivate

# 3. Julia env: Pkg.instantiate against the vendored path-deps
say "Instantiating Julia environment ($REPO_ROOT/julia/env)"
~/.juliaup/bin/julia "+$JULIA_VERSION" --startup-file=no \
    --project="$REPO_ROOT/julia/env" \
    -e 'using Pkg; Pkg.instantiate()' || die "Pkg.instantiate failed"

# 4. Confirm ODEPE imports
say "Confirming using ODEParameterEstimation"
~/.juliaup/bin/julia "+$JULIA_VERSION" --startup-file=no \
    --project="$REPO_ROOT/julia/env" \
    -e 'using ODEParameterEstimation; println("OK, ODEPE version: ", pkgversion(ODEParameterEstimation))' \
    || die "using ODEParameterEstimation failed"

# 5. AMIGO2 detection (advisory; missing AMIGO2 only blocks amigo2_* cells)
say "Checking AMIGO2 + MATLAB (optional, only needed for amigo2_* cells)"
if ! command -v matlab >/dev/null 2>&1; then
    warn "matlab not on PATH. Skip if you only plan to reproduce ODEPE cells. To run AMIGO2 cells, install MATLAB and ensure 'matlab' is on PATH."
fi
if [ -z "${AMIGO2_PATH:-}" ]; then
    warn "AMIGO2_PATH env var not set. To run AMIGO2 cells, install AMIGO2 (see SNAPSHOT.toml [external_dependencies.amigo2] and docs/AMIGO2_SETUP.md) and export AMIGO2_PATH=/path/to/AMIGO2_R2025"
elif [ ! -d "$AMIGO2_PATH" ]; then
    warn "AMIGO2_PATH=$AMIGO2_PATH is set but the directory does not exist."
else
    say "AMIGO2 found at \$AMIGO2_PATH=$AMIGO2_PATH"
fi
chmod +x "$REPO_ROOT/bin/gcc" 2>/dev/null || true

say "setup.sh complete. Try ./reproduce_one.sh harmonic_0_0  (ODEPE smoke)"
if command -v matlab >/dev/null 2>&1 && [ -d "${AMIGO2_PATH:-}" ]; then
    say "AMIGO2 also ready. Try ./reproduce_one.sh -v amigo2_0_10 harmonic_0_0  (AMIGO2 smoke)"
fi
