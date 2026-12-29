import Core.Midpoint

/-!
# The native orientation difference under subdivision

The reflected register removes the negative replay by its own response
on every conductor. An arbitrary joint controller at 11,13 can retain
both mark certificates without any ordinary address.
-/
namespace Core.NativeTurn
open Core.ForwardPhase Core.MixedClock Core.Midpoint Core.PhaseLock
open Core.SharedArc Core.CommonCrossing Core.NativeClock Core.AngularLimits
open Core.SingleSweep Core.AngularRake Filter Topology Nat
open scoped Classical
noncomputable section

/-- An obstruction, once paid on the translated pair, is permanent
on all subsequent conductors. -/
theorem paid (x : Branch) (_hx : compatiblePair x) (seen : hasCharge x) :
    ∀ᶠ M in clocks, charged M (x.val M) := by
  obtain ⟨p,hp,tag⟩ := seen
  exact onClocks.mpr ⟨p^2,pow_pos hp.pos _,fun M hm d =>
    (chargeHere x M hm).mpr ⟨p,hp,d,tag⟩⟩

theorem reversedInput (x : Branch) (hx : compatiblePair x) :
    compatiblePair (reverse x) ↔ ¬ hasCharge x := by
  constructor
  · intro ok tag
    obtain ⟨M,positive,detected⟩ := (positiveClock.and (paid x hx tag)).exists
    exact (antiAlias _ _ _ (reflection x M positive)
      (nativeProjects x hx _ positive)).mpr detected (nativeProjects _ ok _ positive)
  · intro dark p k hp
    let M := p^(k+1)
    have pos : 0 < M := pow_pos hp.pos _
    have blocked : ¬ charged M (x.val M) := by
      intro hit
      obtain ⟨q,hq,_,branch⟩ := (chargeHere x M pos).mp hit
      exact dark ⟨q,hq,branch⟩
    have h := (antiAlias M _ _ (reflection x M pos) (nativeProjects x hx M pos)).not.mpr blocked
    have response := of_not_not h
    exact ⟨response.1.2 p k hp (dvd_refl _),response.2.2 p k hp (dvd_refl _)⟩

theorem replayZero (M : ℕ) (pos : 0 < M) : ¬ charged M (backwardUnit.val M) := by
  intro msg
  obtain ⟨p,hp,d,hit⟩ := msg
  have link := (dvd_pow_self p (by decide : 2 ≠ 0)).trans d
  change p ∣ M-1 ∨ p ∣ M-1+2 at hit
  rcases hit with lower | upper
  · have bad := Nat.dvd_sub link lower
    rw [show M-(M-1)=1 by omega] at bad
    exact hp.not_dvd_one bad
  · have bad := Nat.dvd_sub upper link
    rw [show M-1+2-M=1 by omega] at bad
    exact hp.not_dvd_one bad

theorem rejectedUnit : ¬ hasCharge backwardUnit := by
  rintro ⟨p,hp,e⟩
  exact replayZero (p^2) (pow_pos hp.pos _)
    ((chargeHere backwardUnit _ (pow_pos hp.pos _)).mpr ⟨p,hp,dvd_refl _,e⟩)

theorem onePositiveSelf (x : Branch) (n : ℕ) (rep : physical x n) :
    hasCharge x := by
  obtain ⟨p,hp,dv⟩ := Nat.exists_prime_and_dvd (by omega : n+2 ≠ 1)
  refine ⟨p,hp,Or.inr ?_⟩
  have e : x.val p ≡ n [MOD p] := (Nat.mod_eq_of_lt (x.lt p hp.pos)).trans (rep p hp.pos)
  exact ((e.add_right 2).dvd_iff (dvd_refl _)).mpr dv

/-- When some port is charged, zeros before the latest requested
address must be removed by whole names. The backward zero is automatic. -/
theorem quietCharge (x : Branch) (hx : compatiblePair x) (B : ℕ) :
    forward x B ↔ quiet x ∧ hasCharge x ∧ ∀ m ≤ B, ¬ physical x m := by
  constructor
  · intro live
    obtain ⟨n,_,rep⟩ := (forward_iff _ _).mp live
    exact ⟨suppression _ _ rep,onePositiveSelf _ _ rep,((compatibleLock x hx B).mp live).2.2⟩
  · rintro ⟨lull,native,blank⟩
    have noBack : x ≠ backwardUnit := by rintro rfl;exact rejectedUnit native
    exact (bothOrders _ _).1.mp ((oneJointMove _ B ⟨hx,noBack,blank⟩).mp lull)

/-- The two distinguished local clocks are present and remain at the
native addresses at every power. Darkness still occurs on full refinement. -/
theorem positiveMixed (B : ℕ) :
    compatiblePair mixed ∧ hasCharge mixed ∧ ¬ quiet mixed ∧
    (∀ k, mixed.val (11^k) = 11 % (11^k) ∧
      (advance mixed 2).val (13^k) = 13 % (13^k)) ∧
    (∀ᶠ M in clocks, charged M (mixed.val M)) ∧ forwardReading mixed B = 0 := by
  have aliasOff (n : ℕ) (pos : 0 < n) (miss : ¬ 5 ∣ n) :
      mixed.val n = 11 % n :=
    (offPrime 5 (by decide) (ofNat 11) backwardUnit n pos miss).trans (ofNat_val _ _ pos)
  have tag : hasCharge mixed := by
    refine ⟨11,by decide,Or.inl ?_⟩
    rw [aliasOff 11 (by decide) (by decide)]
    decide
  obtain ⟨_,miss,dim⟩ := mixedLeaves B
  refine ⟨mixedPasses,tag,miss,?_,paid mixed mixedPasses tag,dim⟩
  intro k
  have hp : Nat.Prime 5 := by decide
  refine ⟨aliasOff _ (by positivity) (fun d => (by decide : ¬ 5 ∣ 11) (hp.dvd_of_dvd_pow d)),?_⟩
  change (if (13:ℕ)^k=0 then 0 else (mixed.val (13^k)+2)%13^k)=_
  rw [if_neg (by positivity : (13:ℕ)^k ≠ 0),
    aliasOff _ (by positivity) (fun d => (by decide : ¬ 5 ∣ 13) (hp.dvd_of_dvd_pow d)),
    Nat.mod_add_mod]

end
end Core.NativeTurn
