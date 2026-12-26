import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Nat.Squarefree
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Core.Beat
import Core.Subdivide

/-!
# Natural Line → Unbounded Check → Separated Folds (`2`, `2≫2`, `3`, `3≫2`) + `sol`

Formalizes `lean/Core/natural-line.svg` through period `6` and extends it to the
consecutive natural sweep, tracking the higher candidate `q` of twin pairs `(q - 2, q)`.

## The dual on the natural line

Each pair is read at the same position `q ≥ 3`. The unshifted factor tests the
higher flank `q` and its rotation by two beats tests the lower flank `q - 2`.
The pair survives a fold only when both tests leave an open beat.

## Rotational space

An ostinato of period `L` represents the unbounded natural line by repeating
its finite cycle. Beat `q ≥ 1` is stored at index `(q - 1) % L`.
Every factor contributes a periodic shade with a hit at residue zero of
that factor. Rotating the shade by two beats moves the hit to residue two,
with wraparound at the end of its own period. Consequently both flank
tests can be folded at the same position in the accumulated ostinato.

The tracked scalar `sol` is the surviving fraction under these shade
reductions. Initially the cycle contains one open beat and `sol = 1`.
The exact density of an ostinato satisfies `sol * L = openCount` when its
conservation equation holds. A positive open count in a periodic cycle
provides arbitrarily large open positions by repetition.

## Diagram correspondence

- `1A`: `unit`, `step`, `gen` (Peano generator `1, 2, 3, …`)
- `1B`: `step_gt`, `no_max`, `gen_unbounded`
- `2A` / `2B`: `acc2a` (after `factor 2`, `sol = 1/2`), `acc2` (after `factor 2 ≫ 2`, `sol = 1/2`)
- `2C`: `acc2_rest_iff` (`q % 2 = 1`)
- `3A` / `3B`: `acc6a` (after `factor 3`, `sol = 1/3`), `acc6` (after `factor 3 ≫ 2`, `sol = 1/6`)
- `3C`: concrete beat traces on `1..12` + `sol * period = openCount` conservation
- `4A`: `infinite_of_sol_pos` (derives `∀ k, ∃ q > k, open(acc, q)`
        from `0 < sol` and `sol * period = openCount`)
        and `infinite_higher_twin_candidates_from_sol`
- Natural sweep: `naturalState`, `NextNaturalFactor`, and exact coverage of the processed prefix.
-/

namespace Core

namespace NaturalLine

open Core.Ostinato

/-! ## `1A`: Unit generator -/

def unit : ℕ := 1

def step (n : ℕ) : ℕ := n + unit

def gen : ℕ → ℕ
  | 0 => unit
  | k + 1 => step (gen k)

theorem gen_eq (k : ℕ) : gen k = k + 1 := by
  induction k with
  | zero => rfl
  | succ k ih => simp [gen, step, unit, ih]

/-! ## `1B`: Unboundedness check (`n + 1 > n`) -/

theorem step_gt (n : ℕ) : n < step n := by
  simp [step, unit]

theorem no_max (n : ℕ) : ∃ m : ℕ, n < m :=
  ⟨step n, step_gt n⟩

theorem gen_unbounded (B : ℕ) : ∃ k : ℕ, B < gen k :=
  ⟨B, by simp [gen_eq]⟩

/-! ## Offset-by-2 operator (`factor(p) ≫ 2`) & `sol` open count -/

/-- Rotate an ostinato forward by two beats within its own period `L`.

The destination at zero-based index `i` reads the source at
`(i + L - (2 % L)) % L`. Adding `L` implements the cyclic subtraction
using natural-number arithmetic, including indices near the origin.
The rotated ostinato has the same period and the same number of each beat.

For a factor shade, a hit originally at residue zero moves to residue
`2 % L`. In one-based coordinates the destination at `q` therefore
tests the lower flank `q - 2` of the pair. -/
def shift2 (o : Ostinato) : Ostinato where
  beats := (List.range o.period).map (fun i => o.beatAt0 (i + o.period - 2 % o.period))
  nonempty := by simp [period]; exact o.nonempty
  largestFoldedRank := o.largestFoldedRank

/-- Rotation preserves the length of the cycle, so both shades have
the same frequency when folded onto the accumulated ostinato. -/
theorem shift2_period (o : Ostinato) : (shift2 o).period = o.period := by
  simp [period, shift2]

/-- The rotated lookup first reduces the destination modulo the period,
then reads the corresponding source phase two positions earlier. -/
theorem shift2_beatAt0 (o : Ostinato) (i : ℕ) :
    (shift2 o).beatAt0 i = o.beatAt0 (i % o.period + o.period - 2 % o.period) := by
  unfold beatAt0
  have hlen : (shift2 o).period = o.period := shift2_period o
  have hi : i % (shift2 o).period < (shift2 o).beats.length :=
    Nat.mod_lt i (shift2 o).nonempty
  have hidx : i % (shift2 o).period = i % o.period := by rw [hlen]
  have hi' : i % o.period < (shift2 o).beats.length := by
    change i % o.period < (shift2 o).period
    rw [hlen]
    exact Nat.mod_lt i o.nonempty
  calc
    (shift2 o).beats[i % (shift2 o).period]'hi
        = (shift2 o).beats[i % o.period]'hi' := by congr 1
    _ = o.beatAt0 (i % o.period + o.period - 2 % o.period) := by
          simp only [shift2, List.getElem_map, List.getElem_range]

/-- The shifted factor shade hits exactly the congruence class
`q ≡ 2 (mod p)`, equivalent to `p ∣ q - 2` for `q ≥ 3`.

