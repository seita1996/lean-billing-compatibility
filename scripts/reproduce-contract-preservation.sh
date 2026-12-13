#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

lake build +Experiments.UsageChange
output=$(lake env lean -DwarningAsError=true Experiments/ContractPreservation.lean) || {
  printf '%s\n' "$output" >&2
  exit 1
}
printf '%s\n' "$output"
printf '%s\n' "$output" | awk -v expected=4 -v suite=contract-preservation -f scripts/check-axioms.awk
echo 'All contract preservation checks matched the expected outcomes.'
