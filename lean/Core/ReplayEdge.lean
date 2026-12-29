import Core.SweepControls

/-!
# Where joint observation admits moving replay

A premature edge schedule depends only on the clock. It makes even the
backward and mixed controls bright. An extinction schedule, when it exists,
is chosen by finite tests of the whole input and then kept common to every
arm and every slot.
-/
namespace Core.ReplayEdge

open Core.ForwardPhase Core.AngularRake Core.AngularLimits Core.NativeEnvelope
open Core.NativeClock Core.MixedClock Core.SingleSweep Core.DiscountSweep Core.SweepControls
open Filter Topology Finset

noncomputable section
open scoped Classical

def admissible (R : ℕ → ℝ) : Prop := Tendsto R clocks (𝓝[<] 1)

theorem conductorSize : Tendsto (fun M : ℕ => M) clocks atTop := by
  rw [tendsto_atTop]
  intro D
  exact onClocks.mpr ⟨D+1,by omega,fun M pos div =>
    (Nat.le_succ _).trans (Nat.le_of_dvd pos div)⟩

def dent (M : ℕ) := 1 / ((M:ℝ)+1)

theorem dentSmall : Tendsto dent atTop (𝓝 0) :=
  tendsto_one_div_add_atTop_nhds_zero_nat

theorem dentSign (M : ℕ) : 0 < dent M ∧ dent M ≤ 1 := by
  exact ⟨by unfold dent; positivity,
    (div_le_one (by positivity : (0:ℝ) < M+1)).mpr (by simp)⟩

/-- The same schedule is used for the complete packet and every branch. -/
def quick (M : ℕ) := 1 - (dent M)^2

theorem quickLegal : admissible quick := by
  refine tendsto_nhdsWithin_iff.mpr ⟨?_,?_⟩
  · unfold quick
    simpa using (tendsto_const_nhds (x := (1:ℝ))).sub
      ((dentSmall.comp conductorSize).pow 2)
  · exact Eventually.of_forall fun M => show quick M < 1 by
      rw [quick]
      exact sub_lt_self _ (sq_pos_of_pos (dentSign M).1)

theorem quickWindow (M : ℕ) (pos : 0 < M) : 0 < quick M ∧ quick M < 1 := by
  have small : dent M < 1 := (div_lt_one (by positivity : 0 < (M:ℝ)+1)).mpr (by
    simpa using (show 0 < (M:ℝ) by exact_mod_cast pos))
  have hp := (dentSign M).1
  unfold quick
  constructor <;> nlinarith

theorem quickPower (M : ℕ) : 1 - dent M ≤ (quick M)^M := by
  have cap := (dentSign M).2
  have pay : (M:ℝ)*dent M ≤ 1 := by
    rw [dent,← mul_div_assoc]
    exact (div_le_one (by positivity : 0 < (M:ℝ)+1)).mpr (by simp)
  have cost := mul_le_mul_of_nonneg_right pay (dentSign M).1.le
  refine le_trans ?_ (one_add_mul_le_pow
    (show -2 ≤ -(dent M)^2 by nlinarith [sq_nonneg (dent M)]) M)
  nlinarith

theorem quickTrap (x : Branch) (B : ℕ) :
    Tendsto (fun M => energy x B M (quick M)) clocks (𝓝 1) := by
  have small := dentSmall.comp conductorSize
  have limit : Tendsto (fun M => (1-dent M)^2) clocks (𝓝 1) := by
    simpa using ((tendsto_const_nhds (x := (1:ℝ))).sub small).pow 2
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le'
    limit tendsto_const_nhds ?_ ?_
  · filter_upwards [positiveClock] with M pos
    obtain ⟨hr,cut⟩ := quickWindow M pos
    rw [exactEnergy x B M pos _ hr]
    have le : slot x B M + 1 ≤ M := Nat.mod_lt _ pos
    have bound := (quickPower M).trans (pow_le_pow_of_le_one hr.le cut.le le)
    exact pow_le_pow_left₀ (sub_nonneg.mpr (dentSign M).2) bound 2
  · filter_upwards [positiveClock] with M pos
    obtain ⟨hr,cut⟩ := quickWindow M pos
    rw [exactEnergy x B M pos _ hr]
    exact pow_le_one₀ (by positivity) (pow_le_one₀ hr.le cut.le)