For instance, the factor of period 3 hits beats `3, 6, 9, …`.
After the rotation it hits `2, 5, 8, 11, …`, including `q = 11`
whose lower flank is 9. The period-2 rotation has a displacement
of zero modulo 2, so the even hits coincide. -/
theorem shift2_factor_hit_iff (p : ℕ) (hp : 2 ≤ p) {q : ℕ} (hq : 1 ≤ q) :
    (shift2 (factor p hp)).beatAt q = Beat.hit ↔ q % p = 2 % p := by
  unfold beatAt
  rw [shift2_beatAt0, factor_beatAt0]
  have hper : (factor p hp).period = p := factor_period p hp
  rw [hper]
  have hlt : (q - 1) % p < p := Nat.mod_lt _ (by omega)
  have h2lt : 2 % p < p := Nat.mod_lt _ (by omega)
  have hmod_eq : ((q - 1) % p + p - 2 % p) % p + 1 = p ↔ q % p = 2 % p := by
    have hq_succ : q = (q - 1) + 1 := by omega
    have hqmod : q % p = ((q - 1) % p + 1) % p := by
      conv_lhs => rw [hq_succ]
      rw [← Nat.mod_add_mod]
    rw [hqmod]
    by_cases hcmp : 2 % p ≤ (q - 1) % p
    · have hsub : (q - 1) % p + p - 2 % p = ((q - 1) % p - 2 % p) + p := by omega
      rw [hsub, Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]
      constructor
      · intro h
        have hr : (q - 1) % p = p - 1 + 2 % p := by omega
        by_cases hp2 : p = 2
        · subst hp2; omega
        · have : 2 % p = 2 := Nat.mod_eq_of_lt (by omega)
          omega
      · intro h
        by_cases hp2 : p = 2
        · subst hp2; omega
        · have h2 : 2 % p = 2 := Nat.mod_eq_of_lt (by omega)
          rw [h2] at h hcmp ⊢
          by_cases hlast : (q - 1) % p + 1 < p
          · rw [Nat.mod_eq_of_lt hlast] at h; omega
          · have hlast' : (q - 1) % p = p - 1 := by omega
            rw [hlast'] at h
            rw [show p - 1 + 1 = p by omega, Nat.mod_self] at h
            omega
    · have hsub : (q - 1) % p + p - 2 % p < p := by omega
      rw [Nat.mod_eq_of_lt hsub]
      constructor
      · intro h
        have hr : (q - 1) % p + 1 = 2 % p := by omega
        rw [hr, Nat.mod_eq_of_lt h2lt]
      · intro h
        have hsmall : (q - 1) % p + 1 < p := by omega
        rw [Nat.mod_eq_of_lt hsmall] at h
        omega
  simpa using hmod_eq

theorem shift2_factor_only_hit_or_rest (p : ℕ) (hp : 2 ≤ p) {q : ℕ} (_hq : 1 ≤ q) :
    (shift2 (factor p hp)).beatAt q = Beat.hit ∨
      (shift2 (factor p hp)).beatAt q = Beat.complexRest := by
  unfold beatAt
  rw [shift2_beatAt0, factor_beatAt0]
  split_ifs <;> simp

/-- Count the surviving open (`complexRest`) residue positions in one
period of `o`. Each counted position represents its full periodic
sequence of open beats on the natural line. -/
def openCount (o : Ostinato) : ℕ :=
  o.beats.count Beat.complexRest

/-- Align the accumulated ostinato and the inbound shade on their common
cycle of length `lcm(acc.period, inbound.period)`. At each position the
fold retains a rest precisely when both input beats have their rest bit set.

`fromCycle` then compresses the result to its shortest repeating cycle.
The compressed ostinato represents the same beat sequence on the natural
line, as established by `fromCycle_beatAt0`. -/
def foldStep (acc inbound : Ostinato) : Ostinato :=
  let raw := foldBeats acc inbound
  fromCycle raw.beats raw.nonempty raw.largestFoldedRank

/-- Paired state carrying the accumulated ostinato and its tracked
surviving fraction `sol : ℚ`. Rational arithmetic records the successive
shade multipliers exactly. The conservation equation identifies this
scalar with the fraction of open beats in the cycle. -/
structure TrackedState where
  ost : Ostinato
  sol : ℚ

/-! ## `0`: Start (`empty`, `sol₀ = 1`)

The input already has unbounded extent by `gen_unbounded`. Unity is
represented by the single open beat, repeated with period 1. All pair
positions enter the dual as open and the initial surviving fraction is 1.
-/

def sol0 : ℚ := 1
def state0 : TrackedState := ⟨empty, sol0⟩

theorem state0_conservation :
    state0.sol * (state0.ost.period : ℚ) = (openCount state0.ost : ℚ) := by
  have hp : state0.ost.period = 1 := by decide
  have hc : openCount state0.ost = 1 := by decide
  rw [hp, hc]; norm_num [state0, sol0]

/-! ## `2A`: Fold `factor 2` (`sol₂a = 1 × 1/2 = 1/2`) -/

def in2 : Ostinato := factor 2 (by decide)
def acc2a : Ostinato := foldStep empty in2
def sol2a : ℚ := sol0 * (1 / 2)
def state2a : TrackedState := ⟨acc2a, sol2a⟩

theorem acc2a_beats : acc2a.beats = [Beat.complexRest, Beat.hit] := by
  decide

theorem state2a_conservation :
    state2a.sol * (state2a.ost.period : ℚ) = (openCount state2a.ost : ℚ) := by
  have hp : state2a.ost.period = 2 := by decide
  have hc : openCount state2a.ost = 1 := by decide
  rw [hp, hc]; norm_num [state2a, sol2a, sol0]

/-! ## `2B` / `2C`: Fold `factor 2 ≫ 2` separately (`sol₂ = 1/2 × 1 = 1/2`)

In rotational space the phase displacement is `2 % 2 = 0`. Both shades
therefore hit the same parity, since the two flanks differ by 2. The
first fold removes the even residue and the second leaves the fraction
unchanged.
-/

def in2Shift : Ostinato := shift2 in2
theorem in2Shift_eq_in2 : in2Shift = in2 := by decide

def acc2 : Ostinato := foldStep acc2a in2Shift
def sol2 : ℚ := sol2a * 1
def state2 : TrackedState := ⟨acc2, sol2⟩

theorem acc2_period : acc2.period = 2 := by decide
theorem acc2_beats : acc2.beats = [Beat.complexRest, Beat.hit] := by decide

theorem state2_conservation :
    state2.sol * (state2.ost.period : ℚ) = (openCount state2.ost : ℚ) := by
  have hp : state2.ost.period = 2 := by decide
  have hc : openCount state2.ost = 1 := by decide
  rw [hp, hc]; norm_num [state2, sol2, sol2a, sol0]

theorem acc2_rest_iff {q : ℕ} (hq : 1 ≤ q) :
    acc2.beatAt q = Beat.complexRest ↔ q % 2 = 1 := by
  unfold beatAt beatAt0
  have hp : acc2.period = 2 := acc2_period
  have hb : acc2.beats = [Beat.complexRest, Beat.hit] := acc2_beats
  have hmod : (q - 1) % 2 = 0 ∨ (q - 1) % 2 = 1 := by omega
  rcases hmod with h0 | h1
  · have hrest : acc2.beats[(q - 1) % acc2.period]'(Nat.mod_lt _ acc2.nonempty) = Beat.complexRest := by
      simp [hb, hp, h0]
    rw [hrest]; simp only [true_iff]; omega
  · have hhit : acc2.beats[(q - 1) % acc2.period]'(Nat.mod_lt _ acc2.nonempty) = Beat.hit := by
      simp [hb, hp, h1]
    rw [hhit]; exact ⟨fun h => (by cases h), fun hq1 => by omega⟩

/-! ## `3A`: Fold `factor 3` (`sol₆a = 1/2 × 2/3 = 1/3`)

The periods 2 and 3 align on their common cycle of length 6.
The remaining odd phase has three representatives in this cycle.
The unshifted shade hits residue zero modulo 3, eliminating beat 3
and leaving beats 1 and 5 open. Its multiplier is `2/3`.
-/

def in3 : Ostinato := factor 3 (by decide)
def acc6a : Ostinato := foldStep acc2 in3
def sol6a : ℚ := sol2 * (2 / 3)
def state6a : TrackedState := ⟨acc6a, sol6a⟩

theorem acc6a_beats :
    acc6a.beats =
      [Beat.complexRest, Beat.hit, Beat.hit, Beat.hit, Beat.complexRest, Beat.hit] := by
  decide

theorem state6a_conservation :
    state6a.sol * (state6a.ost.period : ℚ) = (openCount state6a.ost : ℚ) := by
  have hp : state6a.ost.period = 6 := by decide
  have hc : openCount state6a.ost = 2 := by decide
  rw [hp, hc]; norm_num [state6a, sol6a, sol2, sol2a, sol0]

/-! ## `3B`: Fold `factor 3 ≫ 2` separately (`sol₆ = 1/3 × 1/2 = 1/6`)

The period-3 shade rotates by two phases, from residue zero to residue
two modulo 3. It now hits beat 5 among the two remaining representatives.
Beat 1 survives, representing the open residue class `q ≡ 1 (mod 6)`
on the entire line. The rotated shade has multiplier `1/2` relative
to the two survivors of the first shade.
-/

def in3Shift : Ostinato := shift2 in3
def acc6 : Ostinato := foldStep acc6a in3Shift
def sol6 : ℚ := sol6a * (1 / 2)
def state6 : TrackedState := ⟨acc6, sol6⟩

theorem acc6_period : acc6.period = 6 := by decide

theorem acc6_beats :
    acc6.beats =
      [Beat.complexRest, Beat.hit, Beat.hit, Beat.hit, Beat.hit, Beat.hit] := by
  decide

theorem sol6_eq : sol6 = 1 / 6 := by
  norm_num [sol6, sol6a, sol2, sol2a, sol0]

theorem sol6_pos : 0 < sol6 := by
  rw [sol6_eq]; norm_num

theorem state6_conservation :
    state6.sol * (state6.ost.period : ℚ) = (openCount state6.ost : ℚ) := by
  have hp : state6.ost.period = 6 := by decide
  have hc : openCount state6.ost = 1 := by decide
  rw [hp, hc]; norm_num [state6, sol6, sol6a, sol2, sol2a, sol0]

theorem acc6_rest_iff {q : ℕ} (hq : 1 ≤ q) :
    acc6.beatAt q = Beat.complexRest ↔ q % 6 = 1 := by
  unfold beatAt beatAt0
  have hp : acc6.period = 6 := acc6_period
  have hb : acc6.beats = [Beat.complexRest, Beat.hit, Beat.hit, Beat.hit, Beat.hit, Beat.hit] :=
    acc6_beats
  have hcases : (q - 1) % 6 = 0 ∨ (q - 1) % 6 = 1 ∨ (q - 1) % 6 = 2 ∨
                (q - 1) % 6 = 3 ∨ (q - 1) % 6 = 4 ∨ (q - 1) % 6 = 5 := by omega
  rcases hcases with h | h | h | h | h | h <;>
    simp [hb, hp, h] <;>
    omega

theorem acc6_rest_iff_not_dvd {q : ℕ} (hq : 3 ≤ q) :
    acc6.beatAt q = Beat.complexRest ↔
      ¬ (2 ∣ q) ∧ ¬ (3 ∣ q) ∧ ¬ (2 ∣ (q - 2)) ∧ ¬ (3 ∣ (q - 2)) := by
  rw [acc6_rest_iff (by omega)]
  simp only [Nat.dvd_iff_mod_eq_zero]
  have hcases : q % 6 = 0 ∨ q % 6 = 1 ∨ q % 6 = 2 ∨ q % 6 = 3 ∨ q % 6 = 4 ∨ q % 6 = 5 := by omega
  rcases hcases with h | h | h | h | h | h
  · rw [h]; exact ⟨fun hx => (by cases hx), fun hx => False.elim (hx.1 (by omega))⟩
  · rw [h]; exact ⟨fun _ => ⟨by omega, by omega, by omega, by omega⟩, fun _ => rfl⟩
  · rw [h]; exact ⟨fun hx => (by cases hx), fun hx => False.elim (hx.1 (by omega))⟩
  · rw [h]; exact ⟨fun hx => (by cases hx), fun hx => False.elim (hx.2.1 (by omega))⟩
  · rw [h]; exact ⟨fun hx => (by cases hx), fun hx => False.elim (hx.1 (by omega))⟩
  · rw [h]; exact ⟨fun hx => (by cases hx), fun hx => False.elim (hx.2.2.2 (by omega))⟩

/-! ## `3C`: Concrete `1..12` trace for all four separated steps -/

theorem acc2a_trace_12 :
    (List.range 12).map (fun i => acc2a.beatAt (i + 1)) =
      [Beat.complexRest, Beat.hit, Beat.complexRest, Beat.hit,
       Beat.complexRest, Beat.hit, Beat.complexRest, Beat.hit,
       Beat.complexRest, Beat.hit, Beat.complexRest, Beat.hit] := by decide

theorem acc2_trace_12 :
    (List.range 12).map (fun i => acc2.beatAt (i + 1)) =
      [Beat.complexRest, Beat.hit, Beat.complexRest, Beat.hit,
       Beat.complexRest, Beat.hit, Beat.complexRest, Beat.hit,
       Beat.complexRest, Beat.hit, Beat.complexRest, Beat.hit] := by decide

theorem acc6a_trace_12 :
    (List.range 12).map (fun i => acc6a.beatAt (i + 1)) =
      [Beat.complexRest, Beat.hit, Beat.hit, Beat.hit,
       Beat.complexRest, Beat.hit, Beat.complexRest, Beat.hit,
       Beat.hit, Beat.hit, Beat.complexRest, Beat.hit] := by decide

theorem acc6_trace_12 :
    (List.range 12).map (fun i => acc6.beatAt (i + 1)) =
      [Beat.complexRest, Beat.hit, Beat.hit, Beat.hit,
       Beat.hit, Beat.hit, Beat.complexRest, Beat.hit,
       Beat.hit, Beat.hit, Beat.hit, Beat.hit] := by decide

/-! ## `4A`: `0 < sol` certifies infinitely many open higher-twin candidates -/

/-- General witness from `sol` conservation: if `0 < sol` and `sol * L = openCount`,
then at least one open beat exists per period, so `ℕ` contains arbitrarily large open beats. -/
theorem infinite_of_sol_pos (s : TrackedState)
    (hpos : 0 < s.sol)
    (hcons : s.sol * (s.ost.period : ℚ) = (openCount s.ost : ℚ)) :
    ∀ k : ℕ, ∃ q : ℕ, k < q ∧ s.ost.beatAt q = Beat.complexRest := by
  have hper_pos : (0 : ℚ) < (s.ost.period : ℚ) := by exact_mod_cast s.ost.period_pos
  have hprod_pos : (0 : ℚ) < s.sol * (s.ost.period : ℚ) := mul_pos hpos hper_pos
  have hcnt_pos : 0 < openCount s.ost := by
    have : (0 : ℚ) < (openCount s.ost : ℚ) := by rwa [← hcons]
    exact_mod_cast this
  have hmem : Beat.complexRest ∈ s.ost.beats := by
    by_contra hnot
    have hzero : openCount s.ost = 0 := by
      unfold openCount
      exact List.count_eq_zero.mpr hnot
    omega
  rcases List.mem_iff_getElem.mp hmem with ⟨idx, hidx, hval⟩
  intro k
  let q : ℕ := (idx + 1) + (k + 1) * s.ost.period
  have hq_gt : k < q := by
    have hmul : k + 1 ≤ (k + 1) * s.ost.period := Nat.le_mul_of_pos_right _ s.ost.period_pos
    omega
  refine ⟨q, hq_gt, ?_⟩
  rw [beatAt_add_period s.ost (b := idx + 1) (by omega) (k + 1)]
  unfold beatAt beatAt0
  have hidx_mod : (idx + 1 - 1) % s.ost.period = idx := by
    simp only [Nat.add_sub_cancel]
    exact Nat.mod_eq_of_lt hidx
  calc
    s.ost.beats[(idx + 1 - 1) % s.ost.period]'(Nat.mod_lt _ s.ost.nonempty)
        = s.ost.beats[idx]'hidx := by congr 1
    _ = Beat.complexRest := hval

/-- Instantiated at `state6` (`sol₆ = 1/6 > 0`): infinitely many higher-twin candidates `q`
with neither `2` nor `3` dividing `q` or `q - 2`. -/
theorem infinite_higher_twin_candidates_from_sol (k : ℕ) :
    ∃ q : ℕ,
      max k 2 < q ∧
      acc6.beatAt q = Beat.complexRest ∧
      ¬ (2 ∣ q) ∧ ¬ (3 ∣ q) ∧
      ¬ (2 ∣ (q - 2)) ∧ ¬ (3 ∣ (q - 2)) := by
  rcases infinite_of_sol_pos state6 sol6_pos state6_conservation (max k 2) with ⟨q, hq, hrest⟩
  have hq3 : 3 ≤ q := by omega
  have hndvd := (acc6_rest_iff_not_dvd hq3).mp hrest
  exact ⟨q, hq, hrest, hndvd.1, hndvd.2.1, hndvd.2.2.1, hndvd.2.2.2⟩

/-! ## Twin-Fold Procedure along the natural factors `2, 3, 4, …` -/

/-- Euclid 9.20 Mechanism 3 adapted to gap `2`:
no odd prime `p ≥ 3` can divide both `q` and `q - 2`, because it would divide
their difference `q - (q - 2) = 2`. -/
theorem odd_prime_not_dvd_both {p q : ℕ} (_hp : Nat.Prime p) (hp3 : 3 ≤ p) (hq : 2 ≤ q)
    (hq_dvd : p ∣ q) (hy_dvd : p ∣ (q - 2)) : False := by
  have h2_eq : q = (q - 2) + 2 := by omega
  have h2 : p ∣ 2 := by
    have : p ∣ (q - 2) + 2 := h2_eq ▸ hq_dvd
    exact (Nat.dvd_add_right hy_dvd).mp this
  have hle : p ≤ 2 := Nat.le_of_dvd (by decide) h2
  omega

/-- Scalar multiplier for the next natural factor `t ≥ 2`, after
processing every factor from `2` through `t - 1`.

When the new prime period `t` is coprime to the accumulated period `L`,
each previously open residue has `t` lifts in the joint cycle of length
`L * t`. Those lifts visit every phase of the factor exactly once.
The two shades act on this same set of rotational phases.

- For `t = 2`, residue zero and residue two coincide. The unshifted
  shade leaves one of two phases and the rotated shade leaves it unchanged,
  so the combined multiplier is `1/2`.
- For an odd prime `t ≥ 3`, the unshifted shade excludes phase zero,
  giving the multiplier `(t - 1)/t`. The rotated shade excludes phase two
  among the remaining `t - 1` phases, giving `(t - 2)/(t - 1)`.
  Their combined multiplier is `(t - 2)/t`.
- For composite `t`, a smaller prime factor has already contributed
  both shades. The new shades are covered, giving multiplier 1.

Each multiplier is positive. The prime cases strictly reduce the
surviving fraction, while the composite case preserves it. The
consecutive-history hypothesis justifies the composite branch. -/
def twinSolFactor (L t : ℕ) : ℚ :=
  if Nat.gcd L t ≠ 1 then
    1
  else if t = 2 then
    1 / 2
  else
    ((t - 1 : ℕ) : ℚ) / (t : ℚ) * (((t - 2 : ℕ) : ℚ) / ((t - 1 : ℕ) : ℚ))

theorem twinSolFactor_eq_of_odd_coprime {L t : ℕ} (hcop : Nat.Coprime L t) (ht3 : 3 ≤ t) :
    twinSolFactor L t = ((t - 2 : ℕ) : ℚ) / (t : ℚ) := by
  unfold twinSolFactor
  have hne1 : ¬ (Nat.gcd L t ≠ 1) := by simpa using hcop.gcd_eq_one
  have hne2 : t ≠ 2 := by omega
  have ht1_ne : (((t - 1 : ℕ) : ℚ)) ≠ 0 := by
    have : (0 : ℕ) < t - 1 := by omega
    exact_mod_cast this.ne'
  simp only [hne1, hne2, ↓reduceIte]
  field_simp [ht1_ne]

theorem twinSolFactor_pos {L t : ℕ} (ht : 2 ≤ t) : 0 < twinSolFactor L t := by
  unfold twinSolFactor
  split_ifs with h1 h2
  · norm_num
  · norm_num
  · have ht3 : 3 ≤ t := by omega
    have hnum1 : (0 : ℚ) < ((t - 1 : ℕ) : ℚ) := by exact_mod_cast (show 0 < t - 1 by omega)
    have hnum2 : (0 : ℚ) < ((t - 2 : ℕ) : ℚ) := by exact_mod_cast (show 0 < t - 2 by omega)
    have hden  : (0 : ℚ) < (t : ℚ) := by exact_mod_cast (show 0 < t by omega)
    positivity

/-- For any coprime fold step `t ≥ 2`, the scalar multiplier lies strictly in `(0, 1)`. -/
theorem twinSolFactor_mem_Ioo_of_coprime {L t : ℕ} (ht : 2 ≤ t) (hcop : Nat.Coprime L t) :
    0 < twinSolFactor L t ∧ twinSolFactor L t < 1 := by
  refine ⟨twinSolFactor_pos ht, ?_⟩
  by_cases ht2 : t = 2
  · subst ht2
    unfold twinSolFactor
    have hne1 : ¬ (Nat.gcd L 2 ≠ 1) := by simpa using hcop.gcd_eq_one
    simp only [hne1, ↓reduceIte]
    norm_num
  · have ht3 : 3 ≤ t := by omega
    rw [twinSolFactor_eq_of_odd_coprime hcop ht3]
    have hden : (0 : ℚ) < (t : ℚ) := by exact_mod_cast (show 0 < t by omega)
    have hlt  : ((t - 2 : ℕ) : ℚ) < (t : ℚ) := by exact_mod_cast (show t - 2 < t by omega)
    exact (div_lt_one hden).mpr hlt

/-- For every `t ≥ 2` (including noncoprime `t`, where the multiplier is `1`),
`0 < twinSolFactor L t ≤ 1`. -/
theorem twinSolFactor_mem_Ioc {L t : ℕ} (ht : 2 ≤ t) :
    0 < twinSolFactor L t ∧ twinSolFactor L t ≤ 1 := by
  by_cases hcop : Nat.Coprime L t
  · rcases twinSolFactor_mem_Ioo_of_coprime ht hcop with ⟨h0, h1⟩
    exact ⟨h0, le_of_lt h1⟩
  · unfold twinSolFactor
    have hne1 : Nat.gcd L t ≠ 1 := by simpa [Nat.Coprime] using hcop
    simp only [hne1, ne_eq, not_false_eq_true, ↓reduceIte]
    exact ⟨by norm_num, le_rfl⟩

/-- Both separated shade multipliers for any odd step `t ≥ 3` lie strictly in `(0, 1)`. -/
theorem odd_shade_factors_mem_Ioo {t : ℕ} (ht3 : 3 ≤ t) :
    (0 < ((t - 1 : ℕ) : ℚ) / (t : ℚ) ∧ ((t - 1 : ℕ) : ℚ) / (t : ℚ) < 1) ∧
    (0 < ((t - 2 : ℕ) : ℚ) / ((t - 1 : ℕ) : ℚ) ∧ ((t - 2 : ℕ) : ℚ) / ((t - 1 : ℕ) : ℚ) < 1) := by
  have ht_pos  : (0 : ℚ) < (t : ℚ) := by exact_mod_cast (show 0 < t by omega)
  have ht1_pos : (0 : ℚ) < ((t - 1 : ℕ) : ℚ) := by exact_mod_cast (show 0 < t - 1 by omega)
  have ht2_pos : (0 : ℚ) < ((t - 2 : ℕ) : ℚ) := by exact_mod_cast (show 0 < t - 2 by omega)
  refine ⟨⟨by positivity, (div_lt_one ht_pos).mpr ?_⟩, ⟨by positivity, (div_lt_one ht1_pos).mpr ?_⟩⟩
  · exact_mod_cast (show t - 1 < t by omega)
  · exact_mod_cast (show t - 2 < t - 1 by omega)

/-- Apply a finite sequence of scalar shade reductions `rs` to `sol₀`. -/
def reduceSol (sol₀ : ℚ) (rs : List ℚ) : ℚ :=
  rs.foldl (· * ·) sol₀

/-- Although the limit may approach `0`, no finite sequence of factors in `(0, 1)`
can ever bring a positive `sol` to `0` (`0 < reduceSol sol₀ rs`). -/
theorem reduceSol_pos (sol₀ : ℚ) (rs : List ℚ)
    (h0 : 0 < sol₀)
    (hrs : ∀ r ∈ rs, 0 < r ∧ r < 1) :
    0 < reduceSol sol₀ rs := by
  unfold reduceSol
  induction rs generalizing sol₀ with
  | nil => simpa using h0
  | cons r rs ih =>
    simp only [List.foldl_cons]
    have hr := hrs r (by simp)
    exact ih (sol₀ * r) (mul_pos h0 hr.1) (fun x hx => hrs x (by simp [hx]))

/-- Every nonempty finite sequence of factors in `(0, 1)` strictly reduces `sol`
while remaining strictly positive: `0 < reduceSol sol₀ rs < sol₀`. -/
theorem reduceSol_mem_Ioo (sol₀ : ℚ) (rs : List ℚ)
    (h0 : 0 < sol₀)
    (hne : rs ≠ [])
    (hrs : ∀ r ∈ rs, 0 < r ∧ r < 1) :
    0 < reduceSol sol₀ rs ∧ reduceSol sol₀ rs < sol₀ := by
  refine ⟨reduceSol_pos sol₀ rs h0 hrs, ?_⟩
  have hle : ∀ (s : ℚ) (xs : List ℚ), 0 < s → (∀ x ∈ xs, 0 < x ∧ x < 1) →
      xs.foldl (· * ·) s ≤ s := by
    intro s xs hs hxs
    induction xs generalizing s with
    | nil => exact le_rfl
    | cons x xs ih =>
      simp only [List.foldl_cons]
      have hx := hxs x (by simp)
      have hmul_le : s * x ≤ s := by
        calc s * x ≤ s * 1 := mul_le_mul_of_nonneg_left (le_of_lt hx.2) (le_of_lt hs)
          _ = s := mul_one s
      exact le_trans (ih (s * x) (mul_pos hs hx.1) (fun y hy => hxs y (by simp [hy]))) hmul_le
  cases rs with
  | nil => exact absurd rfl hne
  | cons r rest =>
    unfold reduceSol
    simp only [List.foldl_cons]
    have hr := hrs r (by simp)
    have hmul_lt : sol₀ * r < sol₀ := by
      calc sol₀ * r < sol₀ * 1 := mul_lt_mul_of_pos_left hr.2 h0
        _ = sol₀ := mul_one sol₀
    exact lt_of_le_of_lt
      (hle (sol₀ * r) rest (mul_pos h0 hr.1) (fun y hy => hrs y (by simp [hy])))
      hmul_lt

/-- Apply the two shades of a factor to the accumulated ostinato in
sequence. The first fold excludes positions where `t ∣ q`; the second
uses the same factor rotated by two beats to exclude positions where
`t ∣ q - 2`.

Each shade is aligned to the same natural-line coordinate through the
periodic lookup. The scalar receives the product of the corresponding
retained fractions, computed by `twinSolFactor`. The scalar update is
intended for the consecutive sweep defined by `naturalState` below. -/
private def foldTwinStepRaw (s : TrackedState) (t : ℕ) (ht : 2 ≤ t) : TrackedState :=
  let inT      := factor t ht
  let inTShift := shift2 inT
  let accA     := foldStep s.ost inT
  let acc'     := foldStep accA inTShift
  let sol'     := s.sol * twinSolFactor s.ost.period t
  ⟨acc', sol'⟩

private theorem foldTwinStepRaw_sol_pos (s : TrackedState) (t : ℕ) (ht : 2 ≤ t) (hpos : 0 < s.sol) :
    0 < (foldTwinStepRaw s t ht).sol := by
  exact mul_pos hpos (twinSolFactor_pos ht)

/-- The accumulator after exactly `n` twin folds, starting at `state0`.
At stage `n` all natural factors `2, …, n + 1` have been processed; the
next inbound factor is necessarily `n + 2`. -/
def naturalState : ℕ → TrackedState
  | 0 => state0
  | n + 1 => foldTwinStepRaw (naturalState n) (n + 2) (by omega)

theorem naturalState_rank (n : ℕ) :
    (naturalState n).ost.largestFoldedRank = n + 1 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change (foldTwinStepRaw (naturalState n) (n + 2) (by omega)).ost.largestFoldedRank = n + 1 + 1
    simp [foldTwinStepRaw, foldStep, fromCycle, foldBeats, shift2_period, factor_period, ih]

/-- The next inbound factor is the successor of the accumulator's actual rank. -/
theorem naturalState_next_factor (n : ℕ) :
    step (naturalState n).ost.largestFoldedRank = n + 2 := by
  simp [naturalState_rank, step, unit]

/-- A valid accumulator/input pair comes from the full consecutive sweep.
The existence of its stage is the history certificate for the accumulator. -/
def NextNaturalFactor (s : TrackedState) (t : ℕ) : Prop :=
  ∃ n : ℕ, s = naturalState n ∧ t = n + 2

theorem naturalState_next_input (n : ℕ) : NextNaturalFactor (naturalState n) (n + 2) :=
  ⟨n, rfl, rfl⟩

theorem nextNaturalFactor_rank {s : TrackedState} {t : ℕ} (hnext : NextNaturalFactor s t) :
    t = step s.ost.largestFoldedRank := by
  rcases hnext with ⟨n, rfl, rfl⟩
  exact (naturalState_next_factor n).symm

/-- Perform the next natural twin fold. An arbitrary state or skipped incoming
factor cannot be supplied without a certificate of the consecutive history. -/
def foldTwinStep (s : TrackedState) (t : ℕ) (hnext : NextNaturalFactor s t) : TrackedState :=
  foldTwinStepRaw s t (by rcases hnext with ⟨n, _, rfl⟩; omega)

theorem foldTwinStep_naturalState (n : ℕ) :
    foldTwinStep (naturalState n) (n + 2) (naturalState_next_input n) = naturalState (n + 1) :=
  rfl

theorem foldTwinStep_next {s : TrackedState} {t : ℕ} (hnext : NextNaturalFactor s t) :
    NextNaturalFactor (foldTwinStep s t hnext) (t + 1) := by
  rcases hnext with ⟨n, rfl, rfl⟩
  exact ⟨n + 1, rfl, by omega⟩

/-- The tracked scalar is positive at every finite stage of the natural
sweep. Start with `sol₀ = 1`. At each transition multiplication by the
positive retained fraction preserves positivity, regardless of whether
the next factor contributes a new shade or is already covered. -/
theorem iterate_foldTwinStep_sol_pos (n : ℕ) : 0 < (naturalState n).sol := by
  induction n with
  | zero => norm_num [naturalState, state0, sol0]
  | succ n ih =>
    exact foldTwinStepRaw_sol_pos (naturalState n) (n + 2) (by omega) ih

theorem foldTwinStep_sol_pos (s : TrackedState) (t : ℕ) (hnext : NextNaturalFactor s t) :
    0 < (foldTwinStep s t hnext).sol := by
  rcases hnext with ⟨n, rfl, rfl⟩
  exact iterate_foldTwinStep_sol_pos (n + 1)

theorem foldStep_beatAt (a b : Ostinato) (q : ℕ) :
    (foldStep a b).beatAt q = Beat.fold (a.beatAt q) (b.beatAt q) := by
  unfold foldStep beatAt
  rw [fromCycle_beatAt0]
  exact foldBeats_beatAt0 a b (q - 1)

theorem foldStep_only_hit_or_rest (a b : Ostinato) (q : ℕ) :
    (foldStep a b).beatAt q = Beat.hit ∨ (foldStep a b).beatAt q = Beat.complexRest := by
  rw [foldStep_beatAt]
  unfold Beat.fold
  split_ifs <;> simp

theorem naturalState_only_hit_or_rest (n q : ℕ) :
    (naturalState n).ost.beatAt q = Beat.hit ∨
      (naturalState n).ost.beatAt q = Beat.complexRest := by
  cases n with
  | zero => simp [naturalState, state0, empty, beatAt, beatAt0, period]
  | succ n => exact foldStep_only_hit_or_rest _ _ q

/-- General beatwise law for any `foldTwinStepRaw`:
a beat `q ≥ 3` remains open iff it was open in `s` AND `t` divides neither `q` nor `q - 2`. -/
private theorem foldTwinStepRaw_rest_iff_not_dvd (s : TrackedState) (t : ℕ) (ht : 2 ≤ t)
    (hbin : ∀ q, 1 ≤ q → s.ost.beatAt q = Beat.hit ∨ s.ost.beatAt q = Beat.complexRest)
    {q : ℕ} (hq : 3 ≤ q) :
    (foldTwinStepRaw s t ht).ost.beatAt q = Beat.complexRest ↔
      s.ost.beatAt q = Beat.complexRest ∧ ¬ (t ∣ q) ∧ ¬ (t ∣ (q - 2)) := by
  let inT := factor t ht
  let inTShift := shift2 inT
  let accA := foldStep s.ost inT
  have h1 : 1 ≤ q := by omega
  have hbinA : accA.beatAt q = Beat.hit ∨ accA.beatAt q = Beat.complexRest := by
    exact foldStep_only_hit_or_rest _ _ q
  have hInT : inT.beatAt q = Beat.hit ∨ inT.beatAt q = Beat.complexRest :=
    factor_only_hit_or_rest t ht h1
  have hInS : inTShift.beatAt q = Beat.hit ∨ inTShift.beatAt q = Beat.complexRest :=
    shift2_factor_only_hit_or_rest t ht h1
  have hrest_step : ∀ (a b : Ostinato),
      (a.beatAt q = Beat.hit ∨ a.beatAt q = Beat.complexRest) →
      (b.beatAt q = Beat.hit ∨ b.beatAt q = Beat.complexRest) →
      ((foldStep a b).beatAt q = Beat.complexRest ↔
        a.beatAt q = Beat.complexRest ∧ b.beatAt q = Beat.complexRest) := by
    intro a b ha hb
    rw [foldStep_beatAt, Beat.fold_eq_complexRest_iff]
    rcases ha with ha | ha <;> rcases hb with hb | hb <;> simp [ha, hb]
  have hshift_rest : inTShift.beatAt q = Beat.complexRest ↔ ¬ (t ∣ (q - 2)) := by
    have hhit := shift2_factor_hit_iff t ht h1
    have hmod_iff : q % t = 2 % t ↔ t ∣ (q - 2) := by
      rw [Nat.dvd_iff_mod_eq_zero]
      have hq_eq : q = (q - 2) + 2 := by omega
      constructor
      · intro h
        by_cases ht2 : t = 2
        · subst ht2; omega
        · have h2 : 2 % t = 2 := Nat.mod_eq_of_lt (by omega)
          rw [h2] at h
          have hm : ((q - 2) % t + 2) % t = 2 := by
            rw [Nat.mod_add_mod, ← hq_eq, h]
          set r := (q - 2) % t
          have hr_lt : r < t := Nat.mod_lt _ (by omega)
          by_cases hsum : r + 2 < t
          · rw [Nat.mod_eq_of_lt hsum] at hm; omega
          · have hsub : r + 2 = (r + 2 - t) + t := by omega
            rw [hsub, Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)] at hm
            omega
      · intro h
        rw [hq_eq, Nat.add_mod, h, zero_add, Nat.mod_mod]
    rcases hInS with hh | hr
    · have : t ∣ (q - 2) := hmod_iff.mp (hhit.mp hh)
      rw [hh]; exact ⟨fun hx => (by cases hx), fun hnd => False.elim (hnd this)⟩
    · have : ¬ (t ∣ (q - 2)) := by
        intro hd
        have hh : inTShift.beatAt q = Beat.hit := hhit.mpr (hmod_iff.mpr hd)
        rw [hr] at hh; cases hh
      rw [hr]; exact ⟨fun _ => this, fun _ => rfl⟩
  have hfac_rest : inT.beatAt q = Beat.complexRest ↔ ¬ (t ∣ q) :=
    factor_beatAt_eq_complexRest_iff t ht h1
  change (foldStep accA inTShift).beatAt q = Beat.complexRest ↔ _
  rw [hrest_step accA inTShift hbinA hInS, hrest_step s.ost inT (hbin q h1) hInT,
      hfac_rest, hshift_rest]
  tauto

