import Plausible
import Experiments.Regression

open Plausible

namespace Billing.Search

def samplePlan : Gen V1.Plan := do
  let index ← Gen.choose Nat 0 1 (by decide)
  return if index.val = 0 then .basic else .pro

/-- Both Nat fields use Plausible's standard size-dependent sampler. -/
def smallInput : Gen V1.Input := do
  return ⟨← samplePlan, ← SampleableExt.interpSample Nat, ← SampleableExt.interpSample Nat⟩

/-- Exercise positive usage and discounts above the base, for both plans. -/
def excessInput : Gen V1.Input := do
  let plan ← samplePlan
  let usage ← SampleableExt.interpSample Nat
  let excess ← SampleableExt.interpSample Nat
  return ⟨plan, usage + 1, (V1.tariff plan).base + 1 + excess⟩

instance : Shrinkable V1.Input where
  shrink x :=
    let edge := (V1.tariff x.plan).base + 1
    let discounts := (if edge < x.discount then [edge] else []) ++ Shrinkable.shrink x.discount
    (Shrinkable.shrink x.usage).map (fun usage => { x with usage := usage }) ++
      discounts.map (fun discount => { x with discount := discount })

def config : Configuration :=
  { randomSeed := some 42, numInst := 100, maxSize := 100, numRetries := 10 }

inductive Outcome where
  | noCounterexample
  | found
  | gaveUp
  deriving DecidableEq, Repr

def run (label : String) (p : Prop) [Testable p]
    (expected : Outcome) (cfg : Configuration) : IO Unit := do
  IO.println s!"{label} (seed={cfg.randomSeed}, numInst={cfg.numInst}, maxSize={cfg.maxSize}, numRetries={cfg.numRetries})"
  let observed ←
    match ← Testable.checkIO p cfg with
    | .success _ =>
      IO.println "  no counterexample found"
      pure Outcome.noCounterexample
    | .failure _ details shrinks =>
      IO.println s!"  counterexample (successful shrinks: {shrinks})"
      for detail in details do
        IO.println s!"  {detail}"
      pure Outcome.found
    | .gaveUp slots =>
      IO.println s!"  gave up (slots with no qualifying sample: {slots})"
      pure Outcome.gaveUp
  unless observed = expected do
    throw (IO.userError s!"{label}: expected {repr expected}, observed {repr observed}")

def search (label : String) (generator : Gen V1.Input) (candidate : V2.Input → Nat)
    (expected : Outcome) (cfg : Configuration := config) : IO Unit :=
  letI := SampleableExt.mkSelfContained generator
  run label (NamedBinder "x" (V2.Compatible candidate)) expected cfg

#eval search "normal / standard" smallInput V2.bill .noCounterexample
#eval search "mutation / standard" smallInput Regression.bill .noCounterexample
#eval search "mutation / larger maxSize" smallInput Regression.bill .found
  { config with maxSize := 400 }
#eval search "mutation / targeted" excessInput Regression.bill .found
#eval search "repaired / targeted" excessInput V2.bill .noCounterexample

def guarded (label : String) (generator : Gen V1.Input) (expected : Outcome) : IO Unit :=
  letI := SampleableExt.mkSelfContained generator
  run label
    (NamedBinder "x" (∀ x : V1.Input,
      NamedBinder "h" (x.discount > (V1.tariff x.plan).base →
        Regression.bill (V2.migrate x) = V1.bill x)))
    expected config

#eval guarded "mutation / standard with excess guard" smallInput .gaveUp
#eval guarded "mutation / targeted with excess guard" excessInput .found

-- The guard is satisfiable, even though the standard generator never reaches it.
example : (V1.tariff Regression.witness.plan).base < Regression.witness.discount := by decide

end Billing.Search
