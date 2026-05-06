# Third-Party Software Notices

This repository vendors source code from five upstream Julia packages so it
can be archived as a self-contained reproducibility artifact. Each package's
license terms are reproduced below alongside the vendored copy. The
top-level `LICENSE` of this repository is **GPL-3.0**, inherited from
`ODEParameterEstimation` (the most restrictive license among the vendored
components).

## Vendored components

### julia/ODEParameterEstimation/

- Upstream: <https://github.com/orebas/ODEParameterEstimation>
- License: **GPL-3.0** (`julia/ODEParameterEstimation/LICENSE`).
- Vendored at commit `7f2b313`. Authored by Oren Bassik et al.

### julia/GaussianProcesses.jl/

- Upstream: <https://github.com/STOR-i/GaussianProcesses.jl>
- License: **MIT** (`julia/GaussianProcesses.jl/LICENSE`).
- Vendored at commit `9a538305` (tag `v0.12.5`).
- Modification: a small patch (`patches/GaussianProcesses.jl.patch`) was applied to drop a `[compat]` block in `Project.toml` so the package resolves under Julia 1.11.5's modern dependency stack. The patch is preserved verbatim under `patches/`.

### julia/mpfi.jl/

- Upstream: <https://gitlab.inria.fr/ckatsama/mpfi.jl>
- License: **MIT** (`julia/mpfi.jl/LICENSE`), copyright Christina Katsamaki.
- Vendored at commit `93719687`.
- The wrapper itself is MIT. The underlying GNU MPFI C library (which the wrapper dynamically links to via `MPFI_jll`) is GPL-licensed; that does not extend obligations to the wrapper or to this repo, since this repo distributes only the Julia source for the wrapper, not the C library.

### julia/rs.jl/

- Upstream: <https://gitlab.inria.fr/pace/rs.jl>
- License: **MIT** (`julia/rs.jl/LICENSE`), copyright Fabrice Rouillier.
- Vendored at commit `727d466b`.
- Modification: a small patch (`patches/rs.jl.patch`) was applied to drop a `[compat]` block in `Project.toml`. The patch is preserved verbatim under `patches/`.

### julia/RationalUnivariateRepresentation.jl/

- Upstream: <https://gitlab.inria.fr/newrur/RationalUnivariateRepresentation.jl>
- Authors per `Project.toml`: Alexander Demin, Fabrice Rouillier, Joao Ruiz.
- No upstream LICENSE file is present. Anyone re-using this vendored copy should consult the upstream repository or the listed authors for licensing terms.
- Vendored at version `0.0.8` (commit hash recorded in SNAPSHOT.toml).
- This component is used at runtime by paper-era ODEPE (top-level `using RationalUnivariateRepresentation`; called as `RationalUnivariateRepresentation.zdim_parameterization` inside `optimized_multishot_estimation.jl:293`). It is therefore not optional for paper-era replication.

## Pipeline scripts

The Python pipeline (`pipeline/generate_data.py`, `generate_scripts.py`,
`estimate.py`), the Julia/Mustache template
(`pipeline/templates/julia_template_for_estimation_odepe.jl`), and the
configuration files (`pipeline/config/{config.json, systems.json}`) were
copied from <https://github.com/sumiya11/no-matlab-no-worry> at commit
`0b6d8fbd7` (2025-10-08). The upstream repo carries no explicit LICENSE
file at the top level; ODEPE-relevant scripts only have been included.

## Data

The CSV data under `data/` (source CSVs from October and September 2025
benchmark runs, plus the per-experiment preserved files at the
`results/october_5_2025/filetree/odepe/` paths inside no-matlab-no-worry)
is benchmark output produced by the paper's authors. Re-distribution
within this archive is at the authors' discretion.

## Summary of obligations

Anyone building on this archive must:

- Comply with GPL-3.0 (the top-level license, inherited from ODEParameterEstimation).
- Preserve the per-package LICENSE files for the MIT-licensed vendored components.
- Treat the RationalUnivariateRepresentation.jl source as having no explicit upstream license and consult the listed authors before any re-distribution beyond this archive.
