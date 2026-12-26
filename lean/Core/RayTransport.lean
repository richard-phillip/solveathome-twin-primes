import Core.RayProjection

/-!
# The same first-order operator in every affine section

Periodic clocks, +2 turns and arbitrary finite section maps are
intertwined. Coincident labels must be identified before projection.
The last statement uses the actual lower row of the integer rotor.
-/

namespace Core.RayTransport

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.RayIsolation Core.RayProjection
open Core.RotorInput Core.PhaseFibre
open Filter

noncomputable section

/-- Substitute n = x.r + x.m*k at the shared origin. -/
def sectionMap (x : Ray) : RingAtInfinity →+* RingAtInfinity where
  toFun v := v.compTendsto (mark x) (by
    apply tendsto_atTop.2
    intro B
    exact (eventually_ge_atTop B).mono (fun n tall ↦ tall.trans (rising _ _)))
  map_one' := rfl
  map_zero' := rfl
  map_mul' v w := by
    induction v,w using Germ.inductionOn₂ with
    | _ f g => rfl
  map_add' v w := by
    induction v,w using Germ.inductionOn₂ with
    | _ f g => rfl

def reindex (x i : Ray) : Ray := ⟨i.r+i.m*x.r,i.m*x.m,Nat.mul_pos i.pos x.pos⟩

theorem composite (x i : Ray) (n : ℕ) :
    mark (reindex x i) n = mark i (mark x n) := by
  simp [mark,reindex,mul_add,add_assoc,mul_assoc]

theorem separate_labels (x : Ray) : Function.Injective (reindex x) := by
  intro i j same
  have step := Nat.eq_of_mul_eq_mul_right x.pos (congrArg Ray.m same : i.m*x.m = j.m*x.m)
  have origin : i.r+i.m*x.r = j.r+j.m*x.r := congrArg Ray.r same
  rw [step] at origin
  have base := Nat.add_right_cancel origin
  cases i; cases j
  simp_all

def readThrough (x : Ray) (F : Rule) : Rule :=
  fun n v ↦ F (mark x n) (v ∘ reindex x)

variable {F : Rule} {S : Finset Ray} {M : ℕ}

theorem through (x : Ray) (p : sees F S M) :
    sees (readThrough x F) (S.image (reindex x)) M := by
  intro a b clock v w agree
  apply p _ _ ((clock.mul_left x.m).add_left x.r)
  exact fun i hi ↦ agree _ (Finset.mem_image_of_mem _ hi)

theorem actual_through (x : Ray) (F : Rule) :
    actual (readThrough x F) = sectionMap x (actual F) := by
  change actual _ = value (fun n ↦ F (mark x n) (sample (mark x n)))
  apply congrArg value
  funext n
  change F _ _ = _
  exact congrArg (F _) (funext fun i ↦ by simp [Function.comp,sample,composite])

theorem first_through (x : Ray) (F : Rule) (S : Finset Ray) :
    first (readThrough x F) (S.image (reindex x)) = sectionMap x (first F S) := by
  change first _ _ = value (fun n ↦ response F S (mark x n) (sample (mark x n)))
  apply congrArg value
  funext n
  rw [response,response,Finset.sum_image (separate_labels x).injOn]
  have pull (i : Ray) : alone (reindex x i) ∘ reindex x = alone i := by
    funext j
    simp [alone,(separate_labels x).eq_iff]
  simp only [readThrough,pull,sample,composite]
  rfl

/-- All fixed affine clock sections, with no depth cap. -/
theorem naturality (x : Ray) {z w : RingAtInfinity} (law : projects z w) :
    projects (sectionMap x z) (sectionMap x w) := by
  obtain ⟨F,S,M,m,p,rfl,rfl⟩ := law
  exact ⟨_,_,M,m,through x p,actual_through x F,first_through x F S⟩

def lag (h : ℕ) : Ray := ⟨h,1,by decide⟩

theorem turn (h : ℕ) {z w : RingAtInfinity} (law : projects z w) :
    projects (forward h z) (forward h w) := by
  have shift (v : RingAtInfinity) : sectionMap (lag h) v = forward h v := by
    induction v using Germ.inductionOn with
    | _ f =>
      change value (fun n ↦ f (mark (lag h) n)) = value (fun n ↦ f (n+h))
      simp [lag,mark,add_comm]
  simpa only [shift] using naturality (lag h) law

theorem gate_action (g : Stream) {M : ℕ} (m : 0 < M)
    (clock : ∀ a b, a ≡ b [MOD M] → g a = g b)
    {z w : RingAtInfinity} (law : projects z w) :
    projects (value g * z) (value g * w) := by
  obtain ⟨F,S,N,n,p,rfl,rfl⟩ := law
  refine ⟨fun t v ↦ g t * F t v,S,M*N,Nat.mul_pos m n,?_,rfl,?_⟩
  · intro a b phase v u read
    exact congrArg₂ (· * ·) (clock a b (phase.of_dvd (dvd_mul_right _ _)))
      (p a b (phase.of_dvd (dvd_mul_left _ _)) v u read)
  · change _ = value (fun t ↦ g t * response F S t (sample t))
    apply congrArg value
    funext t
    simp only [response,mul_add,Finset.mul_sum,← mul_sub]
    congr 1
    exact Finset.sum_congr rfl (fun i _ ↦ by ring)

/-- One positive slope cannot identify two different views, even
when the carry changes the little section's lag. -/
theorem chart_pair (r M : ℕ) (m : 0 < M) :
    projects (value (cut r M jointAt)) 0 := by
  let x : Ray := ⟨r,M,m⟩
  change projects (sectionMap x (value jointAt)) 0
  rw [wired,lower_value]
  have off (i : Ray) : view (reindex x i) = sectionMap x (view i) := by
    change _ = value (fun n ↦ sample (mark x n) i)
    apply congrArg value
    funext n
    simp [sample,composite]
  have apart : reindex x (lag 0) ≠ reindex x (lag 2) :=
    (separate_labels x).ne (by decide)
  have law := loses _ _ apart
  rw [off,off,← map_mul] at law
  have base : view (lag 0) = lowerRow := by
    simp [view,lowerRow,sample,mark,lag]
  have upper : view (lag 2) = forward 2 lowerRow := by
    change _ = value (fun n ↦ speaker (n+2))
    simp [view,sample,mark,lag,add_comm]
  rwa [base,upper] at law

/-- One input. Read the value, apply +2 internally, then compare
projecting before and after the mixed contraction. -/
theorem on_rotor :
    projects (value lower) (value lower) ∧
    projects (forward 2 (value lower)) (forward 2 (value lower)) ∧
    projects (value jointAt) 0 := by
  have live : projects (value lower) (value lower) := by
    rw [lower_value]
    have source : view (lag 0) = lowerRow := by
      simp [view,lowerRow,sample,mark,lag]
    rw [← source]
    exact keeps _
  refine ⟨live,turn 2 live,?_⟩
  have port : cut 0 1 jointAt = jointAt := by funext n; simp [cut]
  rw [← port]
  exact chart_pair 0 1 (by decide)

end
end Core.RayTransport
