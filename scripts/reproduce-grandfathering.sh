#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

echo '== PriceRevision: old and current tariffs =='
lake build +Billing.PriceRevision +Billing.Cases

echo '== Migration tests, counterexample, and axiom audit =='
output=$(lake env lean -DwarningAsError=true Experiments/Grandfathering.lean) || {
  printf '%s\n' "$output" >&2
  exit 1
}
printf '%s\n' "$output"
if ! printf '%s\n' "$output" | awk '
  /^Legacy fixed expected bills: [0-9]+ passed$/ { next }
  /^Wrong migration: [0-9]+\/[0-9]+ legacy cases mismatch$/ { next }
  /^Witness bills \(Original, PriceRevision correct migration, PriceRevision wrong migration\): \([0-9]+, [0-9]+, [0-9]+\)$/ { next }
  { print }
' | awk -v expected=7 -v suite=grandfathering -f scripts/check-axioms.awk; then
  echo 'Axiom audit failed: expected 7 declarations using only the allowed axioms.' >&2
  exit 1
fi
echo 'All PriceRevision experiment checks matched the expected outcomes.'
