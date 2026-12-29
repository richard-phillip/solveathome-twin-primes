import Core.SmallOffsets

/-!
# Simultaneous complete false payments with one repeated common displacement
-/
namespace Core.ResonanceRows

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
open Core.SmallOffsets

open Core.SignedPeriod

def offset (n p i : ℕ) := (p-(n+2))/i

theorem billAt (n p i L : ℕ) (first : n+2 ≡ 1 [MOD L.factorial])
    (last : p ≡ 1 [MOD L.factorial]) (pos : 0 < i) (small : i≤L)
    (late : n+2<p) : i*offset n p i + (n+2)=p := by
  have joint := (last.trans first.symm).of_dvd (Nat.dvd_factorial pos small)
  have toll := (Nat.modEq_iff_dvd' late.le).mp joint.symm
  rw [offset,Nat.mul_div_cancel' toll,Nat.sub_add_cancel late.le]

theorem copiedArm (n p i d s : ℕ) (actual : i*d+(n+2)=p)
    (turn : p∣d+s) : i*s ≡ n+2 [MOD p] := by
  have row := dvd_mul_of_dvd_right turn i
  rw [Nat.mul_add] at row
  exact Nat.ModEq.add_left_cancel' (i*d)
    ((Nat.modEq_zero_iff_dvd.mpr row).trans
      (Nat.modEq_zero_iff_dvd.mpr (by rw [actual])).symm)

theorem onlySeat (n p i j H d : ℕ) (high : H*(n+2)+n+2<p)
    (weight : 1 ≤ i) (short : i≤H) (taken : 1 ≤ j) (early : j≤H)
    (hp : Nat.Prime n) (large : H+2<n)
    (basis : i*d+(n+2)=p) :
    ¬p∣n+j*d ∧ (p∣n+j*d+2 ↔ j=i) := by
  have price (r : ℕ) (_paid : 0 < r) (cost : r≤n+2) (due : p∣r+j*d) :
      i*r=j*(n+2) := by
    have row := dvd_mul_of_dvd_left due i
    rw [Nat.mul_comm _ i,Nat.mul_add,Nat.mul_left_comm i j] at row
    have proper : p∣j*(i*d)+j*(n+2) := by rw [←Nat.mul_add,basis];exact dvd_mul_left _ _
    rw [Nat.add_comm] at row
    have same := Nat.ModEq.add_left_cancel' (j*(i*d))
      ((Nat.modEq_zero_iff_dvd.mpr row).trans (Nat.modEq_zero_iff_dvd.mpr proper).symm)
    have low := Nat.mul_le_mul short cost
    have upper := Nat.mul_le_mul_right (n+2) early
    exact same.eq_of_lt_of_lt (by omega) (by omega)
  constructor
  · intro tag
    have lock := price n hp.pos (by omega) tag
    have receipt : n∣j*(n+2) := by rw [←lock];exact dvd_mul_left _ _
    rcases hp.dvd_mul.mp receipt with left|right
    · exact (Nat.le_of_dvd (by omega) left).not_gt (by omega)
    have fee := (Nat.dvd_add_right (dvd_refl n)).mp right
    exact (Nat.le_of_dvd (by decide : 0<2) fee).not_gt (by omega)
  rw [show n+j*d+2=n+2+j*d by omega]
  constructor
  · intro tag
    exact Nat.eq_of_mul_eq_mul_right (by omega) (price _ (by omega) le_rfl tag).symm
  rintro rfl
  rw [Nat.add_comm,basis]

/-- A single array for the original input. Resolve a booked prime to
the unique ordinary coefficient having that self. -/
def editedDigit (S : Finset Branch) (H n : ℕ) (Q : ℕ → ℕ) (p : ℕ) :=
  if h : ∃ i∈Icc 1 H, Q i=p then offset n p h.choose
  else if p∣n+2 then smallChange S p else 0

def repeatedSource (S : Finset Branch) (H n : ℕ) (Q : ℕ → ℕ) :=
  assemble (fun p => ofNat (editedDigit S H n Q p))

theorem editRow (S : Finset Branch) (H n : ℕ) (Q : ℕ → ℕ) (p k : ℕ)
    (pr : Nat.Prime p) :
    (repeatedSource S H n Q).val (p^k) ≡ editedDigit S H n Q p [MOD p^k] := by
  rw [repeatedSource,installed _ _ pr k,ofNat_val _ _ (pow_pos pr.pos _)]
  exact Nat.mod_modEq _ _

theorem orderAt (S : Finset Branch) (H n : ℕ) (Q : ℕ → ℕ)
    (monoQ : StrictMono Q) (i : ℕ) (seat : i∈Icc 1 H) :
    editedDigit S H n Q (Q i)=offset n (Q i) i := by
  have ticket : ∃ k∈Icc 1 H, Q k=Q i := ⟨i,seat,rfl⟩
  rw [editedDigit,dif_pos ticket,monoQ.injective ticket.choose_spec.2]

end
end Core.ResonanceRows
