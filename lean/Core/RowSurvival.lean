import Core.SilentReference

/-!
# One later success pays the selected components and propagates a scalar record
-/
namespace Core.RowSurvival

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
open Core.SilentReference

open Core.SignedPeriod Core.AffineRow Core.WholeReturn Core.ContactRepeat Core.CounterTurn
open Core.SourceWord Core.SeatedWord Core.BothTimestamps Core.SameDisplacement
open Core.MovingRequest Core.WholeMirror Core.OrbitEdit

theorem pins (y : Branch) (n k : ℕ) (alignedY : aligned y)
    (p : ℕ) (hp : Nat.Prime p) :
    (play y n k).val p=(ofNat n).val p := by
  have tick := launch y n k _ hp.pos
  rw [alignedY p hp,Nat.mul_zero,Nat.add_zero] at tick
  rw [ofNat_val _ _ hp.pos]
  exact (tick.trans (Nat.mod_modEq _ _).symm).eq_of_lt_of_lt ((play _ _ _).lt _ hp.pos)
    (Nat.mod_lt _ hp.pos)

theorem nameFreedom (x : Branch) (s : ℕ) (p : ℕ) (hp : Nat.Prime p)
    (lit : compatiblePair x) (event : compatiblePair (ofNat s)) (charge : markedAt x p)
    (originTap : x.val p=(ofNat s).val p) : clean (origin x s) p := by
  intro j
  have ticket := moved x s _ (pow_pos hp.pos j)
  rw [←sameSeat _ _ _ hp lit event charge originTap.symm _,ofNat_val _ _ (pow_pos hp.pos j)] at ticket
  have clear := Nat.ModEq.add_right_cancel' s (show (origin x s).val (p^j)+s ≡ 0+s [MOD p^j]
    by rw [Nat.zero_add];exact ticket.trans (Nat.mod_modEq _ _))
  exact clear.eq_of_lt_of_lt ((origin _ _).lt _ (pow_pos hp.pos j)) (pow_pos hp.pos j)

theorem position (y : Branch) (n : ℕ) (old : 2≤n) (paid : aligned y)
    (go : compatiblePair (advance y n)) : D (advance y n)=1 := by
  obtain ⟨p,hp,fee⟩ := Nat.exists_prime_and_dvd (by omega : n≠1)
  have law := turnRow y n _ hp.pos
  rw [paid p hp,Nat.zero_add] at law
  exact (rightSign _).mpr ⟨go,p,hp,Or.inl ((law.dvd_iff (dvd_refl _)).mpr fee)⟩

theorem onceOrEvery (y : Branch) (n : ℕ) (old : 2≤n) (paid : aligned y) (lit : D (advance y n)=1) :
    (∃ k>0, compatiblePair (carryTo (advance y n) y k)) ↔
      keepsAll (advance y n) y := by
  constructor
  · rintro ⟨k,positive,again⟩
    have once := ((rightSign _).mp lit).1
    rw [inOrder] at again
    have booked := once
    rw [←launchOne] at booked
    have correct := atTwoTurns paid old (by omega : 1≠k+1) booked again
    have fact := ((rightSign _).mp ((naturalName _ old).mpr correct)).1
    apply (wholeRepeat _ _).mpr
    refine ⟨lit,paid,?_⟩
    intro p hp due
    have first := pins y n 1 paid p hp
    rw [launchOne] at first
    have cleanAt := nameFreedom _ _ _ hp once fact due first
    rwa [resetRow] at cleanAt
  exact fun all => ⟨1,by decide,((rightSign _).mp (all 1)).1⟩

end
end Core.RowSurvival
