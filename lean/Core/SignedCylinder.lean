import Core.FullDifference

/-!
# Separate cylinder data and fixed-address data

Both projected supports are existential images. Their intersection
contains rows on which the two orientations require different lifts.
Following an already chosen lift is a different experiment.
-/
namespace Core.SignedCylinder

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.MixedClock Core.WholeSource Core.PrimeShadow
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Filter Topology
open scoped Classical
noncomputable section

/-- Simultaneously clear in both orientations through every depth. -/
def untouched (M n : ℕ) : Prop :=
  ∀ p, Nat.Prime p → p ∣ M → ¬p∣n ∧ ¬p∣n+2

theorem sharedImage (M n : ℕ) (pos : 0<M) :
    (∃ x : Branch, x.val M = n%M ∧ J x=1 ∧ J (reverse x)=1) ↔ untouched M n := by
  constructor
  · rintro ⟨x,row,yes,also⟩ p hp tag
    have live : compatiblePair x := by
      rw [localRead] at yes
      split at yes <;> simp_all
    have second : compatiblePair (reverse x) := by
      rw [localRead] at also
      split at also <;> simp_all
    have law := (reversedInput _ live).mp second
    have proj : x.val p ≡ n [MOD p] := by
      rw [←x.reduce p M hp.pos pos tag,row,Nat.mod_mod_of_dvd _ tag]
      exact Nat.mod_mod _ _
    exact ⟨fun bill => law ⟨p,hp,Or.inl ((proj.dvd_iff (dvd_refl _)).mpr bill)⟩,
      fun bill => law ⟨p,hp,Or.inr (((proj.add_right 2).dvd_iff (dvd_refl _)).mpr bill)⟩⟩
  · intro free
    let z := assemble (fun p => if p∣M then ofNat n else backwardUnit)
    have unit (p : ℕ) (hp : Nat.Prime p) : ¬p∣z.val p ∧ ¬p∣z.val p+2 := by
      have loc := installed (fun p => if p∣M then ofNat n else backwardUnit) p hp 1
      rw [pow_one] at loc
      unfold z
      rw [loc]
      by_cases h : p ∣ M
      · rw [if_pos h,ofNat_val _ _ hp.pos]
        exact ⟨mt ((Nat.mod_modEq n p).dvd_iff (dvd_refl _)).mp (free _ hp h).1,
          mt (((Nat.mod_modEq n p).add_right 2).dvd_iff (dvd_refl _)).mp (free _ hp h).2⟩
      rw [if_neg h]
      exact ⟨fun touch => rejectedUnit ⟨p,hp,Or.inl touch⟩,
        fun touch => rejectedUnit ⟨p,hp,Or.inr touch⟩⟩
    have ok : compatiblePair z := by
      intro p k hp
      have row := reduceRow z hp.pos (pow_pos hp.pos (k+1))
        (dvd_pow_self p (by omega : k+1≠0))
      exact ⟨Or.inl (mt (row.dvd_iff (dvd_refl _)).mp (unit _ hp).1),
        Or.inl (mt ((row.add_right 2).dvd_iff (dvd_refl _)).mp (unit _ hp).2)⟩
    have back := (reversedInput _ ok).mpr (by
      rintro ⟨p,hp,h⟩
      exact h.elim (unit p hp).1 (unit p hp).2)
    refine ⟨z,?_,by rw [localRead,if_pos ok],by rw [localRead,if_pos back]⟩
    rw [←ofNat_val n M pos]
    apply fromPowers _ _ M pos
    intro p hp sub k
    unfold z
    rw [installed _ _ hp,if_pos sub]

/-- Native subtraction on a row retains only the imbalance of the
two existential tests. A simultaneous lift is a third question. -/
theorem projected (M n : ℕ) [NeZero M] :
    signal M n = (if canSee M n 1 then 1 else 0) -
      (if canSee M n (-1) then 1 else 0) := by
  rw [signal,twoFromOne,twoFromOne,positiveImage _ _ (NeZero.pos M),
    negativeImage _ _ (NeZero.pos M)]

