import Locksmith

/-!
# Primorial stages

One period supplies source slots. A signed turn retains its carry.
The destination is certified in the effective range of the next fold.
-/

namespace BriseSoleil

local notation "ℕ" => Nat

/--
The stage ends at prime p and folds in the next prime r.
-/
def Next (p r : ℕ) : Prop :=
  Prime p ∧ Prime r ∧ p < r ∧ ∀ q, p < q → q < r → ¬ Prime q

def primorial : ℕ → ℕ
  | 0 => 1
  | p + 1 =>
    let m := primorial p
    if Prime (p + 1) then m * (p + 1) else m

theorem primorial_pos (p : ℕ) :
    0 < primorial p := by
  induction p with
  | zero => exact Nat.zero_lt_one
  | succ p ih =>
    rw [primorial]
    split
    · exact Nat.mul_pos ih (Nat.succ_pos p)
    · exact ih

/--
Open slots in [1, m]. The last slot represents residue zero.
-/
def slots (m : ℕ) : List ℕ :=
  (List.range' 1 m).filter fun t =>
    (t - 1).Coprime m ∧ (t + 1).Coprime m

theorem seam {m : ℕ} (pos : 0 < m) :
    m ∈ slots m := by
  rw [slots, List.mem_filter, List.mem_range'_1, decide_eq_true_eq]
  refine ⟨⟨pos, by omega⟩, ?_, ?_⟩
  · rw [Nat.coprime_iff_gcd_eq_one, Nat.gcd_comm]
    rw [← Nat.gcd_sub_self_left (show m - 1 ≤ m by omega)]
    rw [show m - (m - 1) = 1 by omega, Nat.gcd_one_left]
  · rw [Nat.coprime_iff_gcd_eq_one, Nat.add_comm, Nat.gcd_add_self_left]
    exact Nat.gcd_one_left m

/--
For t in [1, m] and c in [lo, hi), all shifts c - t lie in
[lo - m, hi - 1). Compute these bounds once before searching.
-/
def turns (w : Window) (m : ℕ) : List Int :=
  (List.range (w.hi + m - (w.lo + 1))).map fun (i : ℕ) =>
    (w.lo : Int) - m + i

theorem turn_mem {w : Window} {m t c : ℕ}
    (slot : t ∈ slots m) (inside : w.lo ≤ c ∧ c < w.hi) :
    (c : Int) - t ∈ turns w m := by
  have bounds := (List.mem_range'_1.mp (List.mem_filter.mp slot).1)
  refine List.mem_map.mpr ⟨c + m - (w.lo + t), List.mem_range.mpr ?_, ?_⟩
  · omega
  · omega

/--
One permitted turn places a twin in the effective range.
-/
def Rotation (p r : ℕ) : Prop :=
  let m := primorial p
  let w := Window.front p r
  ∃ d ∈ turns w m, ∃ c, c ∈ Locksmith.twins w (slots m) d

theorem rotation_iff (p r : ℕ) :
    Rotation p r ↔
      ∃ c, p + 2 < c + 1 ∧ c + 1 < r * r ∧ TwinCenter c := by
  constructor
  · rintro ⟨d, _, c, hit⟩
    obtain ⟨_, lo, hi, twin⟩ := Locksmith.mem_twins.mp hit
    obtain ⟨left, right⟩ := (front_iff p r c).mp ⟨lo, hi⟩
    exact ⟨c, left, right, twin⟩
  · rintro ⟨c, lo, hi, twin⟩
    have inside := (front_iff p r c).mpr ⟨lo, hi⟩
    have slot := seam (primorial_pos p)
    refine ⟨_, turn_mem slot inside, c, Locksmith.mem_twins.mpr ?_⟩
    refine ⟨⟨_, slot, ?_⟩, inside.1, inside.2, twin⟩
    unfold turned
    omega

end BriseSoleil
