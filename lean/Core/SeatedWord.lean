import Core.TicketCost

/-!
# All launch readings lower fixed through all powers, paid second port at its own name
-/
namespace Core.SeatedWord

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
open Core.TicketCost

open Core.SignedPeriod Core.ContactRepeat Core.HeldRow Core.OrbitEdit Core.OrbitLedger
open Core.SingleOrbit Core.OrbitFailure Core.CommonTickets Core.SmallOffsets Core.ResonanceRows

variable {S : Finset Branch} {H W n : ℕ} {Q : ℕ → ℕ}

/-- This single address is obtained before observing its charge at any depth. -/
def play (y : Branch) (n k : ℕ) := advance (repeatTurn y k) n

theorem launch (y : Branch) (n k M : ℕ) (pos : 0<M) :
    (play y n k).val M ≡ n+k*y.val M [MOD M] := by
  have tape := (Core.CounterTurn.turnRow (repeatTurn y k) n M pos).trans
    ((Nat.mod_modEq _ _).add_right n)
  rwa [Nat.add_comm _ n] at tape

theorem namedTurn (y : Branch) (n k M : ℕ) (pos : 0<M) :
    (advance (play y n k) 2).val M ≡ k*y.val M+(n+2) [MOD M] := by
  have mark := (Core.CounterTurn.turnRow (play y n k) 2 M pos).trans
    ((launch y n k _ pos).add_right 2)
  rwa [Nat.add_comm n,Nat.add_assoc] at mark

theorem inOrder (y : Branch) (n k : ℕ) :
    carryTo (advance y n) y k=play y n (k+1) := by
  apply byRows
  intro M pos
  have bill := launch y n (k+1) M pos
  rw [Nat.succ_mul,Nat.add_comm _ (y.val M),←Nat.add_assoc,Nat.add_comm n] at bill
  have started := (carryLaw (advance y n) y k M pos).trans
    ((Core.CounterTurn.turnRow y n _ pos).add_right _)
  exact (started.trans bill.symm).eq_of_lt_of_lt ((carryTo _ _ _).lt _ pos) ((play _ _ _).lt _ pos)

theorem seatsExact (line : receiptBook S H W n Q) (k : ℕ) (bookedK : k∈Icc 1 H) :
    sealedAt (play (repeatedSource S H n Q) n k) n (Q k) := by
  let y := repeatedSource S H n Q
  let x := play y n k
  have hp := line.2.1.1
  have hq := (line.2.2.2.1 k).2.1
  have cap := line.1
  unfold coverCost at cap
  obtain ⟨due,small⟩ := mem_Icc.mp bookedK
  have sure := booked line _ bookedK
  have pair (p : ℕ) (pr : Nat.Prime p) : ∀ j, x.val (p^j) ≡ n+k*editedDigit S H n Q p [MOD p^j] :=
    fun j => (launch y n k _ (pow_pos pr.pos j)).trans (((editRow _ _ _ _ _ j pr).mul_left k).add_left n)
  refine ⟨?_,?_,?_⟩
  · intro j
    have pos := pow_pos hp.pos j
    have own := launch y n k _ pos
    rw [unclipped line _ hp (Or.inr rfl) j,Nat.mul_zero,Nat.add_zero] at own
    exact (own.trans (Nat.mod_modEq _ _).symm).eq_of_lt_of_lt ((play _ _ _).lt _ pos)
      (Nat.mod_lt _ pos)
  · intro j
    have pos := pow_pos hq.pos j
    have chair := (namedTurn y n k _ pos).trans
      (((editRow S H n Q _ _ hq).mul_left k).add_right _)
    rw [sure] at chair
    exact (chair.trans (Nat.mod_modEq _ _).symm).eq_of_lt_of_lt ((advance _ _).lt _ pos)
      (Nat.mod_lt _ pos)
  intro p pr below above
  have base := pair p pr 1
  rw [pow_one] at base
  rw [markedAt]
  intro arms
  have bill := arms.imp (base.dvd_iff (dvd_refl _)).mp
      ((base.add_right 2).dvd_iff (dvd_refl _)).mp
  by_cases visit : ∃ i∈Icc 1 H, Q i=p
  · obtain ⟨i,within,rfl⟩ := visit
    have rules := onlySeat _ _ i k H _ (line.2.2.2.1 i).1
      (mem_Icc.mp within).1 (mem_Icc.mp within).2 due small hp (by omega) (booked line _ within)
    exact bill.elim rules.1 (fun tag => above (congrArg Q ((rules.2.mp tag).symm)))
  rw [editedDigit,dif_neg visit] at bill
  by_cases fee : p∣n+2
  · rw [if_pos fee] at bill
    have arms := noUpperHere S H W n p k pr (freshUpper _ _ line.2.1 _ pr fee) fee due small
    exact bill.elim arms.1 arms.2
  rw [if_neg fee,Nat.mul_zero,Nat.add_zero] at bill
  exact bill.elim (fun lower => below ((Nat.dvd_prime_two_le hp pr.two_le).mp lower)) fee

theorem allOld (row : receiptBook S H W n Q) (pos : 1≤H)
    (bound : ∀ z∈S, observe z W ∧ observe (reverse z) W) (z : Branch) (inc : z∈S) :
    J (together (repeatedSource S H n Q) z)=J z ∧
    J (reverse (together (repeatedSource S H n Q) z))=J (reverse z) ∧
    D (together (repeatedSource S H n Q) z)=D z := by
  let y := repeatedSource S H n Q
  have fixed (p : ℕ) (pr : Nat.Prime p) (untouched : clean y p)
      (j : ℕ) : (together y z).val (p^j)=z.val (p^j) := by
    have posj := pow_pos pr.pos j
    simp only [together,if_neg posj.ne',untouched j,Nat.zero_add,Nat.mod_eq_of_lt (z.lt _ posj)]
  exact fourReports _ _ _ (bound _ inc).1 (bound _ inc).2
    (fun p pr old => fixed _ pr (unclipped row _ pr (Or.inl (by omega))))
    (fun p pr => (passSamples pos row _ inc p pr).imp (fixed _ pr) id)

end
end Core.SeatedWord
