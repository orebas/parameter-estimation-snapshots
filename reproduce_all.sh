#!/usr/bin/env bash
# Run reproduce_one.sh against every per-experiment dir in data/per_experiment/.
# Wall-clock estimate: roughly 10 days serial. Use Slurm or GNU parallel for
# faster turnaround.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$REPO_ROOT/_reproduce_all_logs"
mkdir -p "$LOG_DIR"

VARIANTS=("${@:-odepe odepe_polish}")
PASS=0
FAIL=0
FAILED_IDS=()

for variant in $VARIANTS; do
    [ -d "$REPO_ROOT/data/per_experiment/$variant" ] || continue
    for ID_DIR in "$REPO_ROOT/data/per_experiment/$variant"/*; do
        ID="$(basename "$ID_DIR")"
        LOG="$LOG_DIR/${variant}_${ID}.log"
        echo "[$(date +%H:%M:%S)] $variant/$ID -> $LOG"
        if SNAPSHOT_REPRODUCE_VARIANT="$variant" \
           "$REPO_ROOT/reproduce_one.sh" "$ID" >"$LOG" 2>&1; then
            PASS=$((PASS + 1))
        else
            FAIL=$((FAIL + 1))
            FAILED_IDS+=("$variant/$ID")
        fi
    done
done

echo
echo "=========="
echo "passed: $PASS"
echo "failed: $FAIL"
if [ "$FAIL" -gt 0 ]; then
    echo "failed ids:"
    printf "  %s\n" "${FAILED_IDS[@]}"
    exit 1
fi
