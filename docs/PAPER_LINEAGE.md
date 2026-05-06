# Lineage: which paper, which run, where

This snapshot is associated with the manuscript:

> Bassik, O.; Demin, A.; Ovchinnikov, A.
> *Making Algebraic Parameter Estimation Practical for Noisy Data via Gaussian Process Regression.*
> IEEE submission, 2026.

## The data this snapshot reproduces

The paper's `combined_results_filtered.csv` (in the paper repo at
`dataset_package/combined_results_filtered.csv`) is the result of:

1. Running the benchmark suite at `sumiya11/no-matlab-no-worry@0b6d8fbd`
   on 2025-10-05 against ODEPE @ 7f2b313, producing
   `results/october_5_2025/result.csv` (3300 rows: odepe, odepe_polish,
   amigo2_0_10, sciml).
2. Running a separate benchmark at the same commit on 2025-09-16 with
   wider AMIGO2 search bounds, producing
   `results/september_16_2025_search_bound_100/result.csv` (550 rows:
   amigo2_0_100).
3. Combining and oracle-best-preprocessing on 2025-11-11 into the 2750-row
   `combined_results_filtered.csv`.

This snapshot captures (1) for the ODEPE-side variants. AMIGO2 (which
needs MATLAB) and SciML (separate Julia env) are not vendored; they
would each be a separate snapshot if reviewers asked for them.

## Snapshot version → paper version mapping

| snapshot tag | paper version | notes |
| --- | --- | --- |
| `v1.0` | initial IEEE submission | this archive |

Successor snapshot tags will list the paper-revision identifier they
correspond to (e.g. `v1.1` might be the rev2 submission or a
camera-ready run).

## How to find which paper experiment a recovered row corresponds to

Per-experiment ID format: `<system>_<instance>_<noise_label>`. The
1100 directories under `data/per_experiment/` are indexed by these
IDs. The variant (odepe vs odepe_polish) lives one level up in the
path.

To find the paper's exact recovered values for, say,
`crauste_3_1em2` under odepe_polish:

```python
import pandas as pd, ast
df = pd.read_csv("dataset_package/combined_results_filtered.csv")
row = df[(df.id == "crauste_3_1em2") & (df.run == "odepe_polish")].iloc[0]
print(ast.literal_eval(row.result))
```

The same row, in this snapshot, lives at:

```
data/per_experiment/odepe_polish/crauste_3_1em2/result.csv
```

with the 16-ish polynomial-system candidates ODEPE actually returned.
The paper's `result` column is the oracle-best of those candidates.
