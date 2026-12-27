import Core.MarkedWinding

/-!
# Independent translates and the contraction at a single row

One additional stream is used only as a falsifier. Deleting an entry with
a lit successor is a fixed rule on one source. Every single-column test in
an arbitrarily large affine panel can still have an exact integral pivot
on this stream. The same-origin multiplication has zero image.
-/

namespace Core.CommonMinor

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.RayIsolation
open Core.CarryTurn Core.ProtectedSum Core.ForwardPhase
open Finset

noncomputable section

/-- A stationary rule on one word, before either arm or its sections. -/
def erase (f : Stream) : Stream := fun n ↦ f n * (1 - f (n+2))

def shadow := erase speaker

def successor (i : Ray) : Ray := ⟨i.r+2,i.m,i.pos⟩

theorem own_next (i : Ray) (n : ℕ) :
    mark (successor i) n = mark i n + 2 := by
  simp [mark,successor,Nat.add_right_comm]

theorem mute (f : Stream) : couple (erase f) = 0 := by
  ext n
  change f n * (1 - f (n+2)) * (f (n+2) * (1 - f (n+2+2))) = 0
  exact (by decide : ∀ a b c : Bit, a * (1 - b) * (b * (1 - c)) = 0) _ _ _

/-- The upper section is taken after carrying through the old origin. -/
theorem no_crossing (x : Branch) (k : ℕ) :
    sectionAt x k shadow * ahead (carry x k) (sectionAt (advance x 2) k shadow) = 0 := by
  rw [← transport,shadow,mute]
  rfl

theorem receiver_dark (k j : ℕ) (wide : 4 ≤ 2^k) :
    out shadow (2^k) j = 0 := by
  rw [no_inverse _ _ _ wide,shadow,mute]
  simp [Core.DigitPort.light]

/-- The integer columns for every live affine view have actual unit rows.
The phase and cutoff are shared by all the columns. -/
def unitRows (f : Stream) (S : Finset Ray) (r M : ℕ) : Prop :=
  ∀ B : ℕ, ∃ row : Ray → ℕ, ∀ i ∈ S, B < row i ∧ row i ≡ r [MOD M] ∧
    ∀ j ∈ S, f (mark j (row i)) = alone i j

def live (r M : ℕ) (i : Ray) : Prop :=
  ∀ B : ℕ, ∃ n > B, n ≡ r [MOD M] ∧ sample n i = 1

/-- The original and deleted input give the same entire first response
on every possible old unit row. The tested rule cannot tell them apart. -/
theorem same_controls (S : Finset Ray) (n : ℕ) (i : Ray)
    (single : ∀ j ∈ S ∪ S.image successor, sample n j = alone i j) :
    ∀ j ∈ S, shadow (mark j n) = sample n j := by
  intro j hj
  have actual := single j (Finset.mem_union_left _ hj)
  have upper := single (successor j) (Finset.mem_union_right _
    (Finset.mem_image_of_mem successor hj))
  rw [sample,own_next] at upper
  change sample n j * (1 - speaker (mark j n + 2)) = sample n j
  by_cases eq : j = i
  · subst j
    have apart : successor i ≠ i := by
      intro h
      have := congrArg Ray.r h
      simp [successor] at this
    simp [upper,alone,apart]
  · simp [actual,alone,eq]

/-- The same physical minor is an identity matrix on BOTH launches.
Enlarge the family before choosing the witnesses. Overlaps between
the extra probes and the original labels do not require disjointness. -/
theorem common_rows (S : Finset Ray) (r M : ℕ) (pos : 0 < M)
    (lit : ∀ i ∈ S, live r M i) (B : ℕ) :
    ∃ row : Ray → ℕ, ∀ i ∈ S, B < row i ∧ row i ≡ r [MOD M] ∧
      ∀ j ∈ S, speaker (mark j (row i)) = alone i j ∧
        shadow (mark j (row i)) = alone i j := by
  classical
  let T := S ∪ S.image successor
  have pick : ∀ i, ∃ u : ℕ, i ∈ S → B < u ∧ u ≡ r [MOD M] ∧
      ∀ j ∈ S, speaker (mark j u) = alone i j ∧ shadow (mark j u) = alone i j := by
    intro i
    by_cases hi : i ∈ S
    · obtain ⟨K,replay⟩ := isolate i T pos
      obtain ⟨n,tall,phase,on⟩ := lit i hi K
      obtain ⟨u,past,clock,table⟩ := replay n tall on B
      refine ⟨u,fun _ ↦ ⟨past,clock.trans phase,?_⟩⟩
      intro j hj
      exact ⟨table j (Finset.mem_union_left _ hj),
        (same_controls S u i table j hj).trans (table j (Finset.mem_union_left _ hj))⟩
    · exact ⟨0,fun h ↦ (hi h).elim⟩
  exact Classical.skolem.mp pick

theorem both_banks (S : Finset Ray) (r M : ℕ) (pos : 0 < M)
    (lit : ∀ i ∈ S, live r M i) :
    unitRows speaker S r M ∧ unitRows shadow S r M := by
  constructor
  · intro B
    obtain ⟨row,ok⟩ := common_rows S r M pos lit B
    exact ⟨row,fun i hi ↦ ⟨(ok i hi).1,(ok i hi).2.1,fun j hj ↦ (ok i hi).2.2 j hj |>.1⟩⟩
  · intro B
    obtain ⟨row,ok⟩ := common_rows S r M pos lit B
    exact ⟨row,fun i hi ↦ ⟨(ok i hi).1,(ok i hi).2.1,fun j hj ↦ (ok i hi).2.2 j hj |>.2⟩⟩

