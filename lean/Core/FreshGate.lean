import Core.LastRow

/-!
# A single operator order checks an entire fresh layer

The old carrier is assumed live. The packet can otherwise be a
superposition. Read one angular order M as a polynomial, not just its
constant term. The defect in its eigenvalue equation is the precise
on/off datum. Its output needs N−M rows at conductor N=pM.
-/

namespace Core.FreshGate

open Polynomial Core.OffsetJet Core.RootRing Core.OrbitTone Core.OriginTransfer
open Core.WalkHarmonic Core.JetTransport Core.NextDigit

noncomputable section

variable {p k : ℕ} [Fact p.Prime] {R : Type*} [Field R] {z ξ : R}

/-- Normalized Hasse derivative on the local angular port. -/
def lens (M : ℕ) (w : Cell p) := rotor (ZMod p) ^ M * hasseDeriv M w

theorem lens_atom (m M : ℕ) :
    lens M (tag p m) = C ((tag p m).coeff M) * tag p m := by
  have choose : hasseDeriv M (tag p m) =
      C ((tag p m).coeff M) * tag p (m - M) := by
    ext i
    rw [hasseDeriv_coeff, coeff_C_mul]
    simp only [tag,rotor,coeff_one_add_X_pow]
    have h := Nat.choose_mul (n := m) (k := i + M) (s := M) (Nat.le_add_left _ _)
    rw [Nat.add_sub_cancel] at h
    exact_mod_cast (congrArg (fun a : ℕ ↦ (a : ZMod p)) (by rw [mul_comm]; exact h))
  by_cases small : m < M
  · rw [lens,choose]
    simp [tag,rotor,coeff_one_add_X_pow, Nat.choose_eq_zero_of_lt small]
  rw [lens,choose,mul_left_comm]
  unfold tag
  rw [← pow_add, Nat.add_sub_of_le (le_of_not_gt small)]

