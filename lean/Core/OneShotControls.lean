import Core.FinalRegistration

/-!
# Where the native absence test and the historical binary row are necessary
-/
namespace Core.OneShotControls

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
open Core.FinalRegistration

open Core.SignedPeriod Core.ContactRepeat Core.AffineRow Core.WholeReturn
open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure
open Core.CounterTurn Core.WholeMirror Core.WholeReprise Core.OneExtraLight

theorem changeFree (x : Branch) (n : ℕ) (p : ℕ) (hp : Nat.Prime p)
    (away : clean (origin x n) p) :
    sameP (settle x n) x p := by
  intro j
  have pos := pow_pos hp.pos j
  have bill := throughOne x n _ pos
  rw [away,Nat.mul_zero,Nat.add_zero] at bill
  exact bill.eq_of_lt_of_lt ((settle _ _).lt _ pos) (x.lt _ pos)

theorem unmarkedUpper (x : Branch) (n p : ℕ) (_hp : Nat.Prime p)
    (life : compatiblePair x) (old : ∀ r, Nat.Prime r → r∣n+2 → r=p)
    (oddBill : ¬p∣x.val p+2)
    (stay : ∀ r, Nat.Prime r → r≠p → clean (origin x n) r) :
    P (reverse x)=1 := by
  have no : ¬upperPayer x := by
    rintro ⟨r,pr,pays⟩
    by_cases sameProw : r=p
    · exact oddBill (by rwa [←sameProw])
    have test := moved x n r pr.pos
    have zero := stay _ pr sameProw 1
    rw [pow_one] at zero
    rw [zero,Nat.zero_add] at test
    have tag := ((test.add_right 2).dvd_iff (dvd_refl _)).mpr pays
    exact sameProw (old _ pr tag)
  unfold P
  split
  · rfl
  exact False.elim (no ((unpaidInReverse _ life).mp (by rw [P,if_neg ‹_›])))

theorem holdsAgain (x : Branch) (n p : ℕ) (hp : Nat.Prime p)
    (live : D x=1) (bright : ¬markedAt (settle x n) p)
    (anchored : ∃ r, Nat.Prime r ∧ r≠p ∧ markedAt x r)
    (past : ∀ r, Nat.Prime r → r≠p → clean (origin x n) r) :
    D (settle x n)=1 := by
  apply (rightSign _).mpr
  obtain ⟨r,hr,fresh,fee⟩ := anchored
  constructor
  · intro z k pr
    by_cases paid : z=p
    · subst z;exact quietSite _ _ hp bright k
    rw [changeFree _ _ _ pr (past _ pr paid)]
    exact ((rightSign _).mp live).1 z k pr
  exact ⟨r,hr,by rw [firstSame (changeFree _ _ _ hr (past _ hr fresh))];exact fee⟩

theorem deepControl :
    let t := Core.OneBinary.control
    (∀ k, D (carryTo t (origin t 11) k)=1) ∧ D (settle t 11)=1 ∧
    P (reverse t)=0 ∧ ¬atTwo (origin t 11) := by
  let z := Core.OneBinary.control
  let y := origin z 11
  have same := keep Core.OneBinary.joint.2.1
  have hot := binaryDifference.1
  have gauge : neutral y :=
    ⟨binaryZero z 11 Core.OneBinary.joint.2.1,
      (Core.RotorChecks.recover _).mp binaryCopies.1⟩
  have lit : compatiblePair z := Core.OneBinary.joint.1
  have copied : retained (settle z 11) z := by
    have bin := throughOne z 11 2 (by decide)
    rw [gauge.1,Nat.mul_zero,Nat.add_zero] at bin
    exact ⟨bin.eq_of_lt_of_lt ((settle _ _).lt _ (by decide)) (z.lt _ (by decide)),
      fun p hp odd => changeFree z 11 p hp (gauge.2 _ hp odd)⟩
  have high := same.2 13 (by decide) (by decide) 1
  rw [pow_one,ofNat_val _ _ (by decide),Nat.mod_eq_of_lt (by decide : 11<13)] at high
  refine ⟨fun k => (signSame (quietAddition gauge z k)).trans hot,
    (signSame copied).trans hot,(unpaidInReverse z lit).mpr ?_,binaryCopies.2⟩
  exact ⟨13,by decide,by rw [show z.val _=_ from high]⟩

end
end Core.OneShotControls
