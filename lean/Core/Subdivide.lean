import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Core.Beat

/-!
# Subdivide (Ostinato Fold & Prime Coverage Invariant)

Formalizes the exact operator stack and assertions in `tools/decomp/subdivide.svg`:
- Core construction column:
  - `1A`: `factor t` (single-factor ostinato of length `R = t`)
  - `2A`: `span` (`Nat.lcm L R`)
  - `2B`: `foldBeats` (pairwise `Beat.fold` over `span`)
  - `2C`: `fromCycle` / `subdivide` (minimal repeating period `L′`)
- Right-hand assertions:
  - `1B`: `2 ≤ t`
  - `1C`: `modSum_eq_zero_iff` (`Σ (L mod p) == 0 ↔ ∀ p ∈ ps, p ∣ L`) & `CoversPrimesBelow acc t`
  - `1D`: `IsSingleFactor (factor t ht)`
  - `2D`: `coprime_iff_prime_of_covers` (`gcd(L, t) = 1 ↔ Nat.Prime t`)
  - `3A`: `CoversPrimesBelow (subdivide acc t ht) (t + 1)` (prime divisibility of `L′` via `obs3`)
  - `3B–3C`: `subdivide_hit_iff`, `subdivide_hits_all_multiples`, `subdivide_composite_covered`,
             and `subdivide_beat_one_rest`
-/

namespace Core

/-- Finite nonempty periodic cycle of `Beat`s paired with `largestFoldedRank`. -/
structure Ostinato where
  beats : List Beat
  nonempty : 0 < beats.length
  largestFoldedRank : ℕ
  deriving DecidableEq, Repr

namespace Ostinato

def period (o : Ostinato) : ℕ :=
  o.beats.length

theorem period_pos (o : Ostinato) : 0 < o.period :=
  o.nonempty

/-- 0-based cyclic lookup (`i % period`). -/
def beatAt0 (o : Ostinato) (i : ℕ) : Beat :=
  o.beats[i % o.period]' (Nat.mod_lt i o.nonempty)

/-- 1-based cyclic lookup (`b ≥ 1` maps to `(b - 1) % period`). -/
def beatAt (o : Ostinato) (b : ℕ) : Beat :=
  o.beatAt0 (b - 1)

theorem beatAt_add_period (o : Ostinato) {b : ℕ} (hb : 1 ≤ b) (k : ℕ) :
    o.beatAt (b + k * o.period) = o.beatAt b := by
  unfold beatAt beatAt0
  have h : b + k * o.period - 1 = (b - 1) + k * o.period := by omega
  have hmod : ((b - 1) + k * o.period) % o.period = (b - 1) % o.period := by
    rw [Nat.add_mul_mod_self_right]
  congr 1
  rw [h, hmod]

/-- Helper for `1C` & `3A`: sum of remainders `Σ (L mod p)`. -/
def modSum (L : ℕ) (ps : List ℕ) : ℕ :=
  ps.foldl (fun s p => s + L % p) 0

private theorem foldl_add_mod_eq_zero (L init : ℕ) (ps : List ℕ) :
    ps.foldl (fun s p => s + L % p) init = 0 ↔ init = 0 ∧ ∀ p ∈ ps, p ∣ L := by
  induction ps generalizing init with
  | nil => simp
  | cons p ps ih =>
    simp only [List.foldl_cons, ih, List.mem_cons, forall_eq_or_imp]
    constructor
    · rintro ⟨hsum, hrest⟩
      have hi : init = 0 := by omega
      have hm : L % p = 0 := by omega
      exact ⟨hi, Nat.dvd_of_mod_eq_zero hm, hrest⟩
    · rintro ⟨hi, hp, hrest⟩
      have hm : L % p = 0 := Nat.mod_eq_zero_of_dvd hp
      exact ⟨by omega, hrest⟩

/-- Section `1C` / `3A`: `Σ (L mod p) = 0 ↔ ∀ p ∈ ps, p ∣ L`. -/
theorem modSum_eq_zero_iff (L : ℕ) (ps : List ℕ) :
    modSum L ps = 0 ↔ ∀ p ∈ ps, p ∣ L := by
  simpa [modSum] using foldl_add_mod_eq_zero L 0 ps

