import Core.CounterTurn

/-!
# Preserving the sign on the opposing turn of the same entire orbit
-/
namespace Core.JointBooking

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
open Core.CounterTurn

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure

def witnessed (y : Branch) (n q : ℕ) : Prop :=
  sealedAt (advance y n) n q ∧ clean y n ∧
    ∀ p, Nat.Prime p → p≠n → ¬markedAt (back y n) p

theorem rearClear (n q : ℕ) (hq : Nat.Prime q) (high : n+2<q) :
    ¬(reverse (ofNat n)).val q ≡ n [MOD q] ∧
    ¬(reverse (ofNat n)).val q ≡ n+2 [MOD q] := by
  have pos := hq.pos
  have cost := reflection (ofNat n) q pos
  rw [ofNat_val _ _ pos,Nat.mod_eq_of_lt (by omega : n<q)] at cost
  have odd : ¬q∣2 := fun d => (Nat.le_of_dvd (by decide : 0<2) d).not_gt (by omega)
  have free (u : ℕ) (large : 0<u) (small : u<q) : ¬q∣2*u :=
    fun d => (hq.dvd_mul.mp d).elim odd (fun tag => small.not_ge (Nat.le_of_dvd large tag))
  have bound := (reverse (ofNat n)).lt q pos
  constructor
  · intro yes
    rw [yes.eq_of_lt_of_lt bound (by omega),show n+(n+2)=2*(n+1) by omega] at cost
    exact free _ (by omega) (by omega) cost
  · intro yes
    rw [yes.eq_of_lt_of_lt bound high,show n+(n+2+2)=2*(n+2) by omega] at cost
    exact free _ (by omega) high cost

