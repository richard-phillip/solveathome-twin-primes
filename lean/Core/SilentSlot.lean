import Core.JointBooking

/-!
# Closing an unreserved ordinary label on both signs
-/
namespace Core.SilentSlot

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
open Core.JointBooking

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.SingleScar
open Core.CounterTurn

def erased (y : Branch) (s p r : ℕ) : Prop :=
  Nat.Prime p ∧ Nat.Prime r ∧
    (y.val (p^2) + s ≡ 0 [MOD p^2]) ∧ y.val (r^2) ≡ s [MOD r^2]

theorem cannotPay (x : Branch) (p a : ℕ) (hp : Nat.Prime p) (side : a=0 ∨ a=2)
    (zero : x.val (p^2)+a ≡ 0 [MOD p^2]) : ¬compatiblePair x := by
  intro active
  have read : localFlank p 1 (x.val (p^2)+a) := by
    rcases side with rfl|rfl
    · rw [Nat.add_zero];exact (active _ 1 hp).1
    exact (active _ 1 hp).2
  have price := read.resolve_left (not_not.mpr
    ((zero.dvd_iff (dvd_pow_self _ (by decide : 2≠0))).mpr (dvd_zero p)))
  have bad := Nat.le_of_dvd hp.pos (Nat.modEq_zero_iff_dvd.mp (price.symm.trans zero))
  rw [pow_two] at bad
  exact (lt_mul_of_one_lt_right hp.pos hp.one_lt).not_ge bad

theorem noReverse (x : Branch) (p a : ℕ) (hp : Nat.Prime p) (side : a=0 ∨ a=2)
    (zero : x.val (p^2)+a ≡ 0 [MOD p^2]) : ¬compatiblePair (reverse x) := by
  have tag := reflection x (p^2) (pow_pos hp.pos _)
  have row := Nat.modEq_zero_iff_dvd.mp zero
  have check : p^2∣(reverse x).val (p^2)+(2-a) := by
    have pos : a≤2 := by omega
    apply (Nat.dvd_add_left row).mp
    rwa [show (reverse x).val (p^2)+(2-a)+(x.val (p^2)+a)=
      x.val (p^2)+((reverse x).val (p^2)+2) by omega]
  exact cannotPay _ _ _ hp (by omega) (Nat.modEq_zero_iff_dvd.mpr check)

theorem silentRead (x : Branch) (p a : ℕ) (hp : Nat.Prime p) (side : a=0 ∨ a=2)
    (zero : x.val (p^2)+a ≡ 0 [MOD p^2]) : D x=0 := by
  rw [difference,if_neg (cannotPay _ _ _ hp side zero),if_neg (noReverse _ _ _ hp side zero)]
  rfl

theorem muted (y : Branch) (n s p r : ℕ) (one : s=n ∨ s=n+2)
    (killed : erased y s p r) :
    D (advance y n)=0 ∧ D (back y n)=0 := by
  obtain ⟨hp,hr,low,high⟩ := killed
  have tap := turnRow y n _ (pow_pos hp.pos 2)
  have top := moved y (n+2) _ (pow_pos hr.pos 2)
  have red := top.trans high
  rcases one with eq|eq <;> subst s
  · exact ⟨silentRead _ _ 0 hp (Or.inl rfl) (by rw [Nat.add_zero];exact tap.trans low),
      silentRead _ _ 2 hr (Or.inr rfl) (Nat.ModEq.add_right_cancel' n (by
        rw [Nat.zero_add,Nat.add_assoc,Nat.add_comm 2 n]
        exact red))⟩
  · exact ⟨silentRead _ _ 2 hp (Or.inr rfl) (by
        rw [←Nat.add_assoc] at low;exact (tap.add_right 2).trans low),
      silentRead _ _ 0 hr (Or.inl rfl) (by
        rw [Nat.add_zero]
        exact Nat.ModEq.add_right_cancel' (n+2) (by rw [Nat.zero_add];exact red))⟩

end
end Core.SilentSlot
