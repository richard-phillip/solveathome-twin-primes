import Core.SharedEdge

/-!
# Orientation without choosing a sign in advance

Only the angular value at reciprocal clock angles is inspected.
Absence of the closed central third on one divisibility tail yields
a signed ordinary value. On marked input the only negative one is −1.
-/
namespace Core.PhaseLock

open Core.ForwardPhase Core.AngularLimits Core.MixedClock
open Core.PrimePowerSubdivision Core.DualOffset Filter Topology

def clear (x : Branch) (M : ℕ) : Prop :=
  3*x.val M < M ∨ 2*M < 3*x.val M

/-- Every sufficiently refined reciprocal angle avoids the central arc.
No arm supplies a choice of direction. -/
def gap (x : Branch) : Prop := ∀ᶠ M in clocks, clear x M

def physical (x : Branch) (n : ℕ) : Prop := ∀ M > 0, x.val M = n % M

def negative (x : Branch) (h : ℕ) : Prop := ∀ M > 0, M ∣ x.val M + h

/-- No physical value presently selected. These are the two possible
signed readings indicated by the conductor M. -/
def pinned (x : Branch) (M a b : ℕ) : Prop :=
  x.val M + a ≡ b [MOD M]

private theorem projectPin (x : Branch) (M L a b : ℕ) (hm : 0 < M) (hl : 0 < L)
    (d : M ∣ L) (tag : pinned x L a b) : pinned x M a b := by
  have row : x.val L ≡ x.val M [MOD M] :=
    (x.reduce M L hm hl d).trans (Nat.mod_eq_of_lt (x.lt _ hm)).symm
  exact (row.symm.add_right a).trans (Nat.ModEq.of_dvd d tag)

/-- Two lifts on the same outer third carry the same signed origin.
Crossing to the opposite edge in a single doubling is forbidden. -/
theorem edgeStep (x : Branch) (M : ℕ) (pos : 0 < M)
    (now : clear x M) (later : clear x (M*2)) :
    (3*x.val M < M ∧ 3*x.val (M*2) < M*2 ∧ x.val (M*2) = x.val M) ∨
    (2*M < 3*x.val M ∧ 2*(M*2) < 3*x.val (M*2) ∧
       M*2 - x.val (M*2) = M - x.val M) := by
  have hi := x.lt M pos
  have hi' := x.lt (M*2) (by omega)
  have law := x.reduce M (M*2) pos (by omega) (dvd_mul_right _ _)
  have flip : x.val (M*2) = x.val M ∨ x.val (M*2) = x.val M + M := by
    have cap : x.val (M*2) / M < 2 := (Nat.div_lt_iff_lt_mul pos).mpr (by omega)
    have carry := Nat.mod_add_div (x.val (M*2)) M
    rw [law] at carry
    interval_cases k : x.val (M*2)/M <;> simp at carry <;> omega
  unfold clear at now later
  omega

private theorem fixedPanel (x : Branch) (N : ℕ) (_pos : 0 < N)
    (ok : ∀ M > 0, N ∣ M → clear x M) (L : ℕ) (lt : 0 < L) (req : N ∣ L) :
    ∃ a b : ℕ, ∀ k, pinned x (L*2^k) a b := by
  have st (k : ℕ) := edgeStep x (L*2^k) (by positivity)
    (ok _ (by positivity) (req.trans (dvd_mul_right _ _)))
    (ok _ (by positivity) ((req.trans (dvd_mul_right _ _)).trans (dvd_mul_right _ _)))
  rcases ok L lt req with lo | hi
  · have all (k : ℕ) : x.val (L*2^k) = x.val L := by
      induction k with
      | zero => simp
      | succ k ih =>
        have small : 3*x.val (L*2^k) < L*2^k := by
          rw [ih]
          exact lo.trans_le (Nat.le_mul_of_pos_right _ (by positivity))
        rw [pow_succ,←Nat.mul_assoc]
        exact ((st k).resolve_right (fun u => by omega)).2.2.trans ih
    refine ⟨0,x.val L,fun k => ?_⟩
    unfold pinned
    rw [all,add_zero]
  · have all (k : ℕ) : L*2^k - x.val (L*2^k) = L - x.val L := by
      induction k with
      | zero => simp
      | succ k ih =>
        have lim := Nat.le_mul_of_pos_right L (by positivity : 0 < (2:ℕ)^k)
        have bound := x.lt (L*2^k) (by positivity)
        have start := x.lt L lt
        rw [pow_succ,←Nat.mul_assoc]
        exact ((st k).resolve_left (fun u => by omega)).2.2.trans ih
    refine ⟨L-x.val L,0,fun k => ?_⟩
    apply Nat.modEq_zero_iff_dvd.mpr
    rw [←all, Nat.add_sub_of_le (x.lt _ (by positivity)).le]

