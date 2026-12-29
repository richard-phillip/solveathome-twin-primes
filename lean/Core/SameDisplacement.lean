import Core.NativeAbsence

/-!
# Scalar registration at two different readings on one whole address
-/
namespace Core.SameDisplacement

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
open Core.NativeAbsence

open Core.SourceWord Core.SignedPeriod Core.ContactRepeat Core.AffineRow Core.WholeReturn
open Core.CounterTurn Core.WholeReprise Core.CommonTickets Core.SmallOffsets
open Core.ResonanceRows Core.TicketCost Core.SeatedWord

/-- Only first digits are registered here. The completed scalar trials
can have different ordinary turn labels, but they use ONE displacement. -/
def adjustable (y : Branch) : Prop :=
  ∀ H, ∃ a : Branch, ∀ k<H, compatiblePair (carryTo a y k)

theorem levelOne (y : Branch) (former : adjustable y) : aligned y := by
  intro p hp
  obtain ⟨peer,word⟩ := former (p+p)
  exact firstEscape peer y _ hp word

/-- No division by the separation of the two samples in the profinite
dual is needed. Cancel the displacement in a single congruence, then
choose a sufficiently fine price on this very same component. -/
theorem trueReceipt (y : Branch) (p : ℕ) (hp : Nat.Prime p) (m i j : ℕ) (different : i≠j)
    (left : ∀ k, m+i*y.val (p^(k+1)) ≡ p [MOD p^(k+1)])
    (right : ∀ k, m+j*y.val (p^(k+1)) ≡ p [MOD p^(k+1)]) : m=p := by
  let k := i*p+j*m+i*m+j*p
  let M := p^(k+1)
  have big : i*p+j*m+i*m+j*p<M := (Nat.lt_succ_self _).trans (Nat.lt_pow_self hp.one_lt)
  have target (a b : ℕ) (due : ∀ r, m+a*y.val (p^(r+1)) ≡ p [MOD p^(r+1)]) :
      b*p+a*m ≡ b*m+(b*a)*y.val M+a*m [MOD M] := by
    have cost := ((due k).symm.mul_left b).add_right (a*m)
    rwa [Nat.mul_add,←Nat.mul_assoc] at cost
  have l := target _ j left
  have r := target _ i right
  rw [Nat.mul_comm j i,Nat.add_right_comm,Nat.add_comm (j*m)] at l
  rw [Nat.add_right_comm] at r
  have eq := (l.trans r.symm).eq_of_lt_of_lt (by omega) (by omega)
  have proof : ((i:ℤ)-j)*((m:ℤ)-p)=0 := by
    have swap : (j:ℤ)*p+i*m=i*p+j*m := by exact_mod_cast eq
    linarith
  have cancel := (mul_eq_zero.mp proof).resolve_left (sub_ne_zero.mpr (by exact_mod_cast different))
  exact_mod_cast (sub_eq_zero.mp cancel)

theorem atTwoTurns {y : Branch} {n i j : ℕ} (set : aligned y) (age : 2≤n)
    (space : i≠j) (a : compatiblePair (play y n i)) (b : compatiblePair (play y n j)) :
    Nat.Prime n ∧ Nat.Prime (n+2) := by
  have pay (t : ℕ) (hot : compatiblePair (play y n t)) (s : ℕ)
      (arm : s=0 ∨ s=2) (p : ℕ) (pr : Nat.Prime p) (debt : p∣n+s) (k : ℕ) :
      n+s+t*y.val (p^(k+1)) ≡ p [MOD p^(k+1)] := by
    let M := p^(k+1)
    have law (m : ℕ) (positive : 0<m) :
        (play y n t).val m+s ≡ n+s+t*y.val m [MOD m] := by
      have step := (launch y n t _ positive).add_right s
      rwa [Nat.add_right_comm n] at step
    have tag := law p pr.pos
    rw [set _ pr,Nat.mul_zero,Nat.add_zero] at tag
    have sub := dvd_pow_self p (by omega : k+1≠0)
    have row := (reduceRow (play y n t) pr.pos (pow_pos pr.pos (k+1)) sub).add_right s
    have cost := (row.dvd_iff (dvd_refl _)).mpr ((tag.dvd_iff (dvd_refl _)).mpr debt)
    have record : localFlank p k ((play y n t).val M+s) := by
      rcases arm with rfl|rfl
      · rw [Nat.add_zero];exact (hot p k pr).1
      exact (hot p k pr).2
    exact (law M (pow_pos pr.pos _)).symm.trans (record.resolve_left (not_not.mpr cost))
  have name (s : ℕ) (arm : s=0 ∨ s=2) : Nat.Prime (n+s) := by
    obtain ⟨p,hp,stamp⟩ := Nat.exists_prime_and_dvd (by omega : n+s≠1)
    rw [trueReceipt _ _ hp _ _ _ space (pay i a _ arm _ hp stamp) (pay j b _ arm _ hp stamp)]
    exact hp
  exact ⟨name _ (Or.inl rfl),name _ (Or.inr rfl)⟩

end
end Core.SameDisplacement
