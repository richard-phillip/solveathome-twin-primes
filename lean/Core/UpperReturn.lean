import Core.WholeMirror

/-!
# A single positive self fires a decisive repeated turn at its own ordinary count
-/
namespace Core.UpperReturn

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
open Core.WholeMirror

open Core.SignedPeriod Core.ContactRepeat Core.AffineRow Core.WholeReturn
open Core.CounterTurn Core.OneCenter Core.RepeatTape Core.SingleOrbit Core.OrbitFailure
open Core.OrbitLedger Core.WholeMirror

theorem exposedName (x : Branch) (q k : ℕ) (hq : Nat.Prime q)
    (upper : q∣x.val q+2) (same : compatiblePair x)
    (light : compatiblePair (carryTo x (origin x k) q)) : q∣k+2 := by
  have quiet := fullCost _ _ _ hq same (Or.inr upper) light 1
  rw [pow_one] at quiet
  have bill := moved x k q hq.pos
  rw [quiet,Nat.zero_add] at bill
  exact ((bill.add_right 2).dvd_iff (dvd_refl _)).mpr upper

theorem keepsLower {x y : Branch} (p k : ℕ) (hp : Nat.Prime p)
    (odd : p≠2) (sourceLit : compatiblePair x) (safe : clean y p) (mark : p∣x.val p) : ¬compatiblePair (reverse (carryTo x y k)) := by
  have line := backCarry x y k _ hp.pos
  have old := safe 1
  rw [pow_one] at old
  rw [old,Nat.mul_zero,Nat.add_zero,Nat.add_right_comm] at line
  have top := (Nat.dvd_add_left mark).mp line
  intro visit
  let M := p^2
  have pos := pow_pos hp.pos 2
  have lift := (reduceRow (reverse (carryTo x y k)) hp.pos pos
    (dvd_pow_self _ (by decide : 2≠0))).add_right 2
  have own := (visit p 1 hp).2.resolve_left
    (not_not.mpr ((lift.dvd_iff (dvd_refl _)).mpr top))
  have source := (sourceLit p 1 hp).1.resolve_left
    (not_not.mpr (((reduceRow x hp.pos pos (dvd_pow_self _ (by decide : 2≠0))).dvd_iff
    (dvd_refl _)).mpr mark))
  have fee := carryLaw x y k _ pos
  rw [safe 2,Nat.mul_zero,Nat.add_zero] at fee
  have bill := Nat.modEq_zero_iff_dvd.mpr (reflection (carryTo x y k) _ pos)
  have debit := (fee.trans source).add own
  have power := Nat.modEq_zero_iff_dvd.mp (debit.symm.trans bill)
  rw [pow_two,←Nat.mul_two] at power
  have two := (Nat.mul_dvd_mul_iff_left hp.pos).mp power
  exact odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp two)

theorem breaksZero (x : Branch) (n q : ℕ) (hp : Nat.Prime n) (low : 2<n)
    (hq : Nat.Prime q) (beyond : n+2<q) (due : sealedAt x n q)
    (free : clean (origin x n) n) :
    D (carryTo x (origin x n) q)=0 := by
  obtain ⟨lo,hi⟩ := launchMarks hp hq due
  have first := aliveAt hp low hq beyond due
  have dark : ¬compatiblePair (carryTo x (origin x n) q) := fun light =>
    beyond.not_ge (Nat.le_of_dvd (by omega) (exposedName _ _ _ hq hi first light))
  rw [difference,if_neg dark,if_neg (keepsLower _ _ hp (by omega) first free lo)]
  rfl

theorem wholeTapeFailure (T : ℕ) (large : 2≤T) :
    (∀ t, D (back (center T) t)= -D (advance (center T) t)) ∧
    (∀ B, ∃ n>B, ∃ q>n+2, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ Nat.Prime q ∧
      D (advance (center T) n)=1 ∧ D (back (center T) n)= -1 ∧
      D (carryTo (advance (center T) n) (center T) q)=0) ∧
    (∃ z, D (together (center T) (reverse z))≠ -D (together (center T) z)) := by
  refine ⟨Core.ReflectionTape.pairTape T large,?_,breaksSomewhere T⟩
  intro B
  obtain ⟨n,late,hp,dead,q,high,hq,proof,lit,due,_⟩ := rises T (B+2)
  refine ⟨n,by omega,q,high,hp,dead,hq,lit,due,?_⟩
  have loss := breaksZero _ _ _ hp (by omega) hq high proof.1
    (by rw [resetRow];exact proof.2.1)
  rwa [resetRow] at loss

end
end Core.UpperReturn
