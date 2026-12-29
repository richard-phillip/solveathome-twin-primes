import Core.MovedRegister

/-!
# A realized ordinary peak and its exact residual

The lit increment is measured at the vertex already forced by unary
calibration. The variational form forbids a spurious rise from *any*
alternative aligned origin, including the recurring dark control.
-/
namespace Core.AngularLift

open Core.ForwardPhase Core.NativeClock Core.SingleScar Core.UnarySlack
open Core.SourceWord Core.OriginMaximum Core.EarlierSelf Core.AngularLimits
open Core.DiscountSweep Core.UnaryRotor Core.FullTurnMaximum Core.MovedRegister
open Filter Topology
noncomputable section
open scoped Classical

theorem namedRow (s : ℕ) : advance (ofNat 0) s = ofNat s := by
  apply extClocks
  intro M pos
  change (if M=0 then 0 else ((ofNat 0).val M+s)%M)=_
  rw [if_neg pos.ne',ofNat_val _ _ pos,ofNat_val _ _ pos,Nat.zero_mod,Nat.zero_add]

/-- Reinsert the common clock origin and the delayed two-turn price
to recover the native whole-register response. -/
theorem physicalPayment (B : ℕ) (late : 1 ≤ B) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    turnedRead (ofNat 0) B r = r^(B+2) * glow B r := by
  have on := pairSum (ofNat 0) B r pos cut
  have early : ∑ j ∈ Finset.range (B+1), paidJoint (ofNat 0) B r j = 0 := by
    apply Finset.sum_eq_zero
    intro i hi
    have old := Finset.mem_range.mp hi
    exact if_neg (fun test => by have := test.2.1;omega)
  have slice := on.sum_add_tsum_nat_add (B+1)
  rw [early,zero_add] at slice
  unfold turnedRead glow
  rw [← slice,← tsum_mul_left]
  apply tsum_congr
  intro j
  have start := show 2 ≤ j+(B+1) by omega
  have big := show B < j+(B+1) by omega
  unfold paidJoint native
  rw [namedRow,add_comm j (B+1)]
  by_cases active : compatiblePair (ofNat (B+1+j))
  · rw [if_pos active,if_pos ⟨by omega,by omega,active⟩,←pow_add]
    ring_nf
  · simp [active]

/-- Compare the angular maximum with the unary-only read on that
same physical origin. -/
theorem peakLaw (B : ℕ) (late : 1 ≤ B) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    IsGreatest {v | ∃ y, aligned y ∧ response y B r = v}
        (r*unaryRead (ofNat 0) r + (1-r)/4 * (r^(B+2)*glow B r)) := by
  rw [← physicalPayment _ late _ pos cut]
  refine ⟨⟨ofNat 0,standard,rfl⟩,?_⟩
  rintro v ⟨y,row,rfl⟩
  exact (ordinaryPeak _ row B _ pos cut).1

theorem residual (B : ℕ) (late : 1 ≤ B) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    (∃ y, aligned y ∧ r*unaryRead (ofNat 0) r < response y B r) ↔
      ∃ x : Branch, compatiblePair x ∧ forwardReading x B = 1 := by
  have hi : 0 < (1-r)/4 := by linarith
  have steady := pow_pos pos (B+2)
  simp only [(bothOrders _ _).1]
  rw [←lightSource _ _ pos cut]
  constructor
  · rintro ⟨y,row,above⟩
    have bound := (ordinaryPeak y row B r pos cut).1
    conv_rhs at bound => rw [response,physicalPayment _ late _ pos cut]
    have step := lt_of_lt_of_le above bound
    have joy : 0 < (1-r)/4 * (r^(B+2)*glow B r) := by linarith
    exact pos_of_mul_pos_right (pos_of_mul_pos_right joy hi.le) steady.le
  · intro light
    refine ⟨ofNat 0,standard,?_⟩
    rw [response,physicalPayment _ late _ pos cut]
    exact lt_add_of_pos_right _ (mul_pos hi (mul_pos steady light))

/-- A strict rise over the unperturbed physical unary output, once per
cut. The radius is chosen once, the row still may vary with the cut. -/
theorem allCuts (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    (∀ B : ℕ, ∃ y, aligned y ∧ r*unaryRead (ofNat 0) r < response y (B+1) r) ↔
      ∀ B : ℕ, ∃ n > B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  rw [←forwardPair]
  constructor
  · intro gain B
    obtain ⟨x,live,vis⟩ := (residual _ (by omega : 1 ≤ B+1) _ pos cut).mp (gain B)
    obtain ⟨n,big,address⟩ := (forward_iff x (B+1)).mp ((bothOrders _ _).1.mp vis)
    exact ⟨x,live,(bothOrders _ _).1.mpr ((forward_iff x B).mpr ⟨n,by omega,address⟩)⟩
  · exact fun kept B => (residual _ (by omega) _ pos cut).mpr (kept (B+1))

end
end Core.AngularLift
