import Core.RotorInput

/-!
# Isolating one affine view of the rotor against a finite family

After a sufficiently late single firing one can preserve the requested
clock and relaunch that one view in isolation. Identical labels share a bit. The depth and the finite family are
chosen before asking for the relaunch. No simultaneous firing is used.
-/

namespace Core.RayIsolation

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm

noncomputable section

structure Ray where
  r : ℕ
  m : ℕ
  pos : 0 < m
  deriving DecidableEq

def mark (i : Ray) (n : ℕ) := i.r + i.m*n

def distinct (i j : Ray) := i.r*j.m ≠ j.r*i.m

def sample (n : ℕ) (i : Ray) : Bit := speaker (mark i n)

def alone (i : Ray) : Ray → Bit := fun j ↦ if j = i then 1 else 0

theorem rising (i : Ray) (n : ℕ) : n ≤ mark i n :=
  (Nat.le_mul_of_pos_left _ i.pos).trans (Nat.le_add_left _ _)

theorem advance_mark (i : Ray) (n d : ℕ) :
    mark i (n+d) = mark i n + i.m*d := by
  simp [mark,mul_add,add_assoc]

/-- Beyond a fixed cross-product bound no extra view can contain
the whole prime from the selected view as a factor. -/
theorem separate (i j : Ray) (different : distinct i j) (n : ℕ)
    (large : i.r*j.m < n) (other : j.r*i.m < n)
    (live : (mark i n).Prime) : (mark i n).Coprime (mark j n) := by
  apply live.coprime_iff_not_dvd.mpr
  intro divides
  have a : mark i n * j.m ≡ 0 [MOD mark i n] :=
    Nat.modEq_zero_iff_dvd.mpr (dvd_mul_right _ _)
  have b : mark j n * i.m ≡ 0 [MOD mark i n] :=
    Nat.modEq_zero_iff_dvd.mpr (dvd_mul_of_dvd_left divides _)
  have both := a.trans b.symm
  rw [show mark i n * j.m = i.r*j.m + i.m*j.m*n by unfold mark; ring,
      show mark j n * i.m = j.r*i.m + i.m*j.m*n by unfold mark; ring] at both
  exact different ((Nat.ModEq.add_right_cancel (Nat.ModEq.refl _) both).eq_of_lt_of_lt
    (large.trans_le (rising i n)) (other.trans_le (rising i n)))

private def stride (S : Finset Ray) (M n : ℕ) := M * ∏ j ∈ S, mark j n

private theorem stride_pos (S : Finset Ray) {M n : ℕ} (m : 0 < M) (tall : 1 < n) :
    0 < stride S M n :=
  Nat.mul_pos m (Finset.prod_pos (fun j _ ↦ by have := rising j n; omega))

private theorem dark (S : Finset Ray) {M n t : ℕ} (m : 0 < M) (tall : 1 < n)
    (pos : 0 < t) {j : Ray} (mem : j ∈ S) :
    sample (n + stride S M n*t) j = 0 := by
  have step := stride_pos S m tall
  have lo := rising j n
  have old : mark j n ∣ stride S M n :=
    dvd_mul_of_dvd_right (Finset.dvd_prod_of_mem (fun k ↦ mark k n) mem) M
  have later : mark j n ∣ mark j (n + stride S M n*t) := by
    rw [advance_mark]
    exact dvd_add (dvd_refl _) (dvd_mul_of_dvd_right (dvd_mul_of_dvd_left old _) _)
  have higher : mark j n < mark j (n + stride S M n*t) := by
    rw [advance_mark]
    exact Nat.lt_add_of_pos_right (Nat.mul_pos j.pos (Nat.mul_pos step pos))
  exact if_neg (Nat.not_prime_of_dvd_of_lt later (by omega) higher)

theorem all_dark (S : Finset Ray) {M : ℕ} (m : 0 < M) (n B : ℕ) :
    ∃ u, B < u ∧ u ≡ n [MOD M] ∧ ∀ j ∈ S, sample u j = 0 := by
  let k := n+M*(B+2)
  have top : B+2 ≤ k := (Nat.le_mul_of_pos_left _ m).trans (Nat.le_add_left _ _)
  refine ⟨k+stride S M k*1,by omega,?_,fun _ hj ↦ dark S m (by omega) (by decide) hj⟩
  have lift : M ∣ stride S M k := dvd_mul_right _ _
  have old : k ≡ n [MOD M] := by simp [k,Nat.ModEq]
  exact (show k + stride S M k*1 ≡ k [MOD M] by
    simpa using (Nat.modEq_zero_iff_dvd.mpr lift).add_left k).trans old

