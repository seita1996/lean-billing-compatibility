#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

echo '== Environment =='
uname -smr
lean --version
lake --version

echo '== Normal build (V1/V2, unit cases, proofs) =='
lake build

echo '== Regression and behavior-preserving refactor =='
lake build +Experiments.Regression +Experiments.Refactor Plausible
lake env lean -DwarningAsError=true Experiments/Evidence.lean

echo '== Plausible =='
lake env lean -DwarningAsError=true Experiments/Search.lean

echo '== Axiom audit =='
axioms=$(lake env lean -DwarningAsError=true Experiments/Axioms.lean)
printf '%s\n' "$axioms"
# Every declaration must report either no axioms or a subset of these kernel axioms.
printf '%s\n' "$axioms" | awk '
  / does not depend on any axioms$/ { next }
  / depends on axioms: \[/ {
    sub(/^.* depends on axioms: \[/, "")
    sub(/\]$/, "")
    count = split($0, names, ", ")
    for (i = 1; i <= count; i++)
      if (names[i] !~ /^(propext|Classical\.choice|Quot\.sound)$/) invalid = 1
    next
  }
  { invalid = 1 }
  END { exit (NR == 0 || invalid) }
'

echo '== Expected failure: stale rfl proof =='
if stale=$(lake env lean negative/StaleProof.lean 2>&1); then
  echo 'Stale proof unexpectedly succeeded' >&2
  exit 1
fi
printf '%s\n' "$stale"
printf '%s\n' "$stale" | grep -F 'error: type mismatch' >/dev/null
printf '%s\n' "$stale" | grep -F 'Billing.Refactor.bill (Billing.V2.migrate' >/dev/null
echo 'All experiment checks matched the expected outcomes.'
