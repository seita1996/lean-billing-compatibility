#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

lake build +Experiments.Grandfathering
output=$(lake env lean -DwarningAsError=true Experiments/Compensation.lean) || {
  printf '%s\n' "$output" >&2
  exit 1
}
printf '%s\n' "$output"
printf '%s\n' "$output" | grep -Fx '(86, 86, 109, 86)' >/dev/null
printf '%s\n' "$output" | awk '$0 != "(86, 86, 109, 86)"' |
  awk -v expected=2 -v suite=compensation -f scripts/check-axioms.awk
echo 'All compensation checks matched the expected outcomes.'
