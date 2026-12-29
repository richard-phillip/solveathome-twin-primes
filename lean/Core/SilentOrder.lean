import Core.SilentTrace

/-!
# Moving late probes and the ordering of observations

No threshold uniform in M is needed. A clock fixed before the probe
detects address errors arbitrarily far along the one-arm ordinary tape.
-/
namespace Core.SilentOrder

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.AngularLimits Core.PulseLoss Core.SingleScar
open Core.JointPeriod Core.OutputTrace Core.JointAlias Core.SingleSweep
open Core.UnaryRotor Core.HistoryControl Core.ProbePeriod Core.SilentTrace Core.EvenSelf
open Filter Topology
open scoped Classical
noncomputable section

theorem sameBranch (x : Branch) (n : ℕ) :
    x=ofNat n ↔ Core.SilentTrace.preserve (origin x n) ∧ atTwo (origin x n) := by
  rw [recover]
  constructor
  · intro e
    have h : agrees x (ofNat n) := by
      rw [e]
      exact (exactHistory _ _).mpr ⟨rfl,fun _ _ _ _ => rfl⟩
    exact ⟨h,(reconstruct h).mpr e⟩
  exact fun h => (reconstruct h.1).mp h.2

theorem allCuts :
    (∀ B, ∃ x, compatiblePair x ∧ ∃ n>B, Core.SilentTrace.preserve (origin x n)) ↔
      ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  simp only [transfer,forwardPair]

/-- Failed comparison gives a single old divisor on *every* refinement
of which such tests continue to separate the two launches. -/
theorem persistent (y : Branch) (fail : ¬ Core.SilentTrace.preserve y) :
    ∃ D>0, ∀ M>0, D ∣ M → ∀ _ : NeZero M, ∀ T, ∃ t>T,
      Nat.Prime t ∧ ¬ Nat.Prime (t+2) ∧
      portRead (turn (head M) ((ofNat 0).val M)) t = 1 ∧
      portRead (turn (head M) (y.val M)) t = 0 := by
  unfold Core.SilentTrace.preserve at fail
  push Not at fail
  obtain ⟨d,pos,law⟩ := fail
  refine ⟨4*d,by omega,?_⟩
  intro M pm sub inst T
  have zero : 4 ∣ M := (dvd_mul_right 4 d).trans sub
  have bad : ¬Core.SilentTrace.compareOn M T y := by
    intro h
    obtain ⟨_,lost⟩ := law M pm ((dvd_mul_left d 4).trans sub) zero T
    exact lost h
  unfold Core.SilentTrace.compareOn at bad
  push Not at bad
  obtain ⟨t,late,hp,dead,yes,no⟩ := bad
  refine ⟨t,late,hp,dead,yes,?_⟩
  rw [twoFromHead] at no ⊢
  split <;> simp_all

theorem requestedControl :
    compatiblePair mixed ∧
    (∀ B, forwardReading mixed B = 0) ∧
    (∀ k, mixed.val (2^k) = 11%(2^k)) ∧
    (¬ Core.SilentTrace.preserve (origin mixed 11)) ∧
    (∀ t, Nat.Prime t → ¬Nat.Prime (t+2) →
      ∀ᶠ M in clocks, ∀ _ : NeZero M,
      portRead (turn (head M) ((ofNat 0).val M)) t = 1 →
      portRead (turn (head M) ((origin mixed 11).val M)) t = 1) := by
  refine ⟨mixedPasses,fun B => (mixedControl.2.2.2 B).1,
    fun k => (binaryLive k).1,?_,fun t _ h => erased _ t h⟩
  rw [recover]
  exact fun h => mixedDetected ((exactHistory _ _).mpr
    ⟨(keep h).1.symm,fun p hp odd k => ((keep h).2 p hp odd k).symm⟩)

theorem backwardFails (n : ℕ) :
    ¬ Core.SilentTrace.preserve (origin backwardUnit n) := by
  rw [recover]
  exact rejectsBackward n

/-- Matching a physical launch reconstructs a physical source even
when the tested cofinal joint mask cannot select the launch branch. -/
theorem darkMatch :
    compatiblePair Core.OneBinary.control ∧
    Core.SilentTrace.preserve Core.OneBinary.y ∧
    (∀ B, forwardReading Core.OneBinary.control B=0) ∧ ¬atTwo Core.OneBinary.y :=
  ⟨Core.OneBinary.joint.1,(recover _ _).mpr Core.OneBinary.joint.2.1,
    Core.OneBinary.joint.2.2,Core.OneBinary.separates.2.2.2.2.1⟩

end
end Core.SilentOrder
