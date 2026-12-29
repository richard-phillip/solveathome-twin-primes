import Core.ExactUpper

/-!
# The ordinary full signed history of the paid seven component
-/
namespace Core.TwoScars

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
open Core.ExactUpper

open Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure Core.SignedPeriod
open Core.SignedPresets Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.ReceiptKernel Core.PaidFortySeven Core.UnexportedPulse
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference
open Core.ScalarSymmetry Core.SignedReturnCost Core.ControlSeparation Core.SparseCalibration
open Core.EarlierSelf Core.SeatedWord Core.UniqueSign
open Core.SameDisplacement Core.StoredInput Core.UniqueScalar Core.AffineRow

open Core.FreeReading Core.CommonAlias Core.EightExceptions Core.HistoryInvariance
open Core.ClockKernel

open Core.AllOldPeriods Core.FixedOrChanging Core.PaidCoverage Core.OneBinary

open Core.ExactUpper

theorem oldSpot (n p : ℕ) (hp : Nat.Prime p) (off : p≠7) (j : ℕ) :
    (advance base47 n).val (p^(j+1)) ≡ n [MOD p^(j+1)] := by
  have line := turnRow base47 n _ (pow_pos hp.pos (j+1))
  rw [sameSource _ hp off _,Nat.zero_add] at line
  exact line

theorem brightBoth (x : Branch) (lit : compatiblePair x) : hits x 0 ∧ hits x 2 := by
  have tag : advance x 0=x := by
    apply byRows
    intro M pos
    have move := turnRow x 0 _ pos
    rw [Nat.add_zero] at move
    exact move.eq_of_lt_of_lt ((advance _ _).lt _ pos) (x.lt _ pos)
  exact (offsetPair x 0).mp (tag.symm ▸ lit)

theorem rearBill (s p a : ℕ) (pr : Nat.Prime p) (fee : p∣s) (x : Branch)
    (row : ∀ k, s+(x.val (p^(k+1))+a) ≡ 0 [MOD p^(k+1)]) :
    ¬hits x a := by
  intro pays
  have first := row 0
  rw [pow_one] at first
  have due := (Nat.dvd_add_right fee).mp (Nat.modEq_zero_iff_dvd.mp first)
  let k := s+p
  have receipt := readSelf x pr due pays k
  have bad := Nat.modEq_zero_iff_dvd.mp (((receipt.add_left s).symm).trans (row k))
  have high := Nat.lt_pow_self (n:=k+1) pr.one_lt
  have low := Nat.le_of_dvd (show 0<s+p by have := pr.pos;omega) bad
  exact high.not_ge (low.trans (Nat.le_succ k))

theorem rearDark (x : Branch) (n : ℕ) (large : 2≤n)
    (old : ∀ p, Nat.Prime p → p≠7 → ∀ j, x.val (p^(j+1)) ≡ n [MOD p^(j+1)]) :
    J (reverse x)=0 := by
  rw [localRead,if_neg]
  intro pair
  obtain ⟨low,high⟩ := brightBoth _ pair
  have line (p : ℕ) (hp : Nat.Prime p) (off : p≠7) (j : ℕ) :
      n+((reverse x).val (p^(j+1))+2) ≡ 0 [MOD p^(j+1)] :=
    ((old p hp off j).symm.add_right _).trans
      (Nat.modEq_zero_iff_dvd.mpr (reflection x _ (pow_pos hp.pos _)))
  by_cases seat : 7∣n
  · obtain ⟨r,pr,fee⟩ := Nat.exists_prime_and_dvd (by omega : n+2≠1)
    have off : r≠7 := by
      rintro rfl
      exact (by decide : ¬7∣2) ((Nat.dvd_add_right seat).mp fee)
    refine rearBill _ r 0 pr fee _ ?_ low
    intro k
    rw [Nat.add_zero,Nat.add_right_comm]
    exact line r pr off k
  obtain ⟨p,hp,paid⟩ := Nat.exists_prime_and_dvd (by omega : n≠1)
  exact rearBill _ p 2 hp paid _ (line _ hp (by rintro rfl;exact seat paid)) high

theorem tape (n : ℕ) (large : 2≤n) :
    J (reverse (advance base47 n))=0 ∧ J (reverse (ofNat n))=0 ∧
    D (advance base47 n)=(if n=5 then 0 else if n=47 then 1 else D (ofNat n)) := by
  have lost := rearDark _ n large (oldSpot n)
  have native := rearDark (ofNat n) n large (fun _ hp _ j => by
    rw [ofNat_val _ _ (pow_pos hp.pos _)];exact Nat.mod_modEq _ _)
  refine ⟨lost,native,?_⟩
  rw [D,D,lost,native,sub_zero,sub_zero,launchPorts _ large]

end
end Core.TwoScars
