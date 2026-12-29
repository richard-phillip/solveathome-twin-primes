import Core.PulseLoss

/-!
# Common losses on the late, completed-silent tape

At each queried component either a single synchronized loss occurs, or
there is a silent source turn separating the two rows. Vary the precision
through a cofinal subset, always with the same candidate x.
-/
namespace Core.EchoTest
open Core.ForwardPhase Core.PrimePowerSubdivision Core.SingleScar
open Core.AngularLimits Core.DualOffset Core.PulseLoss Core.PhaseLock Core.PrimeShadow

def echoes (x : Branch) (n : ℕ) : Prop :=
  ∀ p, Nat.Prime p → ∀ D : ℕ, ∃ k ≥ D, ∃ t > 2,
    ¬ Nat.Prime (n+t) ∧ loss (ofNat n) p k t ∧ loss x p k t

theorem allClocks (x : Branch) (n : ℕ)
    (onPowers : ∀ p, Nat.Prime p → ∀ j : ℕ, x.val (p^j) = n % (p^j)) :
    physical x n := by
  intro M pos
  have onDvd (p j : ℕ) (hp : Nat.Prime p) (d : p^j ∣ M) :
      x.val M ≡ n [MOD p^j] := by
    exact (x.reduce _ _ (pow_pos hp.pos _) pos d).trans (onPowers p hp j)
  rcases le_total (x.val M) n with h|h
  · have hit := (Nat.dvd_iff_prime_pow_dvd_dvd (n-x.val M) M).mpr
      (fun p j hp d => (Nat.modEq_iff_dvd' h).mp (onDvd p j hp d))
    exact (Nat.mod_eq_of_lt (x.lt M pos)).symm.trans ((Nat.modEq_iff_dvd' h).mpr hit)
  · have hit := (Nat.dvd_iff_prime_pow_dvd_dvd (x.val M-n) M).mpr
      (fun p j hp d => (Nat.modEq_iff_dvd' h).mp (onDvd p j hp d).symm)
    exact (Nat.mod_eq_of_lt (x.lt M pos)).symm.trans ((Nat.modEq_iff_dvd' h).mpr hit).symm

theorem lowerProjection (x : Branch) (p n j k : ℕ) (hp : Nat.Prime p) (h : j ≤ k)
    (matchRow : x.val (p^k) = n % (p^k)) : x.val (p^j) = n % (p^j) := by
  have div := pow_dvd_pow p h
  rw [← x.reduce _ _ (pow_pos hp.pos _) (pow_pos hp.pos _) div,matchRow,Nat.mod_mod_of_dvd _ div]

theorem linked (x : Branch) (n : ℕ) :
    echoes x n ↔ physical x n := by
  constructor
  · intro e
    refine allClocks x n ?_
    intro p hp j
    obtain ⟨k,big,t,_,_,l,r⟩ := e p hp j
    exact lowerProjection _ _ _ _ _ hp (by omega) (captureLoss x n p k t hp l r)
  · intro addr p hp D
    obtain ⟨t,after,drop,cold⟩ := lateLoss n p D 0 hp
    refine ⟨D,le_rfl,t,by omega,cold,drop,?_⟩
    unfold loss
    rw [addr _ (pow_pos hp.pos _),addr _ (pow_pos hp.pos _)]
    simpa only [loss,ofNat_val n _ (pow_pos hp.pos _)] using drop

/-- A prescribed congruence error falsifies every sufficiently deep
attempt, even far down the tape and with no timing restriction on x. -/
theorem denied (x : Branch) (n p j : ℕ) (hp : Nat.Prime p) (bad : x.val (p^j) ≠ n%(p^j))
    (k T : ℕ) (depth : j ≤ k+1) :
    ∃ t > T+2, ¬ Nat.Prime (n+t) ∧ loss (ofNat n) p k t ∧ ¬ loss x p k t := by
  obtain ⟨t,late,dark,cold⟩ := lateLoss n p k T hp
  exact ⟨t,late,cold,dark,fun l => bad (lowerProjection _ _ _ _ _ hp depth
    (captureLoss _ _ _ _ _ hp dark l))⟩

theorem fires (x : Branch) (n B : ℕ) (_hx : compatiblePair x) (late : B < n)
    (echo : echoes x n) :
    forwardReading x B = 1 ∧
      ∀ M > 0, agree x (ofNat n) M := by
  have same := (linked x n).mp echo
  exact ⟨(bothOrders x B).1.mpr ((forward_iff x B).mpr ⟨n,late,same⟩),
    fun M pos => exactTape _ _ _ ((same M pos).trans (ofNat_val n M pos).symm)⟩

theorem exactResidual (B : ℕ) :
    (∃ n > B, ∃ x, compatiblePair x ∧ echoes x n) ↔
    ∃ x : Branch, compatiblePair x ∧ forwardReading x B = 1 := by
  constructor
  · rintro ⟨n,late,x,hx,sync⟩
    exact ⟨x,hx,(fires x n B hx late sync).1⟩
  · rintro ⟨x,hx,light⟩
    obtain ⟨n,late,agree⟩ := (forward_iff x B).mp ((bothOrders x B).1.mp light)
    exact ⟨n,late,x,hx,(linked _ _).mpr agree⟩

end Core.EchoTest