private theorem constantCost (x : Branch) (N : ℕ) (pos : 0 < N)
    (ok : ∀ M > 0, N ∣ M → clear x M) :
    ∃ a b : ℕ, ∀ M > 0, pinned x M a b := by
  obtain ⟨a,b,spine⟩ := fixedPanel x N pos ok N pos (dvd_refl _)
  refine ⟨a,b,?_⟩
  intro D pd
  obtain ⟨s,t,other⟩ := fixedPanel x N pos ok (D*N) (Nat.mul_pos pd pos) (dvd_mul_left _ _)
  let k := a+b+s+t+1
  have size : a+b+s+t < N*2^k := lt_of_le_of_lt (by dsimp [k];omega)
    ((Nat.lt_pow_self (by decide)).trans_le (Nat.le_mul_of_pos_left _ pos))
  have high : 0 < N*2^k := by positivity
  have high' : 0 < D*N*2^k := by positivity
  have d : N*2^k ∣ D*N*2^k := by rw [Nat.mul_assoc]; exact dvd_mul_left _ _
  have h := projectPin x _ _ s t high high' d (other k)
  have tag : b+s ≡ t+a [MOD N*2^k] := by
    have eq : x.val (N*2^k)+a+s ≡ x.val (N*2^k)+s+a [MOD N*2^k] := by
      rw [Nat.add_right_comm]
    exact ((Nat.ModEq.add_right s (spine k)).symm.trans eq).trans
      (Nat.ModEq.add_right a h)
  unfold Nat.ModEq at tag
  rw [Nat.mod_eq_of_lt (by omega : b+s < N*2^k),Nat.mod_eq_of_lt
    (by omega : t+a < N*2^k)] at tag
  have down := projectPin x D _ s t pd high'
    ((dvd_mul_right D N).trans (dvd_mul_right _ _)) (other k)
  apply Nat.ModEq.add_right_cancel' s
  rw [Nat.add_right_comm,tag]
  exact Nat.ModEq.add_right a down

theorem signedLock (x : Branch) :
    gap x ↔ (∃ n, physical x n) ∨ (∃ h > 0, negative x h) := by
  constructor
  · intro h
    obtain ⟨N,pos,ok⟩ := onClocks.mp h
    obtain ⟨a,b,law⟩ := constantCost x N pos ok
    by_cases order : a ≤ b
    · left
      refine ⟨b-a,?_⟩
      intro M hm
      have eq := law M hm
      unfold pinned at eq
      have he := Nat.ModEq.add_right_cancel' a
        (show x.val M+a ≡ b-a+a [MOD M] by rw [Nat.sub_add_cancel order];exact eq)
      exact (Nat.mod_eq_of_lt (x.lt _ hm)).symm.trans he
    · right
      refine ⟨a-b,by omega,?_⟩
      intro M hm
      have eq := law M hm
      unfold pinned at eq
      apply Nat.modEq_zero_iff_dvd.mp
      apply Nat.ModEq.add_right_cancel' b
      rwa [zero_add,add_assoc,Nat.sub_add_cancel (by omega : b ≤ a)]
  · rintro (⟨n,ordinary⟩ | ⟨h,ph,reverse⟩)
    · refine onClocks.mpr ⟨3*n+1,by omega,?_⟩
      intro M hm d
      have big := Nat.le_of_dvd hm d
      exact Or.inl (by rw [ordinary M hm,Nat.mod_eq_of_lt (by omega : n < M)]; omega)
    · refine onClocks.mpr ⟨3*h+1,by omega,?_⟩
      intro M hm d
      have big := Nat.le_of_dvd hm d
      have paid := Nat.le_of_dvd (by omega : 0 < x.val M + h) (reverse M hm)
      exact Or.inr (by omega)