/-- The first digit of an odd prime can hide both full signs in a row
which admits *no single lift* surviving both orientations. -/
theorem firstMark :
    canSee 3 1 1 ∧ canSee 3 1 (-1) ∧ canSee 3 1 0 ∧ signal 3 1=0 ∧
      ¬∃ x, x.val 3 = 1%3 ∧ J x=1 ∧ J (reverse x)=1 := by
  have one : canSee 3 1 1 :=
    ⟨ofNat 1,ofNat_val _ _ (by decide), (rightSign _).mpr
      ⟨by
        rw [←show advance (ofNat 0) 1=ofNat 1 from Core.AngularLift.namedRow 1,offsetPair]
        exact ⟨by
          intro p k hp
          rw [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod,Nat.zero_add]
          exact Or.inl hp.not_dvd_one,
          (atName _ _ (by decide)).mpr (by decide)⟩,
       onePositiveSelf _ 1 (ofNat_val 1)⟩⟩
  have other : canSee 3 1 (-1) := by
    rw [negativeImage _ _ (by decide),show opposite 3 1=0 by decide]
    exact (positiveImage _ _ (by decide)).mp
      ⟨ofNat 3,ofNat_val _ _ (by decide),(rightSign _).mpr
        ⟨by
          rw [←Core.AngularLift.namedRow 3,offsetPair]
          exact ⟨(atName _ _ (by decide)).mpr (by decide),
            (atName _ _ (by decide)).mpr (by decide)⟩,
         onePositiveSelf _ 3 (ofNat_val 3)⟩⟩
  exact ⟨one,other,zeroImage _ _ (by decide),
    by rw [projected,if_pos one,if_pos other,sub_self],
    fun h => ((sharedImage _ _ (by decide)).mp h 3 (by decide) (by decide)).2 (by decide)⟩

theorem stabilized (x : Branch) :
    ∀ᶠ M in clocks, gate M (x.val M) ↔ compatiblePair x := by
  by_cases h : compatiblePair x
  · exact positiveClock.mono fun M pos => iff_of_true (nativeProjects x h M pos) h
  have miss : ∃ p k, Nat.Prime p ∧
      ¬pairWith And 2 (localFlank p k) (x.val (p^(k+1))) := by
    unfold compatiblePair at h
    push Not at h
    exact h
  obtain ⟨p,k,hp,dead⟩ := miss
  have pos := pow_pos hp.pos (k+1)
  apply onClocks.mpr
  refine ⟨p^(k+1),pos,?_⟩
  intro M pm sub
  refine iff_of_false (fun g => dead ?_) h
  have u := gateDescend _ _ _ _ sub (reduceRow x pos pm sub) g
  exact ⟨u.1.2 _ _ hp (dvd_refl _),u.2.2 _ _ hp (dvd_refl _)⟩

/-- Exact stabilization, with no averaging. The tail depends on x. -/
theorem signalOnLift (x : Branch) :
    ∀ᶠ M in clocks, ∀ _ : NeZero M, signal M (x.val M) = (D x : ℂ) := by
  filter_upwards [positiveClock,stabilized x,stabilized (reverse x)] with M pm yes back
  intro inst
  rw [signal,twoFromOne,twoFromOne,←show (reverse x).val M=opposite M (x.val M) by
    simp only [reverse,if_neg pm.ne'],yes,back,difference]
  split_ifs <;> norm_num

/-- At an ordinary forward address above the unit, the reflected
product is always zero, including on ordinary failed rows. -/
theorem naturalName (n : ℕ) (late : 2≤n) :
    D (ofNat n) = 1 ↔ Nat.Prime n ∧ Nat.Prime (n+2) := by
  rw [rightSign, and_iff_left (onePositiveSelf _ n (ofNat_val n)),
    ←Core.AngularLift.namedRow n,offsetPair,atName _ _ (by omega),atName _ _ (by omega)]
  simp

theorem supplies (B : ℕ) (pos : 0<B) :
    (∃ x, D x=1 ∧ forward x B) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨x,diff,dir⟩
    obtain ⟨n,late,row⟩ := (forward_iff _ _).mp dir
    have eq := byRows x (ofNat n) fun M pm => (row M pm).trans (ofNat_val _ _ pm).symm
    exact ⟨n,late,(naturalName _ (by omega)).mp (eq ▸ diff)⟩
  · rintro ⟨n,late,lit⟩
    exact ⟨ofNat n,(naturalName _ (by omega)).mpr lit,
      (forward_iff _ _).mpr ⟨n,late,ofNat_val _⟩⟩

end
end Core.SignedCylinder
