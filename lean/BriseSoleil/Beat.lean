/-!
# BriseSoleil beat

The wheel stores one two-bit observation per position. The low bit records
whether the position is open. The high bit records certification.
-/

namespace BriseSoleil

/--
4-state 2-bit dipole beat (`0b00`..`0b11`).
-/
inductive Beat where
  | hit
  | complexRest
  | primeNode
  | primeRest
  deriving DecidableEq, Repr

namespace Beat

/--
Two-bit encoding of a single observation.
-/
@[simp]
def bits : Beat → BitVec 2
  | hit         => 0b00#2
  | complexRest => 0b01#2
  | primeNode   => 0b10#2
  | primeRest   => 0b11#2

end Beat

end BriseSoleil
