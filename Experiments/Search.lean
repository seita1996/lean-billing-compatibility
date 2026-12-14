import Plausible
import Experiments.Regression

open Plausible

namespace Billing.Search

def samplePlan : Gen Original.Plan := do
  let index ← Gen.choose Nat 0 1 (by decide)
  return if index.val = 0 then .basic else .pro

/-- 利用量と割引額はどちらも、試行のサイズを上限とする標準の自然数生成器で選ぶ。 -/
def smallInput : Gen Original.Input := do
  return ⟨← samplePlan, ← SampleableExt.interpSample Nat, ← SampleableExt.interpSample Nat⟩

/-- どちらのプランでも、利用量が正で割引額が基本料金を超える入力を直接作る。 -/
def excessInput : Gen Original.Input := do
  let plan ← samplePlan
  let usage ← SampleableExt.interpSample Nat
  let excess ← SampleableExt.interpSample Nat
  return ⟨plan, usage + 1, (Original.tariff plan).base + 1 + excess⟩

-- 反例を簡単にするため、プランを保ったまま件数や割引額を減らす。基本料金の 1 円上も候補にする。
instance : Shrinkable Original.Input where
  shrink x :=
    let edge := (Original.tariff x.plan).base + 1
    let discounts := (if edge < x.discount then [edge] else []) ++ Shrinkable.shrink x.discount
    (Shrinkable.shrink x.usage).map (fun usage => { x with usage := usage }) ++
      discounts.map (fun discount => { x with discount := discount })

-- この設定では標準の自然数生成器の上限は 99。最も安い基本料金 100 円にも届かない。
def config : Configuration :=
  { randomSeed := some 42, numInst := 100, maxSize := 100, numRetries := 10 }

-- 反例が見つからない場合と、前提を満たす入力すら得られない場合を区別する。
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

def search (label : String) (generator : Gen Original.Input) (candidate : FreePlanOnly.Input → Nat)
    (expected : Outcome) (cfg : Configuration := config) : IO Unit :=
  letI := SampleableExt.mkSelfContained generator
  run label (NamedBinder "x" (FreePlanOnly.Compatible candidate)) expected cfg

#eval search "normal / standard" smallInput FreePlanOnly.bill .noCounterexample
#eval search "mutation / standard" smallInput Regression.bill .noCounterexample
#eval search "mutation / larger maxSize" smallInput Regression.bill .found
  { config with maxSize := 400 }
#eval search "mutation / targeted" excessInput Regression.bill .found
#eval search "repaired / targeted" excessInput FreePlanOnly.bill .noCounterexample

-- 割引額が基本料金を超えた入力だけを採用する。前提を付けても生成範囲は広がらない。
def guarded (label : String) (generator : Gen Original.Input) (expected : Outcome) : IO Unit :=
  letI := SampleableExt.mkSelfContained generator
  run label
    (NamedBinder "x" (∀ x : Original.Input,
      NamedBinder "h" (x.discount > (Original.tariff x.plan).base →
        Regression.bill (FreePlanOnly.migrate x) = Original.bill x)))
    expected config

#eval guarded "mutation / standard with excess guard" smallInput .gaveUp
#eval guarded "mutation / targeted with excess guard" excessInput .found

-- 今回の標準設定で前提を満たす入力が出ないのは、前提が矛盾するためではない。具体例で確認する。
example : (Original.tariff Regression.witness.plan).base < Regression.witness.discount := by decide

end Billing.Search
