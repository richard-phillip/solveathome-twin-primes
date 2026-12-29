import Core.HistoryControl

/-!
# Assemble whole component prescriptions on an unlimited family

Different moduli are used only to compute the projection of the same
chosen element. The force of agreement at all prime powers gives the
reduction law even when the full prescription is infinite.
-/
namespace Core.WholeSource

open Core.ForwardPhase Core.MixedClock Core.SingleScar Core.EarlierSelf
open Core.SourceTime Core.PulseLoss

theorem namedAt (z : ℕ → Branch) (D : ℕ) (pos : 0 < D) :
    ∃ w : Branch, ∀ p, Nat.Prime p → p ∣ D → ∀ j : ℕ, w.val (p^j) = (z p).val (p^j) := by
  induction D using Nat.strong_induction_on with
  | h D ih =>
    by_cases unit : D=1
    · exact ⟨ofNat 0,fun p hp d => False.elim (hp.not_dvd_one (unit ▸ d))⟩
    obtain ⟨p,hp,div⟩ := Nat.exists_prime_and_dvd unit
    obtain ⟨r,eq⟩ := div
    have posR := Nat.pos_of_dvd_of_pos (show r ∣ D from ⟨p,by rw [eq,mul_comm]⟩) pos
    have smaller : r < D := by rw [eq]; exact lt_mul_of_one_lt_left posR hp.one_lt
    obtain ⟨w,right⟩ := ih r smaller posR
    refine ⟨splice p hp w (z p),?_⟩
    intro q hq paid j
    by_cases same : p=q
    · subst q;exact atPrime _ hp _ _ _
    have skip := hq.coprime_iff_not_dvd.mp ((Nat.coprime_primes hq hp).mpr (Ne.symm same))
    have avoid := hp.coprime_iff_not_dvd.mp ((Nat.coprime_primes hp hq).mpr same)
    rw [eq,hq.dvd_mul,or_iff_right skip] at paid
    rw [offPrime _ _ _ _ _ (pow_pos hq.pos _) (fun d => avoid (hp.dvd_of_dvd_pow d))]
    exact right _ hq paid j

theorem fromPowers (x w : Branch) (M : ℕ) (pos : 0 < M)
    (rows : ∀ p, Nat.Prime p → p ∣ M → ∀ j : ℕ, x.val (p^j) = w.val (p^j)) :
    x.val M = w.val M := by
  have proj (p k : ℕ) (hp : Nat.Prime p) (pay : p^k ∣ M) :
      x.val M ≡ w.val M [MOD p^k] := by
    by_cases zero : k=0
    · simp [zero,Nat.ModEq,Nat.mod_one]
    have h := reduceRow x (pow_pos hp.pos _) pos pay
    rw [rows p hp ((dvd_pow_self p zero).trans pay)] at h
    exact h.trans (reduceRow w (pow_pos hp.pos _) pos pay).symm
  have eq : x.val M ≡ w.val M [MOD M] := by
    rcases le_total (x.val M) (w.val M) with h|h
    · exact (Nat.modEq_iff_dvd' h).mpr ((Nat.dvd_iff_prime_pow_dvd_dvd _ M).mpr
        (fun p k hp d => (Nat.modEq_iff_dvd' h).mp (proj p k hp d)))
    · exact ((Nat.modEq_iff_dvd' h).mpr ((Nat.dvd_iff_prime_pow_dvd_dvd _ M).mpr
        (fun p k hp d => (Nat.modEq_iff_dvd' h).mp (proj p k hp d).symm))).symm
  unfold Nat.ModEq at eq
  rwa [Nat.mod_eq_of_lt (x.lt _ pos),Nat.mod_eq_of_lt (w.lt _ pos)] at eq

noncomputable section
open scoped Classical

def block (z : ℕ → Branch) (M : ℕ) : Branch :=
  if pos : 0 < M then (namedAt z M pos).choose else ofNat 0

theorem reads (z : ℕ → Branch) (M : ℕ) (pos : 0 < M) (p : ℕ)
    (hp : Nat.Prime p) (div : p ∣ M) (j : ℕ) :
    (block z M).val (p^j) = (z p).val (p^j) := by
  rw [block,dif_pos pos]
  exact (namedAt z M pos).choose_spec p hp div j

/-- One branch computed before any launch or time is requested. -/
def assemble (z : ℕ → Branch) : Branch where
  val M := (block z M).val M
  zero := (block z 0).zero
  lt M pos := (block z M).lt M pos
  reduce M N hm hn d := by
    rw [(block z N).reduce _ _ hm hn d]
    exact fromPowers _ _ M hm fun p hp div j =>
      (reads z N hn p hp (div.trans d) j).trans (reads z M hm p hp div j).symm

theorem installed (z : ℕ → Branch) (p : ℕ) (hp : Nat.Prime p) (j : ℕ) :
    (assemble z).val (p^j) = (z p).val (p^j) := by
  cases j with
  | zero =>
    rw [pow_zero,Nat.lt_one_iff.mp ((assemble z).lt _ (by decide)),
      Nat.lt_one_iff.mp ((z p).lt _ (by decide))]
  | succ j =>
    exact reads z _ (pow_pos hp.pos _) _ hp (dvd_pow_self p (by omega : j+1 ≠ 0)) _

end
end Core.WholeSource
