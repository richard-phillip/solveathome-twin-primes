/-!
# Beat (Two-Bit Dipole) and Pure Fold

Core 4-state, 2-bit dipole `Beat` (`hit`, `complexRest`, `primeNode`, `primeRest`)
and pure `Beat.fold` operator.
-/

namespace Core

/-- 4-state 2-bit dipole beat (`0b00`..`0b11`). -/
inductive Beat where
  | hit
  | complexRest
  | primeNode
  | primeRest
  deriving DecidableEq, Repr

namespace Beat

/-- Low bit marks open rest states (`complexRest`, `primeRest`); high bit marks prime states. -/
@[simp]
def bits : Beat → BitVec 2
  | hit         => 0b00#2
  | complexRest => 0b01#2
  | primeNode   => 0b10#2
  | primeRest   => 0b11#2

/-- Pure `beat-fold`: returns `complexRest` iff both beats have their rest bit set (`0b01`). -/
@[simp]
def fold (a b : Beat) : Beat :=
  if (a.bits &&& b.bits &&& 0b01#2) == 0b01#2 then complexRest else hit

theorem fold_eq_complexRest_iff (a b : Beat) :
    fold a b = complexRest ↔ (a = complexRest ∨ a = primeRest) ∧ (b = complexRest ∨ b = primeRest) := by
  cases a <;> cases b <;> decide

theorem fold_eq_hit_iff (a b : Beat) :
    fold a b = hit ↔ ¬ ((a = complexRest ∨ a = primeRest) ∧ (b = complexRest ∨ b = primeRest)) := by
  cases a <;> cases b <;> decide

theorem fold_comm (a b : Beat) : fold a b = fold b a := by
  cases a <;> cases b <;> decide

end Beat

end Core