/-- Explicit rows of a single observation, in characteristic p. -/
theorem line (w : Cell p) (i k : ℕ) :
    (lens (p ^ k) w).coeff i =
      ((↑((i + p ^ k).choose (p ^ k))) : ZMod p) * w.coeff (i + p ^ k) +
      (↑(i.choose (p ^ k)) : ZMod p) * w.coeff i := by
  rw [lens,rotor,add_pow_char_pow _ _ p,one_pow,add_mul,one_mul,coeff_add,
    hasseDeriv_coeff,coeff_X_pow_mul']
  split
  · next hi => rw [hasseDeriv_coeff, Nat.sub_add_cancel hi]
  · next hi => simp [Nat.choose_eq_zero_of_lt (not_le.mp hi)]

/-- At every row below the next conductor and above the old mark
the highest coefficient in that equation has nonzero multiplier. -/
theorem pivot {i : ℕ} (low : p ^ k ≤ i) (high : i < p ^ (k + 1)) :
    (↑(i.choose (p ^ k)) : ZMod p) ≠ 0 := by
  have hp := (Fact.out : p.Prime).pos
  have pos : 0 < p ^ k := by positivity
  have digit := digit_rule (p := p) i k
  simp only [tag,rotor,coeff_one_add_X_pow] at digit
  rw [digit, ne_eq, ZMod.natCast_eq_zero_iff]
  have least := Nat.le_div_iff_mul_le pos |>.mpr (by simpa using low : 1 * p ^ k ≤ i)
  have most : i / p ^ k < p := (Nat.div_lt_iff_lt_mul pos).mpr (by rwa [pow_succ'] at high)
  exact Nat.not_dvd_of_pos_of_lt least most

/-- The detector compares normalized derivatives through N−M rows.
Equal response and equal low input force equal high input. -/
theorem recover {w v : Cell p} (β : ZMod p)
    (left : agree (p ^ (k + 1) - p ^ k) (lens (p ^ k) w) (C β * w))
    (right : agree (p ^ (k + 1) - p ^ k) (lens (p ^ k) v) (C β * v))
    (low : agree (p ^ k) w v) : agree (p ^ (k + 1)) w v := by
  rw [agree_iff] at left right low ⊢
  intro i
  induction i using Nat.strong_induction_on with
  | h i ih =>
    intro high
    by_cases old : i < p ^ k
    · exact low _ old
    let j := i - p ^ k
    have live : 0 < p ^ k := pow_pos (Fact.out : p.Prime).pos _
    have room : j < p ^ (k + 1) - p ^ k := by omega
    have identity : j + p ^ k = i := by omega
    have a := left j room
    have b := right j room
    rw [line,coeff_C_mul,identity,ih j (by omega) (by omega)] at a
    rw [line,coeff_C_mul,identity] at b
    exact mul_left_cancel₀ (pivot (le_of_not_gt old) high)
      (add_right_cancel (a.trans b.symm))

def test (p k : ℕ) (w : Cell p) : Prop :=
  agree (p ^ (k + 1) - p ^ k) (lens (p ^ k) w) (C (w.coeff (p ^ k)) * w)

theorem passes_tag {m : ℕ} {w : Cell p} (same : agree (p ^ (k + 1)) w (tag p m)) :
    test p k w := by
  have hp := (Fact.out : p.Prime).one_lt
  have gap : p ^ k < p ^ (k + 1) := pow_lt_pow_right₀ hp (Nat.lt_succ_self k)
  rw [agree_iff] at same
  rw [test,agree_iff]
  intro i hi
  have image := congrArg (fun g : Cell p ↦ g.coeff i) (lens_atom (p := p) m (p ^ k))
  rw [line, coeff_C_mul] at image
  rw [line, coeff_C_mul, same i (by omega), same (i + p ^ k) (by omega), same _ gap]
  exact image

theorem single_gate (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (hx : IsPrimitiveRoot ξ (p ^ (k + 1 + 1))) {w : Cell p}
    (old : first z w (k + 1) ≠ 0) :
    first ξ w (k + 1 + 1) ≠ 0 ↔ test p (k + 1) w := by
  constructor
  · intro active
    obtain ⟨m,_,read⟩ := (rotor_iff hx w).mp active
    exact passes_tag read
  · intro check
    obtain ⟨a,small,classA⟩ := (rotor_iff hz w).mp old
    let M := p ^ (k + 1)
    let j := (w.coeff M).val
    let m := a + M * j
    have prime := (Fact.out : p.Prime).pos
    have new : m < p ^ (k + 1 + 1) := by
      have pos : 0 < M := by positivity
      have lt : j < p := ZMod.val_lt _
      have right := Nat.mul_le_mul_left M (show j + 1 ≤ p from lt)
      rw [Nat.mul_succ] at right
      rw [pow_succ]
      change a + M * j < M * p
      change a < M at small
      omega
    have selected : (tag p m).coeff M = w.coeff M := by
      have eq := full_turns (p := p) a j (k + 1)
      have gone : (tag p a).coeff M = 0 := by
        simp [tag,rotor,coeff_one_add_X_pow,Nat.choose_eq_zero_of_lt (show a < M from small)]
      change (tag p m).coeff M = (tag p a).coeff M + j at eq
      rw [eq,gone,zero_add]
      exact ZMod.natCast_zmod_val _
    have retained : agree M w (tag p m) := by
      rw [agree_iff]
      intro i hi
      have wheel : a ≡ m [MOD M] := by
        show a % M = (a + M * j) % M
        simp
      exact ((agree_iff _ _).mp classA i hi).trans
        ((agree_iff _ _).mp ((agreement a m _).mpr wheel) i hi)
    refine (rotor_iff hx w).mpr ⟨m,new,?_⟩
    apply recover (w.coeff M) check _ retained
    rw [lens_atom, selected]
    rw [agree_iff]
    exact fun _ _ ↦ rfl

/-- The activity of the next port is invariant under every common
turn, in particular under the +2 choice on a single input. -/
theorem shifted_test (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (hx : IsPrimitiveRoot ξ (p ^ (k + 1 + 1))) {w : Cell p}
    (old : first z w (k + 1) ≠ 0) (d : ℕ) :
    test p (k + 1) (w * tag p d) ↔ test p (k + 1) w := by
  have probe {v : R} {j : ℕ} (root : IsPrimitiveRoot v (p ^ j)) :
      first v (w * tag p d) j ≠ 0 ↔ first v w j ≠ 0 := by
    have hp := (Fact.out : Nat.Prime p).pos
    rw [← mul_ne_zero_iff_left (pow_ne_zero d (root.ne_zero (by positivity))), rotates root]
  rw [← single_gate hz hx ((probe hz).mpr old), ← single_gate hz hx old, probe hx]

/-- The measured quantity is the actual signed two-arm tone. Only
the lower input needs an angular check. -/
theorem signed_gate (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (hx : IsPrimitiveRoot ξ (p ^ (k + 1 + 1))) (visible : ξ ^ 2 + 1 ≠ 0)
    {w : Cell p} (old : first z w (k + 1) ≠ 0) :
    both ξ w (k + 1 + 1) ≠ 0 ↔ test p (k + 1) w := by
  have hp := (Fact.out : Nat.Prime p).pos
  rw [← mul_ne_zero_iff_left (pow_ne_zero 2 (hx.ne_zero (by positivity))), paired hx,
    mul_ne_zero_iff_left visible, single_gate hz hx old]

/-- The paired test is invariant under displacement after correction
for the actual signed phase. The old port can be the only source of a. -/
theorem signed_output (hz : IsPrimitiveRoot z (p ^ (k + 1)))
    (hx : IsPrimitiveRoot ξ (p ^ (k + 1 + 1))) {w : Cell p} {a : ℕ}
    (old : first z w (k + 1) ≠ 0) (small : a < p ^ (k + 1))
    (atAngle : agree (p ^ (k + 1)) w (tag p a))
    (ok : test p (k + 1) w) (d : ℕ) :
    let M := p ^ (k + 1)
    let c := (w.coeff M).val
    ξ ^ (a + M * c + d + 2) * both ξ (w * tag p d) (k + 1 + 1) =
      ξ ^ p * (ξ ^ 2 + 1) := by
  let M := p ^ (k + 1)
  have active := (single_gate hz hx old).mpr ok
  obtain ⟨m,tiny,full⟩ := (rotor_iff hx w).mp active
  have short : M < p ^ (k + 1 + 1) :=
    pow_lt_pow_right₀ (Fact.out : p.Prime).one_lt (Nat.lt_succ_self _)
  have same : m ≡ a [MOD M] := by
    rw [← agreement m a _ (p := p), agree_iff]
    exact fun i hi ↦ ((agree_iff _ _).mp full i (hi.trans short)).symm.trans
      ((agree_iff _ _).mp atAngle i hi)
  have positive : 0 < M := pow_pos (Fact.out : Nat.Prime p).pos _
  have birth : (w.coeff M).val = m / M := by
    have high : m / M < p := (Nat.div_lt_iff_lt_mul positive).mpr
      (by rwa [pow_succ'] at tiny)
    rw [(agree_iff _ _).mp full _ short]
    unfold M
    rw [digit_rule, ZMod.val_natCast, Nat.mod_eq_of_lt high]
  have time : a + M * (w.coeff M).val = m := by
    have low : m % M = a := (show m % M = a % M from same).trans (Nat.mod_eq_of_lt small)
    rw [birth,← low, Nat.mod_add_div]
  have hp := (Fact.out : p.Prime).pos
  have alive := hx.ne_zero (by positivity)
  dsimp only
  change ξ ^ (a + M * (w.coeff M).val + d + 2) * _ = _
  rw [time,pow_add,mul_assoc,paired hx,pow_add,mul_left_comm _ (ξ ^ 2 + 1),mul_assoc,
    rotates hx,same_reading _ full,← phase_law hx m]
  ring

/-- The last output of the angular detector can carry the whole
decision. This statement is about its number of coefficient rows,
without any inference about other possible measurements. -/
def residual (p k : ℕ) (w : Cell p) : Cell p :=
  lens (p ^ k) w - C (w.coeff (p ^ k)) * w

theorem defect_prefix {w v : Cell p} {B : ℕ} (large : p ^ k < B) (h : agree B w v) :
    agree (B - p ^ k) (residual p k w) (residual p k v) := by
  rw [agree_iff] at h ⊢
  intro i hi
  rw [residual,residual,coeff_sub,coeff_sub,line,line,coeff_C_mul,coeff_C_mul,
    h _ large, h i (by omega), h (i + p ^ k) (by omega)]

theorem order_test (w : Cell p) :
    test p k w ↔ ∀ i < p ^ (k + 1) - p ^ k, (residual p k w).coeff i = 0 := by
  simp only [test, agree_iff, residual, coeff_sub,sub_eq_zero]

/-- The old harmonic remains active on the two equal records. No
activity at the new height is among the premises for the second word. -/
theorem last_residual {w v : Cell p} (odd : p ≠ 2)
    (hz : IsPrimitiveRoot z (p ^ (k + 1))) (hx : IsPrimitiveRoot ξ (p ^ (k + 1 + 1)))
    (active : first ξ w (k + 1 + 1) ≠ 0) (dark : first ξ v (k + 1 + 1) = 0)
    (old : agree (p ^ (k + 1 + 1) - 1) w v) :
    let m := p ^ (k + 1 + 1) - p ^ (k + 1) - 1
    (∀ i < m, (residual p (k + 1) v).coeff i = 0) ∧
      (residual p (k + 1) v).coeff m ≠ 0 := by
  have hp := (Fact.out : Nat.Prime p).two_le
  have wide : p ^ (k + 1) < p ^ (k + 1 + 1) - 1 := by
    have top : 0 < p ^ (k + 1) := by positivity
    have hi := Nat.mul_le_mul_left (p ^ (k + 1)) (show 3 ≤ p by omega)
    rw [pow_succ p (k + 1)]
    omega
  obtain ⟨a,_,portion⟩ := (rotor_iff hx _).mp active
  have low : first z v (k + 1) ≠ 0 := by
    rw [rotor_iff hz]
    have pos := pow_pos (Fact.out : p.Prime).pos (k + 1)
    refine ⟨a % _, Nat.mod_lt _ pos,(agree_iff _ _).mpr ?_⟩
    intro i hi
    have shared := (agree_iff _ _).mp old i (hi.trans wide)
    rw [← shared,(agree_iff _ _).mp portion i (by omega)]
    exact (agree_iff _ _).mp (Core.RootRing.reduce p a _) i hi
  have mute : ¬ test p (k + 1) v :=
    fun hit ↦ (single_gate hz hx low).mpr hit dark
  have valid := (order_test _).mp (passes_tag portion)
  have twin := (agree_iff _ _).mp (defect_prefix wide old)
  let m := p ^ (k + 1 + 1) - p ^ (k + 1) - 1
  have short (i : ℕ) (hi : i < m) : (residual p (k + 1) v).coeff i = 0 :=
    (twin i (by unfold m at hi; omega)).symm.trans (valid i (by unfold m at hi; omega))
  refine ⟨short,?_⟩
  intro zero
  apply mute
  rw [order_test]
  intro i small
  change (residual p (k + 1) v).coeff m = 0 at zero
  rcases lt_or_eq_of_le (show i ≤ m by unfold m; omega) with lt | eq
  · exact short i lt
  · rwa [eq]

end
end Core.FreshGate
