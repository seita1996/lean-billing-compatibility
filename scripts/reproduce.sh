#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

echo '== Environment =='
uname -smr
lean --version
lake --version

echo '== Normal build (Original/FreePlanOnly, unit cases, proofs) =='
lake build

echo '== Regression and behavior-preserving refactor =='
lake build +Experiments.Regression +Experiments.Refactor Plausible
lake env lean -DwarningAsError=true Experiments/Evidence.lean

echo '== Plausible =='
lake env lean -DwarningAsError=true Experiments/Search.lean

echo '== Axiom audit =='
axioms=$(lake env lean -DwarningAsError=true Experiments/Axioms.lean)
printf '%s\n' "$axioms"
if ! printf '%s\n' "$axioms" | awk -v expected=21 -v suite=reproduce -f scripts/check-axioms.awk; then
  echo 'Axiom audit failed: expected 21 declarations using only the allowed axioms.' >&2
  exit 1
fi

echo '== Expected failure: stale rfl proof =='
if stale=$(lake env lean negative/StaleProof.lean 2>&1); then
  echo 'Stale proof unexpectedly succeeded' >&2
  exit 1
fi
printf '%s\n' "$stale"
printf '%s\n' "$stale" | grep -F 'error: type mismatch' >/dev/null
printf '%s\n' "$stale" | grep -F 'Billing.Refactor.bill (Billing.FreePlanOnly.migrate' >/dev/null
echo 'All experiment checks matched the expected outcomes.'
