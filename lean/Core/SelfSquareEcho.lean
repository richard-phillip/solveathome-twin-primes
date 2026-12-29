import Core.UniqueSign

/-!
# Which whole displacement addresses preserve a calibrated signed payment
-/
namespace Core.SelfSquareEcho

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
open Core.UniqueSign

open Core.SignedPeriod Core.AffineRow Core.SourceWord Core.ContactRepeat Core.WholeReturn
open Core.SilentReference Core.OrbitFailure Core.OrbitEdit Core.SourceTime Core.TapeRepeat
open Core.RowSurvival Core.WholeReprise Core.CounterTurn Core.SameDisplacement

theorem paidPrice (x v : Branch) (row : aligned v) (lit : D x=1) :
    D (together x v)=1 ↔ ∀ p, Nat.Prime p → markedAt x p → clean v p := by
  have one : D (together x v)=D (carryTo x v 1) := by rw [single]
  rw [one]
  constructor
  · intro live
    have all := simplePlus (z:=x) (y:=v) row 0 1 (by decide) (by rw [zeroTimes];exact lit) live
    exact ((wholeRepeat _ _).mp all).2.2
  intro price
  exact ((wholeRepeat x v).mpr ⟨lit,row,price⟩) 1

theorem priceGate (x v : Branch) (row : aligned v) (lit : D x=1) :
    compatiblePair (together x v) ↔ D (together x v)=1 := by
  constructor
  · intro litSecond
    obtain ⟨p,pr,fee⟩ := ((rightSign _).mp lit).2
    have stable := joinRow x v _ pr.pos
    rw [row _ pr,Nat.add_zero] at stable
    have rowCost := stable.eq_of_lt_of_lt ((together _ _).lt _ pr.pos) (x.lt _ pr.pos)
    exact (rightSign _).mpr ⟨litSecond,p,pr,by rw [rowCost];exact fee⟩
  exact fun light => ((rightSign _).mp light).1

theorem productRow (a y : Branch) (M : ℕ) :
    (scaleBy a y).val M ≡ a.val M*y.val M [MOD M] := Nat.mod_modEq _ _

theorem settled (a y : Branch) (honest : aligned y) : aligned (scaleBy a y) :=
  fun p hp => by change (a.val p*y.val p)%p=0;rw [honest _ hp,Nat.mul_zero,Nat.zero_mod]

/-- One scalar in the infinite time dual, fixed even at prime powers
not touched at the current reading. -/
theorem scalarDue (x y : Branch) (basis : aligned y) (lit : D x=1) (u : Branch) :
    D (together x (scaleBy u y))=1 ↔
     ∀ p, Nat.Prime p → markedAt x p →
       ∀ k, p^k∣u.val (p^k)*y.val (p^k) := by
  rw [paidPrice x _ (settled _ _ basis) lit]
  constructor
  · intro cost p hp tap j
    have free := cost _ hp tap j
    exact Nat.dvd_of_mod_eq_zero free
  exact fun fee p hp tag k => Nat.mod_eq_zero_of_dvd (fee p hp tag k)

/-- Squaring takes place on the whole source. If a digit remains
undue at depth h, the self cost appears by the doubled depth. -/
theorem squareOwn (p : ℕ) (hp : Nat.Prime p) (y : Branch) :
    (∀ j, p^j∣y.val (p^j)*y.val (p^j)) ↔ clean y p := by
  constructor
  · intro paid k
    have pos := pow_pos hp.pos (k+k)
    have law := paid (k+k)
    rw [pow_add] at law
    have charged := (Nat.pow_dvd_pow_iff (by decide : 2≠0)).mp
      (show (p^k)^2∣(y.val (p^(k+k)))^2 by rw [pow_two,pow_two,pow_add p];exact law)
    rw [←y.reduce _ _ (pow_pos hp.pos k) pos (pow_dvd_pow p (by omega : k≤k+k))]
    exact Nat.mod_eq_zero_of_dvd charged
  exact fun empty j => by rw [empty,Nat.mul_zero];exact dvd_zero _

theorem doubledSource (x y : Branch) (basis : aligned y) (lit : D x=1) :
    D (together x (scaleBy y y))=1 ↔ keepsAll x y := by
  rw [scalarDue _ _ basis lit,wholeRepeat]
  constructor
  · exact fun bills => ⟨lit,basis,fun p hp tag => (squareOwn _ hp _).mp (bills p hp tag)⟩
  exact fun due p pr tag => (squareOwn _ pr _).mpr (due.2.2 p pr tag)

end
end Core.SelfSquareEcho
