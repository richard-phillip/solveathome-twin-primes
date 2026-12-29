import Core.ResonanceRows

/-!
# Past observations and common label history under a simultaneous reservation
-/
namespace Core.TicketCost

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
open Core.ResonanceRows

open Core.SmallOffsets Core.CommonTickets
open Core.SignedPeriod Core.HeldRow Core.OrbitEdit Core.OrbitLedger
open Core.SingleOrbit Core.OrbitFailure

def receiptBook (S : Finset Branch) (H W n : ℕ) (Q : ℕ → ℕ) : Prop :=
  coverCost S H W<n ∧ unsignedLabel (coverCost S H W) n ∧ StrictMono Q ∧
  (∀ i, H*(n+2)+n+2<Q i ∧ Nat.Prime (Q i) ∧ Q i ≡ 1 [MOD (coverCost S H W).factorial]) ∧
  ∀ i∈Icc 1 H, ∀ z∈S, ¬ i*z.val (Q i) ≡ n+2 [MOD Q i] ∧
    ¬ i*(z.val (Q i)+2) ≡ n+2 [MOD Q i]

variable {S : Finset Branch} {H W n : ℕ} {Q : ℕ → ℕ}

theorem booked (row : receiptBook S H W n Q) (i : ℕ) (present : i∈Icc 1 H) :
    i*editedDigit S H n Q (Q i)+(n+2)=Q i := by
  obtain ⟨pos,hi⟩ := mem_Icc.mp present
  obtain ⟨late,_,law⟩ := row.2.2.2.1 i
  rw [orderAt _ _ _ _ row.2.2.1 _ present]
  exact billAt n _ _ _ row.2.1.2.2 law pos
    (by unfold coverCost;omega) (by omega)

theorem noSeat {p : ℕ} (pp : Nat.Prime p) (no : ¬∃ i∈Icc 1 H, Q i=p) (skip : ¬p∣n+2) :
    clean (repeatedSource S H n Q) p := by
  intro k
  have spec := editRow S H n Q p k
  have eq : editedDigit S H n Q p=0 := by rw [editedDigit,dif_neg no,if_neg skip]
  have cleanPay := spec pp
  rw [eq] at cleanPay
  exact cleanPay.eq_of_lt_of_lt ((repeatedSource _ _ _ _).lt _ (pow_pos pp.pos k)) (pow_pos pp.pos k)

theorem unclipped (row : receiptBook S H W n Q) :
    ∀ p, Nat.Prime p → p≤W+2 ∨ p=n → clean (repeatedSource S H n Q) p := by
  intro p pp initial
  have small := row.1
  unfold coverCost at small
  apply noSeat pp
  · rintro ⟨i,_,rfl⟩
    have high := (row.2.2.2.1 i).1
    omega
  intro late
  rcases initial with first|rfl
  · have cost := freshUpper _ _ row.2.1 _ pp late
    unfold coverCost at cost
    omega
  have short := Nat.le_of_dvd (by decide : 0<2)
    ((Nat.dvd_add_right (dvd_refl _)).mp late)
  omega

theorem passSamples (big : 1≤H) (row : receiptBook S H W n Q) (z : Branch) (inc : z∈S)
    (p : ℕ) (pp : Nat.Prime p) : shield (repeatedSource S H n Q) z p := by
  let y := repeatedSource S H n Q
  let d := editedDigit S H n Q p
  have first := editRow S H n Q p 1 pp
  rw [pow_one] at first
  have line := (joinRow y z p pp.pos).trans (first.add_right _)
  have guard (clear : ¬p∣d+z.val p ∧ ¬p∣d+z.val p+2) : ¬markedAt (together y z) p :=
    fun tag => tag.elim (fun low => clear.1 ((line.dvd_iff (dvd_refl _)).mp low))
      (fun hi => clear.2 (((line.add_right 2).dvd_iff (dvd_refl _)).mp hi))
  by_cases seen : ∃ i∈Icc 1 H, Q i=p
  · obtain ⟨i,reach,rfl⟩ := seen
    obtain ⟨lo,hi⟩ := row.2.2.2.2 _ reach z inc
    have due := booked row _ reach
    apply Or.inr
    apply guard
    exact ⟨fun paid => lo (copiedArm _ _ _ _ _ due paid),
      fun paid => hi (copiedArm _ _ _ _ _ due (by rwa [←Nat.add_assoc]))⟩
  by_cases bill : p∣n+2
  · have high := freshUpper _ _ row.2.1 _ pp bill
    have width : S.card+S.card+3<p := by
      have bulk := Nat.le_mul_of_pos_left (S.card+S.card+3) (show 0<H by omega)
      unfold coverCost at high
      omega
    apply Or.inr
    apply guard
    unfold d
    rw [editedDigit,dif_neg seen,if_pos bill]
    exact (testedChange S p pp width).2.2 z inc
  exact Or.inl (noSeat pp seen bill)

end
end Core.TicketCost