/-- The input n may already light several rays. First keep its clock,
then realize the chosen ray by itself beyond an independent cutoff. -/
theorem one_lit (i : Ray) (S : Finset Ray) (sep : ∀ j ∈ S, distinct i j)
    {M : ℕ} (m : 0 < M) :
    ∃ K : ℕ, ∀ n > K, sample n i = 1 → ∀ B : ℕ,
      ∃ u, B < u ∧ u ≡ n [MOD M] ∧ sample u i = 1 ∧ ∀ j ∈ S, sample u j = 0 := by
  refine ⟨1+i.m*M+S.sup (fun j ↦ i.r*j.m + j.r*i.m),?_⟩
  intro n big bit B
  have live : Nat.Prime (mark i n) := by
    by_contra off
    simp [sample,speaker,off] at bit
  let D := stride S M n
  have d : 0 < D := stride_pos S m (by omega)
  have coarse : (mark i n).Coprime (i.m*M) :=
    Nat.coprime_of_lt_prime (Nat.mul_pos i.pos m).ne'
      (lt_of_lt_of_le (by omega : i.m*M < n) (rising i n)) live
  have rest : (mark i n).Coprime (∏ j ∈ S, mark j n) := by
    apply Nat.Coprime.prod_right
    intro j hj
    have bound := Finset.le_sup (f := fun x : Ray ↦ i.r*x.m + x.r*i.m) hj
    exact separate i j (sep j hj) n (by omega) (by omega) live
  have valid : (mark i n).Coprime (i.m*D) := by
    unfold D stride
    rw [← mul_assoc]
    exact coarse.mul_right rest
  obtain ⟨p,tall,prime,hit⟩ := Nat.forall_exists_prime_gt_and_modEq
    (mark i n + i.m*D*(B+1)) (Nat.mul_pos i.pos d).ne' valid
  have gap : i.m*D ∣ p-mark i n :=
    (Nat.modEq_iff_dvd' (by omega : mark i n ≤ p)).mp hit.symm
  obtain ⟨t,split⟩ := gap
  have after := Nat.lt_of_mul_lt_mul_left (by omega : i.m*D*(B+1) < i.m*D*t)
  have label : mark i (n+D*t) = p := by rw [advance_mark,← mul_assoc]; omega
  have shifted : M ∣ D*t := dvd_mul_of_dvd_left (dvd_mul_right M _) _
  have past := Nat.le_mul_of_pos_left t d
  refine ⟨n+D*t,by omega,?_,by simp [sample,label,speaker,prime],?_⟩
  · simpa using (Nat.modEq_zero_iff_dvd.mpr shifted).add_left n
  · exact fun j hj ↦ dark S m (by omega) (by omega) hj

/-- A proportional but different view cannot fire together with a
sufficiently late live view. If two prime labels coincide at two
different slopes then their intercepts already exceed the time. -/
theorem parallel_dark (i j : Ray) (ne : j ≠ i) (col : ¬ distinct i j)
    (n : ℕ) (big : i.m + j.m < n) (live : sample n i = 1) : sample n j = 0 := by
  have prime : (mark i n).Prime := by
    by_contra silent
    simp [sample,speaker,silent] at live
  have eq : mark i n * j.m = mark j n * i.m := by
    have cross : i.r*j.m = j.r*i.m := not_not.mp col
    unfold mark
    rw [add_mul,add_mul,cross]
    ring
  have cop : (mark i n).Coprime i.m :=
    Nat.coprime_of_lt_prime i.pos.ne' (lt_of_lt_of_le (by omega : i.m < n) (rising i n)) prime
  have div : mark i n ∣ mark j n :=
    cop.dvd_of_dvd_mul_right (by rw [← eq]; exact dvd_mul_right _ _)
  apply if_neg
  intro both
  have same := (Nat.prime_dvd_prime_iff_eq prime both).mp div
  rw [same] at eq
  have slopes := Nat.eq_of_mul_eq_mul_left both.pos eq
  have starts : j.r = i.r := by unfold mark at same; rw [slopes] at same; omega
  exact ne (by cases i; cases j; simp_all)

/-- No arithmetic independence assumption on a family. Repeated
charts are represented by the same label. A different proportional
chart is eventually dark when the selected chart fires. -/
theorem isolate (i : Ray) (S : Finset Ray) {M : ℕ} (m : 0 < M) :
    ∃ K : ℕ, ∀ n > K, sample n i = 1 → ∀ B : ℕ,
      ∃ u, B < u ∧ u ≡ n [MOD M] ∧ ∀ j ∈ S, sample u j = alone i j := by
  classical
  obtain ⟨K,h⟩ := one_lit i (S.filter (distinct i)) (fun j hj ↦
    (Finset.mem_filter.mp hj).2) m
  refine ⟨K,?_⟩
  intro n late active B
  obtain ⟨u,tall,phase,yes,no⟩ := h n late active (B + i.m + S.sup Ray.m)
  refine ⟨u,by omega,phase,?_⟩
  intro j hj
  by_cases same : j = i
  · simpa [alone,same] using yes
  rw [alone,if_neg same]
  by_cases sep : distinct i j
  · exact no j (Finset.mem_filter.mpr ⟨hj,sep⟩)
  have bound := Finset.le_sup (f := Ray.m) hj
  exact parallel_dark i j same sep u (by omega) yes

end
end Core.RayIsolation
