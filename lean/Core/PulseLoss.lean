import Core.PostCutControl

/-!
# Successive precision losses on the single input

Look only at the lower port at turns later than the disputed turn.
A loss from Q to pQ localizes a self address to the parent clock Q.
The calibration turns themselves have a composite ordinary label.
-/
namespace Core.PulseLoss

open Core.ForwardPhase Core.PrimePowerSubdivision Core.SingleScar
open Core.AngularLimits Core.DualOffset

/-- The same time is used through the subdivision. The second test reads
the child representative, including its carry. -/
def loss (x : Branch) (p k t : ℕ) : Prop :=
  localFlank p k (x.val (p^(k+1))+t) ∧
    ¬ localFlank p (k+1) (x.val (p^(k+2))+t)

theorem reduceRow (x : Branch) {M N : ℕ} (hm : 0 < M) (hn : 0 < N) (d : M ∣ N) :
    x.val N ≡ x.val M [MOD M] := by
  unfold Nat.ModEq
  rw [x.reduce M N hm hn d,Nat.mod_eq_of_lt (x.lt M hm)]

theorem exactLoss (x : Branch) (p k t : ℕ) (hp : Nat.Prime p) :
    loss x p k t ↔
      x.val (p^(k+1))+t ≡ p [MOD p^(k+1)] ∧
      ¬ x.val (p^(k+2))+t ≡ p [MOD p^(k+2)] := by
  have h := (reduceRow x (pow_pos hp.pos (k+1)) (pow_pos hp.pos (k+2))
    (pow_dvd_pow p (by omega))).add_right t
  have law := h.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))
  constructor
  · rintro ⟨parent,child⟩
    have div : p ∣ x.val (p^(k+2))+t := by
      by_contra no
      exact child (Or.inl no)
    exact ⟨parent.resolve_left (not_not.mpr (law.mp div)),fun e => child (Or.inr e)⟩
  · rintro ⟨yes,no⟩
    exact ⟨Or.inr yes,fun c => no (c.resolve_left (not_not.mpr (law.mpr
      ((yes.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))).mpr (dvd_refl _)))))⟩

theorem ordinaryLoss (n p k t : ℕ) (hp : Nat.Prime p) :
    loss (ofNat n) p k t ↔ n+t ≡ p [MOD p^(k+1)] ∧ ¬ n+t ≡ p [MOD p^(k+2)] := by
  have atClock (j : ℕ) : (ofNat n).val (p^j)+t ≡ n+t [MOD p^j] := by
    rw [ofNat_val _ _ (pow_pos hp.pos _)]
    exact Nat.ModEq.add_right _ (Nat.mod_mod _ _)
  rw [exactLoss _ _ _ _ hp]
  exact and_congr ⟨(atClock _).symm.trans,(atClock _).trans⟩
    (not_congr ⟨(atClock _).symm.trans,(atClock _).trans⟩)

theorem lateLoss (n p k T : ℕ) (hp : Nat.Prime p) :
    ∃ t > T+2, loss (ofNat n) p k t ∧ ¬ Nat.Prime (n+t) := by
  let Q := p^(k+1)
  let L := p*(n+T+3)+1
  have div : p ∣ Q := dvd_pow_self p (by omega : k+1 ≠ 0)
  have pos : 0 < Q := pow_pos hp.pos _
  have large : n+T+3 ≤ Q*L :=
    (Nat.le_mul_of_pos_left _ hp.pos).trans ((Nat.le_succ _).trans (Nat.le_mul_of_pos_left L pos))
  let t := p+Q*L-n
  have row : n+t = p+Q*L := by omega
  refine ⟨t,by omega,(ordinaryLoss _ _ _ _ hp).mpr ?_,?_⟩
  · rw [row,show p^(k+2)=Q*p by rw [pow_succ]]
    constructor
    · exact (((dvd_mul_right Q L).modEq_zero_nat).add_left p).trans (by rw [Nat.add_zero])
    · intro wrong
      have g := (Nat.modEq_iff_dvd' (by omega : p ≤ p+Q*L)).mp wrong.symm
      rw [Nat.add_sub_cancel_left] at g
      have pay := (Nat.mul_dvd_mul_iff_left pos).mp g
      exact hp.not_dvd_one ((Nat.dvd_add_right (dvd_mul_right p (n+T+3))).mp pay)
  · have composite : p ∣ n+t := by
      rw [row]
      exact dvd_add (dvd_refl p) (dvd_mul_of_dvd_left div _)
    exact Nat.not_prime_of_dvd_of_lt composite hp.one_lt (by omega)

theorem captureLoss (x : Branch) (n p k t : ℕ) (hp : Nat.Prime p)
    (source : loss (ofNat n) p k t) (echo : loss x p k t) :
    x.val (p^(k+1)) = n % (p^(k+1)) := by
  have on := ((exactLoss _ _ _ _ hp).mp echo).1
  have atN := ((ordinaryLoss _ _ _ _ hp).mp source).1
  have same := Nat.ModEq.add_right_cancel' t (on.trans atN.symm)
  exact (Nat.mod_eq_of_lt (x.lt _ (pow_pos hp.pos _))).symm.trans same

end Core.PulseLoss
