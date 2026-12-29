import Core.SignedPacket

/-!
# The translated false name that hides in every later single-port word

Choose an ordinary prime n > 3 in the class 1 modulo 3. On the full
3-component only, replace n by the label 1, the lower port of 1 and 3.
Across all ordinary nonnegative turns the resulting one-port completed
input and the true source disagree at precisely turn 2. Its own upper
reading at time t is the very same input at t+2.
-/
namespace Core.SingleScar

open Core.ForwardPhase Core.MixedClock Core.AngularRake Core.AngularLimits
open Core.SignedPacket Core.Midpoint Core.NativeTurn Core.PrimePowerSubdivision Core.DualOffset
open Core.NativeClock
open Filter Topology

/-- The complete lower word in rotor time, with self values intact. -/
def hits (x : Branch) (t : ℕ) : Prop :=
  ∀ q k : ℕ, Nat.Prime q → localFlank q k (x.val (q^(k+1))+t)

theorem offsetPair (x : Branch) (t : ℕ) :
    compatiblePair (advance x t) ↔ hits x t ∧ hits x (t+2) := by
  have flank {p k a b : ℕ} (h : a ≡ b [MOD p^(k+1)]) :
      localFlank p k a ↔ localFlank p k b := by
    unfold localFlank
    rw [h.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))]
    exact or_congr_right ⟨h.symm.trans,h.trans⟩
  unfold compatiblePair hits pairWith shift
  rw [←forall_and]
  refine forall_congr' fun p => ?_
  rw [←forall_and]
  refine forall_congr' fun k => ?_
  rw [←imp_and]
  apply imp_congr_right
  intro hp
  have hv : (advance x t).val (p^(k+1)) ≡ x.val (p^(k+1))+t [MOD p^(k+1)] := by
    change (if p^(k+1)=0 then 0 else (x.val (p^(k+1))+t) % (p^(k+1))) ≡ _ [MOD p^(k+1)]
    rw [if_neg (pow_pos hp.pos _).ne']
    exact Nat.mod_mod _ _
  rw [←Nat.add_assoc]
  exact and_congr (flank hv) (flank (hv.add_right 2))

theorem ordinaryPort {n : ℕ} (enough : 2 ≤ n) :
    (∀ p, Nat.Prime p → ∀ k : ℕ, localFlank p k n) ↔ Nat.Prime n := by
  constructor
  · intro all
    obtain ⟨p,hp,hit⟩ := Nat.exists_prime_and_dvd (by omega : n ≠ 1)
    have key := (localFlank_all_depths_iff hp.two_le).mp (all p hp)
    exact (key.resolve_left (not_not.mpr hit)).symm ▸ hp
  · exact fun hp _ hq k => localFlank_of_prime hq hp

theorem atName (n t : ℕ) (late : 2 ≤ n+t) :
    hits (ofNat n) t ↔ Nat.Prime (n+t) := by
  rw [←ordinaryPort late]
  constructor
  · intro h p hp k
    have same : (ofNat n).val (p^(k+1)) ≡ n [MOD p^(k+1)] := by
      rw [ofNat_val _ _ (pow_pos hp.pos _)]
      exact Nat.mod_mod _ _
    have active := h p k hp
    have e := same.add_right t
    unfold localFlank at *
    rw [e.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))] at active
    exact active.imp_right e.symm.trans
  · intro h p k hp
    have same : (ofNat n).val (p^(k+1)) ≡ n [MOD p^(k+1)] := by
      rw [ofNat_val _ _ (pow_pos hp.pos _)]
      exact Nat.mod_mod _ _
    have active := h p hp k
    have e := same.add_right t
    unfold localFlank at *
    rw [←e.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))] at active
    exact active.imp_right e.trans

/-- A witness of the local address actually exposed on every component
away from the two firings being tested. The quantified data below are
on ONE lower phase, with all prime self rows coming from that phase. -/
def calibration (x : Branch) (n : ℕ) : Prop :=
  ∀ p : ℕ, Nat.Prime p → ∃ m : ℕ,
    (∀ k, x.val (p^(k+1)) = m % (p^(k+1))) ∧
    (m=n ∨ (p ∣ n+2 ∧ m+2=p ∧ p<n+2))

theorem supported (x : Branch) (n t : ℕ) (word : calibration x n)
    (big : n > 3) (after : t ≠ 2) :
    hits x t ↔ Nat.Prime (n+t) := by
  rw [←ordinaryPort (show 2 ≤ n+t by omega)]
  have eq (p) (hp : Nat.Prime p) :
      (∀ k, localFlank p k (x.val (p^(k+1))+t)) ↔
      (∀ k, localFlank p k (n+t)) := by
    obtain ⟨m,rep,kind⟩ := word p hp
    have equal (k) : localFlank p k (x.val (p^(k+1))+t) ↔ localFlank p k (m+t) := by
      have u : x.val (p^(k+1)) ≡ m [MOD p^(k+1)]  := by
        rw [rep]
        exact Nat.mod_mod _ _
      have h := u.add_right t
      unfold localFlank
      rw [h.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))]
      exact or_congr_right ⟨h.symm.trans,h.trans⟩
    simp only [equal,localFlank_all_depths_iff hp.two_le]
    rcases kind with rfl | ⟨paid,name,lt⟩
    · rfl
    · have join : n ≡ m [MOD p] := by
        apply Nat.ModEq.add_right_cancel' 2
        rw [name]
        exact (Nat.modEq_zero_iff_dvd.mpr paid).trans
          (Nat.modEq_zero_iff_dvd.mpr (dvd_refl p)).symm
      have bill := (join.add_right t).dvd_iff (dvd_refl _)
      rw [←bill]
      have ghost : m + t ≠ p := by omega
      rw [or_iff_left ghost]
      constructor
      · exact Or.inl
      · rintro (ok | aliasEq)
        · exact ok
        · have d : p ∣ 2-t := by
            have gain := Nat.dvd_sub paid (show p ∣ n+t by rw [aliasEq])
            rwa [Nat.add_sub_add_left] at gain
          have small := Nat.le_of_dvd (by omega : 0 < 2-t) d
          omega
  constructor
  · exact fun yes p hp => (eq p hp).mp (fun k => yes p k hp)
  · exact fun all p k hp => (eq p hp).mpr (all p hp) k

end Core.SingleScar