/-- Each singleton assumption has an elementary single-ray discharge. -/
theorem unit_origin (r M : ℕ) (pos : 0 < M) (i : Ray)
    (ok : (mark i r).Coprime (i.m*M)) : live r M i := by
  intro B
  obtain ⟨p,late,prime,modP⟩ := Nat.forall_exists_prime_gt_and_modEq
    (mark i r + i.m*M*(B+1)) (Nat.mul_pos i.pos pos).ne' ok
  have gap : i.m*M ∣ p - mark i r :=
    (Nat.modEq_iff_dvd' (by omega : mark i r ≤ p)).mp modP.symm
  obtain ⟨t,shift⟩ := gap
  have high := Nat.lt_of_mul_lt_mul_left (by omega : i.m*M*(B+1) < i.m*M*t)
  have row : mark i (r+M*t) = p := by rw [advance_mark,← mul_assoc]; omega
  have far := Nat.le_mul_of_pos_left t pos
  refine ⟨r+M*t,by omega,?_,by simp [sample,row,speaker,prime]⟩
  simp [Nat.ModEq]

/-- Choosing the local refinement at a firing still gives the same
two integral pivot rows provided the active mark is invertible. -/
theorem mobile_pivot (i : Ray) (S : Finset Ray) :
    ∃ K : ℕ, ∀ n > K, sample n i = 1 → ∀ M : ℕ, 0 < M →
      (mark i n).Coprime M → ∀ B : ℕ, ∃ u, B < u ∧ u ≡ n [MOD M] ∧
      ∀ j ∈ S, speaker (mark j u) = alone i j ∧ shadow (mark j u) = alone i j := by
  classical
  obtain ⟨K,again⟩ := Core.RowCylinder.mobile i (S ∪ S.image successor)
  refine ⟨K,?_⟩
  intro n late on M pos clear B
  obtain ⟨u,past,phase,table⟩ := again n late on M pos clear B
  refine ⟨u,past,phase,?_⟩
  intro j hj
  exact ⟨table j (Finset.mem_union_left _ hj),
    (same_controls S u i table j hj).trans (table j (Finset.mem_union_left _ hj))⟩

/-- Translate the exact pivot to an integral split embedding. This works
over any coefficient ring since there is a literal Kronecker minor. -/
theorem integral_split (f : Stream) (S : Finset Ray) (r M : ℕ)
    (available : unitRows f S r M) (B : ℕ) :
    ∃ row : Ray → ℕ, (∀ i ∈ S, B < row i ∧ row i ≡ r [MOD M]) ∧
      ∀ i ∈ S, ∀ w : Ray → ℤ,
        (∑ j ∈ S, (if f (mark j (row i)) = 1 then w j else 0)) = w i := by
  classical
  obtain ⟨row,ok⟩ := available B
  refine ⟨row,fun i hi ↦ ⟨(ok i hi).1,(ok i hi).2.1⟩,?_⟩
  intro i hi w
  rw [Finset.sum_eq_single_of_mem i hi]
  · simp [(ok i hi).2.2 i hi,alone]
  · intro j hj different
    simp [(ok i hi).2.2 j hj,alone,different]

/-- Any row surviving the replay quotient forces a simultaneous
response past every requested *relative* order at one later launch. -/
theorem mixed_rank (f : Stream) :
    (∀ B : ℕ, ∃ n > B, (if f n = 1 then (1:ℤ) else 0) *
      (if f (n+2) = 1 then (1:ℤ) else 0) ≠ 0) ↔
    ∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
      out f (2^k) j = 4 ∧ detector f (2^k) j = 4 := by
  rw [one_future_port,survives]
  have bit_test : ∀ a b : Bit,
      (if a = 1 then (1:ℤ) else 0) * (if b = 1 then (1:ℤ) else 0) ≠ 0 ↔ a*b ≠ 0 := by decide
  simp only [bit_test,couple,Pi.mul_apply,ahead]

/-- An angular witness past both cutoffs cannot be deduced from all
the unit minors, even taken at every finite panel and every clock. -/
theorem failure_of_span :
    (∀ S r M, 0 < M → (∀ i ∈ S, live r M i) → unitRows shadow S r M) ∧
    ¬ (∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
      out shadow (2^k) j = 4 ∧ detector shadow (2^k) j = 4) := by
  refine ⟨fun S r M pos lit ↦ (both_banks S r M pos lit).2,?_⟩
  rw [one_future_port,shadow,mute]
  exact not_not.mpr rfl

open Core.PhaseFibre Core.RotorInput

/-- Retain the observer from the moving control of the actual rotor.
It still sees the deleted word on the very same marked rows. -/
theorem same_character :
    ∃ χ : Observer, over backwardUnit χ ∧ χ (value speaker) = 1 ∧
      χ (forward 2 (value speaker)) = 0 ∧ χ (value shadow) = 1 ∧
      χ (forward 2 (value shadow)) = 0 ∧ χ (value (couple shadow)) = 0 := by
  obtain ⟨χ,_,lo,hi,_,clock,_⟩ := Core.MarkedWinding.one_shadow_observer
  have bind : value lower = value speaker := by
    exact (equal _ _).mpr ⟨6,fun n hn ↦ lower_calibration n hn⟩
  rw [bind] at lo hi
  have code : value shadow = value speaker * (1 - forward 2 (value speaker)) := rfl
  have live : χ (value shadow) = 1 := by rw [code,map_mul,lo,map_sub,map_one,hi];simp
  have killed : value shadow * forward 2 (value shadow) = 0 := by
    change value (couple shadow) = 0
    rw [shadow,mute]
    rfl
  have seen := congrArg χ killed
  rw [map_mul,live,one_mul,map_zero] at seen
  refine ⟨χ,clock,lo,hi,live,seen,?_⟩
  rw [shadow,mute,show value 0 = 0 from rfl,map_zero]

end
end Core.CommonMinor
