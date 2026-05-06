# Reproducibility recipe (condensed)

The full audit is in the paper repo at
`docs/reproducibility_audit.md`. This is the executive summary.

## What this snapshot reproduces

Running `./reproduce_one.sh harmonic_0_0` against this snapshot produces
parameter recoveries that match the paper's `harmonic_0_0` row of
`combined_results_filtered.csv` to roughly 1e-9 precision (most rows
agree at machine epsilon, 1e-14 to 1e-16; a handful differ at 1e-9 to
1e-10 due to HomotopyContinuation.jl's unseeded internal RNG).

Bit-perfect reproducibility (level 4 in the audit's framing) is
**not** achievable with this snapshot alone. It would require seeding
the polynomial-system solver inside ODEPE, which is a code change
to ODEPE rather than an environmental fix.

## What constitutes "the environment"

Five Julia packages, one Python pipeline, one config, one Manifest.

- ODEParameterEstimation @ 7f2b313 (2025-09-13).
- GaussianProcesses.jl @ 9a538305 + small patch.
- mpfi.jl @ 93719687.
- rs.jl @ 727d466b + small patch.
- RationalUnivariateRepresentation.jl v0.0.8.
- Pipeline from sumiya11/no-matlab-no-worry @ 0b6d8fbd.
- `pipeline/config/{config.json, systems.json}` are the paper-era versions
  (multiplicative noise; bounds [0,1]; ODEPE_POLISH=false for the `odepe`
  variant, =true for the `odepe_polish` variant).

All vendored byte-for-byte under `julia/`, `pipeline/`, etc.

## The path that does NOT work

Running ODEPE from HEAD (post-paper) or pulling the Manifest from
HEAD `no-matlab-no-worry` will silently produce different numbers,
because three configuration values changed three days after the
paper run:

- `NOISE_TYPE`: MULTIPLICATIVE → ADDITIVE
- `ODEPE_POLISH`: "false" → "true"
- (resulting RNG sequence shift)

This snapshot pins all of those at the paper-era values.

## Verification command

```bash
./setup.sh                         # one-time setup
./reproduce_one.sh harmonic_0_0    # ~5 minutes
```

Expected output: `PASS: within tolerance 1.000e-06`.

For broader validation:

```bash
./reproduce_one.sh biohydrogenation_0_0
./reproduce_one.sh daisy_mamil4_0_1em4
./reproduce_one.sh crauste_0_1em2
```

Each takes 5-30 minutes. `./reproduce_all.sh` runs the full 1100-experiment
benchmark and is the level-3 verification.

## Cross-references

- Long-form audit (paper repo): `docs/reproducibility_audit.md`
- Diagnostic study explaining why some systems are challenging:
  `docs/method_failure_modes.md` (in paper repo)
- Reconditioning investigation:
  `docs/2026-05-01_variable_scaling_investigation.md` (in ODEPE repo)
