import Core.FixedDebit

/-!
# The unary angular ceiling has cofinal dark near-maximizers

This controls moving launch times jointly with the origin. Every named
price is attained. Moving the name all the way out can lose attainment.
-/
namespace Core.UnattainedTest

open Core.ForwardPhase Core.SingleScar Core.SourceWord Core.FullSchedule
open Core.OriginMaximum Core.FixedDebit Core.RotationBudget Core.EarlierSelf
open Core.RecurringAlias Core.HistoryControl Core.AngularLimits Core.StoredInput
open Core.PostCutControl Core.PulseControl Core.PhaseLock Core.PrimeShadow
open Finset Filter Topology
noncomputable section
open scoped Classical

/-- Each proposed pair at an ordinary unary prime name has a best unary
value. There is just one common time and the candidate survives on K. -/
def attainable (B : ℕ) (r : ℝ) : Set ℝ :=
  {a | ∃ n > B, 3 < n ∧ Nat.Prime n ∧ ∃ y : Branch,
    aligned y ∧ compatiblePair (advance y n) ∧ unaryRead y r = a}

def falsePeak (B : ℕ) (r : ℝ) : Set ℝ :=
  {a | ∃ n > B, nonPair n ∧ unaryRead (bestAt (n+2)) r = a}

theorem aliasDark (n : ℕ) (hole : nonPair n) :
    ∀ t B, forwardReading (advance (bestAt (n+2)) t) B = 0 :=
  newComposite _ (legal (n+2)) (n+2) (by omega) rfl hole.2.2

theorem subset (B : ℕ) (r : ℝ) : falsePeak B r ⊆ attainable B r := by
  rintro _ ⟨n,big,hp,rfl⟩
  exact ⟨n,big,hp.1,hp.2.1,_,(bestInput _ (by omega)).1,lowerStill n hp.1 hp.2.1,rfl⟩

theorem bestAtCut (n : ℕ) (_hole : nonPair n) (D : ℕ)
    (late : D < n) (safe : (n+2).Coprime (D+2).factorial) :
    ∀ s ≥ 2, s < D → (hits (bestAt (n+2)) s ↔ hits (ofNat 0) s) := by
  intro s enough seen
  rw [(bestInput _ (by omega : 2 ≤ n+2)).2.2 s enough,ordinaryHits s enough,
    or_iff_right (by omega : s ≠ n+2)]
  exact and_iff_left_of_imp fun hp div =>
    hp.not_dvd_one (by simpa only [safe] using Nat.dvd_gcd div (Nat.dvd_factorial hp.pos (by omega : s ≤ D+2)))

theorem aliasKin (B D : ℕ) :
    ∃ n > B, nonPair n ∧ D < n ∧ (n+2).Coprime (D+2).factorial := by
  let H := (D+2).factorial
  have live : 0 < H := Nat.factorial_pos _
  have bot : (H-1).Coprime H := by
    apply Nat.coprime_of_dvd
    intro p hp h d
    exact hp.not_dvd_one (by simpa [Nat.sub_sub_self live] using Nat.dvd_sub d h)
  have top : (H-1+2).Coprime H := by
    apply Nat.coprime_of_dvd
    intro p hp h d
    apply hp.not_dvd_one
    have spent := Nat.dvd_sub h d
    rwa [show H-1+2-H=1 by omega] at spent
  obtain ⟨n,late,hp,_,ent⟩ := unaryLaunch (B+D) H (H-1) live bot top
  exact ⟨n,by omega,hp,by omega,ent⟩

theorem oldPrefix (B D : ℕ) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    ∃ a ∈ falsePeak B r, fee (hits (ofNat 0)) r D ≤ a := by
  obtain ⟨n,late,hp,after,unit⟩ := aliasKin B D
  let y := bestAt (n+2)
  have same : fee (hits y) r D = fee (hits (ofNat 0)) r D := by
    unfold fee
    have set : lamps (hits y) D = lamps (hits (ofNat 0)) D := by
      ext s
      simp only [lamps,mem_filter,mem_range]
      exact and_congr_right fun h => and_congr_right fun seen => bestAtCut n hp D after unit s seen h
    rw [set]
  refine ⟨_,⟨n,late,hp,rfl⟩,?_⟩
  rw [←same]
  have h := (turns (hits y) _ pos cut).sum_le_tsum (range D)
    (fun i _ => by unfold beam;split <;> positivity)
  simpa only [fee,lamps,sum_filter,beam,unaryRead] using h

theorem darkCeiling (B : ℕ) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    IsLUB (falsePeak B r) (unaryRead (ofNat 0) r) ∧
      unaryRead (ofNat 0) r ∉ falsePeak B r := by
  refine ⟨⟨?_,?_⟩,?_⟩
  · rintro _ ⟨n,_,_,rfl⟩
    exact (greatest _ (bestInput (n+2) (by omega)).1 _ pos cut).1
  · intro z top
    refine le_of_tendsto (history _ _ pos cut) ?_
    filter_upwards with D
    obtain ⟨a,h,high⟩ := oldPrefix B D r pos cut
    exact high.trans (top h)
  · rintro ⟨n,_,hp,atTop⟩
    exact hp.2.2 ((namedPeak n hp.1 hp.2.1 _ pos cut).2.mp atTop)

theorem attainedResidual (B : ℕ) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    IsLUB (attainable B r) (unaryRead (ofNat 0) r) ∧
    (unaryRead (ofNat 0) r ∈ attainable B r ↔
      ∃ n > B, 3 < n ∧ Nat.Prime n ∧ Nat.Prime (n+2)) := by
  refine ⟨⟨?_,fun _ top => (darkCeiling B r pos cut).1.2
    (fun _ mem => top (subset B r mem))⟩,?_⟩
  · rintro _ ⟨_,_,_,_,y,row,_,rfl⟩
    exact (greatest _ row _ pos cut).1
  · constructor
    · rintro ⟨n,big,old,lower,y,row,lit,matchOrdinary⟩
      have same := (greatest y row _ pos cut).2.mp matchOrdinary
      rw [same] at lit
      exact ⟨n,big,old,lower,(ordinaryHits _ (by omega)).mp ((offsetPair _ _).mp lit).2⟩
    · rintro ⟨n,big,old,lower,upper⟩
      exact ⟨n,big,old,lower,ofNat 0,standard,(ordinaryLaunch _ old lower upper).1,rfl⟩

end
end Core.UnattainedTest