/-- Section `1A` (`factor`, given `1B`: `2 ≤ t`):
elementary single-factor ostinato of length `R = t`,
with `complexRest` at `1..t-1` and `hit` at beat `t`. -/
def factor (t : ℕ) (ht : 2 ≤ t) : Ostinato where
  beats := (List.range t).map (fun i => if i + 1 == t then Beat.hit else Beat.complexRest)
  nonempty := by simp; omega
  largestFoldedRank := t

theorem factor_period (t : ℕ) (ht : 2 ≤ t) : (factor t ht).period = t := by
  simp [period, factor]

theorem factor_beatAt0 (t : ℕ) (ht : 2 ≤ t) (i : ℕ) :
    (factor t ht).beatAt0 i =
      if i % t + 1 == t then Beat.hit else Beat.complexRest := by
  unfold beatAt0 factor
  have hlen :
      ((List.range t).map (fun j => if j + 1 == t then Beat.hit else Beat.complexRest)).length = t := by
    simp
  simp only [period, hlen, List.getElem_map, List.getElem_range]

theorem factor_beatAt_eq_hit_iff (t : ℕ) (ht : 2 ≤ t) {b : ℕ} (hb : 1 ≤ b) :
    (factor t ht).beatAt b = Beat.hit ↔ t ∣ b := by
  unfold beatAt
  rw [factor_beatAt0 t ht (b - 1)]
  constructor
  · intro h
    by_cases heq : (b - 1) % t + 1 == t
    · have heq' : (b - 1) % t + 1 = t := by simpa using heq
      have hmod : b % t = 0 := by
        have hsucc : b = (b - 1) + 1 := by omega
        rw [hsucc, ← Nat.mod_add_mod, heq', Nat.mod_self]
      exact Nat.dvd_of_mod_eq_zero hmod
    · simp [heq] at h
  · intro hdvd
    have heq : (b - 1) % t + 1 = t := by
      rcases hdvd with ⟨k, hk⟩
      have hkpos : 0 < k := by
        by_contra hk0
        have : k = 0 := by omega
        subst this
        omega
      have htk : b = t * (k - 1) + t := by
        calc b = t * k := hk
          _ = t * ((k - 1) + 1) := by congr 1; omega
          _ = t * (k - 1) + t := by rw [Nat.mul_add, mul_one]
      have hsub : b - 1 = t * (k - 1) + (t - 1) := by omega
      rw [hsub, Nat.mul_add_mod, Nat.mod_eq_of_lt (by omega)]
      omega
    simp [heq]

theorem factor_beatAt_eq_complexRest_iff (t : ℕ) (ht : 2 ≤ t) {b : ℕ} (hb : 1 ≤ b) :
    (factor t ht).beatAt b = Beat.complexRest ↔ ¬ (t ∣ b) := by
  rw [← factor_beatAt_eq_hit_iff t ht hb]
  unfold beatAt
  rw [factor_beatAt0 t ht (b - 1)]
  split_ifs <;> simp

theorem factor_only_hit_or_rest (t : ℕ) (ht : 2 ≤ t) {b : ℕ} (hb : 1 ≤ b) :
    (factor t ht).beatAt b = Beat.hit ∨ (factor t ht).beatAt b = Beat.complexRest := by
  by_cases h : t ∣ b
  · exact Or.inl ((factor_beatAt_eq_hit_iff t ht hb).mpr h)
  · exact Or.inr ((factor_beatAt_eq_complexRest_iff t ht hb).mpr h)

/-- Section `1D`: incoming ostinato is necessarily a single-factor ostinato. -/
def IsSingleFactor (o : Ostinato) : Prop :=
  ∃ (r : ℕ) (hr : 2 ≤ r), o = factor r hr

theorem factor_is_single_factor (t : ℕ) (ht : 2 ≤ t) :
    IsSingleFactor (factor t ht) :=
  ⟨t, ht, rfl⟩

/-- Section `2A`: common subdivision span `lcm(L, R)`. -/
def span (acc inbound : Ostinato) : ℕ :=
  Nat.lcm acc.period inbound.period

theorem span_pos (acc inbound : Ostinato) : 0 < span acc inbound :=
  Nat.lcm_pos acc.nonempty inbound.nonempty

/-- Section `2B`: pairwise `Beat.fold` tiled across `span = lcm(L, R)`. -/
def foldBeats (acc inbound : Ostinato) : Ostinato :=
  let s := span acc inbound
  { beats := (List.range s).map (fun i => Beat.fold (acc.beatAt0 i) (inbound.beatAt0 i))
    nonempty := by simp [s]; exact span_pos acc inbound
    largestFoldedRank := max acc.largestFoldedRank inbound.period }

theorem foldBeats_period (acc inbound : Ostinato) :
    (foldBeats acc inbound).period = span acc inbound := by
  simp [period, foldBeats]

theorem foldBeats_beatAt0 (acc inbound : Ostinato) (i : ℕ) :
    (foldBeats acc inbound).beatAt0 i = Beat.fold (acc.beatAt0 i) (inbound.beatAt0 i) := by
  unfold beatAt0
  have hlen : (foldBeats acc inbound).period = span acc inbound := foldBeats_period acc inbound
  have hL : (i % span acc inbound) % acc.period = i % acc.period :=
    Nat.mod_mod_of_dvd i (Nat.dvd_lcm_left acc.period inbound.period)
  have hR : (i % span acc inbound) % inbound.period = i % inbound.period :=
    Nat.mod_mod_of_dvd i (Nat.dvd_lcm_right acc.period inbound.period)
  have hidx : i % (foldBeats acc inbound).period = i % span acc inbound := by rw [hlen]
  have hs : i % span acc inbound < (foldBeats acc inbound).beats.length := by
    change i % span acc inbound < (foldBeats acc inbound).period
    rw [hlen]
    exact Nat.mod_lt i (span_pos acc inbound)
  calc
    (foldBeats acc inbound).beats[i % (foldBeats acc inbound).period]'(Nat.mod_lt i (foldBeats acc inbound).nonempty)
        = (foldBeats acc inbound).beats[i % span acc inbound]'hs := by
            congr 1
    _ = Beat.fold (acc.beats[(i % span acc inbound) % acc.period]'(Nat.mod_lt _ acc.nonempty))
                  (inbound.beats[(i % span acc inbound) % inbound.period]'(Nat.mod_lt _ inbound.nonempty)) := by
          simp only [foldBeats, List.getElem_map, List.getElem_range]
          rfl
    _ = Beat.fold (acc.beats[i % acc.period]'(Nat.mod_lt i acc.nonempty))
                  (inbound.beats[i % inbound.period]'(Nat.mod_lt i inbound.nonempty)) := by
          congr 2

theorem foldBeats_hit_iff (acc inbound : Ostinato)
    (hacc : ∀ b, 1 ≤ b → acc.beatAt b = Beat.hit ∨ acc.beatAt b = Beat.complexRest)
    (hin : ∀ b, 1 ≤ b → inbound.beatAt b = Beat.hit ∨ inbound.beatAt b = Beat.complexRest)
    {b : ℕ} (hb : 1 ≤ b) :
    (foldBeats acc inbound).beatAt b = Beat.hit ↔
      acc.beatAt b = Beat.hit ∨ inbound.beatAt b = Beat.hit := by
  unfold beatAt
  rw [foldBeats_beatAt0, Beat.fold_eq_hit_iff]
  have ha := hacc b hb
  have hi := hin b hb
  unfold beatAt at ha hi
  rcases ha with ha | ha <;> rcases hi with hi | hi <;> simp [ha, hi]

theorem foldBeats_only_hit_or_rest (acc inbound : Ostinato) {b : ℕ} (_hb : 1 ≤ b) :
    (foldBeats acc inbound).beatAt b = Beat.hit ∨
      (foldBeats acc inbound).beatAt b = Beat.complexRest := by
  unfold beatAt
  rw [foldBeats_beatAt0]
  unfold Beat.fold
  split_ifs <;> simp

/-- Minimal repeating period divisor `p ∣ beats.length`. -/
def minPeriod (beats : List Beat) : ℕ :=
  let s := beats.length
  let candidates := (List.range (s - 1)).map (· + 1)
  (candidates.find? (fun n =>
    s % n == 0 && beats.drop n == beats.take (s - n))).getD s

theorem minPeriod_le (beats : List Beat) : minPeriod beats ≤ beats.length := by
  unfold minPeriod
  dsimp only
  cases h : ((List.range (beats.length - 1)).map (· + 1)).find?
      (fun n => beats.length % n == 0 && beats.drop n == beats.take (beats.length - n)) with
  | none => simp [Option.getD_none]
  | some m =>
    have hm := List.mem_of_find?_eq_some h
    simp only [List.mem_map, List.mem_range] at hm
    rcases hm with ⟨i, hi, rfl⟩
    simp only [Option.getD_some]
    omega

theorem minPeriod_pos (beats : List Beat) (nonempty : 0 < beats.length) :
    0 < minPeriod beats := by
  unfold minPeriod
  dsimp only
  cases h : ((List.range (beats.length - 1)).map (· + 1)).find?
      (fun n => beats.length % n == 0 && beats.drop n == beats.take (beats.length - n)) with
  | none => simpa [Option.getD_none] using nonempty
  | some m =>
    have hm := List.mem_of_find?_eq_some h
    simp only [List.mem_map, List.mem_range] at hm
    rcases hm with ⟨i, _, rfl⟩
    simp [Option.getD_some]

theorem minPeriod_dvd (beats : List Beat) : minPeriod beats ∣ beats.length := by
  unfold minPeriod
  dsimp only
  cases h : ((List.range (beats.length - 1)).map (· + 1)).find?
      (fun n => beats.length % n == 0 && beats.drop n == beats.take (beats.length - n)) with
  | none => simp [Option.getD_none]
  | some m =>
    have hpred := List.find?_some h
    simp only [Bool.and_eq_true, beq_iff_eq] at hpred
    simpa [Option.getD_some] using Nat.dvd_of_mod_eq_zero hpred.1

/-- Section `2C`: reduce a raw cycle to its shortest repeating period `p ∣ span`. -/
def fromCycle (beats : List Beat) (nonempty : 0 < beats.length) (rank : ℕ) : Ostinato where
  beats := beats.take (minPeriod beats)
  nonempty := by
    have hpos := minPeriod_pos beats nonempty
    have hle := minPeriod_le beats
    simp only [List.length_take, Nat.min_eq_left hle]
    exact hpos
  largestFoldedRank := rank

private theorem period_shift_eq (beats : List Beat) (p : ℕ)
    (hrot : beats.drop p = beats.take (beats.length - p))
    {j : ℕ} (hj : p ≤ j) (hjt : j < beats.length) :
    beats[j] = beats[j - p]'(by omega) := by
  have h1 : (beats.drop p)[j - p]'(by simp; omega) = beats[p + (j - p)]'(by omega) :=
    List.getElem_drop
  have h2 : (beats.take (beats.length - p))[j - p]'(by simp; omega) = beats[j - p]'(by omega) :=
    List.getElem_take
  have hidx : p + (j - p) = j := by omega
  have heq : (beats.drop p)[j - p]'(by simp; omega) =
      (beats.take (beats.length - p))[j - p]'(by simp; omega) := by
    simp [hrot]
  rw [h1, h2] at heq
  simpa [hidx] using heq

private theorem getElem_mod_of_period (beats : List Beat) (p : ℕ) (hp : 0 < p)
    (hple : p ≤ beats.length)
    (hrot : beats.drop p = beats.take (beats.length - p)) :
    ∀ {j : ℕ} (hjt : j < beats.length),
      beats[j] = beats[j % p]'(lt_of_lt_of_le (Nat.mod_lt j hp) hple) := by
  intro j
  induction j using Nat.strong_induction_on with
  | _ j ih =>
    intro hjt
    by_cases hlt : j < p
    · simp [Nat.mod_eq_of_lt hlt]
    · have hge : p ≤ j := le_of_not_gt hlt
      have hstep := period_shift_eq beats p hrot hge hjt
      have hsub_lt : j - p < j := by omega
      have hsub_len : j - p < beats.length := by omega
      have hrec := ih (j - p) hsub_lt hsub_len
      have hmod : (j - p) % p = j % p := by
        have hj_eq : j = (j - p) + p := by omega
        conv_rhs => rw [hj_eq]
        rw [Nat.add_mod_right]
      simpa [hmod] using hstep.trans hrec

theorem fromCycle_period (beats : List Beat) (nonempty : 0 < beats.length) (rank : ℕ) :
    (fromCycle beats nonempty rank).period = minPeriod beats := by
  simp [period, fromCycle, Nat.min_eq_left (minPeriod_le beats)]

theorem fromCycle_period_dvd (beats : List Beat) (nonempty : 0 < beats.length) (rank : ℕ) :
    (fromCycle beats nonempty rank).period ∣ beats.length := by
  rw [fromCycle_period]
  exact minPeriod_dvd beats

theorem fromCycle_beatAt0 (beats : List Beat) (nonempty : 0 < beats.length) (rank : ℕ) (i : ℕ) :
    (fromCycle beats nonempty rank).beatAt0 i =
      beats[i % beats.length]'(Nat.mod_lt i nonempty) := by
  have hp : 0 < minPeriod beats := minPeriod_pos beats nonempty
  have hple : minPeriod beats ≤ beats.length := minPeriod_le beats
  have hdvd : minPeriod beats ∣ beats.length := minPeriod_dvd beats
  have hper : (fromCycle beats nonempty rank).period = minPeriod beats :=
    fromCycle_period beats nonempty rank
  have hidx : i % (fromCycle beats nonempty rank).period = i % minPeriod beats := by rw [hper]
  have hrot : beats.drop (minPeriod beats) = beats.take (beats.length - minPeriod beats) := by
    unfold minPeriod
    dsimp only
    cases h : ((List.range (beats.length - 1)).map (· + 1)).find?
        (fun n => beats.length % n == 0 && beats.drop n == beats.take (beats.length - n)) with
    | none => simp [Option.getD_none]
    | some m =>
      have hpred := List.find?_some h
      simp only [Bool.and_eq_true, beq_iff_eq] at hpred
      simpa [Option.getD_some] using hpred.2
  have hget := getElem_mod_of_period beats (minPeriod beats) hp hple hrot (Nat.mod_lt i nonempty)
  have hmod_mod : (i % beats.length) % minPeriod beats = i % minPeriod beats :=
    Nat.mod_mod_of_dvd i hdvd
  calc
    (fromCycle beats nonempty rank).beatAt0 i
        = (beats.take (minPeriod beats))[i % minPeriod beats]'(by simp [Nat.min_eq_left hple]; exact Nat.mod_lt i hp) := by
            unfold beatAt0 fromCycle
            congr 1
    _ = beats[i % minPeriod beats]'(lt_of_lt_of_le (Nat.mod_lt i hp) hple) := List.getElem_take
    _ = beats[(i % beats.length) % minPeriod beats]'(lt_of_lt_of_le (Nat.mod_lt _ hp) hple) := by
            congr 1; exact hmod_mod.symm
    _ = beats[i % beats.length]'(Nat.mod_lt i nonempty) := hget.symm

/-- Full `subdivide` pipeline (`1A` → `2A` → `2B` → `2C`). -/
def subdivide (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t) : Ostinato :=
  let raw := foldBeats acc (factor t ht)
  fromCycle raw.beats raw.nonempty raw.largestFoldedRank

theorem subdivide_period_dvd_lcm (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t) :
    (subdivide acc t ht).period ∣ Nat.lcm acc.period t := by
  have hdvd := fromCycle_period_dvd
    (foldBeats acc (factor t ht)).beats
    (foldBeats acc (factor t ht)).nonempty
    (foldBeats acc (factor t ht)).largestFoldedRank
  have hraw : (foldBeats acc (factor t ht)).beats.length = Nat.lcm acc.period t := by
    change (foldBeats acc (factor t ht)).period = Nat.lcm acc.period t
    rw [foldBeats_period, span, factor_period]
  exact hraw ▸ hdvd

theorem subdivide_beatAt (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t) (b : ℕ) :
    (subdivide acc t ht).beatAt b = (foldBeats acc (factor t ht)).beatAt b := by
  unfold subdivide beatAt
  rw [fromCycle_beatAt0]
  rfl

theorem subdivide_only_hit_or_rest (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t) {b : ℕ} (hb : 1 ≤ b) :
    (subdivide acc t ht).beatAt b = Beat.hit ∨
      (subdivide acc t ht).beatAt b = Beat.complexRest := by
  rw [subdivide_beatAt]
  exact foldBeats_only_hit_or_rest acc (factor t ht) hb

/-- Precondition (`1C`) & Postcondition (`3A`):
`acc` has prime period support `{p prime | p < t}` and hits exactly the multiples of those primes. -/
def CoversPrimesBelow (acc : Ostinato) (t : ℕ) : Prop :=
  (∀ p, Nat.Prime p → (p ∣ acc.period ↔ p < t)) ∧
  (∀ b, 1 ≤ b → (acc.beatAt b = Beat.hit ↔ ∃ p, Nat.Prime p ∧ p < t ∧ p ∣ b)) ∧
  (∀ b, 1 ≤ b → acc.beatAt b = Beat.hit ∨ acc.beatAt b = Beat.complexRest)

/-- Base case `t = 2`: empty accumulator `[complexRest]` of period `1`. -/
def empty : Ostinato where
  beats := [Beat.complexRest]
  nonempty := by decide
  largestFoldedRank := 1

theorem empty_covers_primes_below_two : CoversPrimesBelow empty 2 := by
  refine ⟨?_, ?_, ?_⟩
  · intro p hp
    constructor
    · intro hdvd
      exact False.elim (hp.not_dvd_one hdvd)
    · intro hlt
      exact False.elim (not_lt_of_ge hp.two_le hlt)
  · intro b hb
    constructor
    · intro h
      simp [empty, beatAt, beatAt0, period] at h
    · rintro ⟨p, hp, hlt, _⟩
      exact False.elim (not_lt_of_ge hp.two_le hlt)
  · intro b hb
    exact Or.inr (by simp [empty, beatAt, beatAt0, period])

/-- Section `2D`: under `1C`, `gcd(L, t) = 1 ↔ Nat.Prime t`. -/
theorem coprime_iff_prime_of_covers (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t)
    (hcov : CoversPrimesBelow acc t) :
    Nat.Coprime acc.period t ↔ Nat.Prime t := by
  constructor
  · intro hcop
    by_contra hnp
    let p := t.minFac
    have hp : Nat.Prime p := Nat.minFac_prime (by omega)
    have hpt : p ∣ t := Nat.minFac_dvd t
    have hplt : p < t := by
      have hle : p ≤ t := Nat.le_of_dvd (by omega) hpt
      refine lt_of_le_of_ne hle ?_
      intro heq
      apply hnp
      simpa [p, heq] using hp
    have hpL : p ∣ acc.period := (hcov.1 p hp).mpr hplt
    have hp1 : p ∣ 1 := by
      have hgcd : p ∣ Nat.gcd acc.period t := Nat.dvd_gcd hpL hpt
      rwa [hcop.gcd_eq_one] at hgcd
    exact hp.not_dvd_one hp1
  · intro htp
    refine (htp.coprime_iff_not_dvd.mpr ?_).symm
    intro htL
    have hlt := (hcov.1 t htp).mp htL
    exact (lt_irrefl t) hlt

/-- Section `3B–3C` (exact beatwise coverage law):
`hit(acc′, b) ⇔ hit(acc, b) ∨ hit(in, b)`. -/
theorem subdivide_hit_iff (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t)
    (hcov : CoversPrimesBelow acc t) {b : ℕ} (hb : 1 ≤ b) :
    (subdivide acc t ht).beatAt b = Beat.hit ↔
      acc.beatAt b = Beat.hit ∨ (factor t ht).beatAt b = Beat.hit := by
  rw [subdivide_beatAt]
  exact foldBeats_hit_iff acc (factor t ht) hcov.2.2 (fun _ hb => factor_only_hit_or_rest t ht hb) hb

/-- Section `3B–3C` (composite absorption when `gcd(L, t) > 1`):
every multiple of a composite `t` is already hit by `acc`. -/
theorem subdivide_composite_covered (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t)
    (hcov : CoversPrimesBelow acc t) (hnotprime : ¬ Nat.Prime t) {b : ℕ} (hb : 1 ≤ b)
    (htb : t ∣ b) :
    acc.beatAt b = Beat.hit := by
  let p := t.minFac
  have hp : Nat.Prime p := Nat.minFac_prime (by omega)
  have hpt : p ∣ t := Nat.minFac_dvd t
  have hplt : p < t := by
    have hle : p ≤ t := Nat.le_of_dvd (by omega) hpt
    refine lt_of_le_of_ne hle ?_
    intro heq
    apply hnotprime
    simpa [p, heq] using hp
  exact (hcov.2.1 b hb).mpr ⟨p, hp, hplt, dvd_trans hpt htb⟩

/-- Section `3B–3C` (prime coverage up to `t`, and all multiples):
`hit(acc′, b) ⇔ ∃ p ≤ t, prime(p) ∧ p ∣ b`. -/
theorem subdivide_hit_iff_prime_le (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t)
    (hcov : CoversPrimesBelow acc t) {b : ℕ} (hb : 1 ≤ b) :
    (subdivide acc t ht).beatAt b = Beat.hit ↔
      ∃ p, Nat.Prime p ∧ p ≤ t ∧ p ∣ b := by
  rw [subdivide_hit_iff acc t ht hcov hb, hcov.2.1 b hb, factor_beatAt_eq_hit_iff t ht hb]
  constructor
  · rintro (⟨p, hp, hlt, hpb⟩ | htb)
    · exact ⟨p, hp, le_of_lt hlt, hpb⟩
    · by_cases htp : Nat.Prime t
      · exact ⟨t, htp, le_rfl, htb⟩
      · have hhit := subdivide_composite_covered acc t ht hcov htp hb htb
        rcases (hcov.2.1 b hb).mp hhit with ⟨p, hp, hlt, hpb⟩
        exact ⟨p, hp, le_of_lt hlt, hpb⟩
  · rintro ⟨p, hp, hle, hpb⟩
    by_cases hlt : p < t
    · exact Or.inl ⟨p, hp, hlt, hpb⟩
    · have heq : p = t := by omega
      subst heq
      exact Or.inr hpb

/-- Every multiple `k * p` (`k ≥ 1`) of every prime `p ≤ t` is hit in `acc′`. -/
theorem subdivide_hits_all_multiples (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t)
    (hcov : CoversPrimesBelow acc t) {p k : ℕ}
    (hp : Nat.Prime p) (hple : p ≤ t) (hk : 1 ≤ k) :
    (subdivide acc t ht).beatAt (k * p) = Beat.hit := by
  have hb : 1 ≤ k * p := Nat.mul_pos hk hp.pos
  exact (subdivide_hit_iff_prime_le acc t ht hcov hb).mpr ⟨p, hp, hple, dvd_mul_left p k⟩

/-- Beat `1` remains open (`complexRest`) after `subdivide`. -/
theorem subdivide_beat_one_rest (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t)
    (hcov : CoversPrimesBelow acc t) :
    (subdivide acc t ht).beatAt 1 = Beat.complexRest := by
  have hor := subdivide_only_hit_or_rest acc t ht (b := 1) le_rfl
  rcases hor with hhit | hrest
  · rcases (subdivide_hit_iff_prime_le acc t ht hcov (b := 1) le_rfl).mp hhit with
      ⟨p, hp, _, hp1⟩
    exact False.elim (hp.not_dvd_one hp1)
  · exact hrest

/-- Full induction step (`3A` + `3B–3C`):
`CoversPrimesBelow acc t → CoversPrimesBelow (subdivide acc t ht) (t + 1)`.
Minimized period `L′` retains every prime `p ≤ t` via the beat-1 contradiction (`obs3`). -/
theorem subdivide_covers_primes_succ (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t)
    (hcov : CoversPrimesBelow acc t) :
    CoversPrimesBelow (subdivide acc t ht) (t + 1) := by
  refine ⟨?_, ?_, ?_⟩
  · intro p hp
    constructor
    · intro hpL'
      have hdvd_lcm : p ∣ Nat.lcm acc.period t :=
        dvd_trans hpL' (subdivide_period_dvd_lcm acc t ht)
      have hmul : Nat.lcm acc.period t ∣ acc.period * t := by
        exact Nat.lcm_dvd (dvd_mul_right _ _) (dvd_mul_left _ _)
      rcases hp.dvd_mul.mp (dvd_trans hdvd_lcm hmul) with hpL | hpt
      · have hlt : p < t := (hcov.1 p hp).mp hpL
        omega
      · have hle : p ≤ t := Nat.le_of_dvd (by omega) hpt
        omega
    · intro hlt
      have hple : p ≤ t := by omega
      by_contra hndvd
      haveI : NeZero p := ⟨hp.ne_zero⟩
      set L' := (subdivide acc t ht).period
      have hcop : Nat.Coprime L' p := (hp.coprime_iff_not_dvd.mpr hndvd).symm
      have hunit : IsUnit ((L' : ℕ) : ZMod p) := (ZMod.isUnit_iff_coprime L' p).mpr hcop
      let k : ℕ := ((-((1 : ZMod p)) * (((L' : ℕ) : ZMod p)⁻¹)).val)
      have hk_zero : ((1 + k * L' : ℕ) : ZMod p) = 0 := by
        push_cast
        have hval : (k : ZMod p) = -(1 : ZMod p) * (((L' : ℕ) : ZMod p)⁻¹) := by
          exact ZMod.natCast_zmod_val _
        have hinv : (((L' : ℕ) : ZMod p)⁻¹) * ((L' : ℕ) : ZMod p) = 1 :=
          ZMod.inv_mul_of_unit _ hunit
        rw [hval]
        calc
          (1 : ZMod p) + -(1 : ZMod p) * (((L' : ℕ) : ZMod p)⁻¹) * (L' : ZMod p)
              = 1 - ((((L' : ℕ) : ZMod p)⁻¹) * ((L' : ℕ) : ZMod p)) := by
                  simp [sub_eq_add_neg]
          _ = 1 - 1 := by rw [hinv]
          _ = 0 := sub_self 1
      have hpdvd : p ∣ 1 + k * L' := (ZMod.natCast_eq_zero_iff (1 + k * L') p).mp hk_zero
      have hhit : (subdivide acc t ht).beatAt (1 + k * L') = Beat.hit :=
        (subdivide_hit_iff_prime_le acc t ht hcov (by omega)).mpr ⟨p, hp, hple, hpdvd⟩
      have hper : (subdivide acc t ht).beatAt (1 + k * L') = (subdivide acc t ht).beatAt 1 :=
        beatAt_add_period (subdivide acc t ht) (b := 1) le_rfl k
      rw [hper, subdivide_beat_one_rest acc t ht hcov] at hhit
      cases hhit
  · intro b hb
    simpa [Nat.lt_succ_iff] using subdivide_hit_iff_prime_le acc t ht hcov hb
  · intro b hb
    exact subdivide_only_hit_or_rest acc t ht hb

/-- Section `2D` (`gcd = 1`, prime `t`): `subdivide` grows `span` by exact factor `× t`. -/
theorem span_eq_mul_of_coprime (acc : Ostinato) (t : ℕ) (ht : 2 ≤ t)
    (hcop : Nat.Coprime acc.period t) :
    span acc (factor t ht) = acc.period * t := by
  simp [span, factor_period, hcop.lcm_eq_mul]

/-- Concrete sanity checks matching `subdivide.svg`. -/
theorem check_two_three :
    let acc2 := subdivide empty 2 (by decide)
    let acc3 := subdivide acc2 3 (by decide)
    acc2.period = 2 ∧ acc3.period = 6 := by
  decide

theorem check_six_four_keeps :
    let acc2 := subdivide empty 2 (by decide)
    let acc3 := subdivide acc2 3 (by decide)
    let acc4 := subdivide acc3 4 (by decide)
    acc4.period = 6 ∧ acc4.beats = acc3.beats := by
  decide

end Ostinato

end Core
