import Core.LocalPair

/-!
# A common degree for the finite vector of local valuations

A degree can be shared even though the centered products differ. This
assembles local costs only. It supplies neither a common Galois group
nor an arithmetic realization of the initial chart profiles.
-/

namespace Core.PrimePowerSubdivision

open Finset

/-- Encode a nonnegative profile on a finite set of primes by one natural number. -/
def packDegree (P : Finset ℕ) (f : ℕ → ℕ) : ℕ := ∏ q ∈ P, q ^ f q

theorem packDegree_pos {P : Finset ℕ} (pr : ∀ q ∈ P, Nat.Prime q) (f : ℕ → ℕ) :
    0 < packDegree P f :=
  Nat.pos_of_ne_zero (Finset.prod_ne_zero_iff.mpr (fun q hq ↦ pow_ne_zero _ (pr q hq).ne_zero))

theorem packDegree_val {p : ℕ} [hp : Fact p.Prime] (P : Finset ℕ) (f : ℕ → ℕ)
    (pr : ∀ q ∈ P, Nat.Prime q) :
    offsetOrder p (packDegree P f) = if p ∈ P then f p else 0 := by
  induction P using Finset.induction_on with
  | empty =>
    simp [packDegree, offsetOrder]
  | @insert q P hq ih =>
    have hq' := pr q (mem_insert_self q P)
    have hP : ∀ r ∈ P, Nat.Prime r := fun r hr ↦ pr r (mem_insert_of_mem hr)
    have hpos := packDegree_pos hP f
    rw [packDegree, prod_insert hq]
    change offsetOrder p (q ^ f q * packDegree P f) = _
    have hadd : offsetOrder p (q ^ f q * packDegree P f) =
        offsetOrder p (q ^ f q) + offsetOrder p (packDegree P f) := by
      have left : (↑(q ^ f q) : ℤ) ≠ 0 := by
        exact_mod_cast (pow_ne_zero (f q) hq'.ne_zero)
      have right : (↑(packDegree P f) : ℤ) ≠ 0 := by exact_mod_cast hpos.ne'
      rw [offsetOrder, Nat.cast_mul, padicValInt.mul left right]
    rw [hadd, ih hP]
    by_cases eq : p = q
    · subst q
      have power : offsetOrder p (p ^ f p) = f p := by
        unfold offsetOrder
        have lower := (padicValInt_dvd_iff (p := p) (f p) (↑(p ^ f p))).mp
          (by rw [Nat.cast_pow])
        have upper : ¬ (p : ℤ) ^ (f p + 1) ∣ ↑(p ^ f p) := by
          have h : ¬ p ^ (f p + 1) ∣ p ^ f p :=
            Nat.not_dvd_of_pos_of_lt (pow_pos hp.out.pos _) (pow_lt_pow_right₀ hp.out.one_lt (Nat.lt_succ_self _))
          exact_mod_cast h
        rw [padicValInt_dvd_iff] at upper
        omega
      simp [power, hq]
    · have hn : ¬ p ∣ q ^ f q := by
        intro h
        exact eq ((Nat.prime_dvd_prime_iff_eq hp.out hq').mp (hp.out.dvd_of_dvd_pow h))
      have unit : offsetOrder p (q ^ f q) = 0 := by
        apply padicValInt.eq_zero_of_not_dvd
        exact_mod_cast hn
      simp [unit, eq]

/-- At every index p the same effective pair m,m+2 defines the input digits. -/
noncomputable def sharedDegree (P : Finset ℕ) (K m : ℕ) : ℕ :=
  packDegree P (fun q ↦ twinDepth q K m)

theorem sharedDegree_price {p : ℕ} [hp : Fact p.Prime] {P : Finset ℕ}
    (pr : ∀ q ∈ P, Nat.Prime q) (hpP : p ∈ P) (K m d a : ℕ) :
    stepCost p d a (↑(sharedDegree P K m) : ℤ) =
      twinDepth p K m + stepCost p d a 0 := by
  have hc := packDegree_val (p := p) P (fun q ↦ twinDepth q K m) pr
  rw [if_pos hpP] at hc
  simp only [stepCost, sharedDegree, offsetOrder, padicValInt.zero, zero_add] at hc ⊢
  rw [hc]

/-- If a layer is present then the common degree is divisible by its prime.
All other prime factors of the package are units at p. -/
theorem sharedDegree_mark {p : ℕ} {P : Finset ℕ} (hpP : p ∈ P)
    (K m : ℕ) (ht : 0 < twinDepth p K m) :
    p ∣ sharedDegree P K m := by
  exact dvd_trans (dvd_pow_self p ht.ne')
    (Finset.dvd_prod_of_mem (fun q ↦ q ^ twinDepth q K m) hpP)

theorem sharedDegree_succ {p : ℕ} [hp : Fact p.Prime] {P : Finset ℕ} (hpP : p ∈ P)
    (K m : ℕ) (ht : 0 < twinDepth p K m) :
    padicValInt p (↑(sharedDegree P K m) + 1) = 0 := by
  apply padicValInt.eq_zero_of_not_dvd
  intro hd
  have hy : (p : ℤ) ∣ (sharedDegree P K m : ℤ) := by
    exact_mod_cast sharedDegree_mark hpP K m ht
  have one := dvd_sub hd hy
  rw [add_sub_cancel_left] at one
  have : p ∣ 1 := by exact_mod_cast one
  exact hp.out.ne_one (Nat.dvd_one.mp this)

/-- All odd primes seeing the window within the height bound recover
the original scalar law at one degree. -/
theorem sharedDegree_exact {p : ℕ} [Fact p.Prime] {P : Finset ℕ} {K m : ℕ}
    (pr : ∀ q ∈ P, Nat.Prime q) (hpP : p ∈ P) (ho : Odd p)
    (hl : p < m) (hr : m + 2 < p ^ (K + 1)) (d a : ℕ) :
    stepCost p d a (↑(sharedDegree P K m)) = stepCost p d a (twinExponent p m) := by
  rw [sharedDegree_price pr hpP]
  exact twin_cost d a ho hl.ne' (by omega) (prec_of_height ho hl hr)

/-- Both offsets stay at the same integer when precision increases.
The exception m=p persists at every cap. -/
theorem twinDepth_mono {p : ℕ} [Fact p.Prime] (K t m : ℕ) :
    twinDepth p K m ≤ twinDepth p (K + t) m := by
  simp only [twinDepth, depth_eq]
  split_ifs <;> omega

/-- One rectangular refinement. First add the new digits at the old primes,
then insert the new primes at full precision. The bands overlap only when
the disjointness hypothesis is omitted. -/
theorem sharedDegree_rectangle (P Q : Finset ℕ) (h : Disjoint P Q)
    (pr : ∀ q ∈ P, Nat.Prime q) (K t m : ℕ) :
    sharedDegree (P ∪ Q) (K + t) m =
      sharedDegree P K m *
        packDegree P (fun q ↦ twinDepth q (K + t) m - twinDepth q K m) *
        sharedDegree Q (K + t) m := by
  unfold sharedDegree packDegree
  rw [prod_union h, ← prod_mul_distrib]
  congr 1
  apply prod_congr rfl
  intro q hq
  let : Fact q.Prime := ⟨pr q hq⟩
  rw [← pow_add, Nat.add_sub_of_le (twinDepth_mono (p := q) K t m)]

/-- A fixed prime in the old set sees precisely the new digits and the
Frobenius-index charge. Width contributes no extra p-adic valuation. -/
theorem sharedDegree_telescope {p : ℕ} [Fact p.Prime] {P Q : Finset ℕ}
    (pr : ∀ q ∈ P ∪ Q, Nat.Prime q) (h : p ∈ P) (K t m d a b : ℕ) :
    stepCost p d (a + b) ↑(sharedDegree (P ∪ Q) (K + t) m) =
      stepCost p d a ↑(sharedDegree P K m) +
        (twinDepth p (K + t) m - twinDepth p K m) + 3 * b := by
  have sub : ∀ q ∈ P, Nat.Prime q := fun q hq ↦ pr q (mem_union_left _ hq)
  rw [sharedDegree_price pr (mem_union_left Q h), sharedDegree_price sub h]
  have mono := twinDepth_mono (p := p) K t m
  simp only [stepCost, padicValInt.zero, zero_add]
  omega

end Core.PrimePowerSubdivision
