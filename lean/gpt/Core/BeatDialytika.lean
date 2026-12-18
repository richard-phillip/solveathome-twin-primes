import Core.Beat

/-!
🔐
# BeatDialytika

Core four-state, two-dimensional dipole computed from left and right `Beat`s.

Substate              | `0` twin?           | `1` certain twin
----------------------|---------------------|--------------------
`1` unobserved-open   | `0b01` complexRest  | `0b11` twinRest
`0` actualized-closed | `0b00` notTwin      | `0b10` primeTwin
🔐
-/

namespace Core

/--
🔐
Four-state dialytika dipole in `𝔹²` where 𝔹 = {0, 1} ⊂ ℕ.
The low bit encodes observation status; high bit records twin certification.
Both `twinRest` (open/unobserved) and `primeTwin` (closed/actualized)
represent certified twin states.
🔐
-/
inductive DialytikaState where
  | notTwin
  | complexRest
  | primeTwin
  | twinRest
  deriving DecidableEq, Repr

/--
🔐
Record of left and right `Beat` observations whose dialytika state (`state`)
and 2-bit dipole (`bits`) are computed properties.
🔐
-/
structure BeatDialytika where
  left : Beat
  right : Beat
  deriving DecidableEq, Repr

namespace BeatDialytika

/--
🔐
Build a dialytika dipole from its left and right ordinary `Beat`s.
🔐
-/
@[simp]
def new (left right : Beat) : BeatDialytika :=
  { left := left, right := right }

/--
🔐
Computed four-state dialytika value from `left` and `right` `Beat`s:
- `.composite` on either flank yields `.notTwin`
- certified prime on both flanks (`.primeNode` / `.primeRest`) yields
  `.primeTwin` (both actualized) or `.twinRest` (at least one open)
- otherwise `.complexRest`.
🔐
-/
@[simp]
def state (d : BeatDialytika) : DialytikaState :=
  match d.left, d.right with
  | .composite, _          => .notTwin
  | _, .composite          => .notTwin
  | .primeNode, .primeNode => .primeTwin
  | .primeNode, .primeRest => .twinRest
  | .primeRest, .primeNode => .twinRest
  | .primeRest, .primeRest => .twinRest
  | _, _                   => .complexRest

/--
🔐
usize repr
🔐
-/
@[simp]
def bits (d : BeatDialytika) : BitVec 2 :=
  match d.state with
  | .notTwin     => 0b00#2
  | .complexRest => 0b01#2
  | .primeTwin   => 0b10#2
  | .twinRest    => 0b11#2

/--
🔐
Static `beat-dialytika-fold`:
takes `left` and `right` `Beat`s and returns a `BeatDialytika` recording both
flanks, whose `state` is queried as a computed property.
🔐
-/
@[simp]
def fold (left right : Beat) : BeatDialytika :=
  new left right

end BeatDialytika

end Core
