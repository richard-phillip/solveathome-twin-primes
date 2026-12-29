import Core.OneExtraLight

/-!
# An origin tested at every fixed finite signed multiplicity, exposed by the one internal turn
-/
namespace Core.FinalRegistration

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
open Core.OneExtraLight

open Core.WholeReprise
open Core.SignedPeriod Core.ContactRepeat Core.AffineRow Core.WholeReturn
open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure
open Core.CounterTurn Core.CommonTickets Core.SmallOffsets Core.ResonanceRows Core.UpperReturn
open Core.SeatedWord Core.NameChorus

theorem lowerVisible (x : Branch) (n : ℕ) (hn : Nat.Prime n) (odd : 2<n)
    (charge : n∣x.val n) (due : compatiblePair x) (free : clean (origin x n) n) :
    ¬compatiblePair (reverse (settle x n)) := by
  intro wrong
  have xMark : n∣(reverse (settle x n)).val n+2 := by
    have row := throughOne x n _ hn.pos
    have quiet := free 1
    rw [pow_one] at quiet
    rw [quiet,Nat.mul_zero,Nat.add_zero] at row
    exact (Nat.dvd_add_right ((row.dvd_iff (dvd_refl _)).mpr charge)).mp
      (reflection _ _ hn.pos)
  have tower := pow_pos hn.pos 2
  have cost := reduceRow x hn.pos tower (dvd_pow_self _ (by decide : 2≠0))
  have lit := (due n 1 hn).1.resolve_left (not_not.mpr ((cost.dvd_iff (dvd_refl _)).mpr charge))
  have pay := nameAt _ _ hn wrong xMark 1
  have row := throughOne x n _ tower
  rw [free,Nat.mul_zero,Nat.add_zero] at row
  have closed := Nat.modEq_zero_iff_dvd.mpr (reflection (settle x n) _ tower)
  have fail := Nat.modEq_zero_iff_dvd.mp (((row.trans lit).add pay).symm.trans closed)
  rw [pow_two,←Nat.mul_two] at fail
  have oddFail := (Nat.mul_dvd_mul_iff_left hn.pos).mp fail
  exact odd.not_ge (Nat.le_of_dvd (by decide : 0<2) oddFail)

theorem stoppedAt {y : Branch} (n q : ℕ) (hn : Nat.Prime n) (odd : 2<n)
    (hq : Nat.Prime q) (past : n+2<q)
    (tag : sealedAt (advance y n) n q) (held : clean y n) :
    P (reverse (advance y n))=0 ∧ D (settle (advance y n) n)=0 := by
  let x := advance y n
  have lit := aliveAt hn odd hq past tag
  obtain ⟨lower,upper⟩ := launchMarks hn hq tag
  have field : ¬compatiblePair (settle x n) := fun again =>
    past.ne ((upperTurn _ _ _ hq lit upper again).symm)
  have loss := lowerVisible x n hn odd lower lit (by rw [resetRow];exact held)
  exact ⟨(unpaidInReverse _ lit).mpr ⟨q,hq,upper⟩,by change D (settle x n)=0;rw [difference,if_neg field,if_neg loss];rfl⟩

theorem arbitraryList (S : Finset Branch) (H W B : ℕ) (positiveCount : 1≤H) :
    ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ ∃ y : Branch, ∃ Q : ℕ → ℕ, StrictMono Q ∧
      (∀ p, Nat.Prime p → p≤W+2 → clean y p) ∧ atTwo y ∧
      (∀ z∈S, J (together y z)=J z ∧ J (reverse (together y z))=J (reverse z) ∧
        D (together y z)=D z) ∧
      (∀ k<H, D (carryTo (advance y n) y k)=1 ∧ D (reverse (carryTo (advance y n) y k))= -1 ∧
        sealedAt (carryTo (advance y n) y k) n (Q (k+1)) ∧ Nat.Prime (Q (k+1)) ∧
        n+2<Q (k+1)) ∧
      P (reverse (advance y n))=0 ∧ D (settle (advance y n) n)=0 ∧
      (∀ t b, forwardReading (advance y t) b=0) := by
  obtain ⟨n,late,hp,dead,y,Q,up,tag,prior,stored,booked,_,_,dark,_,two⟩ :=
    copiesAt S H W (B+2) positiveCount
  have first := (booked _ (mem_Icc.mpr ⟨le_refl 1,positiveCount⟩)).1
  rw [←zero_add 1,←inOrder,zeroTimes] at first
  have due := stoppedAt _ _ hp (by omega) (tag 1).1 (tag 1).2 first (prior _ hp (Or.inr rfl))
  refine ⟨n,by omega,hp,dead,y,Q,up,fun _ pr tiny => prior _ pr (Or.inl tiny),two,stored,?_,
    due.1,due.2,dark⟩
  intro k small
  obtain ⟨paid,lit,black,_⟩ := booked (k+1) (mem_Icc.mpr ⟨by omega,by omega⟩)
  rw [inOrder]
  exact ⟨lit,black,paid,tag _⟩

end
end Core.FinalRegistration