/-- The two rotated shade tests implement the joint divisibility
condition for the flanks of a single candidate pair. A previously open
position remains open exactly when both sides survive the incoming factor. -/
theorem foldTwinStep_rest_iff_not_dvd (s : TrackedState) (t : ℕ)
    (hnext : NextNaturalFactor s t) {q : ℕ} (hq : 3 ≤ q) :
    (foldTwinStep s t hnext).ost.beatAt q = Beat.complexRest ↔
      s.ost.beatAt q = Beat.complexRest ∧ ¬ (t ∣ q) ∧ ¬ (t ∣ (q - 2)) := by
  rcases hnext with ⟨n, rfl, rfl⟩
  exact foldTwinStepRaw_rest_iff_not_dvd _ _ _
    (fun b _ => naturalState_only_hit_or_rest n b) hq

/-- A beat survives stage `n` exactly when neither flank is divisible by
any of the natural factors already processed, from `2` through `n + 1`. -/
theorem naturalState_rest_iff (n : ℕ) {q : ℕ} (hq : 3 ≤ q) :
    (naturalState n).ost.beatAt q = Beat.complexRest ↔
      ∀ t : ℕ, 2 ≤ t → t ≤ n + 1 → ¬ (t ∣ q) ∧ ¬ (t ∣ (q - 2)) := by
  induction n with
  | zero =>
    constructor
    · intro _ t ht hle
      omega
    · intro _
      simp [naturalState, state0, empty, beatAt, beatAt0, period]
  | succ n ih =>
    change (foldTwinStepRaw (naturalState n) (n + 2) (by omega)).ost.beatAt q = Beat.complexRest ↔ _
    rw [foldTwinStepRaw_rest_iff_not_dvd _ _ _ (fun b _ => naturalState_only_hit_or_rest n b) hq, ih]
    constructor
    · rintro ⟨hprev, hnew⟩ t ht hle
      by_cases heq : t = n + 2
      · simpa [heq] using hnew
      · exact hprev t ht (by omega)
    · intro h
      exact ⟨fun t ht hle => h t ht (by omega), h (n + 2) (by omega) (by omega)⟩

