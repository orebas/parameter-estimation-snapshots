# Adding a new ODE system (cookbook for a new snapshot tag)

Use this when you want to extend the benchmark with a new ODE system
without changing the underlying ODEPE version. For ODEPE-version bumps,
see the README's "Snapshot tags" section instead.

## Step 1: define the system

Edit a copy of `pipeline/config/systems.json`. Each entry has this schema:

```json
{
  "name": "your_system_name",
  "state_variables": ["x1", "x2"],
  "parameter_variables": ["a", "b"],
  "measurement_variables": ["y1"],
  "ode_system": {
    "x1": "-a*x2",
    "x2": "x1/b"
  },
  "measurements": {
    "y1": "x1"
  },
  "non_identifiable": []
}
```

Keep the existing 11 systems alongside your new one if you want to
re-run them at the same time.

## Step 2: run the expansion script

```bash
./expand_with_new_system.sh /tmp/new_systems.json /tmp/results-with-new-ode
```

This:

1. Generates clean data for every (system × instance) pair in the JSON
   under the snapshot's pinned numpy seed (=0) and parameter sampler.
2. Generates noisy variants at the five paper-era noise levels using
   the multiplicative noise model from the paper-era config.
3. Renders per-experiment ODEPE script.jl files via the vendored
   Mustache template.
4. Runs ODEPE on each instance under Julia 1.11.5 and the vendored env.
5. Writes results under the chosen output directory.

Wall time per experiment ranges from ~5 minutes (harmonic-class) to
~30 minutes (crauste, biohydrogenation, daisy_mamil4).

## Step 3: fold results into the archive

```bash
mkdir -p data/per_experiment/odepe/<your_system_name>_0_0
cp -r /tmp/results-with-new-ode/filetree/tmp/<your_system_name>_0_0/* \
      data/per_experiment/odepe/<your_system_name>_0_0/
# repeat for each (instance, noise) combo
```

## Step 4: bump the manifest and tag

1. Edit `SNAPSHOT.toml`'s `[snapshot]` section: bump `version` to e.g. `1.1`
   and update `note`.
2. `git add data/per_experiment/<new>` and `git commit`.
3. `git tag v1.1` and push.
4. Zenodo (if enabled on the GitHub repo) auto-mints a fresh DOI from the new tag.

## What does NOT change

- The vendored Julia packages.
- `julia/env/Project.toml` and `Manifest.toml`.
- `pipeline/templates/`, `setup.sh`, the run scripts.

If any of those need to change, you are making a different kind of
snapshot (a version bump, not a data extension); see the README.

## Naming conventions for new systems

`<name>_<instance_index>_<noise_label>` where `noise_label` is one of
`0`, `1em8`, `1em6`, `1em4`, `1em2`. Avoid system names with hyphens
or other path-special characters.
