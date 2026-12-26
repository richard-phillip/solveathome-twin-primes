import Core.RayIsolation

/-!
# The constant and single-view response on actual completed signals

A panel has finitely many affine views of the one input and a periodic
clock. Its row rule can be any truth table. The first-order part is
well defined on equal tails, even for unrelated clocks and view sets.
-/

namespace Core.RayProjection

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.RayIsolation
open Filter

noncomputable section

abbrev Rule := ℕ → (Ray → Bit) → Bit

def sees (F : Rule) (S : Finset Ray) (M : ℕ) : Prop :=
  ∀ n t, n ≡ t [MOD M] → ∀ v w : Ray → Bit, (∀ i ∈ S, v i = w i) → F n v = F t w

def finiteRule (F : Rule) := ∃ S M, 0 < M ∧ sees F S M

def actual (F : Rule) : RingAtInfinity := value (fun n ↦ F n (sample n))

def response (F : Rule) (S : Finset Ray) (n : ℕ) (v : Ray → Bit) : Bit :=
  F n 0 + ∑ i ∈ S, v i * (F n (alone i) - F n 0)

def first (F : Rule) (S : Finset Ray) : RingAtInfinity :=
  value (fun n ↦ response F S n (sample n))

variable {F G : Rule} {S T : Finset Ray} {M N : ℕ}

/-- A true tail identity passes each all-off test, and also each
one-light test whenever the indicated label is active sufficiently late. -/
theorem read_controls (room : 0 < M) (panel : sees F S M) (silent : actual F = 0) :
    (∀ n, F n 0 = 0) ∧ ∀ i, ∃ K, ∀ n > K, sample n i = 1 → F n (alone i) = 0 := by
  obtain ⟨B,gone⟩ := (equal _ 0).mp silent
  constructor
  · intro n
    obtain ⟨u,past,clock,blank⟩ := all_dark S room n B
    exact (panel u n clock (sample u) 0 blank).symm.trans (gone u past.le)
  · intro i
    obtain ⟨K,active⟩ := isolate i S room
    refine ⟨K,?_⟩
    intro n late on
    obtain ⟨u,past,clock,only⟩ := active n late on B
    exact (panel u n clock (sample u) (alone i) only).symm.trans (gone u past.le)

theorem respects_zero (room : 0 < M) (panel : sees F S M) (silent : actual F = 0) :
    first F S = 0 := by
  obtain ⟨off,each⟩ := read_controls room panel silent
  choose K work using each
  apply (equal _ 0).mpr
  refine ⟨S.sup K+1,?_⟩
  intro n past
  change response F S n (sample n) = 0
  rw [response,off,zero_add]
  apply Finset.sum_eq_zero
  intro i hi
  have late := Finset.le_sup (f := K) hi
  by_cases on : sample n i = 1
  · rw [work i n (by omega) on,sub_zero,mul_zero]
  have dark : sample n i = 0 := ((by decide : ∀ b : Bit, b = 1 ∨ b = 0) _).resolve_left on
  rw [dark,zero_mul]

theorem enlarge (p : sees F S M) (incl : S ⊆ T) : first F S = first F T := by
  apply congrArg value
  funext n
  unfold response
  congr 1
  apply Finset.sum_subset incl
  intro i _ outside
  have off : F n (alone i) = F n 0 := by
    apply p n n (Nat.ModEq.refl _)
    intro j hj
    have d : j ≠ i := fun same ↦ outside (same ▸ hj)
    simp [alone,d]
  rw [off,sub_self,mul_zero]

theorem additive (F G : Rule) (S : Finset Ray) :
    first (F + G) S = first F S + first G S := by
  change first (F + G) S = value (fun n ↦ response F S n (sample n) + response G S n (sample n))
  apply congrArg value
  funext n
  simp only [response,Pi.add_apply,add_sub_add_comm,mul_add,Finset.sum_add_distrib]
  ring

theorem subtractive (F G : Rule) (S : Finset Ray) :
    first (F - G) S = first F S - first G S := by
  change first (F - G) S = value (fun n ↦ response F S n (sample n) - response G S n (sample n))
  apply congrArg value
  funext n
  have law (a b c d : Bit) : a - b - (c - d) = a - c - (b - d) := by ring
  simp only [response,Pi.sub_apply]
  simp_rw [show ∀ i, F n (alone i) - G n (alone i) - (F n 0 - G n 0) =
    (F n (alone i) - F n 0) - (G n (alone i) - G n 0) from fun _ ↦ law _ _ _ _]
  simp only [mul_sub,Finset.sum_sub_distrib]
  ring