/-- The consecutive subdivision reaches the primality observation depth for
each positive position `q` at stage `sqrt(q) - 1`. Its recorded rank is
exactly `sqrt(q)`, the floor of the square root of the higher flank. -/
theorem naturalState_sqrt_rank (q : ℕ) (hq : 1 ≤ q) :
    (naturalState (q.sqrt - 1)).ost.largestFoldedRank = q.sqrt := by
  rw [naturalState_rank]
  have hs : 1 ≤ q.sqrt := Nat.le_sqrt.mpr (by omega)
  omega

/-- Observe each candidate pair at its own square-root cutoff. At that
stage the dual character certifies twin primality, since any composite
flank has a divisor at most the cutoff. For `q ≥ 5` both flank values
exceed the cutoff, so a prime flank has yet to meet its own factor. -/
theorem naturalState_sqrt_rest_iff_twin_prime {q : ℕ} (hq : 5 ≤ q) :
    (naturalState (q.sqrt - 1)).ost.beatAt q = Beat.complexRest ↔
      Nat.Prime (q - 2) ∧ Nat.Prime q := by
  have hs : 1 ≤ q.sqrt := Nat.le_sqrt.mpr (by omega)
  have hrank : q.sqrt - 1 + 1 = q.sqrt := by omega
  have hslt : q.sqrt < q - 2 := by
    apply Nat.sqrt_lt.mpr
    have hmul : 2 * (q - 2) < (q - 2) * (q - 2) :=
      Nat.mul_lt_mul_of_pos_right (by omega) (by omega)
    omega
  rw [naturalState_rest_iff (q.sqrt - 1) (by omega), hrank]
  constructor
  · intro h
    refine ⟨Nat.prime_def_le_sqrt.mpr ⟨by omega, ?_⟩,
      Nat.prime_def_le_sqrt.mpr ⟨by omega, ?_⟩⟩
    · intro t ht hle
      exact (h t ht (le_trans hle (Nat.sqrt_le_sqrt (Nat.sub_le q 2)))).2
    · intro t ht hle
      exact (h t ht hle).1
  · rintro ⟨hlo, hhi⟩ t ht hle
    constructor
    · intro hd
      have heq := (Nat.dvd_prime_two_le hhi ht).mp hd
      omega
    · intro hd
      have heq := (Nat.dvd_prime_two_le hlo ht).mp hd
      omega

/-- At subdivision cutoff `T`, the observation band is
`T² ≤ q < (T + 1)²`. Throughout this band the same accumulated
ostinato supplies the exact twin-primality character. As the sweep
increments `T`, these bands traverse the natural line. -/
theorem naturalState_square_band_rest_iff_twin_prime (T : ℕ) {q : ℕ} (hq : 5 ≤ q)
    (hlo : T * T ≤ q) (hhi : q < (T + 1) * (T + 1)) :
    (naturalState (T - 1)).ost.beatAt q = Beat.complexRest ↔
      Nat.Prime (q - 2) ∧ Nat.Prime q := by
  have hle : T ≤ q.sqrt := Nat.le_sqrt.mpr hlo
  have hlt : q.sqrt < T + 1 := Nat.sqrt_lt.mpr hhi
  have heq : q.sqrt = T := by omega
  simpa [heq] using naturalState_sqrt_rest_iff_twin_prime hq

/-- A composite next factor cannot remove a previously surviving beat:
its least prime factor has already been processed. -/
theorem naturalState_composite_step_rest_iff (n : ℕ) (hcomp : ¬ Nat.Prime (n + 2))
    {q : ℕ} (hq : 3 ≤ q) :
    (naturalState (n + 1)).ost.beatAt q = Beat.complexRest ↔
      (naturalState n).ost.beatAt q = Beat.complexRest := by
  rw [naturalState_rest_iff (n + 1) hq, naturalState_rest_iff n hq]
  constructor
  · intro h t ht hle
    exact h t ht (by omega)
  · intro h t ht hle
    by_cases heq : t = n + 2
    · subst t
      let p := (n + 2).minFac
      have hp : Nat.Prime p := Nat.minFac_prime (by omega)
      have hpdvd : p ∣ n + 2 := Nat.minFac_dvd _
      have hplt : p < n + 2 := by
        have hle := Nat.le_of_dvd (by omega : 0 < n + 2) hpdvd
        by_contra hnot
        have heq : p = n + 2 := by omega
        exact hcomp (heq ▸ hp)
      have hprev := h p hp.two_le (by omega)
      exact ⟨fun hd => hprev.1 (dvd_trans hpdvd hd), fun hd => hprev.2 (dvd_trans hpdvd hd)⟩
    · exact h t ht (by omega)

/-- Both inbound shadows leave the residue represented by beat `1` open. -/
theorem naturalState_beat_one_rest (n : ℕ) :
    (naturalState n).ost.beatAt 1 = Beat.complexRest := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have ht : 2 ≤ n + 2 := by omega
    have hf : (factor (n + 2) ht).beatAt 1 = Beat.complexRest := by
      apply (factor_beatAt_eq_complexRest_iff _ _ (by decide)).mpr
      intro hd
      have := Nat.le_of_dvd (by decide : 0 < 1) hd
      omega
    have hs : (shift2 (factor (n + 2) ht)).beatAt 1 = Beat.complexRest := by
      rcases shift2_factor_only_hit_or_rest (n + 2) ht (by decide : 1 ≤ 1) with hh | hr
      · have hm := (shift2_factor_hit_iff (n + 2) ht (by decide : 1 ≤ 1)).mp hh
        by_cases heq : n + 2 = 2
        · simp [heq] at hm
        · rw [Nat.mod_eq_of_lt (by omega : 1 < n + 2),
              Nat.mod_eq_of_lt (by omega : 2 < n + 2)] at hm
          omega
      · exact hr
    change (foldStep (foldStep (naturalState n).ost (factor (n + 2) ht))
      (shift2 (factor (n + 2) ht))).beatAt 1 = Beat.complexRest
    rw [foldStep_beatAt, foldStep_beatAt, ih, hf, hs]
    decide

theorem foldStep_period_dvd_lcm (a b : Ostinato) :
    (foldStep a b).period ∣ Nat.lcm a.period b.period := by
  change (foldStep a b).period ∣ span a b
  rw [← foldBeats_period a b]
  exact fromCycle_period_dvd (foldBeats a b).beats (foldBeats a b).nonempty
    (foldBeats a b).largestFoldedRank

private theorem foldTwinStepRaw_period_dvd_lcm (s : TrackedState) (t : ℕ) (ht : 2 ≤ t) :
    (foldTwinStepRaw s t ht).ost.period ∣ Nat.lcm s.ost.period t := by
  let a := foldStep s.ost (factor t ht)
  have ha := foldStep_period_dvd_lcm s.ost (factor t ht)
  rw [factor_period] at ha
  have hb := foldStep_period_dvd_lcm a (shift2 (factor t ht))
  rw [shift2_period, factor_period] at hb
  exact dvd_trans hb (Nat.lcm_dvd ha (Nat.dvd_lcm_right _ _))

/-- The minimized period has exactly the prime support of the processed prefix. -/
theorem naturalState_period_prime_iff (n p : ℕ) (hp : Nat.Prime p) :
    p ∣ (naturalState n).ost.period ↔ p ≤ n + 1 := by
  constructor
  · induction n with
    | zero =>
      intro hd
      exact False.elim (hp.not_dvd_one hd)
    | succ n ih =>
      intro hd
      have hper : (naturalState (n + 1)).ost.period ∣
          Nat.lcm (naturalState n).ost.period (n + 2) :=
        foldTwinStepRaw_period_dvd_lcm _ _ (by omega)
      have hlcm : Nat.lcm (naturalState n).ost.period (n + 2) ∣
          (naturalState n).ost.period * (n + 2) :=
        Nat.lcm_dvd (dvd_mul_right _ _) (dvd_mul_left _ _)
      rcases hp.dvd_mul.mp (dvd_trans hd (dvd_trans hper hlcm)) with hprev | hnew
      · have := ih hprev
        omega
      · exact Nat.le_of_dvd (by omega) hnew
  · intro hple
    by_contra hndvd
    haveI : NeZero p := ⟨hp.ne_zero⟩
    let L := (naturalState n).ost.period
    have hcop : Nat.Coprime L p := (hp.coprime_iff_not_dvd.mpr hndvd).symm
    have hunit : IsUnit ((L : ℕ) : ZMod p) := (ZMod.isUnit_iff_coprime L p).mpr hcop
    let k : ℕ := ((-((1 : ZMod p)) * (((L : ℕ) : ZMod p)⁻¹)).val)
    have hk_zero : ((1 + k * L : ℕ) : ZMod p) = 0 := by
      push_cast
      have hval : (k : ZMod p) = -(1 : ZMod p) * (((L : ℕ) : ZMod p)⁻¹) :=
        ZMod.natCast_zmod_val _
      have hinv : (((L : ℕ) : ZMod p)⁻¹) * (L : ZMod p) = 1 :=
        ZMod.inv_mul_of_unit _ hunit
      rw [hval, mul_assoc, hinv, mul_one, add_neg_cancel]
    have hpdvd : p ∣ 1 + k * L := (ZMod.natCast_eq_zero_iff _ _).mp hk_zero
    let q := 1 + (k + p) * L
    have hq : 3 ≤ q := by
      have hmul : k + p ≤ (k + p) * L :=
        Nat.le_mul_of_pos_right _ (naturalState n).ost.period_pos
      have := hp.two_le
      omega
    have hdvdq : p ∣ q := by
      dsimp [q]
      rw [Nat.add_mul, ← Nat.add_assoc]
      exact dvd_add hpdvd (dvd_mul_right _ _)
    have hrest : (naturalState n).ost.beatAt q = Beat.complexRest := by
      exact (beatAt_add_period (naturalState n).ost (b := 1) (by decide) (k + p)).trans
        (naturalState_beat_one_rest n)
    exact ((naturalState_rest_iff n hq).mp hrest p hp.two_le hple).1 hdvdq

