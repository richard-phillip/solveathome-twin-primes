/-!
🔐
# Beat

Core four-state, two-dimensional dipole with static `fold` operator.

Substate              | `0` twin?           | `1` certain twin
----------------------|---------------------|--------------------
`1` unobserved-open   | `0b01` complexRest  | `0b11` twinRest
`0` actualized-closed | `0b00` notTwin      | `0b10` primeTwin
-/

namespace Core
/-
Complex dipole in `𝔹²` where 𝔹 = {0, 1} ⊂ ℕ.
The low bit encodes observation status; high bit records twin certification.
Both `primeRest` (open/unobserved) and `primeNode` (closed/actualized)
represent certified twin states.
-/
inductive Beat where
  | composite
  | complexRest
  | primeNode
  | primeRest
  deriving DecidableEq, Repr

namespace Beat

/--
🔐
usize repr
🔐
-/
@[simp]
def bits : Beat → BitVec 2
  | composite   => 0b00#2
  | complexRest => 0b01#2
  | primeNode   => 0b10#2
  | primeRest   => 0b11#2

/--
🔐
Static `beat-fold`:
combines two `Beat` states while rejecting contradictory `composite` + `certified_prime`
(`primeNode` / `primeRest`) pairs at compile time via `_h` (`decide`).
🔐
-/
def fold
    (a b : Beat)
    (_h :
      ¬ ((a = .composite ∧ (b = .primeNode ∨ b = .primeRest)) ∨
         ((a = .primeNode ∨ a = .primeRest) ∧ b = .composite)) := by decide)
    : Beat :=
  match a, b with
  | .composite, _          => .composite
  | _, .composite          => .composite
  | .complexRest, x        => x
  | x, .complexRest        => x
  | .primeNode, _          => .primeNode
  | _, .primeNode          => .primeNode
  | .primeRest, .primeRest => .primeRest

end Beat

end Core
