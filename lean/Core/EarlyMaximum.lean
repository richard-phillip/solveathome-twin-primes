import Core.FiniteLock

/-!
# Refinement after optimizing the measured finite register

At the selected interior test there is no need to couple the successive
candidate origins by assumption. Exact maximizers have one forced row
on each clock. Even arbitrarily chosen asymptotically maximizing origins
eventually share the ordinary full tape on each old clock.
-/
namespace Core.EarlyMaximum

open Core.ForwardPhase Core.AngularLimits Core.SourceWord Core.EarlierSelf
open Core.OriginMaximum Core.MovedRegister Core.FirstDebit Core.FiniteLock
open Core.PrimeShadow Core.FullTurnMaximum Core.AngularLift Core.PulseLoss
open Finset Filter Topology
open scoped Classical
noncomputable section

theorem extOn (y z : Branch) (B M : ℕ) (pm : 0<M) (same : y.val M = z.val M) :
    trace y B M = trace z B M := by
  unfold trace oneInput
  refine sum_congr rfl fun s _ => ?_
  change dot y B M s = dot z B M s
  rw [direct _ _ _ _ pm, direct _ _ _ _ pm, same]

theorem cost (D : ℕ) : 0 < toll D := mul_pos (by norm_num) (pow_pos inside.1 _)

/-- This bound depends only on the old conductor whose equality is
tested. The tail request B is immaterial to the proof. -/
theorem lockOld (y : Branch) (B M D : ℕ) (pm : 0<M) (pd : 0<D) (d : D ∣ M)
    (reg : registered M (y.val M)) (near : trace (ofNat 0) B M < trace y B M + toll D) :
    agree y (ofNat 0) D := by
  by_contra apart
  have wrong : y.val D ≠ 0 := by
    intro same
    exact apart (exactTape _ _ _ (by rw [same,ofNat_val _ _ pd,Nat.zero_mod]))
  exact near.not_ge (separation _ _ _ _ pm pd d reg wrong)

theorem winner (y : Branch) (B M : ℕ) (pm : 0<M) (reg : registered M (y.val M)) :
    trace y B M ≤ trace (ofNat 0) B M ∧
    (trace y B M = trace (ofNat 0) B M ↔ y.val M=0) := by
  by_cases same : y.val M=0
  · have keep := extOn y (ofNat 0) B M pm (by rw [same,ofNat_val _ _ pm,Nat.zero_mod])
    exact ⟨keep.le,iff_of_true keep same⟩
  · have paid := separation y B M M pm pm (dvd_refl _) reg same
    have less := lt_of_lt_of_le (lt_add_of_pos_right _ (cost M)) paid
    exact ⟨less.le,iff_of_false less.ne same⟩

/-- Maximization *before* the limit, over all currently registered
branches. In particular no unmeasured proposal can increase the peak. -/
theorem finitePeak (B M : ℕ) (pm : 0<M) :
    IsGreatest {u | ∃ y,registered M (y.val M) ∧ trace y B M = u} (trace (ofNat 0) B M) := by
  refine ⟨⟨ofNat 0,firstRow _ standard M pm,rfl⟩,?_⟩
  rintro _ ⟨y,a,rfl⟩
  exact (winner _ B M pm a).1

def benchmark (B M : ℕ) := sSup {u | ∃ y,registered M (y.val M) ∧ trace y B M = u}

theorem maxThenRefine (B : ℕ) :
    Tendsto (benchmark B) clocks (𝓝 (response (ofNat 0) B radius)) := by
  refine (sameSource _ _ _ inside.1 inside.2).congr' ?_
  filter_upwards [positiveClock] with M pm
  exact (finitePeak B M pm).csSup_eq.symm

/-- Use an arbitrary independent sequence of proposals for this hostile
control. A proposal itself is still one branch on all components. -/
def follows (Y : ℕ → Branch) (B : ℕ) : Prop :=
  (∀ᶠ M in clocks, registered M ((Y M).val M)) ∧
  Tendsto (fun M => benchmark B M - trace (Y M) B M) clocks (𝓝 0)

theorem timeLock (Y : ℕ → Branch) (B : ℕ) (on : follows Y B) (D : ℕ) (pd : 0<D) :
    ∀ᶠ M in clocks, agree (Y M) (ofNat 0) D := by
  have sub : ∀ᶠ M in clocks, D∣M := onClocks.mpr ⟨D,pd,fun _ _ h => h⟩
  filter_upwards [sub,positiveClock,on.1,on.2.eventually (gt_mem_nhds (cost D))]
    with M h big fixed cheap
  change benchmark B M - trace (Y M) B M < toll D at cheap
  rw [benchmark,(finitePeak B M big).csSup_eq] at cheap
  exact lockOld _ _ _ _ big pd h fixed (by linarith)

theorem selectionValue (Y : ℕ → Branch) (B : ℕ) (on : follows Y B) :
    Tendsto (fun M => trace (Y M) B M) clocks (𝓝 (response (ofNat 0) B radius)) := by
  have net := (maxThenRefine B).sub on.2
  simpa only [sub_zero, sub_sub_cancel] using net

/-- Even on the moving choices the common scalar test has the native
positive residue criterion. A mere attained finite maximum is automatic. -/
theorem exactRead (Y : ℕ → Branch) (B : ℕ) (late : 1≤B) (on : follows Y B) :
    (radius * unaryRead (ofNat 0) radius <
      limUnder clocks (fun M => trace (Y M) B M)) ↔
      ∃ x : Branch, compatiblePair x ∧ forwardReading x B = 1 := by
  rw [(selectionValue _ _ on).limUnder_eq,← residual _ late _ inside.1 inside.2]
  exact ⟨fun h => ⟨ofNat 0,standard,h⟩,by
    rintro ⟨y,row,over⟩
    exact over.trans_le (ordinaryPeak _ row B _ inside.1 inside.2).1⟩

end
end Core.EarlyMaximum
