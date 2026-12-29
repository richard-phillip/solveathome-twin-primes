import Core.SeatedWord

/-!
# Every tested positive multiplicity can retain two real receipts on a false name
-/
namespace Core.NameChorus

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
open Core.SeatedWord

open Core.TicketCost
open Core.SignedPeriod Core.ContactRepeat Core.AffineRow Core.WholeReturn
open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure
open Core.CounterTurn Core.CommonTickets Core.SmallOffsets Core.ResonanceRows Core.UpperReturn

theorem copiesAt (S : Finset Branch) (H W B : ℕ) (first : 1≤H) :
    ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ ∃ y : Branch, ∃ Q : ℕ → ℕ, StrictMono Q ∧
      (∀ i, Nat.Prime (Q i) ∧ n+2<Q i) ∧
      (∀ p, Nat.Prime p → p≤W+2 ∨ p=n → clean y p) ∧
      (∀ z∈S, J (together y z)=J z ∧ J (reverse (together y z))=J (reverse z) ∧
        D (together y z)=D z) ∧
      (∀ j∈Icc 1 H, sealedAt (play y n j) n (Q j) ∧
        D (play y n j)=1 ∧ D (reverse (play y n j))= -1 ∧
        (∀ m, ¬contactLaw (origin (play y n j) m)) ∧
        (∀ b, forwardReading (play y n j) b=0) ∧
        ¬shiftedLight (origin (play y n j) n) ((Q j)^2)) ∧
      (∀ k<H, D (carryTo (advance y n) (origin (advance y n) n) k)=1) ∧
      D (carryTo (advance y n) (origin (advance y n) n) (Q 1))=0 ∧
      (∀ t b, forwardReading (advance y t) b=0) ∧ y.val 2=0 ∧ atTwo y := by
  classical
  choose bound holds using ticket
  let T := W + S.sup (fun z => bound z + bound (reverse z))
  let L := coverCost S H T
  obtain ⟨n,high,valid,Q,steady,site,protectedRows⟩ := places S H L B
  have law : receiptBook S H T n Q :=
    ⟨by unfold L at high;omega,valid,steady,site,protectedRows⟩
  let y := repeatedSource S H n Q
  have hp := valid.1
  have late : 2<n := by unfold L coverCost at high;omega
  have contact (j : ℕ) : Nat.Prime (Q j) ∧ n+2<Q j :=
    ⟨(site j).2.1,by have := (site j).1;omega⟩
  have price (j : ℕ) (seat : j∈Icc 1 H) := seatsExact law j seat
  have own := price 1 (mem_Icc.mpr ⟨le_rfl,first⟩)
  have row : play y n 1=advance y n := by
    rw [←Nat.zero_add 1,←inOrder,zeroTimes]
  rw [row] at own
  have safe := unclipped law
  have depth (z : Branch) (part : z∈S) : observe z T ∧ observe (reverse z) T := by
    have win : bound z + bound (reverse z) ≤ S.sup (fun z => bound z + bound (reverse z)) :=
      Finset.le_sup (f:=fun z => bound z + bound (reverse z)) part
    have lift (u : Branch) (tiny : bound u≤T) : observe u T := by
      constructor
      · intro dark
        obtain ⟨p,over,hq,fail⟩ := (holds u).1 dark
        exact ⟨p,over.trans tiny,hq,fail⟩
      · intro cost
        obtain ⟨p,over,hq,lit⟩ := (holds u).2 cost
        exact ⟨p,over.trans tiny,hq,lit⟩
    exact ⟨lift _ (by unfold T;omega),lift _ (by unfold T;omega)⟩
  have ground : clean y 2 := safe 2 Nat.prime_two (Or.inl (by omega))
  have fee := contact 1
  have stamp := breaksZero _ _ _ hp late fee.1 fee.2 own
    (by rw [resetRow];exact safe n hp (Or.inr rfl))
  have free : y.val 2=0 := by simpa only [pow_one] using ground 1
  refine ⟨n,by omega,hp,valid.2.1,y,Q,steady,contact,?_,allOld law first depth,?_,?_,stamp,
    (emptyLine hp fee.1 fee.2 own).1,free,?_⟩
  · intro p prime seen
    exact safe _ prime (seen.imp_left (by unfold T;omega))
  · intro j taken
    exact ⟨price _ taken,twoPrices hp late (contact j).1 (contact j).2 (price _ taken)⟩
  · intro k early
    rw [resetRow,inOrder]
    have tagged := price (k+1) (mem_Icc.mpr ⟨by omega,by omega⟩)
    exact (twoPrices hp late (contact _).1 (contact _).2 tagged).1
  apply (through _).mpr
  intro p k pr
  by_cases binary : p=2
  · subst p
    rw [ground,Nat.zero_add]
    exact localFlank_of_prime pr Nat.prime_two
  have full : 0<p^(k+1) := pow_pos pr.pos _

  have oldRow := (reduceRow y pr.pos full
    (dvd_pow_self _ (by omega : k+1≠0))).add_right 2
  have light : ¬p∣y.val p+2 := by
    by_cases seat : ∃ i∈Icc 1 H, Q i=p
    · obtain ⟨i,paid,rfl⟩ := seat
      have bill := booked law _ paid
      let d := editedDigit S H n Q (Q i)
      have owned := editRow S H n Q _ 1 pr
      rw [pow_one] at owned
      intro dark
      have payment := ((owned.add_right 2).dvd_iff (dvd_refl _)).mp dark
      have huge := (site i).1
      have dlow : i≤H := (mem_Icc.mp paid).2
      have enough := Nat.le_mul_of_pos_left d (mem_Icc.mp paid).1
      exact (Nat.le_of_dvd (by omega) payment).not_gt (by unfold d at *;omega)
    by_cases charge : p∣n+2
    · have big := freshUpper _ _ valid _ pr charge
      unfold L coverCost at big
      have boundD := Nat.le_mul_of_pos_left (S.card+S.card+3) first
      have rule := editRow S H n Q p 1 pr
      rw [pow_one,editedDigit,dif_neg seat,if_pos charge] at rule
      have win := (testedChange S _ pr (by omega)).2.1
      exact fun d => (Nat.le_of_dvd (by omega)
        (((rule.add_right 2).dvd_iff (dvd_refl _)).mp d)).not_gt (by omega)
    have pin := noSeat (S:=S) pr seat charge 1
    rw [pow_one] at pin
    change ¬p∣(repeatedSource S H n Q).val p+2
    rw [pin,Nat.zero_add]
    exact fun d => binary ((Nat.dvd_prime_two_le Nat.prime_two pr.two_le).mp d)
  exact Or.inl fun lo => light ((oldRow.dvd_iff (dvd_refl _)).mp lo)

end
end Core.NameChorus