/-- At the next natural factor, the gcd test is equivalent to primality. -/
theorem naturalState_coprime_iff_prime (n : ℕ) :
    Nat.Coprime (naturalState n).ost.period (n + 2) ↔ Nat.Prime (n + 2) := by
  constructor
  · intro hcop
    by_contra hcomp
    let p := (n + 2).minFac
    have hp : Nat.Prime p := Nat.minFac_prime (by omega)
    have hpdvd : p ∣ n + 2 := Nat.minFac_dvd _
    have hplt : p < n + 2 := by
      have hle := Nat.le_of_dvd (by omega : 0 < n + 2) hpdvd
      by_contra hnot
      have heq : p = n + 2 := by omega
      exact hcomp (heq ▸ hp)
    have hpL := (naturalState_period_prime_iff n p hp).mpr (by omega)
    have hpG := Nat.dvd_gcd hpL hpdvd
    rw [hcop.gcd_eq_one] at hpG
    exact hp.not_dvd_one hpG
  · intro hp
    refine (hp.coprime_iff_not_dvd.mpr ?_).symm
    intro hd
    have := (naturalState_period_prime_iff n (n + 2) hp).mp hd
    omega

theorem nextNaturalFactor_coprime_iff_prime {s : TrackedState} {t : ℕ}
    (hnext : NextNaturalFactor s t) :
    Nat.Coprime s.ost.period t ↔ Nat.Prime t := by
  rcases hnext with ⟨n, rfl, rfl⟩
  exact naturalState_coprime_iff_prime n

/-- A composite next factor leaves the tracked density unchanged. -/
theorem foldTwinStep_composite_sol (s : TrackedState) (t : ℕ)
    (hnext : NextNaturalFactor s t) (hcomp : ¬ Nat.Prime t) :
    (foldTwinStep s t hnext).sol = s.sol := by
  have hcop : ¬ Nat.Coprime s.ost.period t := by
    intro h
    exact hcomp ((nextNaturalFactor_coprime_iff_prime hnext).mp h)
  change s.sol * twinSolFactor s.ost.period t = s.sol
  simp [twinSolFactor, hcop]

/-- Every fixed finite stage has arbitrarily large surviving candidates.
The open phase represented by beat 1 recurs at `1 + k * L` for every
cycle number `k`. The divisibility condition holds through that stage's
processed prefix. -/
theorem naturalState_unbounded_candidates (n B : ℕ) :
    ∃ q : ℕ, max B 2 < q ∧ (naturalState n).ost.beatAt q = Beat.complexRest ∧
      ∀ t : ℕ, 2 ≤ t → t ≤ n + 1 → ¬ (t ∣ q) ∧ ¬ (t ∣ (q - 2)) := by
  let o := (naturalState n).ost
  let k := max B 2 + 1
  let q := 1 + k * o.period
  have hq : max B 2 < q := by
    have hmul : k ≤ k * o.period := Nat.le_mul_of_pos_right _ o.period_pos
    omega
  have hrest : o.beatAt q = Beat.complexRest :=
    (beatAt_add_period o (b := 1) (by decide) k).trans (naturalState_beat_one_rest n)
  exact ⟨q, hq, hrest, (naturalState_rest_iff n (by omega)).mp hrest⟩

/-! ## CRT lift bijection, exact per-subdivision hit/miss split, and general conservation -/

/-- Exact CRT lift bijection: when `p` is prime and coprime to `L`, for any base
coordinate `r` the `p` lifts `r + k * L` (`k : Fin p`) visit every residue modulo `p`
exactly once. -/
theorem lifted_bijective_mod_prime {L p : ℕ} (hp : Nat.Prime p) (hcop : Nat.Coprime L p) (r : ℕ) :
    Function.Bijective (fun k : Fin p => ((r + k.val * L : ℕ) : ZMod p)) := by
  haveI : NeZero p := ⟨hp.ne_zero⟩
  refine (Fintype.bijective_iff_injective_and_card _).mpr ⟨?_, by simp⟩
  intro k₁ k₂ h
  push_cast at h
  have hmul : (k₁.val : ZMod p) * (L : ZMod p) = (k₂.val : ZMod p) * (L : ZMod p) :=
    add_left_cancel h
  have hunit : IsUnit ((L : ℕ) : ZMod p) := (ZMod.isUnit_iff_coprime L p).mpr hcop
  have hk : (k₁.val : ZMod p) = (k₂.val : ZMod p) := hunit.mul_right_cancel hmul
  apply Fin.ext
  have hv := congrArg ZMod.val hk
  simpa [ZMod.val_natCast, Nat.mod_eq_of_lt k₁.isLt, Nat.mod_eq_of_lt k₂.isLt] using hv

/-- Beatwise law for `foldTwinStepRaw` in `ZMod t`, valid for all `q ≥ 1` and `t ≥ 2`
(including `q = 1` and `q = 2`). -/
private theorem foldTwinStepRaw_rest_iff_zmod (s : TrackedState) (t : ℕ) (ht : 2 ≤ t)
    (hbin : ∀ q, 1 ≤ q → s.ost.beatAt q = Beat.hit ∨ s.ost.beatAt q = Beat.complexRest)
    {q : ℕ} (hq : 1 ≤ q) :
    (foldTwinStepRaw s t ht).ost.beatAt q = Beat.complexRest ↔
      s.ost.beatAt q = Beat.complexRest ∧
      ((q : ℕ) : ZMod t) ≠ 0 ∧
      ((q : ℕ) : ZMod t) ≠ (2 : ZMod t) := by
  haveI : NeZero t := ⟨by omega⟩
  let inT := factor t ht
  let inTShift := shift2 inT
  let accA := foldStep s.ost inT
  have hbinA : accA.beatAt q = Beat.hit ∨ accA.beatAt q = Beat.complexRest :=
    foldStep_only_hit_or_rest _ _ q
  have hInT : inT.beatAt q = Beat.hit ∨ inT.beatAt q = Beat.complexRest :=
    factor_only_hit_or_rest t ht hq
  have hInS : inTShift.beatAt q = Beat.hit ∨ inTShift.beatAt q = Beat.complexRest :=
    shift2_factor_only_hit_or_rest t ht hq
  have hrest_step : ∀ (a b : Ostinato),
      (a.beatAt q = Beat.hit ∨ a.beatAt q = Beat.complexRest) →
      (b.beatAt q = Beat.hit ∨ b.beatAt q = Beat.complexRest) →
      ((foldStep a b).beatAt q = Beat.complexRest ↔
        a.beatAt q = Beat.complexRest ∧ b.beatAt q = Beat.complexRest) := by
    intro a b ha hb
    rw [foldStep_beatAt, Beat.fold_eq_complexRest_iff]
    rcases ha with ha | ha <;> rcases hb with hb | hb <;> simp [ha, hb]
  have hfac_rest : inT.beatAt q = Beat.complexRest ↔ ((q : ℕ) : ZMod t) ≠ 0 := by
    rw [factor_beatAt_eq_complexRest_iff t ht hq]
    exact not_congr (ZMod.natCast_eq_zero_iff q t).symm
  have hshift_rest : inTShift.beatAt q = Beat.complexRest ↔ ((q : ℕ) : ZMod t) ≠ (2 : ZMod t) := by
    have hhit := shift2_factor_hit_iff t ht hq
    have hz : q % t = 2 % t ↔ ((q : ℕ) : ZMod t) = (2 : ZMod t) := by
      constructor
      · intro hm
        have := congrArg (fun x : ℕ => (x : ZMod t)) hm
        simpa [ZMod.natCast_mod] using this
      · intro heq
        have hv := congrArg ZMod.val heq
        simpa [ZMod.val_natCast, show (2 : ZMod t).val = 2 % t by
          simpa using ZMod.val_natCast (n := t) 2] using hv
    rcases hInS with hh | hr
    · have hEq := hz.mp (hhit.mp hh)
      rw [hh]; exact ⟨fun hx => (by cases hx), fun hne => False.elim (hne hEq)⟩
    · have hne : ((q : ℕ) : ZMod t) ≠ (2 : ZMod t) := by
        intro hEq
        have hh := hhit.mpr (hz.mpr hEq)
        rw [hr] at hh; cases hh
      rw [hr]; exact ⟨fun _ => hne, fun _ => rfl⟩
  change (foldStep accA inTShift).beatAt q = Beat.complexRest ↔ _
  rw [hrest_step accA inTShift hbinA hInS, hrest_step s.ost inT (hbin q hq) hInT,
      hfac_rest, hshift_rest]
  tauto

/-- A beat that is already `hit` remains `hit` after `foldTwinStepRaw`. -/
private theorem foldTwinStepRaw_hit_of_hit (s : TrackedState) (t : ℕ) (ht : 2 ≤ t)
    {q : ℕ} (hhit : s.ost.beatAt q = Beat.hit) :
    (foldTwinStepRaw s t ht).ost.beatAt q = Beat.hit := by
  change (foldStep (foldStep s.ost (factor t ht)) (shift2 (factor t ht))).beatAt q = Beat.hit
  rw [foldStep_beatAt, foldStep_beatAt, hhit]
  cases (factor t ht).beatAt q <;> cases (shift2 (factor t ht)).beatAt q <;> decide