theorem negativePort (x : Branch) (hx : compatiblePair x) (h : ℕ)
    (ph : 0 < h) (rev : negative x h) : h = 1 := by
  by_contra bad
  obtain ⟨p,hp,pay⟩ := Nat.exists_prime_and_dvd bad
  let k := h+p
  let M := p^(k+1)
  have pos : 0 < M := pow_pos hp.pos _
  have big : h+p < M := lt_trans (by omega : h+p < k+1) (Nat.lt_pow_self hp.one_lt)
  have hi := x.lt M pos
  have div := rev M pos
  have paid : x.val M+h=M := by
    have le := Nat.le_of_dvd (by omega : 0 < x.val M+h) div
    obtain ⟨q,eq⟩ := div
    have high : x.val M+h < 2*M := by omega
    have small : q < 2 := by
      apply (Nat.mul_lt_mul_left pos).mp
      rw [←eq,mul_comm M]
      exact high
    interval_cases q <;> simp at eq <;> omega
  have touch : p ∣ x.val M := (Nat.dvd_add_left pay).mp
    (paid.symm ▸ (dvd_pow_self p (show k+1 ≠ 0 by omega)))
  have selfRead : x.val M ≡ p [MOD M] := (hx p k hp).1.resolve_left (not_not.mpr touch)
  unfold Nat.ModEq at selfRead
  rw [Nat.mod_eq_of_lt hi,Nat.mod_eq_of_lt (by omega : p < M)] at selfRead
  omega

theorem backwardIdentity (x : Branch) (hx : compatiblePair x) (h : ℕ)
    (ph : 0 < h) (rev : negative x h) : x = backwardUnit := by
  have one := negativePort x hx h ph rev
  subst h
  have row : x.val = backwardUnit.val := by
    funext M
    by_cases pos : 0 < M
    · have mark := rev M pos
      have cap := x.lt M pos
      have exact := Nat.le_of_dvd (by omega : 0 < x.val M+1) mark
      change x.val M = M-1
      omega
    · have zero : M = 0 := by omega
      subst M
      exact x.zero
  cases x
  simp only [backwardUnit] at row ⊢
  congr

/-- The requested cutoff excludes known names at the same origin.
The persistent arc criterion is a statement on one complete branch. -/
theorem compatibleLock (x : Branch) (hx : compatiblePair x) (B : ℕ) :
    forward x B ↔ gap x ∧ x ≠ backwardUnit ∧ ∀ m ≤ B, ¬ physical x m := by
  constructor
  · intro good
    obtain ⟨n,late,rep⟩ := (forward_iff _ _).mp good
    refine ⟨(signedLock x).mpr (Or.inl ⟨n,rep⟩),?_,?_⟩
    · intro eq
      subst x
      exact backward_fails B good
    · intro m old replay
      have both : n % (n+1) = m % (n+1) :=
        (rep (n+1) (by omega)).symm.trans (replay _ (by omega))
      rw [Nat.mod_eq_of_lt (by omega : n < n+1),Nat.mod_eq_of_lt (by omega : m < n+1)] at both
      omega
  · rintro ⟨h,back,out⟩
    rcases (signedLock x).mp h with ⟨m,rep⟩ | ⟨h,ph,rev⟩
    · exact (forward_iff _ _).mpr ⟨m,lt_of_not_ge (fun old => out m old rep),rep⟩
    · exact (back (backwardIdentity x hx h ph rev)).elim

end Core.PhaseLock
