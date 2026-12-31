import MoireRotate

/-!
# BriseSoleil, Part I

The shadow test reads the physical center chosen by a turn.
-/

namespace BriseSoleil

local notation "ℕ" => Nat

/--
I.1. A prime is at least two. Its only divisors are one and itself.
-/
def Prime (p : ℕ) : Prop :=
  2 ≤ p ∧ ∀ d : ℕ, d ∣ p → d = 1 ∨ d = p

/--
I.2. A twin center has a prime on each side, one unit away.
-/
def TwinCenter (t : ℕ) : Prop :=
  Prime (t - 1) ∧ Prime (t + 1)

/-
A turn d selects the physical center t + d before either flank is read.
Use signed coordinates so a left turn can cross the origin without clipping.
-/
def turned (t : ℕ) (d : Int) : Int :=
  (t : Int) + d

/--
I.3. The prime at index n casts a shadow on a center when a flank is
strictly past 2n and is a multiple of that prime with multiplier at least 2.

The caller supplies the prime table. The cutoff uses its index n.
-/
def Shadow (primeAt : ℕ → ℕ) (n t : ℕ) (d : Int) : Prop :=
  let c := turned t d
  let p := primeAt n
  let strike (q : Int) :=
    (2 * n : ℕ) < q ∧ ∃ k : ℕ, 2 ≤ k ∧ q = (k * p : ℕ)
  Prime p ∧ (strike (c - 1) ∨ strike (c + 1))

/--
Reserve one extra beat beyond the largest turn for either flank.
-/
def margin (D : ℕ) : ℕ :=
  D + 1

/--
One fixed input range covers both reads for every turn between -D and D.
The physical center t starts in [a, a + width).
-/
theorem flanks_fit {a width D t : ℕ} {d : Int}
    (inside : a ≤ t ∧ t < a + width)
    (turn : -(D : Int) ≤ d ∧ d ≤ (D : Int)) :
    (a : Int) - margin D ≤ turned t d - 1 ∧
    turned t d + 1 < (a : Int) + width + margin D := by
  unfold turned margin
  omega

end BriseSoleil