theorem bothControls (B : ℕ) :
    admissible quick ∧ compatiblePair backwardUnit ∧ compatiblePair mixed ∧
    forwardReading backwardUnit B = 0 ∧ forwardReading mixed B = 0 ∧
    Tendsto (fun M => energy backwardUnit B M (quick M)) clocks (𝓝 1) ∧
    Tendsto (fun M => energy mixed B M (quick M)) clocks (𝓝 1) :=
  ⟨quickLegal,backward_passes,mixedPasses,(backwardControl B).2.1,
    (mixedControl.2.2.2 B).1,quickTrap _ _,quickTrap _ _⟩

theorem quickRegister (B : ℕ) :
    ∀ᶠ M in clocks, 1 - dent M ≤ whole B M (quick M) := by
  filter_upwards [positiveClock] with M pos
  exact (quickPower M).trans
    (allFinite B M pos _ (quickWindow M pos).1 (quickWindow M pos).2.le)

/-- Choose a diagonal by common refinement, using only exact finite
readings. Each individual threshold is eventually available if the
fixed-radius readings die. No uniform decay hypothesis is needed. -/
theorem diagonal (F : ℕ → ℝ → ℝ)
    (dark : ∀ r, 0 < r → r < 1 → Tendsto (fun M => F M r) clocks (𝓝 0)) :
    ∃ R, admissible R ∧ Tendsto (fun M => F M (R M)) clocks (𝓝 0) := by
  let r (k : ℕ) := 1 - dent (k+1)
  have good (k : ℕ) : 0 < r k ∧ r k < 1 := by
    refine ⟨sub_pos.mpr ?_, sub_lt_self _ (dentSign _).1⟩
    exact (div_lt_one (by positivity : 0 < ((k+1:ℕ):ℝ)+1)).mpr (by push_cast; linarith)
  let paid := fun M k => dist (F M (r k)) 0 < dent k
  let step := fun M => Nat.findGreatest (paid M) M
  have rises : Tendsto step clocks atTop := by
    rw [tendsto_atTop]
    intro k
    have localHit := (Metric.tendsto_nhds.mp (dark _ (good k).1 (good k).2))
      (dent k) (dentSign k).1
    filter_upwards [localHit,conductorSize.eventually (eventually_ge_atTop k)] with M h wide
    exact Nat.le_findGreatest wide (show paid M k from h)
  have interior : Tendsto r atTop (𝓝[<] 1) := by
    refine tendsto_nhdsWithin_iff.mpr ⟨?_,Eventually.of_forall fun k => (good k).2⟩
    have shift : Tendsto (fun k : ℕ => dent (k+1)) atTop (𝓝 0) :=
      (tendsto_add_atTop_iff_nat 1).mpr dentSmall
    simpa using ((tendsto_const_nhds (x := (1:ℝ))).sub shift)
  refine ⟨fun M => r (step M),interior.comp rises,?_⟩
  rw [Metric.tendsto_nhds]
  intro ε positive
  have little := ((dentSmall.comp rises).eventually (gt_mem_nhds positive))
  have test₀ := Metric.tendsto_nhds.mp (dark _ (good 0).1 (good 0).2)
    (dent 0) (dentSign 0).1
  filter_upwards [little,test₀] with M tiny nonempty
  have own : paid M (step M) := Nat.findGreatest_spec (Nat.zero_le _) nonempty
  exact lt_trans own tiny

