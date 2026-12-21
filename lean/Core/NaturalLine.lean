import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Core.Beat
import Core.Subdivide

/-!
# Natural Line → Unbounded Check → Separated Folds (`2`, `2≫2`, `3`, `3≫2`) + `sol`

Formalizes `tools/decomp/natural-line.svg` up to period `6`, tracking the later
(higher) candidate `q` of twin pairs `(q - 2, q)`:
- `1A`: `unit`, `step`, `gen` (Peano generator `1, 2, 3, …`)
- `1B`: `step_gt`, `no_max`, `gen_unbounded`
- `2A` / `2B`: `acc2a` (after `factor 2`, `sol = 1/2`), `acc2` (after `factor 2 ≫ 2`, `sol = 1/2`)
- `2C`: `acc2_rest_iff` (`q % 2 = 1`)
- `3A` / `3B`: `acc6a` (after `factor 3`, `sol = 1/3`), `acc6` (after `factor 3 ≫ 2`, `sol = 1/6`)
- `3C`: concrete beat traces on `1..12` + `sol * period = openCount` conservation
- `4A`: `infinite_of_sol_pos` (derives `∀ k, ∃ q > k, open(acc, q)` directly from `0 < sol`)
        and `infinite_higher_twin_candidates`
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

/-- Rotate an ostinato forward by `2` beats so beat `q` reads the source at `q - 2 (mod L)`. -/
def shift2 (o : Ostinato) : Ostinato where
  beats := (List.range o.period).map (fun i => o.beatAt0 (i + o.period - 2 % o.period))
  nonempty := by simp [period]; exact o.nonempty
  largestFoldedRank := o.largestFoldedRank

theorem shift2_period (o : Ostinato) : (shift2 o).period = o.period := by
  simp [period, shift2]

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

/-- Number of surviving open (`complexRest`) beats in one period of `o`. -/
def openCount (o : Ostinato) : ℕ :=
  o.beats.count Beat.complexRest

/-- Helper: fold one ostinato step and reduce to minimal repeating period. -/
def foldStep (acc inbound : Ostinato) : Ostinato :=
  let raw := foldBeats acc inbound
  fromCycle raw.beats raw.nonempty raw.largestFoldedRank

/-- Paired state carrying the ostinato and its exact surviving density `sol : ℚ`. -/
structure TrackedState where
  ost : Ostinato
  sol : ℚ

/-! ## `0`: Start (`empty`, `sol₀ = 1`) -/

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

/-! ## `2B` / `2C`: Fold `factor 2 ≫ 2` separately (`sol₂ = 1/2 × 1 = 1/2`) -/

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

/-! ## `3A`: Fold `factor 3` (`sol₆a = 1/2 × 2/3 = 1/3`) -/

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

/-! ## `3B`: Fold `factor 3 ≫ 2` separately (`sol₆ = 1/3 × 1/2 = 1/6`) -/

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

/-! ## General Twin-Fold Procedure (Any New `t ≥ 2`, continuing from `state6`) -/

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

/-- General `sol` multiplier for a new `t ≥ 2` given incoming period `L`:
- composite `t` (`gcd(L, t) ≠ 1`): `× 1` (already covered)
- `t = 2`: `× 1/2` (`factor 2` and `factor 2 ≫ 2` coincide)
- odd prime `t ≥ 3` (`gcd(L, t) = 1`): `(t - 1)/t` (from `factor t`) × `(t - 2)/(t - 1)`
  (from `factor t ≫ 2`, guaranteed distinct by `odd_prime_not_dvd_both`) = `(t - 2)/t`. -/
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

/-- For any coprime (prime) fold step `t ≥ 2`, the shade multiplier lies strictly in `(0, 1)`. -/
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

/-- For every `t ≥ 2` (including composite `t`, where the multiplier is `1`),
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

/-- General twin-fold transition: separate `factor t` and `factor t ≫ 2`,
while scaling `sol` by `twinSolFactor L t`. -/
def foldTwinStep (s : TrackedState) (t : ℕ) (ht : 2 ≤ t) : TrackedState :=
  let inT      := factor t ht
  let inTShift := shift2 inT
  let accA     := foldStep s.ost inT
  let acc'     := foldStep accA inTShift
  let sol'     := s.sol * twinSolFactor s.ost.period t
  ⟨acc', sol'⟩

