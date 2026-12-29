import Core.RegisterPair

/-!
# The two orientations at one full address

The unary lamp reads a complete branch. All differences below are
formed before restricting the input to any clock. A translated sample
moves both ports and turns the reflected register backwards.
-/
namespace Core.FullDifference

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.SingleScar Core.HistoryControl Core.PrimeShadow
open Core.FixedContact Core.EvenSelf Core.PhaseLock Core.SignedPacket
open scoped Classical
noncomputable section

def P (x : Branch) : ℤ := if hits x 0 then 1 else 0

def J (x : Branch) : ℤ := P x * P (advance x 2)

def D (x : Branch) : ℤ := J x - J (reverse x)

/-- Both factors on both arms are rotations of the one launch. -/
theorem common (x : Branch) (t : ℕ) :
    D (advance x t) =
      P (advance x t) * P (advance x (t+2)) -
      P (origin (reverse x) t) * P (advance (origin (reverse x) t) 2) := by
  have law : advance (advance x t) 2 = advance x (t+2) := by
    apply byRows
    intro M pos
    simp only [advance,if_neg pos.ne',Nat.mod_add_mod,Nat.add_assoc]
  rw [D,J,J,law,origin,reverseTwice]

theorem localRead (x : Branch) :
    J x = if compatiblePair x then 1 else 0 := by
  have test : compatiblePair x ↔ hits x 0 ∧ hits x 2 := by
    have h := offsetPair x 0
    have eq : advance x 0 = x := by
      apply byRows
      intro M pos
      simp only [advance,if_neg pos.ne',Nat.add_zero,Nat.mod_eq_of_lt (x.lt M pos)]
    rwa [eq] at h
  rw [J,P,P,timeShift,add_zero,test]
  by_cases h : hits x 0 <;> simp [h]

theorem turnOver (x : Branch) : D (reverse x) = -D x := by
  rw [D,D,reverseTwice,neg_sub]

theorem difference (x : Branch) :
    D x = (if compatiblePair x then 1 else 0) -
      (if compatiblePair (reverse x) then 1 else 0) := by
  rw [D,localRead,localRead]

theorem onPair (x : Branch) (hx : compatiblePair x) :
    D x = if hasCharge x then 1 else 0 := by
  rw [difference,if_pos hx,reversedInput x hx]
  by_cases h : hasCharge x <;> simp [h]

theorem rightSign (x : Branch) :
    D x = 1 ↔ compatiblePair x ∧ hasCharge x := by
  by_cases h : compatiblePair x
  · rw [onPair _ h]
    by_cases u : hasCharge x <;> simp [h,u]
  rw [difference,if_neg h]
  split <;> simp [h]

theorem leftSign (x : Branch) :
    D x = -1 ↔ compatiblePair (reverse x) ∧ hasCharge (reverse x) := by
  rw [←rightSign,turnOver,neg_eq_iff_eq_neg]

theorem cancellation (x : Branch) :
    D x = 0 ↔ (compatiblePair x ↔ compatiblePair (reverse x)) := by
  rw [difference]
  by_cases h : compatiblePair x <;> by_cases r : compatiblePair (reverse x) <;> simp [h,r]

theorem threeValues (x : Branch) : D x = -1 ∨ D x = 0 ∨ D x = 1 := by
  rw [difference]
  split_ifs <;> decide

/-- Visible in a cylinder means that a single *whole* lift has that sign. -/
def canSee (M n : ℕ) (s : ℤ) : Prop :=
  ∃ x : Branch, x.val M = n % M ∧ D x = s

/-- Place an upper self beyond the current clock, paying every digit. -/
theorem positiveLift (x : Branch) (ok : compatiblePair x) (M : ℕ) (pos : 0<M) :
    ∃ z : Branch, z.val M = x.val M ∧ D z = 1 := by
  obtain ⟨p,large,hp⟩ := Nat.exists_infinite_primes (M+3)
  have free : ¬p∣M := fun e => by have := Nat.le_of_dvd pos e; omega
  let z := splice p hp x beacon
  refine ⟨z,offPrime _ _ _ _ _ pos free,(rightSign z).mpr
    ⟨splicePair _ _ _ _ ok allowed,p,hp,Or.inr ?_⟩⟩
  have h := upperSelf p hp (by omega) 1
  rw [pow_one] at h
  have row := atPrime p hp x beacon 1
  rw [pow_one] at row
  rw [show z.val p=beacon.val p from row]
  exact (h.dvd_iff (dvd_refl _)).mpr (dvd_refl _)

theorem positiveImage (M n : ℕ) (pos : 0<M) :
    canSee M n 1 ↔ gate M n := by
  rw [exactImage _ _ pos]
  constructor
  · rintro ⟨x,row,pass⟩
    exact ⟨x,((rightSign x).mp pass).1,row⟩
  · rintro ⟨x,pass,row⟩
    obtain ⟨z,agree,light⟩ := positiveLift x pass M pos
    exact ⟨z,agree.trans row,light⟩

theorem negativeImage (M n : ℕ) (pos : 0<M) :
    canSee M n (-1) ↔ gate M (opposite M n) := by
  rw [←positiveImage _ _ pos]
  have row (x : Branch) (t : ℕ) (law : x.val M = t%M) :
      (reverse x).val M = opposite M t % M := by
    change (if M = 0 then 0 else opposite M (x.val M)) = _
    rw [if_neg pos.ne',law,opposite,opposite,Nat.mod_add_mod,Nat.mod_mod]
  constructor
  · rintro ⟨x,addr,neg⟩
    exact ⟨reverse x,row x n addr,by rw [turnOver,neg];decide⟩
  · rintro ⟨x,addr,light⟩
    have law := reflectRow M n pos
    have eq : M ∣ x.val M + (n+2) := by
      have h := (Nat.mod_modEq (opposite M n) M).add_right (n+2)
      rw [addr]
      exact (h.dvd_iff (dvd_refl _)).mpr
        (by rw [show opposite M n+(n+2)=n+(opposite M n+2) by omega];exact law)
    have agree := recoverOpposite pos (reflection x _ pos) eq
    exact ⟨reverse x,(Nat.mod_eq_of_lt ((reverse x).lt _ pos)).symm.trans agree,
      by rw [turnOver,light]⟩

/-- Both orientations can be killed above any visible row. At a new p²
the lower port sees zero and the reflected upper sees zero. -/
theorem darkLift (x : Branch) (M : ℕ) (pos : 0<M) :
    ∃ z : Branch, z.val M = x.val M ∧ ¬ compatiblePair z ∧ ¬ compatiblePair (reverse z) := by
  obtain ⟨p,large,hp⟩ := Nat.exists_infinite_primes (M+1)
  have free : ¬p∣M := fun e => by have := Nat.le_of_dvd pos e; omega
  let z := splice p hp x (ofNat 0)
  have pos2 := pow_pos hp.pos 2
  have seen : z.val (p^2)=0 := by
    rw [show z.val (p^2) = _ from atPrime p hp x (ofNat 0) 2,ofNat_val _ _ pos2,Nat.zero_mod]
  have fail (t : ℕ) (h : p^2∣t) : ¬localFlank p 1 t := by
    intro lit
    have paid := lit.resolve_left
      (not_not.mpr ((dvd_pow_self p (by decide : 2≠0)).trans h))
    have bad : p^2∣p := (paid.dvd_iff (dvd_refl _)).mp h
    exact (Nat.le_of_dvd hp.pos bad).not_gt (by
      rw [pow_two];exact lt_mul_of_one_lt_left hp.pos hp.one_lt)
  refine ⟨z,offPrime _ _ _ _ _ pos free,fun h => fail _ ?_ (h p 1 hp).1,
    fun h => fail _ ?_ (h p 1 hp).2⟩
  · rw [seen];exact dvd_zero _
  · have link := reflection z (p^2) pos2
    rwa [seen,zero_add] at link

theorem zeroImage (M n : ℕ) (pos : 0<M) : canSee M n 0 := by
  obtain ⟨z,row,no,opp⟩ := darkLift (ofNat n) M pos
  exact ⟨z,row.trans (ofNat_val _ _ pos),(cancellation _).mpr (iff_of_false no opp)⟩

/-- The three possible signs, with all quantifiers over actual lifts. -/
theorem fiber (M n : ℕ) (pos : 0<M) (s : ℤ) :
    canSee M n s ↔ s = 0 ∨ (s = 1 ∧ gate M n) ∨ (s = -1 ∧ gate M (opposite M n)) := by
  constructor
  · rintro ⟨x,addr,rfl⟩
    rcases threeValues x with h|h|h
    · exact Or.inr (Or.inr ⟨h,(negativeImage _ _ pos).mp ⟨x,addr,h⟩⟩)
    · exact Or.inl h
    · exact Or.inr (Or.inl ⟨h,(positiveImage _ _ pos).mp ⟨x,addr,h⟩⟩)
  · rintro (rfl|⟨rfl,h⟩|⟨rfl,h⟩)
    · exact zeroImage _ _ pos
    · exact (positiveImage _ _ pos).mpr h
    · exact (negativeImage _ _ pos).mpr h

end
end Core.FullDifference