/-- No genuine row can be killed by a single radius schedule that
approaches one on the complete net. The conclusion requires one
address and no estimates for the number of outputs. -/
theorem genuineReading (x : Branch) (B : ℕ) (f : forward x B)
    (R : ℕ → ℝ) (admiss : admissible R) :
    Tendsto (fun M => energy x B M (R M)) clocks (𝓝 1) := by
  obtain ⟨n,late,re⟩ := (forward_iff _ _).mp f
  apply ((leftPower (n-B)).comp admiss).congr'
  filter_upwards [positiveClock, conductorSize.eventually (eventually_gt_atTop n),
    admiss.eventually inside] with M pos big cut
  simp only [Function.comp_apply,exactEnergy x B M pos _ cut.1,finalSlot x B n late re M big]

theorem branchCalibration (x : Branch) (B : ℕ) :
    (∀ R, admissible R → Tendsto (fun M => energy x B M (R M)) clocks (𝓝 1)) ↔
       forward x B := by
  constructor
  · intro all
    by_contra lost
    obtain ⟨q,rise,dead⟩ := diagonal (fun M r => energy x B M r) (refineLost x B lost)
    exact zero_ne_one (tendsto_nhds_unique dead (all q rise))
  · exact genuineReading x B

/-- One true lower response persists in the whole sum under any
admissible release. The slot is fixed prior to taking the limit. -/
theorem packetLower (x : Branch) (B : ℕ) (hx : compatiblePair x) (f : forward x B)
    (R : ℕ → ℝ) (admiss : admissible R) :
    ∀ᶠ M in clocks, (1:ℝ)/2 < whole B M (R M) := by
  obtain ⟨n,late,rep⟩ := (forward_iff _ _).mp f
  have fixed := ((leftPower (n-B)).comp admiss).eventually (lt_mem_nhds
    (show (1:ℝ)/4 < 1 by norm_num))
  filter_upwards [positiveClock,admiss.eventually inside,fixed,
    conductorSize.eventually (eventually_gt_atTop n)] with M pos win val deep
  let j := slot x B M
  have mark := (nativeRow B M j pos (Nat.mod_lt _ pos)).mpr ⟨x,hx,rfl⟩
  have one : (if gate M (B+1+j) then (R M)^(j+1) else 0) ≤ whole B M (R M) := by
    apply single_le_sum (f := fun i => if gate M (B+1+i) then (R M)^(i+1) else 0)
      _ (mem_range.mpr (Nat.mod_lt _ pos))
    intro i _
    split
    · exact pow_nonneg win.1.le _
    · exact le_rfl
  rw [if_pos mark] at one
  have value : 1/4 < ((R M)^(n-B))^2 := val
  have nn := pow_nonneg win.1.le (n-B)
  rw [show j+1=n-B from finalSlot x B n late rep M deep] at one
  exact lt_of_lt_of_le (by nlinarith) one

/-- A controller may try to extinguish the whole sum using a *single*
schedule on the marked word. Such a release exists exactly when the
cutoff has no real future. -/
theorem oneSweep (B : ℕ) :
    (¬ ∃ R, admissible R ∧ Tendsto (fun M => whole B M (R M)) clocks (𝓝 0)) ↔
      ∃ x, compatiblePair x ∧ forward x B := by
  constructor
  · intro no
    by_contra silence
    apply no
    apply diagonal
    intro r hr cut
    have eq : glow B r = 0 := by
      have live := (lightSource B r hr cut).not.mpr silence
      have nn : 0 ≤ glow B r := tsum_nonneg fun j => by unfold native; split <;> positivity
      exact le_antisymm (not_lt.mp live) nn
    simpa only [eq] using commonPacket B r hr cut
  · rintro ⟨x,hx,h⟩ ⟨R,ok,off⟩
    have zero := off.eventually (gt_mem_nhds (show (0:ℝ)<1/2 by norm_num))
    obtain ⟨M,lt,gt⟩ := (zero.and (packetLower x B hx h R ok)).exists
    exact (lt_asymm lt gt)

end
end Core.ReplayEdge
