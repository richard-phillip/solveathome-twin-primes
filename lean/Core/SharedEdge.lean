import Core.ReplayEdge

/-!
# Matched controls under the same changing readout

One sequence of radii discriminates both escape controls simultaneously.
At cutoff ten, 11 stays live even under that same release.
-/
namespace Core.SharedEdge

open Core.ForwardPhase Core.AngularRake Core.AngularLimits Core.ReplayEdge
open Core.MixedClock Core.DiscountSweep Core.SingleSweep Core.NativeEnvelope
open Filter Topology
noncomputable section

theorem nonnegative (x : Branch) (B M : ℕ) (r : ℝ) : 0 ≤ energy x B M r := by
  unfold energy
  split
  · exact sq_nonneg _
  · exact le_rfl

/-- Conjugacy with the two controls is tested at the *same* radius,
on exactly the same conductors from the same requested label. -/
theorem commonRelease (B : ℕ) :
    ∃ R, admissible R ∧
    Tendsto (fun M => energy backwardUnit B M (R M)) clocks (𝓝 0) ∧
    Tendsto (fun M => energy mixed B M (R M)) clocks (𝓝 0) ∧
    ∀ x, forward x B → Tendsto (fun M => energy x B M (R M)) clocks (𝓝 1) := by
  let F := fun M r => energy backwardUnit B M r + energy mixed B M r
  have nativeLoss : ∀ r, 0 < r → r < 1 → Tendsto (fun M => F M r) clocks (𝓝 0) := by
    intro r hr cut
    have h₁ := refineLost _ B (backward_fails B) r hr cut
    have h₂ := refineLost mixed B ((bothOrders _ _).2.1.mp ((mixedControl.2.2.2 B).1)) r hr cut
    simpa [F] using h₁.add h₂
  obtain ⟨R,ok,off⟩ := diagonal F nativeLoss
  refine ⟨R,ok,?_,?_,fun x hx => genuineReading x B hx R ok⟩
  · exact tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds off
      (fun M => nonnegative _ _ _ _) (fun _ => le_add_of_nonneg_right (nonnegative _ _ _ _))
  · exact tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds off
      (fun M => nonnegative _ _ _ _) (fun _ => le_add_of_nonneg_left (nonnegative _ _ _ _))

theorem splitBench :
    ∃ R, admissible R ∧
    Tendsto (fun M => energy backwardUnit 10 M (R M)) clocks (𝓝 0) ∧
    Tendsto (fun M => energy mixed 10 M (R M)) clocks (𝓝 0) ∧
    Tendsto (fun M => energy (ofNat 11) 10 M (R M)) clocks (𝓝 1) ∧
    ∀ᶠ M in clocks, 1/2 < whole 10 M (R M) := by
  obtain ⟨R,up,left,right,on⟩ := commonRelease 10
  have realRow : forward (ofNat 11) 10 :=
    (forward_iff _ _).mpr ⟨11,by decide,ofNat_val _⟩
  exact ⟨R,up,left,right,on _ realRow,packetLower _ _ lowPair realRow R up⟩

/-- A common upward response along just one approach might still be an
illusion. If the supply obligation fails, one release extinguishes the
whole reading and another keeps it at the edge of at least one unit. -/
theorem incompatibleReadings (B : ℕ)
    (none : ¬ ∃ x : Branch, compatiblePair x ∧ forward x B) :
    (∃ R, admissible R ∧ Tendsto (fun M => whole B M (R M)) clocks (𝓝 0)) ∧
    admissible quick ∧
    (∀ ε : ℝ, 0 < ε → ∀ᶠ M in clocks, 1-ε < whole B M (quick M)) := by
  refine ⟨of_not_not fun h => none ((oneSweep B).mp h),quickLegal,?_⟩
  intro ε pos
  have edge := (dentSmall.comp conductorSize).eventually (gt_mem_nhds pos)
  filter_upwards [quickRegister B,edge] with M paid low
  exact (sub_lt_sub_left (show dent M < ε from low) 1).trans_le paid

/-- Under escape a branch gets *both* extremes as actual limits
along legitimate releases, not only a discrepancy in a single sample. -/
theorem hasTwoLimits (x : Branch) (B : ℕ) (gone : ¬ forward x B) :
    (∃ R, admissible R ∧ Tendsto (fun M => energy x B M (R M)) clocks (𝓝 0)) ∧
      Tendsto (fun M => energy x B M (quick M)) clocks (𝓝 1) :=
  ⟨diagonal (fun M r => energy x B M r) (refineLost x B gone),quickTrap x B⟩

theorem nativeFeedback :
    (∀ B : ℕ, ¬ ∃ R, admissible R ∧
      Tendsto (fun M => whole B M (R M)) clocks (𝓝 0)) ↔
    ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  simp only [oneSweep,late_phase_iff]

end
end Core.SharedEdge