/-- The output depends only on the actual element of the germ ring.
The two presentations can have different clocks, slopes and origins. -/
theorem independent (m : 0 < M) (p : sees F S M) (n : 0 < N) (q : sees G T N)
    (same : actual F = actual G) :
    first F S = first G T := by
  have cut : sees (F-G) (S ∪ T) (M*N) := by
    intro a b phase v w agree
    exact congrArg₂ (· - ·)
      (p a b (phase.of_dvd (dvd_mul_right _ _)) v w
        (fun i hi ↦ agree i (Finset.mem_union_left _ hi)))
      (q a b (phase.of_dvd (dvd_mul_left _ _)) v w
        (fun i hi ↦ agree i (Finset.mem_union_right _ hi)))
  have live : actual (F-G) = 0 := sub_eq_zero.mpr same
  have gone := respects_zero (Nat.mul_pos m n) cut live
  rw [subtractive] at gone
  rw [enlarge p (Finset.subset_union_left (s₂ := T)),enlarge q (Finset.subset_union_right (s₁ := S))]
  exact sub_eq_zero.mp gone

/-- A panel test is kept in its entirety until the angular rows have
stabilized. Applying this operation returns a germ on that same input. -/
def projects (z w : RingAtInfinity) :=
  ∃ F S M, 0 < M ∧ sees F S M ∧ actual F = z ∧ first F S = w

theorem unique {z u v : RingAtInfinity} (hu : projects z u) (hv : projects z v) :
    u = v := by
  obtain ⟨_,_,_,m,p,evalF,rfl⟩ := hu
  obtain ⟨_,_,_,n,q,evalG,rfl⟩ := hv
  exact independent m p n q (evalF.trans evalG.symm)

theorem watches (p : sees F S M) (q : sees G T N) :
    sees (F+G) (S ∪ T) (M*N) := by
  intro a b phase v w agree
  exact congrArg₂ (· + ·)
    (p a b (phase.of_dvd (dvd_mul_right _ _)) v w
      (fun i hi ↦ agree i (Finset.mem_union_left _ hi)))
    (q a b (phase.of_dvd (dvd_mul_left _ _)) v w
      (fun i hi ↦ agree i (Finset.mem_union_right _ hi)))

theorem together {x y u v : RingAtInfinity} (a : projects x u) (b : projects y v) :
    projects (x+y) (u+v) := by
  obtain ⟨F,S,M,m,p,rfl,rfl⟩ := a
  obtain ⟨G,T,N,n,q,rfl,rfl⟩ := b
  refine ⟨F+G,S ∪ T,M*N,Nat.mul_pos m n,watches p q,rfl,?_⟩
  rw [additive,← enlarge p Finset.subset_union_left,← enlarge q Finset.subset_union_right]

theorem remains (p : sees F S M) : sees (response F S) S M := by
  intro a b phase v w agree
  have equiv (x : Ray → Bit) := p a b phase x x (fun _ _ ↦ rfl)
  rw [response,response,equiv 0]
  congr 1
  exact Finset.sum_congr rfl fun i hi ↦ by rw [agree i hi,equiv]

theorem twice (F : Rule) (S : Finset Ray) : first (response F S) S = first F S := by
  have off (n : ℕ) : response F S n 0 = F n 0 := by simp [response]
  have solo (n : ℕ) (i : Ray) (hi : i ∈ S) : response F S n (alone i) = F n (alone i) := by
    simp [response,alone,ite_mul,hi]
  apply congrArg value
  funext n
  rw [response,off]
  exact congrArg (F n 0 + ·) (Finset.sum_congr rfl (fun i hi ↦ by rw [solo n i hi]))

theorem repeated {z w : RingAtInfinity} (p : projects z w) : projects w w := by
  obtain ⟨F,S,M,m,see,_,rfl⟩ := p
  exact ⟨response F S,S,M,m,remains see,rfl,twice F S⟩

/-- The controller observes a single signal at different section
origins. All slopes are positive so eventual equality is respected. -/
def view (i : Ray) := value (fun n ↦ sample n i)

theorem keeps (i : Ray) : projects (view i) (view i) := by
  refine ⟨fun _ v ↦ v i,{i},1,by decide,fun _ _ _ _ _ agree ↦ agree _ (by simp),rfl,?_⟩
  apply congrArg value
  funext n
  simp [response,alone]

theorem loses (i j : Ray) (ne : i ≠ j) : projects (view i * view j) 0 := by
  refine ⟨fun _ v ↦ v i*v j,{i,j},1,by decide,?_,rfl,?_⟩
  · intro _ _ _ _ _ agree
    exact congrArg₂ (· * ·) (agree i (by simp)) (agree j (by simp))
  · apply (equal _ 0).mpr
    refine ⟨0,fun n _ ↦ ?_⟩
    simp [response,alone,ne,Ne.symm ne]

/-- A mixed signal can never be recovered as the first-order part of
any other finite panel, unless it already dies after finite replay. -/
theorem no_alias (i j : Ray) (ne : i ≠ j) :
    (∃ w, projects w (view i * view j)) ↔ view i * view j = 0 := by
  constructor
  · rintro ⟨_,shadow⟩
    exact unique (repeated shadow) (loses i j ne)
  · intro dark
    exact ⟨view i * view j,by simpa only [dark] using loses i j ne⟩

end
end Core.RayProjection
