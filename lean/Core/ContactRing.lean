import Core.PhaseContact

/-!
# A contact in the product of the local angular rings

The target consists of one angular value presented to all clocks.
Only the first coefficient at each prime must be nonzero. Even one
contact forces escape because a recorded atom carries a lower mark
at its own conductor. Replacing recorded outputs by the algebraic
lag orbit is unsound, even with a single genuine seed.
-/

namespace Core.ContactRing

open Polynomial Core.OffsetJet Core.RootRing Core.JetTransport Core.PhaseContact
open Core.ForwardPhase

noncomputable section

/-- At given finite precision one completed packet must supply
the entire desired diagram, without changing origins between rows. -/
def meets (A : ℕ → Prop) (value : (p : ℕ) → ℕ → (ZMod p)[X]) : Prop :=
  ∀ S : Finset ℕ, ∀ e : ℕ, ∃ n, A n ∧
    ∀ p ∈ S, Nat.Prime p → ∀ i ≤ e, agree (p ^ i) (tag p n) (value p i)

def tangent (value : (p : ℕ) → ℕ → (ZMod p)[X]) : Prop :=
  ∀ p : ℕ, p.Prime → (value p 1).coeff 1 ≠ 0

def angle (x : Branch) (p e : ℕ) : (ZMod p)[X] := tag p (x.val (p ^ e))

def spanOf (S : Finset ℕ) (e : ℕ) : ℕ :=
  ∏ p ∈ S, if Nat.Prime p then p ^ e else 1

theorem span_pos (S : Finset ℕ) (e : ℕ) : 0 < spanOf S e := by
  apply Finset.prod_pos
  intro p _
  split
  · exact pow_pos (Nat.Prime.pos ‹_›) _
  · exact Nat.one_pos

theorem divides_span {p : ℕ} {S : Finset ℕ} (hp : p.Prime) (mem : p ∈ S) (e : ℕ) :
    p ^ e ∣ spanOf S e := by
  have h := Finset.dvd_prod_of_mem (fun q : ℕ ↦ if q.Prime then q ^ e else 1) mem
  simpa only [if_pos hp, spanOf] using h

theorem read_cylinder (x : Branch) {n M : ℕ} (pos : 0 < M)
    (label : n % M = x.val M) {p : ℕ} (hp : p.Prime) {e : ℕ} (div : p ^ e ∣ M) :
    agree (p ^ e) (tag p n) (angle x p e) := by
  haveI : Fact p.Prime := ⟨hp⟩
  have power := pow_pos hp.pos e
  rw [angle, agreement]
  show n % (p ^ e) = x.val (p ^ e) % (p ^ e)
  rw [Nat.mod_eq_of_lt (x.lt _ power), ← x.reduce _ _ power pos div, ← label,
    Nat.mod_mod_of_dvd _ div]

theorem fold_all {A : ℕ → Prop} {x : Branch} (joint : touches A x) :
    meets A (angle x) := by
  intro S e
  obtain ⟨n, witness, label⟩ := joint _ (span_pos S e)
  exact ⟨n, witness, fun p mem hp i hi ↦
    read_cylinder x (span_pos S e) label hp
      ((pow_dvd_pow p hi).trans (divides_span hp mem e))⟩

theorem linear {p n : ℕ} : (tag p n).coeff 1 = (n : ZMod p) := by
  simp [tag,rotor,coeff_one_add_X_pow]

theorem gauge (x : Branch) : tangent (angle x) ↔ free x := by
  unfold tangent angle free
  refine forall_congr' fun p ↦ forall_congr' fun hp ↦ ?_
  rw [pow_one, linear, ne_eq, ZMod.natCast_eq_zero_iff]
  exact not_congr (Nat.dvd_iff_mod_eq_zero.trans (by rw [Nat.mod_eq_of_lt (x.lt p hp.pos)]))

/-- The target can be supplied as raw angular coefficients. They
need not come with a coherent time or any given ordinary height. -/
theorem new_from_tangent {A : ℕ → Prop} (physical : ∀ n, A n → Nat.Prime n)
    {value : (p : ℕ) → ℕ → (ZMod p)[X]} (joint : meets A value) (live : tangent value)
    (B : ℕ) : ∃ n : ℕ, B < n ∧ A n := by
  obtain ⟨n, active, seen⟩ := joint (Finset.range (B + 1)) 1
  have prime := physical n active
  refine ⟨n,?_,active⟩
  by_contra! small
  have same := seen n (Finset.mem_range.mpr (by omega)) prime 1 le_rfl
  have read := (agree_iff _ _).mp same 1 (by simpa using prime.one_lt)
  rw [linear, ZMod.natCast_self] at read
  exact live n prime read.symm

