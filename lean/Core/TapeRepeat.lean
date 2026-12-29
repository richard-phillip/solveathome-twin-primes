import Core.UnsignedProbe

/-!
# Bright, dark or one exceptional echo in each orientation
-/
namespace Core.TapeRepeat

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
open Core.UnsignedProbe

open Core.SignedPeriod Core.AffineRow Core.ContactRepeat Core.SilentReference
open Core.UniqueScalar Core.SourceWord Core.SameDisplacement Core.CounterTurn
open Core.EvenSelf Core.OrbitEdit Core.MovingRequest

theorem namesStill {x y : Branch} (pin : aligned y) (k : ℕ) (p : ℕ)
    (hp : Nat.Prime p) : (carryTo x y k).val p=x.val p := by
  have note := carryLaw x y k _ hp.pos
  rw [pin _ hp,Nat.mul_zero,Nat.add_zero] at note
  exact note.eq_of_lt_of_lt ((carryTo _ _ _).lt _ hp.pos) (x.lt _ hp.pos)

theorem joinsOld (z y : Branch) (p : ℕ) (pr : Nat.Prime p)
    (a b : ℕ) (sep : a<b) (matchAt : sameP (carryTo z y a) (carryTo z y b) p) :
    clean y p := by
  apply zeroProduct y p pr (b-a) (by omega)
  intro k
  have pos := pow_pos pr.pos k
  have late := carryLaw z y b _ pos
  rw [←matchAt k] at late
  have first := Nat.ModEq.add_left_cancel' (z.val (p^k))
    (late.symm.trans (carryLaw z y a _ pos))
  rw [Nat.sub_mul]
  by_cases order : a*y.val (p^k)≤b*y.val (p^k)
  · exact (Nat.modEq_iff_dvd' order).mp first.symm
  rw [Nat.sub_eq_zero_of_le (le_of_not_ge order)]
  exact dvd_zero _

theorem identicalCharges {z y : Branch} (digit : aligned y)
    (i j : ℕ) (sep : i<j)
    (prior : compatiblePair (carryTo z y i)) (after : compatiblePair (carryTo z y j))
    (p : ℕ) (pr : Nat.Prime p) (fee : markedAt (carryTo z y i) p) :
    clean y p := by
  apply joinsOld z y p pr i j sep
  have equal := (namesStill (x:=z) digit j p pr).trans (namesStill digit i p pr).symm
  exact fun k => (sameSeat _ _ p pr prior after fee equal k).symm

theorem simplePlus {z y : Branch} (digit : aligned y) (i j : ℕ) (sep : i<j)
    (prior : D (carryTo z y i)=1) (after : D (carryTo z y j)=1) :
    ∀ k, D (carryTo z y k)=1 := by
  have a := (rightSign _).mp prior
  have b := (rightSign _).mp after
  have free := identicalCharges digit _ _ sep a.1 b.1
  intro k
  let u := carryTo z y i
  let v := carryTo z y k
  have same (p : ℕ) (hp : Nat.Prime p) : v.val p=u.val p :=
    (namesStill digit k p hp).trans (namesStill digit i p hp).symm
  obtain ⟨p,pr,seat⟩ := a.2
  apply (rightSign _).mpr
  refine ⟨?_,p,pr,by rw [same _ pr];exact seat⟩
  intro r j tag
  by_cases owned : markedAt u r
  · have pos := pow_pos tag.pos (j+1)
    have read := carryLaw z y k _ pos
    have first := carryLaw z y i _ pos
    rw [free r tag owned _,Nat.mul_zero,Nat.add_zero] at read first
    rw [(read.trans first.symm).eq_of_lt_of_lt (v.lt _ pos) (u.lt _ pos)]
    exact a.1 _ _ tag
  apply Core.OrbitFailure.quietSite _ _ tag _ j
  rw [markedAt,same _ tag]
  exact owned

theorem unsignedGauge (y : Branch) (pulse : noPause y) : seatHeld y := by
  rw [anchorPrice]
  intro p hp
  obtain ⟨z,tape⟩ := pulse (p+p+p)
  exact classPrice _ _ hp z tape

theorem oldPrice (y : Branch) (B : ℕ) :
    noPause y ∧ (∃ n>B, 2≤n ∧ D (advance y n)≠0 ∧ D (back y n)≠0) →
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  rintro ⟨drive,n,bright,name,a,b⟩
  exact ⟨n,bright,Core.BothTimestamps.oppositeSupply _ _ name
    ((anchorPrice _).mp (unsignedGauge _ drive)) a b⟩

end
end Core.TapeRepeat
