import Core.OneShotControls

/-!
# Launch eleven, the missed five, forty-seven and the deep binary copy
-/
namespace Core.NativeAbsence

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open Core.SignedEcho Core.EchoBalance Core.EchoControls Core.ContactSigns
open Core.SourceTime Core.FiniteLights Core.InitialContact Core.LaunchCollection
open Core.PositiveLaunch Core.RotorChecks Core.HiddenContact Core.UnaryRotor
open Core.SignedPresets Core.PaidParity Core.ReservedSeat
open Core.DoubleAlias
open Core.LateNames
open Core.OrderedCopies Core.ContactSigns
open Finset
open scoped Classical
noncomputable section
open Core.OneShotControls

open Core.SignedPeriod Core.AffineRow Core.WholeReturn Core.WholeReprise Core.OneExtraLight

theorem fiveTrial :
    D mixed=1 ∧ D (settle mixed 11)=1 ∧ P (reverse mixed)=0 ∧ ¬twoSelf fiveLaunch 25 := by
  have dose : mixed.val 5=4 := by
    have row := atPrime 5 (by decide) (ofNat 11) backwardUnit 1
    rw [pow_one] at row
    exact row
  have low : mixed.val 11=0 := by
    have away := sameElsewhere 11 (by decide) (by decide) 1
    rw [pow_one] at away
    have seat := moved mixed 11 11 (by decide)
    rw [show (origin mixed 11).val 11=0 from away,Nat.zero_add] at seat
    exact ((dvd_refl 11).modEq_zero_nat.symm.trans seat).symm.eq_of_lt_of_lt
      (mixed.lt _ (by decide)) (by decide)
  have next := throughOne mixed 11 5 (by decide)
  rw [dose,show (origin mixed 11).val 5=3 from labelFive.1] at next
  have last : (settle mixed 11).val 5=2 :=
    next.trans (by decide : 4+(4+2)*3 ≡ 2 [MOD 5]) |>.eq_of_lt_of_lt ((settle _ _).lt _ (by decide))
      (by decide)
  have clear : ¬markedAt (settle mixed 11) 5 := by rw [markedAt,last];decide
  refine ⟨fiveDifference.1,holdsAgain _ _ _ (by decide) fiveDifference.1 clear
    ⟨11,by decide,by decide,Or.inl (by rw [low];exact dvd_zero _)⟩ sameElsewhere,
    (unpaidInReverse _ mixedPasses).mpr ⟨13,by decide,?_⟩,fiveLoses⟩
  have spot := moved mixed 11 13 (by decide)
  have ordinary : (origin mixed 11).val 13=0 := by
    have kick := sameElsewhere 13 (by decide) (by decide) 1
    rw [pow_one] at kick
    exact kick
  rw [ordinary,Nat.zero_add] at spot
  exact ((spot.add_right 2).dvd_iff (dvd_refl _)).mp (dvd_refl _)

theorem sevenFree (p : ℕ) (hp : Nat.Prime p) (away : p≠7) : clean (origin fake 47) p := by
  intro j
  have pos := pow_pos hp.pos j
  have fee : ¬7∣p := fun hit =>
    away ((Nat.dvd_prime hp).mp hit |>.resolve_left (by decide)).symm
  rw [fakeRegistered,offPrime _ _ _ _ _ pos
    (fun d => fee ((by decide : Nat.Prime 7).dvd_of_dvd_pow d)),
    ofNat_val _ _ pos,Nat.zero_mod]

theorem sevenTrial :
    D fake=1 ∧ D (settle fake 47)=1 ∧ P (reverse fake)=1 ∧
      ¬twoSelf (origin fake 47) 49 := by
  have low : fake.val 47=0 := by
    have seat := moved fake 47 47 (by decide)
    have clear := sevenFree 47 (by decide) (by decide) 1
    rw [pow_one] at clear
    rw [clear,Nat.zero_add] at seat
    exact (((dvd_refl 47).modEq_zero_nat).symm.trans seat).symm.eq_of_lt_of_lt
      (fake.lt _ (by decide)) (by decide)
  have light := (rightSign _).mpr
    ⟨fakePass,47,by decide,Or.inl (by rw [low];exact dvd_zero _)⟩
  have high : fake.val 7=2 := by
    have row := atPrime 7 (by decide) (ofNat 47) (ofNat 51) 1
    rw [pow_one,ofNat_val _ _ (by decide)] at row
    exact row
  have zero : (origin fake 47).val 7=4 := by
    have hold := atPrime 7 (by decide) (ofNat 0) (ofNat 4) 1
    rw [pow_one,ofNat_val _ _ (by decide)] at hold
    rw [fakeRegistered]
    exact hold
  have following := throughOne fake 47 7 (by decide)
  rw [high,zero] at following
  have trial : (settle fake 47).val 7=4 :=
    (following.trans (by decide : 2+(2+2)*4 ≡ 4 [MOD 7])).eq_of_lt_of_lt
      ((settle _ _).lt _ (by decide)) (by decide)
  have clear : ¬markedAt (settle fake 47) 7 := by rw [markedAt,trial];decide
  refine ⟨light,holdsAgain _ _ _ (by decide) light clear
    ⟨47,by decide,by decide,Or.inl (by rw [low];exact dvd_zero _)⟩ sevenFree,
    unmarkedUpper _ _ _ (by decide) fakePass ?_ (by rw [high];decide) sevenFree,fortySevenLoses⟩
  intro r pr spend
  have yes := pr.dvd_of_dvd_pow (show r∣7^2 from spend)
  exact (Nat.dvd_prime_two_le (by decide : Nat.Prime 7) pr.two_le).mp yes

end
end Core.NativeAbsence
