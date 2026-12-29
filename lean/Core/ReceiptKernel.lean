import Core.PaidFortySeven

/-!
# The entire return set at a bright address, formed before reading a single conductor
-/
namespace Core.ReceiptKernel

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
open Core.PaidFortySeven

open Core.HeldRow Core.OrbitEdit Core.SignedPeriod Core.AffineRow Core.ContactRepeat
open Core.TapeRepeat Core.OnePaidPilot Core.SourceWord Core.CounterTurn Core.SelfSquareEcho
open Core.FaithfulPhase Core.WholeReprise Core.UniqueScalar Core.SilentReference Core.UnsignedProbe
open Core.WholeReturn Core.WholeMirror Core.MovingRequest

/-- The two products are evaluated at one translated dual address. -/
def lightSet (x y : Branch) : Set Branch :=
  {u | D (together x (scaleBy u y))=1}

def owes (x y : Branch) (p : ℕ) : Prop :=
  markedAt x p ∧ ¬clean y p

theorem peelPower (p : ℕ) (hp : Nat.Prime p) (h k : ℕ) (a b : ℕ)
    (nonzero : ¬p^h∣a) (need : p^(k+h)∣a*b) : p^k∣b := by
  induction h generalizing a with
  | zero => exact (nonzero (by rw [pow_zero];exact one_dvd _)).elim
  | succ h earlier =>
    by_cases jet : p∣a
    · obtain ⟨e,rfl⟩ := jet
      rw [pow_succ',Nat.mul_dvd_mul_iff_left hp.pos] at nonzero
      rw [←Nat.add_assoc,pow_succ',Nat.mul_assoc,Nat.mul_dvd_mul_iff_left hp.pos] at need
      exact earlier _ nonzero need
    exact ((hp.coprime_iff_not_dvd.mpr jet).pow_left k).dvd_of_dvd_mul_left
      ((pow_dvd_pow _ (Nat.le_add_right k (h+1))).trans need)

theorem blindRay (u y : Branch) (p : ℕ) (hp : Nat.Prime p) :
    (∀ j, p^j∣u.val (p^j)*y.val (p^j)) ↔ clean u p ∨ clean y p := by
  constructor
  · intro hold
    by_cases empty : clean u p
    · exact Or.inl empty
    right
    unfold clean at empty
    push Not at empty
    obtain ⟨h,nonzero⟩ := empty
    intro k
    let M := p^(k+h)
    have large := pow_pos hp.pos (k+h)
    have seen := reduceRow u (pow_pos hp.pos h) large (pow_dvd_pow _ (by omega : h≤k+h))
    have set := reduceRow y (pow_pos hp.pos k) large (pow_dvd_pow _ (by omega : k≤k+h))
    have price := hold (k+h)
    have offset : ¬p^h∣u.val M := fun tag => nonzero (Nat.eq_zero_of_dvd_of_lt
      ((seen.dvd_iff (dvd_refl _)).mp tag) (u.lt _ (pow_pos hp.pos _)))
    have owed := peelPower p hp h k _ _ offset price
    exact Nat.eq_zero_of_dvd_of_lt ((set.dvd_iff (dvd_refl _)).mp owed)
      (y.lt _ (pow_pos hp.pos _))
  rintro (low|high) j
  · rw [low,Nat.zero_mul];exact dvd_zero _
  rw [high,Nat.mul_zero];exact dvd_zero _

theorem activeArms {x y : Branch} (first : D x=1) (held : aligned y) (u : Branch) :
    u∈lightSet x y ↔ ∀ p, Nat.Prime p → owes x y p → clean u p := by
  change D _=1 ↔ _
  rw [scalarDue _ _ held first]
  constructor
  · intro bought p hp cost
    exact ((blindRay u y _ hp).mp (bought p hp cost.1)).resolve_right cost.2
  intro bill p pr contact
  apply (blindRay _ _ _ pr).mpr
  by_cases done : clean y p
  · exact Or.inr done
  exact Or.inl (bill p pr ⟨contact,done⟩)

end
end Core.ReceiptKernel
