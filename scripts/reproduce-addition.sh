#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

lake build +Experiments.ContractPreservation
output=$(lake env lean -DwarningAsError=true Experiments/Addition.lean) || {
  printf '%s\n' "$output" >&2
  exit 1
}
printf '%s\n' "$output"
printf '%s\n' "$output" | awk -v expected=3 -v suite=addition -f scripts/check-axioms.awk
echo 'All addition checks matched the expected outcomes.'