theorem pairEdit (b : Page) (S : Finset Branch) (T : ℕ) :
    ∃ e : Page, b.W<e.W ∧ copyThrough e.y b.y b.W ∧
      (∀ z∈S, ∀ p, Nat.Prime p → b.W<p → shield e.y z p) ∧
      ∃ n>b.W+T+2, n+2<e.W ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ Nat.Prime e.W ∧
        witnessed e.y n e.W := by
  classical
  let R := insert backwardUnit S
  let L := b.W+2*(R.card+3)+2
  obtain ⟨q,far,hq,n,late,high,hp,dead,_,freshBill,_,align,ban⟩ :=
    bookAfter (ofNat 0) (initial L).base R T L
  have big : n>b.W+T+2 := by unfold L at late;omega
  let A := insert (reverse (ofNat n)) (insert (ofNat n) R)
  have room : spare A n := by
    intro p pr fee
    have large := freshBill p pr fee
    have a := card_insert_le (reverse (ofNat n)) (insert (ofNat n) R)
    have d := card_insert_le (ofNat n) R
    unfold A L at *
    omega
  let v := edit A n q hq
  let w := attach b.y v (b.W+2)
  have old := earlier b.y v (b.W+2)
  have newAt (p : ℕ) (pr : Nat.Prime p) (lateP : b.W+2<p) :=
    later b.y v (b.W+2) p pr lateP
  have protect (z : Branch) (inside : z∈R) (p : ℕ) (pr : Nat.Prime p)
      (lateP : b.W<p) : shield w z p := by
    by_cases earlierP : p≤b.W+2
    · exact Or.inl fun k => (old _ pr earlierP k).trans (b.tailFree _ pr lateP k)
    have same := newAt p pr (by omega)
    rcases fresh A n q hq z room (mem_insert_of_mem (mem_insert_of_mem inside))
        (ban _ inside) p pr with clear|blank
    · exact Or.inl fun k => (same k).trans (clear k)
    · right
      rw [markedAt,firstSame (addSame same z)]
      exact blank
  have hold (p : ℕ) (pr : Nat.Prime p) : shield w backwardUnit p := by
    by_cases early : p≤b.W
    · have same := old p pr (by omega)
      rcases b.base _ pr with cleanAt|unit
      · exact Or.inl fun k => (same k).trans (cleanAt k)
      · right
        rw [markedAt,firstSame (addSame same backwardUnit)]
        exact unit
    exact protect _ (mem_insert_self _ _) p pr (by omega)
  have calm (p : ℕ) (pr : Nat.Prime p) (small : p≤b.W+2) : clearBoth w n p := by
    have sub := Nat.dvd_factorial pr.pos (show p≤L+2 by unfold L;omega)
    have row := reduceRow (advance (ofNat 0) n) pr.pos (Nat.factorial_pos _) sub
    rw [align] at row
    have mark := reduceRow backwardUnit pr.pos (Nat.factorial_pos _) sub
    have rule := (turnRow (ofNat 0) n _ pr.pos).symm.trans (row.symm.trans mark)
    rw [ofNat_val _ _ pr.pos,Nat.zero_mod,Nat.zero_add] at rule
    exact (clearTransport (old p pr small) n).mpr (oldUnmarked _ _ _ pr (b.base _ pr) rule)
  have cap : boundedSupport w q := fun p pr highP k =>
    (newAt _ pr (by omega) k).trans (supported _ _ _ hq high _ pr highP k)
  have one : sealedAt (advance v n) n q :=
    book A n q hq high hp (by omega) room (mem_insert_of_mem (mem_insert_self _ _))
  have free : clean w n := by
    have away : ¬n∣n+2 := fun fee => (Nat.le_of_dvd (by decide : 0<2)
      ((Nat.dvd_add_right (dvd_refl _)).mp fee)).not_gt (by omega)
    intro j
    exact (newAt n hp (by omega) j).trans
      ((oldElse _ _ _ _ _ hp (by omega) j).trans (intact _ _ _ hp away j))
  have nSeat := turnSame (newAt n hp (by omega)) n
  have qSeat := turnSame (newAt q hq (by omega)) n
  refine ⟨⟨w,q,cap,hold⟩,by dsimp;omega,fun p pr small => old p pr (by omega),
    fun z h => protect _ (mem_insert_of_mem h),n,big,high,hp,dead,hq,⟨?_,?_,?_⟩,free,?_⟩
  · exact fun k => (nSeat k).trans (one.1 k)
  · exact fun k => (turnSame qSeat 2 k).trans (one.2.1 k)
  · intro p pr no noQ
    by_cases tiny : p≤b.W+2
    · exact (calm _ pr tiny).1
    rw [markedAt,firstSame (turnSame (newAt p pr (by omega)) n)]
    exact one.2.2 p pr no noQ
  intro p pr other
  by_cases tiny : p≤b.W+2
  · exact (calm _ pr tiny).2
  have early := firstSame (pairedCopies (newAt p pr (by omega)) n).2
  rw [markedAt,early,fixedBack]
  rcases masked A _ _ hq _ room (mem_insert_self _ _) (rearClear n q hq high) p pr with same|blank
  · rw [firstSame same]
    intro marked
    have tag := (signFlip _ _ pr).mp marked
    rw [markedAt,ofNat_val _ _ pr.pos] at tag
    exact tag.elim
      (fun lo => other ((Nat.dvd_prime_two_le hp pr.two_le).mp
        (((Nat.mod_modEq n p).dvd_iff (dvd_refl _)).mp lo)))
      (fun hi => (by
        have on : p∣n+2 := (((Nat.mod_modEq n p).add_right 2).dvd_iff (dvd_refl _)).mp hi
        by_cases spot : p=q
        · subst p;exact high.not_ge (Nat.le_of_dvd (by omega) on)
        -- exact upper obstructions are edited at each such component
        have arms := effect A n room _ (mem_insert_self _ _) _ pr.pos _ pr (dvd_refl _) on
        have side := joinRow (edit A n q hq) (reverse (ofNat n)) _ pr.pos
        have fixed := oldElse A n q hq p pr spot 1
        rw [pow_one] at fixed
        rw [fixed,firstSame same] at side
        exact marked.elim (fun h => arms.1 ((side.dvd_iff (dvd_refl _)).mp h))
          (fun h => arms.2 (((side.add_right 2).dvd_iff (dvd_refl _)).mp h))))
  exact blank

end
end Core.JointBooking
