import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Prime.Basic

/-!
# Euclid, Elements 9.20 (Literal Form)

Literal section-by-section Lean 4 formalization of Euclid's proof:
"Prime numbers are more than any assigned multitude of prime numbers."

Sections follow the classical proof structure of Elements 9.20:
1. Enunciation     (`elements_9_20`)
2. Setting-out     (`assigned : Finset ℕ`, `all_prime`)
3. Construction    (`least_measured`, `add_unity`)
4. Case Split      (`Nat.Prime N` vs `¬ Nat.Prime N`)
5. Case 1 (Prime)  (`witness_when_prime`)
6. Case 2 (Comp.)  (`witness_when_composite`)
7. Conclusion      (`elements_9_20`, `infinitude_above`)
-/

namespace Euclid

namespace Elements_9_20

/--
Section 3a (Construction — Common Measure):
Given the assigned prime numbers, take the number
measured by all of them: their product `M = ∏ p ∈ assigned, p`.
-/
def least_measured
  (assigned : Finset ℕ) :
  ℕ :=
  ∏ p ∈ assigned,
    p

/--
Section 3b (Construction — Each Assigned Prime Measures `M`):
Every prime `p` in `assigned` divides `least_measured assigned`.
-/
theorem each_assigned_measures
  (assigned : Finset ℕ)
  (p : ℕ)
  (p_in : p ∈ assigned) :
  p ∣ least_measured assigned := by
  exact
    Finset.dvd_prod_of_mem
      (fun x => x)
      p_in

/--
Section 3c (Construction — Positivity of `M`):
Because every member of `assigned` is prime (hence `≥ 2 > 0`),
their product is at least `1`.
-/
theorem one_le_least_measured
  (assigned : Finset ℕ)
  (all_prime :
    ∀ p ∈ assigned,
      Nat.Prime p) :
  1 ≤ least_measured assigned := by
  apply Nat.pos_of_ne_zero
  unfold least_measured
  rw [Finset.prod_ne_zero_iff]
  intro p hp
  exact
    (all_prime p hp).ne_zero

/--
Section 3d (Construction — Add the Unit `1`):
Let the unit `1` be added to `M`, producing `N = M + 1`.
-/
def add_unity
  (assigned : Finset ℕ) :
  ℕ :=
  least_measured assigned + 1

/--
Section 3e (Bound on `N`):
Because `1 ≤ M`, we have `2 ≤ N = M + 1`.
-/
theorem two_le_add_unity
  (assigned : Finset ℕ)
  (all_prime :
    ∀ p ∈ assigned,
      Nat.Prime p) :
  2 ≤ add_unity assigned := by
  have hm :
    1 ≤ least_measured assigned :=
    one_le_least_measured
      assigned
      all_prime
  unfold add_unity
  omega

/--
Core Contradiction (Shared by Case 1 & Case 2):
No number `q` that divides `M + 1` and belongs to `assigned`
can be prime, for then `q` would measure both `M + 1` and `M`,
and therefore measure their difference, the unit `1`.
-/
theorem prime_divisor_not_assigned
  (assigned : Finset ℕ)
  (q : ℕ)
  (q_prime : Nat.Prime q)
  (q_dvd_N : q ∣ add_unity assigned) :
  q ∉ assigned := by
  intro q_in
  have q_dvd_M :
    q ∣ least_measured assigned :=
    each_assigned_measures
      assigned
      q
      q_in
  have q_dvd_one : q ∣ 1 := by
    exact
      (Nat.dvd_add_right q_dvd_M).mp
        q_dvd_N
  exact
    q_prime.not_dvd_one
      q_dvd_one

/--
Section 5 (Case 1 — `N = M + 1` is Prime):
If `N` itself is prime, then one of the prime numbers
has been found not among the assigned ones — namely `N`.
-/
theorem witness_when_prime
  (assigned : Finset ℕ)
  (N_prime : Nat.Prime (add_unity assigned)) :
  ∃ q : ℕ,
    Nat.Prime q
    ∧ q ∉ assigned := by
  refine ⟨
    add_unity assigned,
    N_prime,
    ?_
  ⟩
  exact
    prime_divisor_not_assigned
      assigned
      (add_unity assigned)
      N_prime
      (dvd_refl (add_unity assigned))