/-- A single joint contact that is transverse on the lower row
suffices. The upper row is already built into the packet operator. -/
theorem one_value :
    (∃ v, meets recorded v ∧ tangent v) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  constructor
  · rintro ⟨v,joint,live⟩
    exact cofinal.mp (new_from_tangent (fun _ h ↦ (certified h).1) joint live)
  · intro late
    obtain ⟨x,joint,unit⟩ := one_contact.mpr late
    exact ⟨angle x, fold_all joint, (gauge x).mpr unit⟩

/-- Translate the common value by the lag and test its upper tangent.
Even both tangent conditions can pass on the backward angle. -/
def tangentPair (value : (p : ℕ) → ℕ → (ZMod p)[X]) : Prop :=
  tangent value ∧ tangent (fun p e ↦ value p e * rotor (ZMod p) ^ 2)

theorem backward_clear : tangentPair (angle backwardUnit) := by
  constructor
  · rw [gauge]
    intro p hp
    change p - 1 ≠ 0
    have := hp.two_le
    omega
  · intro p hp
    change (angle backwardUnit p 1 * rotor (ZMod p) ^ 2).coeff 1 ≠ 0
    rw [angle, ← translate, linear, ne_eq, ZMod.natCast_eq_zero_iff]
    rw [pow_one]
    change ¬ p ∣ p - 1 + 2
    rw [show p - 1 + 2 = p + 1 by have := hp.pos; omega, Nat.dvd_add_right (dvd_refl p)]
    exact hp.not_dvd_one

/-- Repeated lag on a single seed trace. -/
def lagged (n : ℕ) : Prop := ∃ j : ℕ, n = 3 + 2 * j

/-- At every finite set of old clocks the same backward reading is
obtained by one actual lag word starting at 3. Its value is composite. -/
theorem counterfeit : meets (fun n ↦ lagged n ∧ ¬ Nat.Prime n) (angle backwardUnit) := by
  intro S e
  let M := spanOf S e
  have pos : 0 < M := span_pos _ _
  let n := (4 * M - 1) * (4 * M + 1)
  have formula : n + 1 = (4 * M) * (4 * M) := by
    have h : 1 ≤ 4 * M := by omega
    unfold n
    rw [Nat.sub_mul, one_mul, Nat.mul_add, Nat.mul_one]
    have : 4 * M ≤ 4 * M * (4 * M) := Nat.le_mul_of_pos_right _ h
    omega
  have odd : lagged n := by
    refine ⟨2 * (4 * (M * M) - 1), ?_⟩
    have : (4 * M) * (4 * M) = 16 * (M * M) := by ring
    have : 1 ≤ M * M := Nat.mul_pos pos pos
    omega
  have composite : ¬ Nat.Prime n := by
    have left : 1 < 4 * M - 1 := by omega
    have high : 4 * M - 1 < n := lt_mul_of_one_lt_right (by omega) (by omega : 1 < 4 * M + 1)
    exact Nat.not_prime_of_dvd_of_lt (dvd_mul_right _ _) left high
  have rem : n % M = backwardUnit.val M := by
    have h : n ≡ M - 1 [MOD M] := by
      apply Nat.ModEq.add_right_cancel' 1
      rw [Nat.sub_add_cancel pos, formula]
      apply Nat.ModEq.trans _ (Nat.modEq_zero_iff_dvd.mpr (dvd_refl M)).symm
      exact Nat.modEq_zero_iff_dvd.mpr (dvd_mul_of_dvd_left (dvd_mul_left _ _) _)
    change n % M = (M - 1) % M at h
    rwa [Nat.mod_eq_of_lt (by omega : M - 1 < M)] at h
  exact ⟨n, ⟨odd,composite⟩, fun p mem hp i hi ↦
    read_cylinder backwardUnit pos rem hp ((pow_dvd_pow p hi).trans (divides_span hp mem e))⟩

end
end Core.ContactRing
