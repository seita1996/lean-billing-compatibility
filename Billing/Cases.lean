import Billing.V1

namespace Billing.Cases

structure Case where
  name : String
  input : V1.Input
  expected : Nat

def representative : List Case :=
  [ ⟨"Basic, zero usage and discount", ⟨.basic, 0, 0⟩, 100⟩
  , ⟨"Basic, usage and discount", ⟨.basic, 3, 20⟩, 86⟩
  , ⟨"Pro, usage and discount", ⟨.pro, 4, 50⟩, 216⟩
  , ⟨"Pro, usage and no discount", ⟨.pro, 4, 0⟩, 266⟩ ]

def boundaries : List Case :=
  [ ⟨"base - 1", ⟨.basic, 3, 99⟩, 7⟩
  , ⟨"base", ⟨.basic, 3, 100⟩, 6⟩
  , ⟨"base + 1", ⟨.basic, 3, 101⟩, 5⟩
  , ⟨"subtotal - 1", ⟨.basic, 3, 105⟩, 1⟩
  , ⟨"subtotal", ⟨.basic, 3, 106⟩, 0⟩
  , ⟨"subtotal + 1", ⟨.basic, 3, 107⟩, 0⟩
  , ⟨"Pro, discount at subtotal", ⟨.pro, 1, 254⟩, 0⟩ ]

#guard representative.all (fun c => V1.bill c.input == c.expected)
#guard boundaries.all (fun c => V1.bill c.input == c.expected)

end Billing.Cases
