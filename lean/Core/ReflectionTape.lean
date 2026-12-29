import Core.TapePrefix

/-!
# Every ordinary symmetry test at one center can hold on a false orbit
-/
namespace Core.ReflectionTape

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
open Core.TapePrefix

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure
open Core.CounterTurn Core.JointBooking Core.SilentSlot Core.FreshSilence Core.TurnBook
open Core.OneCenter Core.RepeatTape

theorem pairTape (T : ℕ) (old : 2≤T) (t : ℕ) :
    D (back (center T) t)= - D (advance (center T) t) := by
  by_cases young : t≤T
  · by_cases born : t=0
    · subst t
      rw [(beginning _).1,(beginning _).2];rfl
    obtain ⟨lo,hi⟩ := prefixTape T t young (by omega)
    rw [lo,hi,turnOver]
  rcases scarAt T t old (by omega) with ⟨a,b⟩|⟨_,_,_,_,_,_,a,b,_⟩
  · rw [a,b];rfl
  rw [a,b]

/-- Reflection around −1 consists of two actual turns of one center.
The discrepancy to the ordinary input persists through every power. -/
theorem allTurns (W : ℕ) :
    ∃ y : Branch, (∀ p, Nat.Prime p → p≤W+2 → clean y p) ∧
      (∀ t≤W, D (advance y t)=D (ofNat t)) ∧
      (∀ t, D (advance y t)= -D (origin y (t+2))) ∧
      (∀ t b, forwardReading (advance y t) b=0) ∧
      (∀ B, ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ ∃ q>n+2, Nat.Prime q ∧
        witnessed y n q ∧ D (advance y n)=1 ∧ D (origin y (n+2))= -1 ∧
        ¬shiftedLight (origin (advance y n) n) (q^2)) ∧
      ∀ n>W+3, D (advance y n)≠0 → Nat.Prime n ∧ ¬Nat.Prime (n+2) := by
  let T := W+3
  let y := center T
  obtain ⟨n,_,hp,_,q,high,hq,paid,_⟩ := rises T 0
  refine ⟨y,?_,?_,?_,(emptyLine hp hq high paid.1).1,rises T,?_⟩
  · intro p pr small k
    have prior : p≤(history T 0).b.W := by change p≤T+5;unfold T;omega
    rw [show y=center T from rfl,held T 0 _ pr prior]
    change (ofNat 0).val _=0
    rw [ofNat_val _ _ (pow_pos pr.pos _),Nat.zero_mod]
  · intro t small
    by_cases start : t=0
    · subst t
      exact (beginning T).1.trans (zeroRow _ (by decide)).symm
    exact (prefixTape T _ (by unfold T;omega : t≤T) (by omega)).1
  · intro t
    have order := pairTape T (by unfold T;omega) t
    rw [back] at order
    exact (by rw [order,neg_neg])
  intro m high active
  rcases scarAt T m (by unfold T;omega) high with silent|receipt
  · exact False.elim (active silent.1)
  exact ⟨receipt.1,receipt.2.1⟩

end
end Core.ReflectionTape
