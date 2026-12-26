import Core.RayTransport

/-!
# Fixed affine labels, growing local precision

Depth is chosen anew at each physical row. A single active label can
still be replayed by itself arbitrarily late if there is even one local
phase cylinder whose conductor is coprime to that label. This statement
uses the actual source and has no uniform bound on the conductor.
-/

namespace Core.RowCylinder

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.RayIsolation Core.RayProjection
open Finset

noncomputable section

private theorem relight (i : Ray) (S : Finset Ray)
    (apart : ∀ j ∈ S, distinct i j) {M : ℕ} (pos : 0 < M)
    {n : ℕ} (above : 1 < n) (high : i.m < n)
    (diff : ∀ j ∈ S, i.r*j.m < n ∧ j.r*i.m < n)
    (on : sample n i = 1) (clear : (mark i n).Coprime M) (B : ℕ) :
    ∃ u, B < u ∧ u ≡ n [MOD M] ∧ sample u i = 1 ∧ ∀ j ∈ S, sample u j = 0 := by
  have live : Nat.Prime (mark i n) := by
    by_contra off
    simp [sample,speaker,off] at on
  let D := M * ∏ j ∈ S, mark j n
  have d : 0 < D :=
    Nat.mul_pos pos (Finset.prod_pos fun j _ ↦ by have := rising j n;omega)
  have coarse : (mark i n).Coprime i.m :=
    Nat.coprime_of_lt_prime i.pos.ne' (high.trans_le (rising i n)) live
  have rest : (mark i n).Coprime (∏ j ∈ S, mark j n) :=
    Nat.Coprime.prod_right (fun j hj ↦ separate i j (apart j hj) n
      (diff j hj).1 (diff j hj).2 live)
  have unit : (mark i n).Coprime (i.m*D) := coarse.mul_right (clear.mul_right rest)
  obtain ⟨p,past,prime,matchP⟩ := Nat.forall_exists_prime_gt_and_modEq
    (mark i n+i.m*D*(B+1)) (Nat.mul_pos i.pos d).ne' unit
  have gap : i.m*D ∣ p-mark i n :=
    (Nat.modEq_iff_dvd' (by omega : mark i n ≤ p)).mp matchP.symm
  obtain ⟨t,split⟩ := gap
  have after := Nat.lt_of_mul_lt_mul_left (by omega : i.m*D*(B+1) < i.m*D*t)
  have label : mark i (n+D*t) = p := by rw [advance_mark,← mul_assoc]; omega
  have shifted : M ∣ D*t := dvd_mul_of_dvd_left (dvd_mul_right M _) _
  have later := Nat.le_mul_of_pos_left t d
  refine ⟨n+D*t,by omega,?_,by simp [sample,label,speaker,prime],?_⟩
  · simpa using (Nat.modEq_zero_iff_dvd.mpr shifted).add_left n
  intro j hj
  have factor : mark j n ∣ D := dvd_mul_of_dvd_right
    (Finset.dvd_prod_of_mem (fun r ↦ mark r n) hj) M
  have div : mark j n ∣ mark j (n+D*t) := by
    rw [advance_mark]
    exact dvd_add (dvd_refl _) (dvd_mul_of_dvd_right (dvd_mul_of_dvd_left factor _) _)
  have big : mark j n < mark j (n+D*t) := by
    rw [advance_mark]
    exact Nat.lt_add_of_pos_right (Nat.mul_pos j.pos (Nat.mul_pos d (by omega)))
  have := rising j n
  exact if_neg (Nat.not_prime_of_dvd_of_lt div (by omega) big)

/-- The threshold is chosen before knowing M. Only the conductor of
the row requested now has to be prime to the selected value. -/
theorem mobile (i : Ray) (S : Finset Ray) :
    ∃ K : ℕ, ∀ n > K, sample n i = 1 → ∀ M : ℕ, 0 < M →
      (mark i n).Coprime M → ∀ B : ℕ, ∃ u, B < u ∧
      u ≡ n [MOD M] ∧ ∀ j ∈ S, sample u j = alone i j := by
  classical
  refine ⟨1+i.m+S.sup (fun j ↦ i.r*j.m+j.r*i.m),?_⟩
  intro n late on M pos clear B
  let T := S.filter (distinct i)
  have split : ∀ j ∈ T, distinct i j := fun j hj ↦ (Finset.mem_filter.mp hj).2
  have bound (j : Ray) (hj : j ∈ T) : i.r*j.m < n ∧ j.r*i.m < n := by
    have lim := Finset.le_sup (f := fun r : Ray ↦ i.r*r.m+r.r*i.m) (Finset.mem_filter.mp hj).1
    omega
  obtain ⟨u,time,phase,yes,no⟩ := relight i T split pos (by omega) (by omega)
    bound on clear (B+i.m+S.sup Ray.m)
  refine ⟨u,by omega,phase,?_⟩
  intro j hj
  by_cases same : j = i
  · simpa [same,alone] using yes
  rw [alone,if_neg same]
  by_cases diff : distinct i j
  · exact no j (Finset.mem_filter.mpr ⟨hj,diff⟩)
  have hi := Finset.le_sup (f := Ray.m) hj
  exact parallel_dark i j same diff u (by omega) yes

/-- This is an exact obstruction to *replaying the chosen singleton*.
Divisibility by this label pins any later copy to a proper multiple.
It is not a theorem that a nonreplayable row has a joint firing. -/
theorem lockout (i : Ray) {n M : ℕ} (on : sample n i = 1)
    (pin : mark i n ∣ M) {u : ℕ} (late : n < u) (same : u ≡ n [MOD M]) :
    sample u i = 0 := by
  have live : (mark i n).Prime := by
    by_contra off
    simp [sample,speaker,off] at on
  have div := (Nat.modEq_iff_dvd' late.le).mp same.symm
  have frozen : mark i n ∣ mark i u := by
    rw [show u=n+(u-n) by omega,advance_mark]
    exact dvd_add (dvd_refl _) (dvd_mul_of_dvd_right (pin.trans div) _)
  have grow : mark i n < mark i u := Nat.add_lt_add_left (Nat.mul_lt_mul_of_pos_left late i.pos) _
  exact if_neg (Nat.not_prime_of_dvd_of_lt frozen live.one_lt grow)

theorem exact_turn (i : Ray) (S : Finset Ray) (has : i ∈ S) :
    ∃ K : ℕ, ∀ n > K, sample n i = 1 → ∀ M : ℕ, 0 < M →
    ((∀ B : ℕ, ∃ u, B < u ∧ u ≡ n [MOD M] ∧ ∀ j ∈ S, sample u j = alone i j) ↔
      ¬ mark i n ∣ M) := by
  obtain ⟨K,again⟩ := mobile i S
  refine ⟨K,?_⟩
  intro n past on M pos
  constructor
  · intro cycle hit
    obtain ⟨u,tall,phase,arms⟩ := cycle n
    have no := lockout i on hit tall phase
    have yes := arms i has
    simp [alone,no] at yes
  · intro free
    have p : (mark i n).Prime := by
      by_contra off
      simp [sample,speaker,off] at on
    exact again n past on M pos (p.coprime_iff_not_dvd.mpr free)

/-- Support means the finite affine family really is fixed. The learned
phase of the truth table is allowed to change without any fixed ceiling. -/
def supported (F : Rule) (S : Finset Ray) : Prop :=
  ∀ n, ∀ v w : Ray → Bit, (∀ i ∈ S, v i = w i) → F n v = F n w

def cylinder (F : Rule) (n M : ℕ) : Prop :=
  ∀ u ≥ n, u ≡ n [MOD M] → ∀ v, F u v = F n v

/-- No one cylinder needs to avoid all possible primes. At an actual
firing only one label at a time has to be free for this argument. -/
def clearAt (F : Rule) (i : Ray) (n : ℕ) : Prop :=
  ∃ M > 0, cylinder F n M ∧ (sample n i = 1 → (mark i n).Coprime M)

def adaptive (F : Rule) (S : Finset Ray) : Prop :=
  supported F S ∧ ∀ i, ∃ B : ℕ, ∀ n > B, clearAt F i n

/-- No common rate of refinement and no uniform conductor. -/
def tower (F : Rule) (S : Finset Ray) (q : ℕ) : Prop :=
  supported F S ∧ ∃ B, ∀ n > B, ∃ e : ℕ, cylinder F n (q^e)

variable {F G : Rule} {S T : Finset Ray}

theorem from_tower {q : ℕ} (one : 0 < q) (p : tower F S q) : adaptive F S := by
  obtain ⟨locality,B,live⟩ := p
  refine ⟨locality,fun i ↦ ⟨B+q,?_⟩⟩
  intro n late
  obtain ⟨e,lock⟩ := live n (by omega)
  refine ⟨q^e,pow_pos one _,lock,?_⟩
  intro on
  have prime : (mark i n).Prime := by
    by_contra off
    simp [sample,speaker,off] at on
  exact (Nat.coprime_of_lt_prime one.ne'
    (lt_of_lt_of_le (by omega : q < n) (rising i n)) prime).pow_right e

/-- A finite collection of independently changing precision settings
uses the common product, with no bound on the rate of growth. -/
theorem difference (p : adaptive F S) (q : adaptive G T) :
    adaptive (F-G) (S ∪ T) := by
  constructor
  · intro n v w agree
    exact congrArg₂ (· - ·) (p.1 n v w (fun i h ↦ agree i (Finset.mem_union_left _ h)))
      (q.1 n v w (fun i h ↦ agree i (Finset.mem_union_right _ h)))
  intro i
  obtain ⟨B,left⟩ := p.2 i
  obtain ⟨D,right⟩ := q.2 i
  refine ⟨B+D,?_⟩
  intro n late
  obtain ⟨M,pos,x,u⟩ := left n (by omega)
  obtain ⟨N,ok,y,v⟩ := right n (by omega)
  refine ⟨M*N,Nat.mul_pos pos ok,?_,fun live ↦ (u live).mul_right (v live)⟩
  intro t past phase w
  exact congrArg₂ (· - ·) (x t past (phase.of_dvd (dvd_mul_right _ _)) w)
    (y t past (phase.of_dvd (dvd_mul_left _ _)) w)

/-- Silence on the actual word forces silence of the zero section and
of each requested singleton row beyond a device-specific cutoff. -/
theorem controls (panel : adaptive F S) (silent : actual F = 0) :
    (∃ B : ℕ, ∀ n > B, F n 0 = 0) ∧
    ∀ i, ∃ K : ℕ, ∀ n > K, sample n i = 1 → F n (alone i) = 0 := by
  obtain ⟨B,gone⟩ := (equal _ 0).mp silent
  constructor
  · let test : Ray := ⟨0,1,by decide⟩
    obtain ⟨K,free⟩ := panel.2 test
    refine ⟨K,?_⟩
    intro n late
    obtain ⟨M,pos,phase,_⟩ := free n late
    obtain ⟨u,tall,keep,off⟩ := all_dark S pos n (n+B)
    have blank : F u (sample u) = F u 0 := panel.1 u _ _ off
    exact (phase u (by omega) keep 0).symm.trans
      (blank.symm.trans (gone u (by omega)))
  intro i
  obtain ⟨K,free⟩ := panel.2 i
  obtain ⟨D,again⟩ := mobile i S
  refine ⟨K+D,?_⟩
  intro n late on
  obtain ⟨M,pos,phase,ok⟩ := free n (by omega)
  obtain ⟨u,tall,keep,lit⟩ := again n (by omega) on M pos (ok on) (n+B)
  have singleton : F u (sample u) = F u (alone i) := panel.1 u _ _ lit
  exact (phase u (by omega) keep (alone i)).symm.trans
    (singleton.symm.trans (gone u (by omega)))

theorem projects_dark (panel : adaptive F S) (silent : actual F = 0) : first F S = 0 := by
  obtain ⟨⟨B,blank⟩,each⟩ := controls panel silent
  choose K known using each
  apply (equal _ 0).mpr
  refine ⟨B+S.sup K+1,?_⟩
  intro n past
  change response F S n (sample n) = 0
  rw [response,blank n (by omega),zero_add]
  apply Finset.sum_eq_zero
  intro i hi
  have cut := Finset.le_sup (f := K) hi
  by_cases on : sample n i = 1
  · rw [known i n (by omega) on,sub_zero,mul_zero]
  have off : sample n i = 0 := ((by decide : ∀ b : Bit, b = 1 ∨ b = 0) _).resolve_left on
  rw [off,zero_mul]

theorem padded (p : supported F S) (inc : S ⊆ T) : first F S = first F T := by
  apply congrArg value
  funext n
  rw [response,response]
  congr 1
  apply Finset.sum_subset inc
  intro i _ stray
  have dark : F n (alone i) = F n 0 := by
    apply p
    intro j hj
    have ne : j ≠ i := fun eq ↦ stray (eq ▸ hj)
    simp [alone,ne]
  rw [dark,sub_self,mul_zero]

/-- Even a nonlinear mask with no global depth can be erased to
first order in a presentation-independent way under the local rule. -/
theorem adaptive_descent (p : adaptive F S) (q : adaptive G T)
    (agree : actual F = actual G) : first F S = first G T := by
  have silent : actual (F-G) = 0 := sub_eq_zero.mpr agree
  have law := projects_dark (difference p q) silent
  rw [subtractive] at law
  rw [padded p.1 (Finset.subset_union_left (s₂ := T)),padded q.1 (Finset.subset_union_right (s₁ := S))]
  exact sub_eq_zero.mp law

/-- If an actual identity fails the response test at late orders,
some ray forces the use of its own prime at all available depths there. -/
theorem needs_mark (ports : supported F S) (dead : actual F = 0) (seen : first F S ≠ 0) :
    ∃ i, ∀ B : ℕ, ∃ n > B, ¬ clearAt F i n := by
  by_contra! across
  exact seen (projects_dark ⟨ports,across⟩ dead)

/-- If a row actually fired and every stabilizing clock must contain
its prime, the singleton test cannot be repeated on that phase. Favor
this formulation over the modulus returned by a particular program,
which may contain a removable factor. -/
theorem essential (i : Ray) (n : ℕ) (localClock : ∃ M > 0, cylinder F n M) :
    ¬clearAt F i n ↔
      sample n i = 1 ∧ ∀ M > 0, cylinder F n M → mark i n ∣ M := by
  constructor
  · intro closed
    have live : sample n i = 1 := by
      by_contra off
      obtain ⟨M,room,pulse⟩ := localClock
      exact closed ⟨M,room,pulse,fun h ↦ (off h).elim⟩
    refine ⟨live,?_⟩
    intro M pos phase
    by_contra avoids
    have prime : (mark i n).Prime := by
      by_contra dark
      simp [sample,speaker,dark] at live
    exact closed ⟨M,pos,phase,fun _ ↦ prime.coprime_iff_not_dvd.mpr avoids⟩
  · rintro ⟨on,locked⟩ ⟨M,pos,phase,free⟩
    have p : (mark i n).Prime := by
      by_contra dark
      simp [sample,speaker,dark] at on
    exact (p.coprime_iff_not_dvd.mp (free on)) (locked M pos phase)

theorem own_prime_needed (ports : supported F S)
    (clocks : ∃ K : ℕ, ∀ n > K, ∃ M > 0, cylinder F n M)
    (dead : actual F = 0) (seen : first F S ≠ 0) :
    ∃ i, ∀ B : ℕ, ∃ n > B, sample n i = 1 ∧
      ∀ M > 0, cylinder F n M → mark i n ∣ M := by
  obtain ⟨K,on⟩ := clocks
  obtain ⟨i,free⟩ := needs_mark ports dead seen
  refine ⟨i,?_⟩
  intro B
  obtain ⟨n,late,lock⟩ := free (B+K)
  exact ⟨n,by omega,(essential i n (on n (by omega))).mp lock⟩

/-- A fixed prime may be read at row-dependent precision, including
at directions needing arbitrarily many digits. Carrying two different
bases through the comparison still does not restore multiplication. -/
theorem towers {p q : ℕ} (m : 0 < p) (n : 0 < q)
    (a : tower F S p) (b : tower G T q) (same : actual F = actual G) :
    first F S = first G T :=
  adaptive_descent (from_tower m a) (from_tower n b) same

/-- Fixed width is a specialization of a cylinder of depth one. -/
theorem clock_to_tower {M : ℕ} (p : sees F S M) : tower F S M := by
  refine ⟨fun n v w same ↦ p n n (Nat.ModEq.refl _) v w same,0,?_⟩
  intro n _
  refine ⟨1,?_⟩
  rw [pow_one]
  intro u _ phase v
  exact p u n phase v v (fun _ _ ↦ rfl)

/-- Even a fresh exponent on each row cannot reconstruct a living
+2 signal as a single-arm response in one tower. This is an iff on
the actual germ. The premise of survival remains open. -/
theorem tower_no_alias (i j : Ray) (ne : i ≠ j) :
    (∃ F S q, 0 < q ∧ tower F S q ∧ first F S = view i * view j) ↔
      view i * view j = 0 := by
  let pair : Rule := fun _ v ↦ v i * v j
  have bare : sees pair {i,j} 1 := by
    intro _ _ _ _ _ agree
    exact congrArg₂ (· * ·) (agree i (by simp)) (agree j (by simp))
  have drop : first pair {i,j} = 0 :=
    unique (z := view i * view j) ⟨pair,{i,j},1,by decide,bare,rfl,rfl⟩ (loses i j ne)
  constructor
  · rintro ⟨F,S,q,pos,t,back⟩
    have closed : tower (response F S) S q := by
      constructor
      · intro n v w agree
        rw [response,response]
        congr 1
        exact sum_congr rfl fun k hk ↦ by rw [agree k hk]
      obtain ⟨D,posD⟩ := t.2
      refine ⟨D,?_⟩
      intro n late
      obtain ⟨d,phase⟩ := posD n late
      refine ⟨d,?_⟩
      intro u lo same v
      have gate := phase u lo same
      rw [response,response,gate 0]
      congr 1
      exact sum_congr rfl fun k _ ↦ by rw [gate]
    have match_rule : actual (response F S) = actual pair := back
    have inherited := towers pos (by decide : 0 < 1) closed (clock_to_tower bare) match_rule
    rw [twice,back,drop] at inherited
    exact inherited
  · intro gone
    exact ⟨pair,{i,j},1,by decide,clock_to_tower bare,drop.trans gone.symm⟩

end
end Core.RowCylinder
