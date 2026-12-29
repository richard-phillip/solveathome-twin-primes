import Core.ProbePeriod

/-!
# Silent comparison on the original two-turn head

The ordinary trace in this comparison is *always* dark after completion.
The cofinal guard is applied before that completion. No observer is averaged.
-/
namespace Core.SilentTrace

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.JointPeriod Core.SingleProbe Core.OutputTrace Core.SingleSweep
open Core.UnaryRotor Core.HistoryControl Core.AngularLimits Core.ProbePeriod
open Filter Topology
open scoped Classical
noncomputable section

theorem corrected (M a : ℕ) (sub : 4∣M) :
    (readUnary M a ∧ readUnary M (a+2)) ↔ gate M a := by
  constructor
  · rintro ⟨lo,hi⟩
    have bottom := lo 2 1 Nat.prime_two sub
    have top := hi 2 1 Nat.prime_two sub
    change (¬2∣a ∨ a%4=2%4) at bottom
    change (¬2∣a+2 ∨ (a+2)%4=2%4) at top
    exact ⟨⟨fun _ => by omega,lo⟩,⟨fun _ => by omega,hi⟩⟩
  exact fun h => ⟨h.1.2,h.2.2⟩

theorem sameContact (M t : ℕ) [NeZero M] (sub : 4∣M) (y : Branch) :
    portRead (turn (head M) (y.val M)) t = 1 ↔ gate M (y.val M+t) := by
  rw [twoFromHead,←corrected M _ sub]
  split <;> simp_all

/-- One and the same input, first at ordinary zero and then at launch
b. Each observation has the prescribed internal turn. -/
def compareOn (M T : ℕ) [NeZero M] (y : Branch) : Prop :=
  ∀ t>T, Nat.Prime t → ¬Nat.Prime (t+2) →
    portRead (turn (head M) ((ofNat 0).val M)) t = 1 →
    portRead (turn (head M) (y.val M)) t = 1

theorem clockTest (M T : ℕ) [NeZero M] (sub : 4∣M) (y : Branch) :
    compareOn M T y ↔ visible M 0 (y.val M) := by
  rw [← angularLaw M _ T]
  unfold silent compareOn
  simp_rw [sameContact M _ sub,readOne,ofNat_val _ _ (NeZero.pos M),Nat.zero_mod,Nat.zero_add]

/-- The bound T can change on every clock. The origin cannot. -/
def preserve (y : Branch) : Prop :=
  ∀ D>0, ∃ M>0, D∣M ∧ 4∣M ∧ ∃ T, ∀ _ : NeZero M, compareOn M T y

theorem rewind (x : Branch) (n M : ℕ) (pos : 0<M) :
    visible M 0 ((origin x n).val M) ↔ visible M ((ofNat n).val M) (x.val M) := by
  have one {D : ℕ} (sub : D∣M) :
      0 ≡ (origin x n).val M [MOD D] ↔ (ofNat n).val M ≡ x.val M [MOD D] := by
    have arrive := (moved x n M pos).of_dvd sub
    have ordinary : 0+n ≡ (ofNat n).val M [MOD D] := by
      rw [Nat.zero_add,ofNat_val _ _ pos]
      exact (Nat.mod_modEq _ _).symm.of_dvd sub
    exact ⟨fun h => ordinary.symm.trans ((h.add_right n).trans arrive),fun h =>
      Nat.ModEq.add_right_cancel' n (ordinary.trans (h.trans arrive.symm))⟩
  constructor
  · intro h
    exact ⟨fun d => (one d).mp (h.1 d),fun p k hp odd d => (one d).mp (h.2 p k hp odd d)⟩
  · intro h
    exact ⟨fun d => (one d).mpr (h.1 d),fun p k hp odd d => (one d).mpr (h.2 p k hp odd d)⟩

theorem recover (x : Branch) (n : ℕ) :
    preserve (origin x n) ↔ agrees x (ofNat n) := by
  constructor
  · intro h D pos
    obtain ⟨M,pm,sub,look,T,signal⟩ := h D pos
    letI : NeZero M := ⟨pm.ne'⟩
    have law := (rewind x n M pm).mp ((clockTest M T look _).mp (signal inferInstance))
    exact ⟨M,pm,sub,T,(sharp _ _ _ _ pm).mpr (flip law)⟩
  · intro h D pos
    let M := 4*D
    have pm := Nat.mul_pos (by decide : 0<4) pos
    have law := (rewind x n M pm).mpr (flip (showAt (keep h) M pm))
    exact ⟨M,pm,dvd_mul_left _ _,dvd_mul_right _ _,0,fun _ =>
      (clockTest M 0 (dvd_mul_right _ _) _).mpr law⟩

theorem transfer (B : ℕ) :
    (∃ x, compatiblePair x ∧ ∃ n>B, preserve (origin x n)) ↔
      ∃ z, compatiblePair z ∧ forwardReading z B = 1 := by
  simp only [recover,reassign]

/-- Completing at each time first makes the entire observation empty,
even starting from the backward unit or from the mixed branch. -/
theorem erased (y : Branch) (t : ℕ) (dark : ¬Nat.Prime (t+2)) :
    ∀ᶠ M in clocks, ∀ _ : NeZero M,
      portRead (turn (head M) ((ofNat 0).val M)) t = 1 →
      portRead (turn (head M) (y.val M)) t = 1 := by
  filter_upwards [jointFromAngular (ofNat 0) t] with M eq
  intro inst hot
  have lost : ¬compatiblePair (advance (ofNat 0) t) := by
    intro h
    have light := ((offsetPair _ _).mp h).2
    apply dark
    simpa only [Nat.zero_add] using (atName _ _ (by omega : 2≤0+(t+2))).mp light
  rw [eq inst,if_neg lost] at hot
  exact (zero_ne_one hot).elim

end
end Core.SilentTrace
