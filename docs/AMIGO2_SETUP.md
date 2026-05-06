# AMIGO2 setup notes

The paper's AMIGO2 cells (`amigo2_0_10` and `amigo2_0_100` variants)
require external software that is not vendored in this snapshot.

## Required external software

1. **MATLAB.** Proprietary, must be installed and licensed by the
   reproducer. Tested with R2024b. The paper's October 2025 run used
   roughly that vintage of MATLAB on a Linux cluster.
2. **AMIGO2 toolbox.** The paper's stdout files explicitly reference
   `AMIGO2_R2025` (downloaded fresh on the cluster from
   <https://nube.iim.csic.es/s/D6MMSQGyFAcJ57k/download/AMIGO2_R2025.zip>).
   Install AMIGO2 anywhere convenient, then export `AMIGO2_PATH` to
   point at the unzipped directory:
   ```bash
   wget https://nube.iim.csic.es/s/D6MMSQGyFAcJ57k/download/AMIGO2_R2025.zip
   unzip AMIGO2_R2025.zip
   export AMIGO2_PATH="$PWD/AMIGO2_R2025"
   ```
3. **A working C compiler.** AMIGO2 compiles per-experiment CVODES
   wrappers via MEX. On modern Linux (GCC 14+) the legacy AMIGO2 C
   code triggers `-Wincompatible-pointer-types` as an error; this
   snapshot's `bin/gcc` is a 3-line wrapper that downgrades it to a
   warning.

The `setup.sh` script checks for MATLAB on PATH and `AMIGO2_PATH`,
prints advisory messages if either is missing, and does NOT fail (so
ODEPE-only reproduction still works for users without MATLAB).

## The bin/gcc wrapper

```bash
#!/bin/bash
# GCC wrapper to suppress strict errors from AMIGO2's legacy C code
exec /usr/bin/gcc -Wno-error=incompatible-pointer-types -Wno-incompatible-pointer-types "$@"
```

`reproduce_one.sh` for an `amigo2_*` variant prepends this wrapper's
directory to MATLAB's `PATH` from inside the runner script, so when
MATLAB invokes `mex` for AMIGO2's per-experiment compilation, the
wrapper is found before the system's `/usr/bin/gcc`.

The wrapper is needed only on modern Linux toolchains. The paper
itself was generated WITHOUT this wrapper on an older Linux build.
The flag does not change the compiled MEX function's numerical
behavior (it downgrades a *compile-time* error to a warning), so
the AMIGO2 numerics with and without the wrapper are equivalent.

## Reproducing one AMIGO2 cell

```bash
export AMIGO2_PATH=/path/to/AMIGO2_R2025
./reproduce_one.sh -v amigo2_0_10 harmonic_0_0
```

Wall time: 5 to 30 minutes per cell, dominated by AMIGO2's eSS
global-search optimizer (200000 cost-function evaluations or
600 seconds, whichever comes first).

The diff tolerance defaults to `1e-2` for AMIGO2 cells. AMIGO2 is a
metaheuristic global optimizer; per-run variance from internal RNG
is well above 1e-9, so bit-exact replication is not expected. A
genuine reproduction match is "same recovered parameters within the
optimizer's stochastic spread."

## Cells that did not complete in the paper run

138 of the 1100 AMIGO2 cells (58 in `amigo2_0_10`, 80 in
`amigo2_0_100`) did not produce a complete result section in the
paper's October / September runs. AMIGO2 optimization completed but
the post-processing step (`mklJac` numerical Jacobian) hit a
"`Execution of script as a function is not supported`" MATLAB error
on certain hard problems. The corresponding rows in the paper's
`combined_results_filtered.csv` have `has_result=False`.

Each such cell carries a `no_result_in_paper.txt` marker file
explaining what happened. When `reproduce_one.sh` is run on a
paper-failure cell, it executes AMIGO2 fresh and reports whatever
the fresh run produces, with no diff target.

## Troubleshooting

**MEX compile error mentioning `mwSize`, `mxArray`, or
"incompatible pointer types".** The gcc wrapper isn't on PATH inside
MATLAB. Confirm `bin/gcc` exists, is executable, and that the
`reproduce_one.sh` PATH-prepend is in your modified script.

**`Execution of script mklJac as a function is not supported`.**
AMIGO2 R2025 has known incompatibilities with newer MATLAB
post-processing on harder problems. The paper itself hit this on
138 cells; not a snapshot regression. The cell will still produce
recovered parameters in the eSS phase; only the correlation-matrix
post-processing fails.

**`Undefined function 'AMIGO_Prep'`.** `AMIGO2_PATH` isn't on the
MATLAB path. Check that the env var is set and points at the
unzipped AMIGO2 root (the directory that contains `AMIGO_PE.m`).

**Long stalls during the first cell**. AMIGO2 compiles a
per-experiment CVODES MEX function on first run for each
(system, configuration) tuple. Subsequent cells with the same
system reuse the compiled MEX.