/--
Section 6 (Case 2 — `N = M + 1` is Not Prime):
If `N` is composite, some prime `q` measures it (Prop. 7.31;
here its least prime factor `N.minFac`). If `q` were in
`assigned`, it would measure `M` and `M + 1`, hence unity `1`,
which is impossible.
-/
theorem witness_when_composite
  (assigned : Finset ℕ)
  (all_prime :
    ∀ p ∈ assigned,
      Nat.Prime p)
  (_N_not_prime :
    ¬ Nat.Prime (add_unity assigned)) :
  ∃ q : ℕ,
    Nat.Prime q
    ∧ q ∉ assigned := by
  let q := (add_unity assigned).minFac
  have h2 :
    2 ≤ add_unity assigned :=
    two_le_add_unity
      assigned
      all_prime
  have q_prime : Nat.Prime q :=
    Nat.minFac_prime
      (by omega)
  have q_dvd_N :
    q ∣ add_unity assigned :=
    Nat.minFac_dvd
      (add_unity assigned)
  refine ⟨
    q,
    q_prime,
    ?_
  ⟩
  exact
    prime_divisor_not_assigned
      assigned
      q
      q_prime
      q_dvd_N

/--
Section 1 & 7 (Enunciation and Conclusion — Elements 9.20):
Prime numbers are more than any assigned multitude of prime numbers.
Splits literally on whether `N = M + 1` is prime or not.
-/
theorem elements_9_20
  (assigned : Finset ℕ)
  (all_prime :
    ∀ p ∈ assigned,
      Nat.Prime p) :
  ∃ q : ℕ,
    Nat.Prime q
    ∧ q ∉ assigned := by
  by_cases hN :
    Nat.Prime (add_unity assigned)
  · exact
      witness_when_prime
        assigned
        hN
  · exact
      witness_when_composite
        assigned
        all_prime
        hN

/--
Archetype with Three Assigned Primes `A, B, C` (Euclid's exact wording):
For any primes `A, B, C`, there exists a prime distinct from all three.
-/
theorem three_primes_archetype
  (A B C : ℕ)
  (hA : Nat.Prime A)
  (hB : Nat.Prime B)
  (hC : Nat.Prime C) :
  ∃ q : ℕ,
    Nat.Prime q
    ∧ q ≠ A
    ∧ q ≠ B
    ∧ q ≠ C := by
  let assigned : Finset ℕ :=
    {A, B, C}
  have all_prime :
    ∀ p ∈ assigned,
      Nat.Prime p := by
    intro p hp
    simp only [
      assigned,
      Finset.mem_insert,
      Finset.mem_singleton
    ] at hp
    rcases hp with rfl | rfl | rfl
    · exact hA
    · exact hB
    · exact hC
  rcases
    elements_9_20
      assigned
      all_prime
  with ⟨
    q,
    q_prime,
    q_not_in
  ⟩
  simp only [
    assigned,
    Finset.mem_insert,
    Finset.mem_singleton,
    not_or
  ] at q_not_in
  exact ⟨
    q,
    q_prime,
    q_not_in.1,
    q_not_in.2.1,
    q_not_in.2.2
  ⟩

/--
Unboundedness Corollary:
For every bound `B : ℕ`, assigning all primes `≤ B` yields a prime `q > B`.
-/
theorem infinitude_above
  (B : ℕ) :
  ∃ q : ℕ,
    Nat.Prime q
    ∧ B < q := by
  let assigned : Finset ℕ :=
    (Finset.range (B + 1)).filter
      Nat.Prime
  have all_prime :
    ∀ p ∈ assigned,
      Nat.Prime p := by
    intro p hp
    exact
      (Finset.mem_filter.mp hp).2
  rcases
    elements_9_20
      assigned
      all_prime
  with ⟨
    q,
    q_prime,
    q_not_in
  ⟩
  have hgt : B < q := by
    by_contra hle
    exact q_not_in (
      Finset.mem_filter.mpr ⟨
        Finset.mem_range.mpr
          (by omega),
        q_prime
      ⟩
    )
  exact ⟨
    q,
    q_prime,
    hgt
  ⟩

/--
Concrete witness runner for finite assigned lists:
computes `(M, N, N_is_prime, q)` literally matching the proof branches.
-/
def run_euclid
  (assigned : List ℕ) :
  ℕ × ℕ × Bool × ℕ :=
  let m :=
    assigned.foldl
      (· * ·)
      1
  let n := m + 1
  let n_prime :=
    Nat.Prime n
  let q :=
    if n_prime then
      n
    else
      n.minFac
  (
    m,
    n,
    n_prime,
    q
  )

#eval run_euclid [2]
#eval run_euclid [2, 3]
#eval run_euclid [2, 3, 5]
#eval run_euclid [2, 3, 5, 7]
#eval run_euclid [2, 3, 5, 7, 11]
#eval run_euclid [2, 3, 5, 7, 11, 13]
#eval run_euclid [3, 5, 11]

end Elements_9_20

end Euclid
