import Core.OriginMaximum

/-!
# Exact unary maximum when a lower prime time must fire jointly

The required label is a time of the one unary source. The user-facing
pair constraint is read only through the internal two-turn.
-/
namespace Core.FixedDebit

open Core.ForwardPhase Core.SingleScar Core.SourceWord Core.FullSchedule
open Core.StoredInput Core.EarlierSelf Core.SourceTime Core.RotationBudget
open Core.OriginMaximum Core.EchoTest Core.PhaseLock Core.PostCutControl
open Filter Topology Finset
noncomputable section
open scoped Classical

def must (m : ℕ) : ℕ → Prop := fun s => s=m

def bestAt (m : ℕ) : Branch := source (fill (must m))

theorem legal (m : ℕ) : disjointMarks (must m) := by
  intro a _ lower b _ upper _ _ _ _
  exact Eq.trans lower (Eq.symm upper)

theorem bestInput (m : ℕ) (start : 2 ≤ m) :
    aligned (bestAt m) ∧ hits (bestAt m) m ∧
    ∀ s ≥ 2, (hits (bestAt m) s ↔ s=m ∨ Nat.Prime s ∧ ¬ s ∣ m) := by
  have release := installedWord _ (legal m)
  refine ⟨release.1,(release.2.1 m start).mpr (Or.inl rfl),?_⟩
  intro s _hi
  rw [bestAt,release.2.1 s _hi]
  exact or_congr_right (and_congr_right fun _ =>
    ⟨fun h => h m start rfl,fun h _ _ pass => (show _ = m from pass).symm ▸ h⟩)

theorem lowerStill (n : ℕ) (old : 3 < n) (lower : Nat.Prime n) :
    compatiblePair (advance (bestAt (n+2)) n) := by
  obtain ⟨_,upper,rule⟩ := bestInput (n+2) (by omega)
  have save : ¬ n ∣ n+2 := by
    intro d
    have pay := (Nat.dvd_add_right (dvd_refl n)).mp d
    have bound := Nat.le_of_dvd (by decide : 0 < 2) pay
    omega
  exact (offsetPair _ _).mpr ⟨(rule n lower.two_le).mpr (Or.inr ⟨lower,save⟩),upper⟩

theorem pairPeak (n : ℕ) (y : Branch) (row : aligned y)
    (lit : compatiblePair (advance y n)) (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    unaryRead y r ≤ unaryRead (bestAt (n+2)) r ∧
    (unaryRead (bestAt (n+2)) r ≤ unaryRead y r ↔ y=bestAt (n+2)) := by
  have keep : carries y (must (n+2)) := by
    intro s _ on
    rw [show s=n+2 from on]
    exact ((offsetPair _ _).mp lit).2
  exact ⟨constrained _ (legal _) _ row keep _ pos cut,
    fullCalibration _ (legal _) _ row keep _ pos cut⟩

theorem coefficientCharge (m : ℕ) (start : 2 ≤ m) (dead : ¬ Nat.Prime m)
    (r : ℝ) (s : ℕ) :
    beam (hits (bestAt m)) r s + (if s ∈ m.primeFactors then r^s else 0) =
    beam (hits (ofNat 0)) r s + (if s=m then r^s else 0) := by
  simp only [Nat.mem_primeFactors]
  by_cases old : 2 ≤ s
  · unfold beam
    simp only [and_iff_right old,(bestInput m start).2.2 s old,ordinaryHits _ old]
    by_cases self : s=m
    · subst s; simp [dead]
    have pos : m≠0 := by omega
    by_cases p : Nat.Prime s <;> by_cases d : s ∣ m <;> simp [self,p,d,pos]
  · have off : ¬ Nat.Prime s := fun hp => old hp.two_le
    simp [beam,old,off,show s≠m by omega]

theorem exactCost (m : ℕ) (start : 2 ≤ m) (dead : ¬ Nat.Prime m)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    unaryRead (bestAt m) r + (∑ p ∈ m.primeFactors, r^p) = unaryRead (ofNat 0) r + r^m := by
  have paid (S : Finset ℕ) :
      HasSum (fun i : ℕ => if i ∈ S then r^i else 0) (∑ i ∈ S, r^i) := by
    simpa using (hasSum_sum_of_ne_finset_zero
      (f:=fun i : ℕ => if i ∈ S then r^i else 0) (s:=S) (fun i h => if_neg h))
  have high : HasSum (fun i : ℕ => if i=m then r^i else 0) (r^m) := by
    simpa using paid {m}
  have left := (turns (hits (bestAt m)) _ pos cut).hasSum.add (paid m.primeFactors)
  have right := (turns (hits (ofNat 0)) _ pos cut).hasSum.add high
  exact left.unique (right.congr_fun (fun s => coefficientCharge _ start dead r s))

theorem namedPeak (n : ℕ) (old : 3 < n) (lower : Nat.Prime n)
    (r : ℝ) (pos : 0 < r) (cut : r < 1) :
    IsGreatest {v : ℝ | ∃ y, aligned y ∧ compatiblePair (advance y n) ∧ unaryRead y r = v}
      (unaryRead (bestAt (n+2)) r) ∧
    (unaryRead (bestAt (n+2)) r = unaryRead (ofNat 0) r ↔ Nat.Prime (n+2)) := by
  have row := (bestInput (n+2) (by omega)).1
  refine ⟨⟨⟨_,row,lowerStill _ old lower,rfl⟩,?_⟩,?_⟩
  · rintro v ⟨y,ok,lit,rfl⟩
    exact (pairPeak _ _ ok lit _ pos cut).1
  · rw [(greatest _ row _ pos cut).2]
    constructor
    · intro same
      have atLabel := (bestInput (n+2) (by omega)).2.1
      rw [same] at atLabel
      exact (ordinaryHits _ (by omega)).mp atLabel
    · intro real
      have lit := (ordinaryLaunch _ old lower real).1
      exact ((pairPeak _ _ standard lit _ pos cut).2.mp (greatest _ row _ pos cut).1).symm

end
end Core.FixedDebit
