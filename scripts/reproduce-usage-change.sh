#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

lake build +Experiments.Compensation
output=$(lake env lean -DwarningAsError=true Experiments/UsageChange.lean) || {
  printf '%s\n' "$output" >&2
  exit 1
}
printf '%s\n' "$output"
printf '%s\n' "$output" | awk -v expected=3 -v suite=usage-change -f scripts/check-axioms.awk
echo 'All usage change checks matched the expected outcomes.'