theorem foldTwinStep_sol_pos (s : TrackedState) (t : ℕ) (ht : 2 ≤ t) (hpos : 0 < s.sol) :
    0 < (foldTwinStep s t ht).sol := by
  exact mul_pos hpos (twinSolFactor_pos ht)

/-- No finite number of `foldTwinStep`s can ever reduce `sol` to `0`. -/
theorem iterate_foldTwinStep_sol_pos (s : TrackedState) (hpos : 0 < s.sol) :
    ∀ ts : List ℕ, (∀ t ∈ ts, 2 ≤ t) →
      0 < (ts.foldl (fun st t =>
        if ht : 2 ≤ t then foldTwinStep st t ht else st) s).sol := by
  intro ts hts
  induction ts generalizing s with
  | nil => simpa using hpos
  | cons t rest ih =>
    simp only [List.foldl_cons]
    have ht : 2 ≤ t := hts t (by simp)
    rw [dif_pos ht]
    exact ih (foldTwinStep s t ht) (foldTwinStep_sol_pos s t ht hpos)
      (fun x hx => hts x (by simp [hx]))

/-- General beatwise law for any `foldTwinStep`:
a beat `q ≥ 3` remains open iff it was open in `s` AND `t` divides neither `q` nor `q - 2`. -/
theorem foldTwinStep_rest_iff_not_dvd (s : TrackedState) (t : ℕ) (ht : 2 ≤ t)
    (hbin : ∀ q, 1 ≤ q → s.ost.beatAt q = Beat.hit ∨ s.ost.beatAt q = Beat.complexRest)
    {q : ℕ} (hq : 3 ≤ q) :
    (foldTwinStep s t ht).ost.beatAt q = Beat.complexRest ↔
      s.ost.beatAt q = Beat.complexRest ∧ ¬ (t ∣ q) ∧ ¬ (t ∣ (q - 2)) := by
  let inT := factor t ht
  let inTShift := shift2 inT
  let accA := foldStep s.ost inT
  have h1 : 1 ≤ q := by omega
  have hfold_beat : ∀ (a b : Ostinato),
      (foldStep a b).beatAt q = Beat.fold (a.beatAt q) (b.beatAt q) := by
    intro a b
    unfold foldStep beatAt
    rw [fromCycle_beatAt0]
    exact foldBeats_beatAt0 a b (q - 1)
  have hbinA : accA.beatAt q = Beat.hit ∨ accA.beatAt q = Beat.complexRest := by
    rw [hfold_beat]
    unfold Beat.fold
    split_ifs <;> simp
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
    rw [hfold_beat, Beat.fold_eq_complexRest_iff]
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

/-- Concrete step checks continuing from `state6`:
- `t = 4` (composite): keeps `L = 6`, `sol = 1/6`
- `t = 5` (prime): grows `L = 30`, `sol = 1/10`, `openCount = 3`
- `t = 6` (composite): keeps `L = 30`, `sol = 1/10` -/
def state30 : TrackedState :=
  let s4 := foldTwinStep state6 4 (by decide)
  foldTwinStep s4 5 (by decide)

theorem check_step4_keeps :
    let s4 := foldTwinStep state6 4 (by decide)
    s4.ost.period = 6 ∧ s4.sol = 1 / 6 := by
  constructor
  · decide
  · norm_num [foldTwinStep, twinSolFactor, state6, sol6, sol6a, sol2, sol2a, sol0, acc6_period]
    decide

theorem check_state30 :
    state30.ost.period = 30 ∧ openCount state30.ost = 3 ∧ state30.sol = 1 / 10 := by
  refine ⟨by decide, by decide, ?_⟩
  have hL6 : (foldStep (foldStep acc6 (factor 4 (by decide))) (shift2 (factor 4 (by decide)))).period = 6 := by decide
  have hg64 : Nat.gcd 6 4 = 2 := by decide
  have hg65 : Nat.gcd 6 5 = 1 := by decide
  norm_num [state30, foldTwinStep, twinSolFactor, state6, sol6, sol6a, sol2, sol2a, sol0, acc6_period, hL6, hg64, hg65]

theorem state30_conservation :
    state30.sol * (state30.ost.period : ℚ) = (openCount state30.ost : ℚ) := by
  rcases check_state30 with ⟨hp, hc, hs⟩
  rw [hp, hc, hs]; norm_num

end NaturalLine

end Core
