import Core.OneCenter

/-!
# A real second sign about one common center at every paid time
-/
namespace Core.RepeatTape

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
open Core.OneCenter

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure
open Core.CounterTurn Core.JointBooking Core.SilentSlot Core.FreshSilence Core.TurnBook

theorem signedInvoice (y : Branch) (n q : ℕ) (hp : Nat.Prime n) (old : 2<n)
    (hq : Nat.Prime q) (high : n+2<q) (paid : witnessed y n q) :
    D (advance y n)=1 ∧ D (back y n)= -1 ∧
      ¬shiftedLight (origin (advance y n) n) (q^2) := by
  obtain ⟨fee,self,rest⟩ := paid
  obtain ⟨pos,_,_,_,bad⟩ := twoPrices hp old hq high fee
  let z := reverse (back y n)
  have echo (k : ℕ) : z.val (n^k)=n%(n^k) := by
    have h := pow_pos hp.pos k
    have bill := reflection (back y n) _ h
    have row := moved y (n+2) _ h
    rw [self] at row
    have uno := Nat.modEq_zero_iff_dvd.mpr bill
    rw [←Nat.add_assoc, Nat.add_right_comm] at uno
    rw [←Nat.add_assoc] at row
    have shared : z.val (n^k) ≡ n [MOD n^k] :=
      Nat.ModEq.add_left_cancel' ((back y n).val (n^k)+2)
        (uno.trans (by rw [Nat.add_right_comm _ 2 n];exact row.symm))
    exact (shared.trans (Nat.mod_modEq _ _).symm).eq_of_lt_of_lt (z.lt _ h)
      (Nat.mod_lt _ h)
  have visit : compatiblePair z := by
    intro p k pr
    by_cases here : p=n
    · subst p
      rw [echo]
      have bill : ¬n∣n+2 := fun d =>
        old.not_ge (Nat.le_of_dvd (by decide : 0<2) ((Nat.dvd_add_right (dvd_refl _)).mp d))
      have move := (Nat.mod_modEq n (n^(k+1))).add_right 2
      exact ⟨Or.inr (Nat.mod_modEq _ _),Or.inl fun due =>
        bill ((move.dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp due)⟩
    exact quietSite z _ pr (mirrorFee _ p pr (rest _ pr here)) k
  have digit := echo 1
  rw [pow_one,Nat.mod_self] at digit
  have revived : D z=1 := (rightSign _).mpr ⟨visit,n,hp,Or.inl (by rw [digit];exact dvd_zero _)⟩
  exact ⟨pos,(leftSign _).mpr ((rightSign _).mp revived),bad⟩

theorem scarAt (T t : ℕ) (old : 2≤T) (late : T<t) :
    (D (advance (center T) t)=0 ∧ D (back (center T) t)=0) ∨
    (Nat.Prime t ∧ ¬Nat.Prime (t+2) ∧ ∃ q>t+2, Nat.Prime q ∧
      witnessed (center T) t q ∧ D (advance (center T) t)=1 ∧
      D (back (center T) t)= -1 ∧ ¬shiftedLight (origin (advance (center T) t) t) (q^2)) := by
  let i := t-(T+1)
  by_cases on : t∈(history T i).kept
  · obtain ⟨j,q,cap,here,above,hp,dead,hq,due⟩ := archived _ _ i (by omega) on
    have paid := bookedForGood T t j q here cap above hp hq due
    exact Or.inr ⟨hp,dead,q,above,hq,paid,signedInvoice _ _ _ hp
      (by omega) hq above paid⟩
  have call := (recorded T i).2.2.2.2.1
  rw [show max 2 (T+i+1)=t by unfold i;omega] at call
  obtain ⟨s,slot,p,early,r,tiny,hp,hr,first,next⟩ := call (by omega) on
  exact Or.inl (muted _ _ _ _ _ slot ⟨hp,hr,by rw [held T (i+1) _ hp early];exact first,
    by rw [held T (i+1) _ hr tiny];exact next⟩)

theorem rises (T B : ℕ) :
    ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ ∃ q>n+2, Nat.Prime q ∧
    witnessed (center T) n q ∧ D (advance (center T) n)=1 ∧ D (back (center T) n)= -1 ∧
    ¬shiftedLight (origin (advance (center T) n) n) (q^2) := by
  obtain ⟨n,high,inside,above,hp,off,hq,_,paid⟩ := (recorded T B).2.2.2.2.2
  have late : B≤(history T B).b.W := (enlarges T).id_le B
  have bill := bookedForGood T _ _ _ inside rfl above hp hq paid
  exact ⟨n,by omega,hp,off,_,above,hq,bill,signedInvoice _ _ _ hp (by omega) hq above bill⟩

end
end Core.RepeatTape