/-- Exact hit and miss counts on the `p` lifts of any prior `complexRest` residue `b`
at a certified prime step `p`. For `p = 2`, 1 lift is `hit` and 1 is `complexRest`;
for every odd prime `p ≥ 3`, 2 lifts are `hit` and `p - 2` are `complexRest`. -/
theorem prime_step_lift_counts (s : TrackedState) (p : ℕ)
    (hnext : NextNaturalFactor s p) (hp : Nat.Prime p)
    {b : ℕ} (hb : 1 ≤ b) (hrest : s.ost.beatAt b = Beat.complexRest) :
    (Finset.univ.filter (fun k : Fin p =>
      (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.complexRest)).card =
        (if p = 2 then 1 else p - 2) ∧
    (Finset.univ.filter (fun k : Fin p =>
      (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.hit)).card =
        (if p = 2 then 1 else 2) := by
  haveI : NeZero p := ⟨hp.ne_zero⟩
  have hcop : Nat.Coprime s.ost.period p := (nextNaturalFactor_coprime_iff_prime hnext).mpr hp
  have hbin : ∀ q, 1 ≤ q → s.ost.beatAt q = Beat.hit ∨ s.ost.beatAt q = Beat.complexRest := by
    rcases hnext with ⟨n, rfl, rfl⟩
    exact fun q _ => naturalState_only_hit_or_rest n q
  have hbin' : ∀ q, (foldTwinStep s p hnext).ost.beatAt q = Beat.hit ∨
      (foldTwinStep s p hnext).ost.beatAt q = Beat.complexRest := by
    rcases hnext with ⟨n, rfl, rfl⟩
    exact fun q => naturalState_only_hit_or_rest (n + 1) q
  let e : Fin p ≃ ZMod p :=
    Equiv.ofBijective (fun k : Fin p => ((b + k.val * s.ost.period : ℕ) : ZMod p))
      (lifted_bijective_mod_prime hp hcop b)
  have hopen_eq : (Finset.univ.filter (fun k : Fin p =>
      (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.complexRest)).card =
      ((Finset.univ.erase (0 : ZMod p)).erase (2 : ZMod p)).card := by
    refine Finset.card_bij (fun k _ => e k) ?_ ?_ ?_
    · intro k hk
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hk
      have hz := (foldTwinStepRaw_rest_iff_zmod s p hp.two_le hbin (by omega : 1 ≤ b + k.val * s.ost.period)).mp hk
      simp only [Finset.mem_erase, Finset.mem_univ, and_true, e, Equiv.ofBijective_apply]
      exact ⟨hz.2.2, hz.2.1⟩
    · intro k₁ _ k₂ _ heq
      exact e.injective heq
    · intro x hx
      refine ⟨e.symm x, ?_, e.apply_symm_apply x⟩
      simp only [Finset.mem_erase, Finset.mem_univ, and_true] at hx
      simp only [Finset.mem_filter, Finset.mem_univ, true_and]
      have hprev : s.ost.beatAt (b + (e.symm x).val * s.ost.period) = Beat.complexRest :=
        (beatAt_add_period s.ost hb (e.symm x).val).trans hrest
      have happ : ((b + (e.symm x).val * s.ost.period : ℕ) : ZMod p) = x := e.apply_symm_apply x
      exact (foldTwinStepRaw_rest_iff_zmod s p hp.two_le hbin
        (by omega : 1 ≤ b + (e.symm x).val * s.ost.period)).mpr
        ⟨hprev, by rw [happ]; exact hx.2, by rw [happ]; exact hx.1⟩
  have hopen_card :
      ((Finset.univ.erase (0 : ZMod p)).erase (2 : ZMod p)).card = (if p = 2 then 1 else p - 2) := by
    by_cases hp2 : p = 2
    · subst hp2
      have h20 : (2 : ZMod 2) = 0 := by decide
      simp [h20, ZMod.card]
    · have h2ne0 : (2 : ZMod p) ≠ 0 := by
        intro h
        have hd : p ∣ 2 := (ZMod.natCast_eq_zero_iff 2 p).mp h
        have hle := Nat.le_of_dvd (by decide : 0 < 2) hd
        have := hp.two_le
        omega
      have hmem : (2 : ZMod p) ∈ (Finset.univ.erase (0 : ZMod p)) :=
        Finset.mem_erase.mpr ⟨h2ne0, Finset.mem_univ _⟩
      rw [if_neg hp2, Finset.card_erase_of_mem hmem, Finset.card_erase_of_mem (Finset.mem_univ _),
          Finset.card_univ, ZMod.card]
      omega
  have hsum :
      (Finset.univ.filter (fun k : Fin p =>
        (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.complexRest)).card +
      (Finset.univ.filter (fun k : Fin p =>
        (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.hit)).card = p := by
    have hdisj : Disjoint
        (Finset.univ.filter (fun k : Fin p =>
          (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.complexRest))
        (Finset.univ.filter (fun k : Fin p =>
          (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.hit)) := by
      refine Finset.disjoint_filter.mpr ?_
      intro k _ hr hh
      rw [hr] at hh; cases hh
    have hunion :
        Finset.univ.filter (fun k : Fin p =>
          (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.complexRest) ∪
        Finset.univ.filter (fun k : Fin p =>
          (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.hit) =
        Finset.univ := by
      ext k
      simp only [Finset.mem_union, Finset.mem_filter, Finset.mem_univ, true_and, iff_true]
      exact (hbin' (b + k.val * s.ost.period)).symm
    rw [← Finset.card_union_of_disjoint hdisj, hunion, Finset.card_univ, Fintype.card_fin]
  have hopen : (Finset.univ.filter (fun k : Fin p =>
      (foldTwinStep s p hnext).ost.beatAt (b + k.val * s.ost.period) = Beat.complexRest)).card =
      (if p = 2 then 1 else p - 2) := hopen_eq.trans hopen_card
  refine ⟨hopen, ?_⟩
  by_cases hp2 : p = 2
  · simp [hp2] at hopen hsum ⊢; omega
  · have := hp.two_le
    simp [hp2] at hopen hsum ⊢; omega

/-- `openCount o` equals the filtered cardinality of `complexRest` indices in `Fin o.period`. -/
theorem openCount_eq_card_fin (o : Ostinato) :
    openCount o = (Finset.univ.filter (fun i : Fin o.period => o.beatAt0 i.val = Beat.complexRest)).card := by
  unfold openCount beatAt0
  have hbij : (Finset.univ.filter (fun i : Fin o.period =>
      o.beats[i.val % o.period]'(Nat.mod_lt i.val o.nonempty) = Beat.complexRest)).card =
      (Finset.univ.filter (fun i : Fin o.beats.length => o.beats[i.val] = Beat.complexRest)).card := by
    refine Finset.card_bij (fun i _ => ⟨i.val, i.isLt⟩) ?_ ?_ ?_
    · intro i hi
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi ⊢
      have heq : o.beats[i.val % o.period]'(Nat.mod_lt i.val o.nonempty) =
          o.beats[i.val]'i.isLt := by congr 1; exact Nat.mod_eq_of_lt i.isLt
      exact heq.symm.trans hi
    · intro i₁ _ i₂ _ h
      exact Fin.ext (congrArg Fin.val h)
    · intro j hj
      refine ⟨⟨j.val, j.isLt⟩, ?_, Fin.ext rfl⟩
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hj ⊢
      have heq : o.beats[j.val % o.period]'(Nat.mod_lt j.val o.nonempty) =
          o.beats[j.val]'j.isLt := by congr 1; exact Nat.mod_eq_of_lt j.isLt
      exact heq.trans hj
  rw [hbij]
  have hlist : ∀ (xs : List Beat),
      xs.count Beat.complexRest =
      (Finset.univ.filter (fun i : Fin xs.length => xs[i.val] = Beat.complexRest)).card := by
    intro xs
    induction xs with
    | nil => simp
    | cons x xs ih =>
      simp only [List.count_cons, List.length_cons]
      have hcard :
          (Finset.univ.filter (fun i : Fin (xs.length + 1) => (x :: xs)[i.val] = Beat.complexRest)).card =
          (if x = Beat.complexRest then 1 else 0) +
          (Finset.univ.filter (fun i : Fin xs.length => xs[i.val] = Beat.complexRest)).card := by
        let f : Fin (xs.length + 1) → ℕ := fun i =>
          if (x :: xs)[i.val] = Beat.complexRest then 1 else 0
        have h1 : (Finset.univ.filter (fun i : Fin (xs.length + 1) =>
            (x :: xs)[i.val] = Beat.complexRest)).card = ∑ i : Fin (xs.length + 1), f i := by
          rw [Finset.card_filter]
        have h2 : (Finset.univ.filter (fun i : Fin xs.length =>
            xs[i.val] = Beat.complexRest)).card = ∑ i : Fin xs.length, f i.succ := by
          rw [Finset.card_filter]
          refine Finset.sum_congr rfl fun i _ => ?_
          simp [f]
        rw [h1, h2, Fin.sum_univ_succ f]
        simp [f]
      rw [hcard, ← ih]
      by_cases hx : x = Beat.complexRest <;> simp [hx, add_comm]
  exact hlist o.beats

/-- Density preservation over any positive multiple `m` of `o.period`. -/
theorem period_density_eq_of_dvd (o : Ostinato) {m : ℕ} (hm : 0 < m) (hdvd : o.period ∣ m) :
    (Finset.univ.filter (fun i : Fin m => o.beatAt0 i.val = Beat.complexRest)).card * o.period =
      openCount o * m := by
  rcases hdvd with ⟨q, hq⟩
  have hqpos : 0 < q := by
    by_contra h0
    have : q = 0 := by omega
    subst this; simp at hq; omega
  have hcard :
      (Finset.univ.filter (fun i : Fin m => o.beatAt0 i.val = Beat.complexRest)).card =
      openCount o * q := by
    rw [openCount_eq_card_fin]
    have hmul :
        (Finset.univ.filter (fun p : Fin o.period × Fin q =>
          o.beatAt0 p.1.val = Beat.complexRest)).card =
        (Finset.univ.filter (fun i : Fin o.period => o.beatAt0 i.val = Beat.complexRest)).card * q := by
      rw [show (Finset.univ.filter (fun p : Fin o.period × Fin q =>
            o.beatAt0 p.1.val = Beat.complexRest)) =
          (Finset.univ.filter (fun i : Fin o.period => o.beatAt0 i.val = Beat.complexRest)) ×ˢ
            (Finset.univ : Finset (Fin q)) by ext ⟨a, b⟩; simp,
          Finset.card_product, Finset.card_univ, Fintype.card_fin]
    rw [← hmul]
    refine Finset.card_bij
      (fun i _ => (⟨i.val % o.period, Nat.mod_lt _ o.period_pos⟩,
                   ⟨i.val / o.period, Nat.div_lt_of_lt_mul (hq ▸ i.isLt)⟩)) ?_ ?_ ?_
    · intro i hi
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi ⊢
      have hmod : (i.val % o.period) % o.period = i.val % o.period := Nat.mod_mod _ _
      change o.beats[(i.val % o.period) % o.period]'(Nat.mod_lt _ o.nonempty) = Beat.complexRest
      have heq_idx : (i.val % o.period) % o.period = i.val % o.period := hmod
      have h1 : o.beats[(i.val % o.period) % o.period]'(Nat.mod_lt _ o.nonempty) =
          o.beats[i.val % o.period]'(Nat.mod_lt _ o.nonempty) := by congr 1
      exact h1.trans hi
    · intro i₁ _ i₂ _ heq
      simp only [Prod.mk.injEq, Fin.mk.injEq] at heq
      apply Fin.ext
      calc i₁.val = o.period * (i₁.val / o.period) + i₁.val % o.period := (Nat.div_add_mod _ _).symm
        _ = o.period * (i₂.val / o.period) + i₂.val % o.period := by rw [heq.1, heq.2]
        _ = i₂.val := Nat.div_add_mod _ _
    · rintro ⟨r, k⟩ hrk
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hrk
      have hlt : r.val + k.val * o.period < m := by
        have h1 : k.val + 1 ≤ q := k.isLt
        have h2 : (k.val + 1) * o.period ≤ q * o.period := Nat.mul_le_mul_right _ h1
        rw [Nat.add_mul, one_mul] at h2
        have h3 : r.val < o.period := r.isLt
        have h4 : m = q * o.period := by rw [hq, Nat.mul_comm]
        omega
      refine ⟨⟨r.val + k.val * o.period, hlt⟩, ?_, ?_⟩
      · simp only [Finset.mem_filter, Finset.mem_univ, true_and]
        have hmod : (r.val + k.val * o.period) % o.period = r.val % o.period :=
          Nat.add_mul_mod_self_right r.val k.val o.period
        change o.beats[(r.val + k.val * o.period) % o.period]'(Nat.mod_lt _ o.nonempty) =
          Beat.complexRest
        have h1 : o.beats[(r.val + k.val * o.period) % o.period]'(Nat.mod_lt _ o.nonempty) =
            o.beats[r.val % o.period]'(Nat.mod_lt _ o.nonempty) := by congr 1
        exact h1.trans hrk
      · apply Prod.ext <;> apply Fin.ext
        · simp [Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt r.isLt]
        · simp [Nat.add_mul_div_right _ _ o.period_pos, Nat.div_eq_of_lt r.isLt]
  rw [hcard, hq]
  ring

/-- For every `n ≥ 1`, beat `2` is `hit` in `naturalState n`. -/
private theorem naturalState_beat_two_hit {n : ℕ} (hn : 1 ≤ n) :
    (naturalState n).ost.beatAt 2 = Beat.hit := by
  induction n with
  | zero => omega
  | succ n ih =>
    cases n with
    | zero => decide
    | succ m =>
      exact foldTwinStepRaw_hit_of_hit (naturalState (m + 1)) (m + 3) (by omega) (ih (by omega))

/-- A composite next factor leaves every beat `q ≥ 1` unchanged. -/
theorem naturalState_composite_step_beatAt_eq (n : ℕ) (hcomp : ¬ Nat.Prime (n + 2))
    {q : ℕ} (hq : 1 ≤ q) :
    (naturalState (n + 1)).ost.beatAt q = (naturalState n).ost.beatAt q := by
  have hn2 : 2 ≤ n := by
    by_contra hlt
    have hcases : n = 0 ∨ n = 1 := by omega
    rcases hcases with rfl | rfl
    · exact hcomp (by decide)
    · exact hcomp (by decide)
  by_cases hq1 : q = 1
  · subst hq1
    rw [naturalState_beat_one_rest (n + 1), naturalState_beat_one_rest n]
  · by_cases hq2 : q = 2
    · subst hq2
      rw [naturalState_beat_two_hit (by omega), naturalState_beat_two_hit (by omega)]
    · have hq3 : 3 ≤ q := by omega
      have hiff := naturalState_composite_step_rest_iff n hcomp hq3
      rcases naturalState_only_hit_or_rest n q with hh | hr
      · rcases naturalState_only_hit_or_rest (n + 1) q with hh' | hr'
        · rw [hh', hh]
        · have := hiff.mp hr'; rw [hh] at this; cases this
      · rw [hiff.mpr hr, hr]

/-- General all-stage conservation: `sol * period = openCount` holds at every stage
of the consecutive natural sweep. -/
theorem naturalState_conservation (n : ℕ) :
    (naturalState n).sol * ((naturalState n).ost.period : ℚ) =
      (openCount (naturalState n).ost : ℚ) := by
  induction n with
  | zero => exact state0_conservation
  | succ n ih =>
    set s := naturalState n
    set t := n + 2
    have ht : 2 ≤ t := by omega
    set next := naturalState (n + 1)
    by_cases htp : Nat.Prime t
    · -- Prime step: CRT lift bijection on period `L * t`.
      have hcop : Nat.Coprime s.ost.period t := (naturalState_coprime_iff_prime n).mpr htp
      have hper_dvd : next.ost.period ∣ s.ost.period * t := by
        have hd := foldTwinStepRaw_period_dvd_lcm s t ht
        rwa [hcop.lcm_eq_mul] at hd
      have hmul_pos : 0 < s.ost.period * t := Nat.mul_pos s.ost.period_pos (by omega)
      have hden := period_density_eq_of_dvd next.ost hmul_pos hper_dvd
      have hraw_count :
          (Finset.univ.filter (fun i : Fin (s.ost.period * t) =>
            next.ost.beatAt0 i.val = Beat.complexRest)).card =
          openCount s.ost * (if t = 2 then 1 else t - 2) := by
        let keep := if t = 2 then 1 else t - 2
        have hsum_bij :
            (Finset.univ.filter (fun i : Fin (s.ost.period * t) =>
              next.ost.beatAt0 i.val = Beat.complexRest)).card =
            (Finset.univ.filter (fun p : Fin s.ost.period × Fin t =>
              next.ost.beatAt (p.1.val + 1 + p.2.val * s.ost.period) = Beat.complexRest)).card := by
          refine Finset.card_bij
            (fun i _ => (⟨i.val % s.ost.period, Nat.mod_lt _ s.ost.period_pos⟩,
                         ⟨i.val / s.ost.period, Nat.div_lt_of_lt_mul i.isLt⟩)) ?_ ?_ ?_
          · intro i hi
            simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi ⊢
            unfold beatAt
            have heq : i.val % s.ost.period + 1 + i.val / s.ost.period * s.ost.period - 1 = i.val := by
              have hdm := Nat.div_add_mod i.val s.ost.period
              have hc : i.val / s.ost.period * s.ost.period = s.ost.period * (i.val / s.ost.period) :=
                Nat.mul_comm _ _
              omega
            rwa [heq]
          · intro i₁ _ i₂ _ heq
            simp only [Prod.mk.injEq, Fin.mk.injEq] at heq
            apply Fin.ext
            calc i₁.val = s.ost.period * (i₁.val / s.ost.period) + i₁.val % s.ost.period :=
                    (Nat.div_add_mod _ _).symm
              _ = s.ost.period * (i₂.val / s.ost.period) + i₂.val % s.ost.period := by
                    rw [heq.1, heq.2]
              _ = i₂.val := Nat.div_add_mod _ _
          · rintro ⟨r, k⟩ hrk
            simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hrk
            have hlt : r.val + k.val * s.ost.period < s.ost.period * t := by
              have h1 : k.val + 1 ≤ t := k.isLt
              have h2 : (k.val + 1) * s.ost.period ≤ t * s.ost.period := Nat.mul_le_mul_right _ h1
              rw [Nat.add_mul, one_mul] at h2
              have h3 : r.val < s.ost.period := r.isLt
              have h4 : s.ost.period * t = t * s.ost.period := Nat.mul_comm _ _
              omega
            refine ⟨⟨r.val + k.val * s.ost.period, hlt⟩, ?_, ?_⟩
            · simp only [Finset.mem_filter, Finset.mem_univ, true_and]
              unfold beatAt at hrk
              have heq : r.val + 1 + k.val * s.ost.period - 1 = r.val + k.val * s.ost.period := by omega
              rwa [heq] at hrk
            · apply Prod.ext <;> apply Fin.ext
              · simp [Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt r.isLt]
              · simp [Nat.add_mul_div_right _ _ s.ost.period_pos, Nat.div_eq_of_lt r.isLt]
        rw [hsum_bij, openCount_eq_card_fin]
        calc
          (Finset.univ.filter (fun p : Fin s.ost.period × Fin t =>
              next.ost.beatAt (p.1.val + 1 + p.2.val * s.ost.period) = Beat.complexRest)).card
              = ∑ r : Fin s.ost.period,
                  (Finset.univ.filter (fun k : Fin t =>
                    next.ost.beatAt (r.val + 1 + k.val * s.ost.period) = Beat.complexRest)).card := by
                simp only [Finset.card_eq_sum_ones, Finset.sum_filter, Fintype.sum_prod_type]
          _ = ∑ r : Fin s.ost.period,
                if s.ost.beatAt0 r.val = Beat.complexRest then keep else 0 := by
                refine Finset.sum_congr rfl ?_
                intro r _
                by_cases hopen : s.ost.beatAt0 r.val = Beat.complexRest
                · rw [if_pos hopen]
                  have hrest_r : s.ost.beatAt (r.val + 1) = Beat.complexRest := by
                    unfold beatAt; simpa using hopen
                  exact (prime_step_lift_counts s t (naturalState_next_input n) htp (by omega) hrest_r).1
                · rw [if_neg hopen]
                  have hhit_r : s.ost.beatAt (r.val + 1) = Beat.hit := by
                    rcases naturalState_only_hit_or_rest n (r.val + 1) with hh | hr
                    · exact hh
                    · exfalso; apply hopen; unfold beatAt at hr; simpa using hr
                  refine Finset.card_eq_zero.mpr (Finset.filter_eq_empty_iff.mpr ?_)
                  intro k _ hok
                  have hhit_k : s.ost.beatAt (r.val + 1 + k.val * s.ost.period) = Beat.hit :=
                    (beatAt_add_period s.ost (by omega) k.val).trans hhit_r
                  have hhit_next : next.ost.beatAt (r.val + 1 + k.val * s.ost.period) = Beat.hit :=
                    foldTwinStepRaw_hit_of_hit s t ht hhit_k
                  rw [hhit_next] at hok; cases hok
          _ = (Finset.univ.filter (fun r : Fin s.ost.period =>
                s.ost.beatAt0 r.val = Beat.complexRest)).card * keep := by
                rw [← Finset.sum_filter, Finset.sum_const, smul_eq_mul]
      rw [hraw_count] at hden
      have hdenQ : ((openCount s.ost : ℚ) * ((if t = 2 then 1 else t - 2 : ℕ) : ℚ)) *
          (next.ost.period : ℚ) = (openCount next.ost : ℚ) * ((s.ost.period : ℚ) * (t : ℚ)) := by
        exact_mod_cast hden
      have hsol_step : next.sol = s.sol * twinSolFactor s.ost.period t := rfl
      have htf : twinSolFactor s.ost.period t =
          ((if t = 2 then 1 else t - 2 : ℕ) : ℚ) / (t : ℚ) := by
        by_cases ht2 : t = 2
        · unfold twinSolFactor
          have hg : Nat.gcd s.ost.period t = 1 := hcop.gcd_eq_one
          rw [if_neg (by rw [hg]; decide), if_pos ht2, if_pos ht2, ht2]
          norm_num
        · have ht3 : 3 ≤ t := by have := htp.two_le; omega
          rw [twinSolFactor_eq_of_odd_coprime hcop ht3, if_neg ht2]
      have hLQ : (s.ost.period : ℚ) ≠ 0 := by exact_mod_cast s.ost.period_pos.ne'
      have htQ : (t : ℚ) ≠ 0 := by exact_mod_cast (show t ≠ 0 by omega)
      rw [hsol_step, htf]
      have hmul : s.sol * (((if t = 2 then 1 else t - 2 : ℕ) : ℚ) / (t : ℚ)) *
          (next.ost.period : ℚ) * ((s.ost.period : ℚ) * (t : ℚ)) =
          (openCount next.ost : ℚ) * ((s.ost.period : ℚ) * (t : ℚ)) := by
        calc s.sol * (((if t = 2 then 1 else t - 2 : ℕ) : ℚ) / (t : ℚ)) *
              (next.ost.period : ℚ) * ((s.ost.period : ℚ) * (t : ℚ))
            = (s.sol * (s.ost.period : ℚ)) * ((if t = 2 then 1 else t - 2 : ℕ) : ℚ) *
                (next.ost.period : ℚ) := by field_simp [htQ]
          _ = (openCount s.ost : ℚ) * ((if t = 2 then 1 else t - 2 : ℕ) : ℚ) *
                (next.ost.period : ℚ) := by rw [ih]
          _ = (openCount next.ost : ℚ) * ((s.ost.period : ℚ) * (t : ℚ)) := hdenQ
      exact mul_right_cancel₀ (mul_ne_zero hLQ htQ) hmul
    · -- Composite step: every beat is unchanged and `sol` is unchanged.
      let m := Nat.lcm s.ost.period t
      have hm_pos : 0 < m := Nat.lcm_pos s.ost.period_pos (by omega)
      have hden_s := period_density_eq_of_dvd s.ost hm_pos (Nat.dvd_lcm_left s.ost.period t)
      have hden_n := period_density_eq_of_dvd next.ost hm_pos
        (foldTwinStepRaw_period_dvd_lcm s t ht)
      have hfilter_eq :
          (Finset.univ.filter (fun i : Fin m => next.ost.beatAt0 i.val = Beat.complexRest)) =
          (Finset.univ.filter (fun i : Fin m => s.ost.beatAt0 i.val = Beat.complexRest)) := by
        ext i
        simp only [Finset.mem_filter, Finset.mem_univ, true_and]
        have hb := naturalState_composite_step_beatAt_eq n htp (q := i.val + 1) (by omega)
        unfold beatAt at hb
        simpa using congrArg (· = Beat.complexRest) hb
      rw [hfilter_eq] at hden_n
      have hsol_eq : next.sol = s.sol :=
        foldTwinStep_composite_sol s t (naturalState_next_input n) htp
      have hLQ : (s.ost.period : ℚ) ≠ 0 := by exact_mod_cast s.ost.period_pos.ne'
      have hmQ : (m : ℚ) ≠ 0 := by exact_mod_cast hm_pos.ne'
      have hden_sQ : (Finset.univ.filter (fun i : Fin m => s.ost.beatAt0 i.val = Beat.complexRest)).card *
          (s.ost.period : ℚ) = (openCount s.ost : ℚ) * (m : ℚ) := by exact_mod_cast hden_s
      have hden_nQ : (Finset.univ.filter (fun i : Fin m => s.ost.beatAt0 i.val = Beat.complexRest)).card *
          (next.ost.period : ℚ) = (openCount next.ost : ℚ) * (m : ℚ) := by exact_mod_cast hden_n
      rw [hsol_eq]
      have hmul : s.sol * (next.ost.period : ℚ) * ((s.ost.period : ℚ) * (m : ℚ)) =
          (openCount next.ost : ℚ) * ((s.ost.period : ℚ) * (m : ℚ)) := by
        calc s.sol * (next.ost.period : ℚ) * ((s.ost.period : ℚ) * (m : ℚ))
            = (s.sol * (s.ost.period : ℚ)) * (m : ℚ) * (next.ost.period : ℚ) := by ring
          _ = (openCount s.ost : ℚ) * (m : ℚ) * (next.ost.period : ℚ) := by rw [ih]
          _ = ((Finset.univ.filter (fun i : Fin m => s.ost.beatAt0 i.val = Beat.complexRest)).card *
                (s.ost.period : ℚ)) * (next.ost.period : ℚ) := by rw [hden_sQ]
          _ = ((Finset.univ.filter (fun i : Fin m => s.ost.beatAt0 i.val = Beat.complexRest)).card *
                (next.ost.period : ℚ)) * (s.ost.period : ℚ) := by ring
          _ = ((openCount next.ost : ℚ) * (m : ℚ)) * (s.ost.period : ℚ) := by rw [hden_nQ]
          _ = (openCount next.ost : ℚ) * ((s.ost.period : ℚ) * (m : ℚ)) := by ring
      exact mul_right_cancel₀ (mul_ne_zero hLQ hmQ) hmul

/-- Conservation corollary for any certified `foldTwinStep`. -/
theorem foldTwinStep_conservation (s : TrackedState) (t : ℕ) (hnext : NextNaturalFactor s t) :
    (foldTwinStep s t hnext).sol * ((foldTwinStep s t hnext).ost.period : ℚ) =
      (openCount (foldTwinStep s t hnext).ost : ℚ) := by
  rcases hnext with ⟨n, rfl, rfl⟩
  exact naturalState_conservation (n + 1)

/-- Positivity of `openCount` at every finite stage, from conservation and `0 < sol`. -/
theorem naturalState_openCount_pos (n : ℕ) : 0 < openCount (naturalState n).ost := by
  have hpos : (0 : ℚ) < (naturalState n).sol * ((naturalState n).ost.period : ℚ) :=
    mul_pos (iterate_foldTwinStep_sol_pos n) (by exact_mod_cast (naturalState n).ost.period_pos)
  have hq : (0 : ℚ) < (openCount (naturalState n).ost : ℚ) := by
    rwa [← naturalState_conservation n]
  exact_mod_cast hq

/-! ## Exact minimal period and `openCount` recurrence -/

private theorem minPeriod_le_of_period (beats : List Beat) (nonempty : 0 < beats.length)
    {p : ℕ} (hp : 0 < p) (hdvd : p ∣ beats.length)
    (hrot : beats.drop p = beats.take (beats.length - p)) :
    minPeriod beats ≤ p := by
  have hple : p ≤ beats.length := Nat.le_of_dvd nonempty hdvd
  by_cases heq : p = beats.length
  · subst heq; exact minPeriod_le beats
  · have hplt : p < beats.length := lt_of_le_of_ne hple heq
    unfold minPeriod
    dsimp only
    let pred : ℕ → Bool := fun n =>
      beats.length % n == 0 && beats.drop n == beats.take (beats.length - n)
    let cands : List ℕ := (List.range (beats.length - 1)).map (· + 1)
    have hp_pred : pred p = true := by
      simp [pred, Nat.mod_eq_zero_of_dvd hdvd, hrot]
    have hidx : p - 1 < beats.length - 1 := by omega
    cases hf : cands.find? pred with
    | none =>
      have hmem : p ∈ cands := by
        refine List.mem_map.mpr ⟨p - 1, List.mem_range.mpr hidx, by omega⟩
      have hfalse := List.find?_eq_none.mp hf p hmem
      simp [hp_pred] at hfalse
    | some m =>
      simp only [Option.getD_some]
      rcases List.find?_eq_some_iff_append.mp hf with ⟨_, xs, ys, hsplit, hnone⟩
      have hmem_p : p ∈ cands :=
        List.mem_map.mpr ⟨p - 1, List.mem_range.mpr hidx, by omega⟩
      by_contra hgt
      have hlt : p < m := Nat.lt_of_not_ge hgt
      have hm_lt : m - 1 < beats.length - 1 := by
        have hm_mem : m ∈ cands := by rw [hsplit]; simp
        rcases List.mem_map.mp hm_mem with ⟨j, hj, rfl⟩
        rw [List.mem_range] at hj; omega
      have hlen_xs : xs.length = m - 1 := by
        have hlt_cands : xs.length < cands.length := by rw [hsplit]; simp
        have hlt_range : xs.length < beats.length - 1 := by simpa [cands] using hlt_cands
        have hget : cands[xs.length]'hlt_cands = m := by simp [hsplit]
        have heq_m : xs.length + 1 = m := by
          have hmap : cands[xs.length]'hlt_cands = (List.range (beats.length - 1))[xs.length]'(by simpa using hlt_range) + 1 := by
            simp [cands]
          rw [hmap, List.getElem_range] at hget
          exact hget
        omega
      have hp_in_xs : p ∈ xs := by
        have hget_p : cands[p - 1]'(by simp [cands, hidx]) = p := by
          simp [cands]; omega
        have hp_lt_xs : p - 1 < xs.length := by omega
        have heq_p : xs[p - 1]'(hp_lt_xs) = p := by
          have h1 : cands[p - 1]'(by rw [hsplit]; simp; omega) = xs[p - 1]'hp_lt_xs := by
            simp [hsplit, List.getElem_append_left hp_lt_xs]
          exact h1.symm.trans hget_p
        exact heq_p ▸ List.getElem_mem hp_lt_xs
      have hfalse := hnone p hp_in_xs
      simp [hp_pred] at hfalse

private theorem period_eq_of_squarefree_and_primes {a b : ℕ} (ha : Squarefree a) (_ha0 : 0 < a)
    (hdiv : b ∣ a) (hprimes : ∀ p, Nat.Prime p → p ∣ a → p ∣ b) : b = a := by
  have hab : a ∣ b := by
    refine (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr ?_
    intro p k hp hpk
    by_cases hk0 : k = 0
    · subst hk0; simp
    · by_cases hk1 : k = 1
      · subst hk1
        simpa using hprimes p hp (by simpa using hpk)
      · have h2 : p * p ∣ a := by
          have hk2 : 2 ≤ k := by omega
          exact dvd_trans (by simpa [pow_two] using Nat.pow_dvd_pow p hk2) hpk
        exact False.elim (hp.not_isUnit (ha p h2))
  exact Nat.dvd_antisymm hdiv hab

private theorem composite_period_eq_of_squarefree (n : ℕ) (hcomp : ¬ Nat.Prime (n + 2))
    (hsq : Squarefree (naturalState n).ost.period) :
    (naturalState (n + 1)).ost.period = (naturalState n).ost.period := by
  set s := naturalState n
  set t := n + 2
  have ht : 2 ≤ t := by omega
  set accA := foldStep s.ost (factor t ht)
  set raw := foldBeats accA (shift2 (factor t ht))
  have hgcd_eq : Nat.gcd s.ost.period (naturalState (n + 1)).ost.period = s.ost.period :=
    period_eq_of_squarefree_and_primes hsq s.ost.period_pos
      (Nat.gcd_dvd_left _ _)
      (fun p hp hpL => Nat.dvd_gcd hpL
        ((naturalState_period_prime_iff (n + 1) p hp).mpr
          (le_trans ((naturalState_period_prime_iff n p hp).mp hpL) (by omega))))
  have hL_dvd_L' : s.ost.period ∣ (naturalState (n + 1)).ost.period :=
    hgcd_eq ▸ Nat.gcd_dvd_right s.ost.period (naturalState (n + 1)).ost.period
  have hL_dvd_raw : s.ost.period ∣ raw.beats.length :=
    dvd_trans hL_dvd_L' (fromCycle_period_dvd raw.beats raw.nonempty raw.largestFoldedRank)
  have hrot : raw.beats.drop s.ost.period =
      raw.beats.take (raw.beats.length - s.ost.period) := by
    apply List.ext_getElem
    · simp
    · intro j hj1 hj2
      rw [List.getElem_drop, List.getElem_take]
      have h1 : raw.beats[s.ost.period + j]'(by simp at hj1; omega) =
          raw.beatAt0 (s.ost.period + j) := by
        unfold beatAt0
        simp [Nat.mod_eq_of_lt (show s.ost.period + j < raw.period by
          simp at hj1; change _ < raw.beats.length; omega)]
      have h2 : raw.beats[j]'(by simp at hj2; omega) = raw.beatAt0 j := by
        unfold beatAt0
        simp [Nat.mod_eq_of_lt (show j < raw.period by
          simp at hj2; change _ < raw.beats.length; omega)]
      rw [h1, h2]
      have hb1 := naturalState_composite_step_beatAt_eq n hcomp (q := s.ost.period + j + 1) (by omega)
      have hb2 := naturalState_composite_step_beatAt_eq n hcomp (q := j + 1) (by omega)
      have heq_raw : ∀ i, raw.beatAt0 i = (naturalState (n + 1)).ost.beatAt0 i := by
        intro i
        change raw.beatAt0 i = (fromCycle raw.beats raw.nonempty raw.largestFoldedRank).beatAt0 i
        rw [fromCycle_beatAt0]
        unfold beatAt0; rfl
      rw [heq_raw, heq_raw]
      have heq1 : (naturalState (n + 1)).ost.beatAt0 (s.ost.period + j) =
          s.ost.beatAt0 (s.ost.period + j) := by
        unfold beatAt at hb1; simpa using hb1
      have heq2 : (naturalState (n + 1)).ost.beatAt0 j = s.ost.beatAt0 j := by
        unfold beatAt at hb2; simpa using hb2
      rw [heq1, heq2]
      unfold beatAt0
      congr 1
      rw [Nat.add_mod_left]
  have hle : (naturalState (n + 1)).ost.period ≤ s.ost.period := by
    change (fromCycle raw.beats raw.nonempty raw.largestFoldedRank).period ≤ s.ost.period
    rw [fromCycle_period]
    exact minPeriod_le_of_period raw.beats raw.nonempty s.ost.period_pos hL_dvd_raw hrot
  exact Nat.le_antisymm hle (Nat.le_of_dvd (naturalState (n + 1)).ost.period_pos hL_dvd_L')

/-- At every stage, the minimized period is squarefree, multiplies by `p` on each
prime step `p`, and is unchanged on each composite step. -/
theorem naturalState_period_step (n : ℕ) :
    Squarefree (naturalState n).ost.period ∧
    (Nat.Prime (n + 2) →
      (naturalState (n + 1)).ost.period = (naturalState n).ost.period * (n + 2)) ∧
    (¬ Nat.Prime (n + 2) →
      (naturalState (n + 1)).ost.period = (naturalState n).ost.period) := by
  have hsq : ∀ k, Squarefree (naturalState k).ost.period := by
    intro k
    induction k with
    | zero =>
      change Squarefree 1
      exact squarefree_one
    | succ k ih =>
      by_cases htp : Nat.Prime (k + 2)
      · have hcop : Nat.Coprime (naturalState k).ost.period (k + 2) :=
          (naturalState_coprime_iff_prime k).mpr htp
        have hdvd : (naturalState (k + 1)).ost.period ∣ (naturalState k).ost.period * (k + 2) := by
          have hd := foldTwinStepRaw_period_dvd_lcm (naturalState k) (k + 2) (by omega)
          rwa [hcop.lcm_eq_mul] at hd
        have hsq_mul : Squarefree ((naturalState k).ost.period * (k + 2)) :=
          (Nat.squarefree_mul hcop).mpr ⟨ih, htp.squarefree⟩
        exact hsq_mul.squarefree_of_dvd hdvd
      · rw [composite_period_eq_of_squarefree k htp ih]
        exact ih
  refine ⟨hsq n, ?_, fun hcomp => composite_period_eq_of_squarefree n hcomp (hsq n)⟩
  intro htp
  have hcop : Nat.Coprime (naturalState n).ost.period (n + 2) :=
    (naturalState_coprime_iff_prime n).mpr htp
  have hdvd : (naturalState (n + 1)).ost.period ∣ (naturalState n).ost.period * (n + 2) := by
    have hd := foldTwinStepRaw_period_dvd_lcm (naturalState n) (n + 2) (by omega)
    rwa [hcop.lcm_eq_mul] at hd
  have hsq_mul : Squarefree ((naturalState n).ost.period * (n + 2)) :=
    (Nat.squarefree_mul hcop).mpr ⟨hsq n, htp.squarefree⟩
  exact period_eq_of_squarefree_and_primes hsq_mul
    (Nat.mul_pos (naturalState n).ost.period_pos (by omega)) hdvd
    (fun p hp hpmul => (naturalState_period_prime_iff (n + 1) p hp).mpr (by
      rcases hp.dvd_mul.mp hpmul with h1 | h2
      · exact le_trans ((naturalState_period_prime_iff n p hp).mp h1) (by omega)
      · exact Nat.le_of_dvd (by omega) h2))

/-- Exact `openCount` recurrence: unchanged on composites, multiplied by `1` at `p = 2`
and by `p - 2` at every odd prime `p ≥ 3`. -/
theorem naturalState_openCount_step (n : ℕ) :
    (Nat.Prime (n + 2) →
      openCount (naturalState (n + 1)).ost =
        openCount (naturalState n).ost * (if n + 2 = 2 then 1 else n)) ∧
    (¬ Nat.Prime (n + 2) →
      openCount (naturalState (n + 1)).ost = openCount (naturalState n).ost) := by
  have hcons0 := naturalState_conservation n
  have hcons1 := naturalState_conservation (n + 1)
  have ⟨_, hper_p, hper_c⟩ := naturalState_period_step n
  constructor
  · intro htp
    have hcop : Nat.Coprime (naturalState n).ost.period (n + 2) :=
      (naturalState_coprime_iff_prime n).mpr htp
    have hper := hper_p htp
    have htf : twinSolFactor (naturalState n).ost.period (n + 2) =
        ((if n + 2 = 2 then 1 else n : ℕ) : ℚ) / ((n + 2 : ℕ) : ℚ) := by
      by_cases ht2 : n + 2 = 2
      · unfold twinSolFactor
        have hg : Nat.gcd (naturalState n).ost.period (n + 2) = 1 := hcop.gcd_eq_one
        rw [if_neg (by rw [hg]; decide), if_pos ht2, if_pos ht2, ht2]
        norm_num
      · have ht3 : 3 ≤ n + 2 := by have := htp.two_le; omega
        rw [twinSolFactor_eq_of_odd_coprime hcop ht3, if_neg ht2]
        simp
    have hq : (openCount (naturalState (n + 1)).ost : ℚ) =
        (openCount (naturalState n).ost : ℚ) * ((if n + 2 = 2 then 1 else n : ℕ) : ℚ) := by
      have htQ : ((n + 2 : ℕ) : ℚ) ≠ 0 := by exact_mod_cast (show n + 2 ≠ 0 by omega)
      calc (openCount (naturalState (n + 1)).ost : ℚ)
          = (naturalState (n + 1)).sol * ((naturalState (n + 1)).ost.period : ℚ) := hcons1.symm
        _ = (naturalState n).sol * twinSolFactor (naturalState n).ost.period (n + 2) *
              (((naturalState n).ost.period : ℚ) * ((n + 2 : ℕ) : ℚ)) := by
              change ((naturalState n).sol * twinSolFactor (naturalState n).ost.period (n + 2)) *
                ((naturalState (n + 1)).ost.period : ℚ) = _
              rw [hper]; push_cast; rfl
        _ = ((naturalState n).sol * ((naturalState n).ost.period : ℚ)) *
              ((if n + 2 = 2 then 1 else n : ℕ) : ℚ) := by
              rw [htf]; field_simp [htQ]
        _ = (openCount (naturalState n).ost : ℚ) * ((if n + 2 = 2 then 1 else n : ℕ) : ℚ) := by
              rw [hcons0]
    exact_mod_cast hq
  · intro hcomp
    have hper := hper_c hcomp
    have hsol : (naturalState (n + 1)).sol = (naturalState n).sol :=
      foldTwinStep_composite_sol (naturalState n) (n + 2) (naturalState_next_input n) hcomp
    have hq : (openCount (naturalState (n + 1)).ost : ℚ) = (openCount (naturalState n).ost : ℚ) := by
      rw [← hcons1, hsol, hper, hcons0]
    exact_mod_cast hq

theorem naturalState_one : naturalState 1 = state2 := by
  change foldTwinStepRaw state0 2 (by decide) = state2
  unfold foldTwinStepRaw state2
  simp only [TrackedState.mk.injEq]
  constructor
  · decide
  · norm_num [state0, sol0, sol2, sol2a, twinSolFactor, period, empty]

theorem naturalState_two : naturalState 2 = state6 := by
  change foldTwinStepRaw (naturalState 1) 3 (by decide) = state6
  rw [naturalState_one]
  unfold foldTwinStepRaw state6
  simp only [TrackedState.mk.injEq]
  constructor
  · decide
  · have hg : Nat.gcd 2 3 = 1 := by decide
    norm_num [state2, acc2_period, sol2, sol2a, sol0, sol6, sol6a, twinSolFactor, hg]

theorem state6_next_input_iff (t : ℕ) : NextNaturalFactor state6 t ↔ t = 4 := by
  constructor
  · intro hnext
    have hr := nextNaturalFactor_rank hnext
    have hstep : step state6.ost.largestFoldedRank = 4 := by decide
    exact hr.trans hstep
  · rintro rfl
    exact ⟨2, naturalState_two.symm, rfl⟩

/-- Concrete step checks continuing from `state6` along the natural sweep:
- `t = 4` (composite): keeps `L = 6`, `sol = 1/6`
- `t = 5` (prime): grows `L = 30`, `sol = 1/10`, `openCount = 3`
- `t = 6` (composite): keeps `L = 30`, `sol = 1/10` -/
def state30 : TrackedState := naturalState 4

private theorem state30_eq_fold :
    state30 = foldTwinStepRaw (foldTwinStepRaw state6 4 (by decide)) 5 (by decide) := by
  change foldTwinStepRaw (foldTwinStepRaw (naturalState 2) 4 (by decide)) 5 (by decide) = _
  rw [naturalState_two]

theorem check_step4_keeps :
    (naturalState 3).ost.period = 6 ∧ (naturalState 3).sol = 1 / 6 := by
  change (foldTwinStepRaw (naturalState 2) 4 (by decide)).ost.period = 6 ∧
    (foldTwinStepRaw (naturalState 2) 4 (by decide)).sol = 1 / 6
  rw [naturalState_two]
  constructor
  · decide
  · norm_num [foldTwinStepRaw, twinSolFactor, state6, sol6, sol6a, sol2, sol2a, sol0, acc6_period]
    decide

theorem check_state30 :
    state30.ost.period = 30 ∧ openCount state30.ost = 3 ∧ state30.sol = 1 / 10 := by
  rw [state30_eq_fold]
  refine ⟨by decide, by decide, ?_⟩
  have hL6 : (foldStep (foldStep acc6 (factor 4 (by decide))) (shift2 (factor 4 (by decide)))).period = 6 := by decide
  have hg64 : Nat.gcd 6 4 = 2 := by decide
  have hg65 : Nat.gcd 6 5 = 1 := by decide
  norm_num [foldTwinStepRaw, twinSolFactor, state6, sol6, sol6a, sol2, sol2a, sol0, acc6_period, hL6, hg64, hg65]

theorem check_step6_keeps :
    (naturalState 5).ost.period = 30 ∧ (naturalState 5).sol = 1 / 10 := by
  change (foldTwinStepRaw state30 6 (by decide)).ost.period = 30 ∧ _
  refine ⟨by decide, ?_⟩
  rcases check_state30 with ⟨hp, _, hs⟩
  change state30.sol * twinSolFactor state30.ost.period 6 = 1 / 10
  rw [hp, hs]
  have hg : Nat.gcd 30 6 = 6 := by decide
  norm_num [twinSolFactor, hg]

theorem state30_conservation :
    state30.sol * (state30.ost.period : ℚ) = (openCount state30.ost : ℚ) := by
  rcases check_state30 with ⟨hp, hc, hs⟩
  rw [hp, hc, hs]; norm_num

end NaturalLine

end Core
