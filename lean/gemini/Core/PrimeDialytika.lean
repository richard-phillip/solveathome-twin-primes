import Mathlib.Data.Finset.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Core.Beat
import Core.BeatDialytika

/-!
🔐
# PrimeDialytika: Minimum Markov-Chain Transpilation of the ±1 Ostinato

C-Dialytika analogue of `Euclid/Infinitude.lean` as a Markov Chain.
- `supply : ℚ` tracks surviving open-center signal on the dual `period : ℕ` from
  the unit generator with period 1.
- Prime `2` scales `supply` by `1/2` (since `+1 ≡ -1 (mod 2)`).
- Each odd prime `p ≥ 3` scales `supply` by `(p-2)/p`
  (beats at `-1` and `+1` mod `p`).
- Each nonprime `p` leaves `supply` unchanged.
- At destination `t + 1`, the left and right heads test `t` and `t + 2`.
  The center head actualizes `primeTwin` exactly when both flanks are prime.
- Non-exhaustion (`0 < supply`) and `supply * period = (openCenters period).card`
  force an unhit `±1`-coprime center `t` whose flanks have prime factors `> N`.
🔐
-/

namespace Core

namespace PrimeDialytika

/--
🔐
Markov state accumulated from `2 .. t`.
Result described in the Dialytika from folding ±1 ostinatos 2 through t, inclusive.
🔐
-/
structure MarkovState where
  /-- Distance of the observation head from the origin at the instant step -/
  t : ℕ
  /-- The open-center signal remaining -/
  supply : ℚ
  /-- The length of the accumulated cycle -/
  period : ℕ
  /-- Stagger-zipped `Beat` at `t` (left flank of `t + 1`) -/
  beatAtT : Core.Beat := .composite
  /-- Stagger-zipped `Beat` at `t + 1` (destination) -/
  beatAtTPlus1 : Core.Beat := .primeNode
  /-- The beat of the most recently observed center -/
  beat : Core.BeatDialytika := Core.BeatDialytika.new .composite .composite

/--
🔐
Initial state on dual at `t = 1`, the "signal generator".
🔐
-/
def begin : MarkovState :=
  {
    t := 1,                               -- begin at unity
    supply := 1,                          -- with complete open-center signal
    period := 1,                          -- and a base frequency of one
    beatAtT := Core.Beat.composite,       -- position 1 is not prime
    beatAtTPlus1 := Core.Beat.primeNode,  -- position 2 is prime
    beat := Core.BeatDialytika.new Core.Beat.composite Core.Beat.composite
  }

private def primeThroughSqrt (position : ℕ) : Bool :=
  decide (2 ≤ position ∧ ∀ d < position.sqrt + 1, 2 ≤ d → ¬ d ∣ position)

private theorem primeThroughSqrt_iff (position : ℕ) :
    primeThroughSqrt position = true ↔ Nat.Prime position := by
  rw [primeThroughSqrt, decide_eq_true_eq, Nat.prime_def_le_sqrt]
  exact and_congr_right fun _ =>
    ⟨fun h d hd hle => h d (Nat.lt_succ_of_le hle) hd,
     fun h d hlt hd => h d hd (Nat.le_of_lt_succ hlt)⟩

/--
🔐
Observe the stagger-zipped `(beat, rightBeat, shadow)` at `destination = state.t + 1`:
couples the carried left-flank `state.beatAtT` with the right-flank observation at
`destination + 1` via `BeatDialytika.new`. The right-flank test uses the exclusive
bound `sqrt(destination + 1) + 1`. The `±1` shadow comes from `state.beatAtTPlus1`.
🔐
-/
def observe (state : MarkovState) : Core.BeatDialytika × Core.Beat × ℚ :=
  let destination := state.t + 1
  let rightBeat :=
    if primeThroughSqrt (destination + 1) then Core.Beat.primeNode else Core.Beat.composite
  let beat := Core.BeatDialytika.new state.beatAtT rightBeat
  match state.beatAtTPlus1 with
  | .primeNode =>
    (beat, rightBeat, if destination == 2 then (1 : ℚ) / 2 else (2 : ℚ) / (destination : ℚ))
  | _ =>
    (beat, rightBeat, 0)

theorem observe_primeTwin_iff (state : MarkovState)
    (hleft : state.beatAtT = if Nat.Prime state.t then Core.Beat.primeNode else Core.Beat.composite) :
    (observe state).1.state = .primeTwin ↔ Nat.Prime state.t ∧ Nat.Prime (state.t + 1 + 1) := by
  unfold observe
  dsimp only
  have hr_iff : primeThroughSqrt (state.t + 1 + 1) = true ↔ Nat.Prime (state.t + 1 + 1) :=
    primeThroughSqrt_iff (state.t + 1 + 1)
  cases state.beatAtTPlus1 <;>
    by_cases h1 : Nat.Prime state.t <;>
    by_cases h2 : Nat.Prime (state.t + 1 + 1) <;>
    simp [hleft, h1, h2, hr_iff]

/--
🔐
Advance one Markov transition from the state observed at `t`.

                         scale signal by ±1
               ┌────←──── shadow of harmonic  ←───☀️────┐
               |           factor  `n` at `t`         prime
               ↓                                        ↑
            /‾‾‾‾‾\                                      ?
Begin ────→  State  ─────────→  ↪️ Advance ──────────→  🔍 Observe
            \_____/                                     ?
               ↑                                        ↓
               |                                     Not prime
               └────←─────────── No change ←──────🌘────┘
🔐
-/
def advance
  (state : MarkovState)
  (observed : Core.BeatDialytika)
  (rightBeat : Core.Beat)
  (shadow : ℚ) : MarkovState :=
  let next_position := state.t + 1
  if shadow = 0 then
    { state with t := next_position
                 beatAtT := state.beatAtTPlus1
                 beatAtTPlus1 := rightBeat
                 beat := observed }
  else
    { t := next_position
      supply := (1 - shadow) * state.supply

      period := next_position * state.period
      beatAtT := state.beatAtTPlus1
      beatAtTPlus1 := rightBeat
      beat := observed }

/--
🔐
Set the Markov chain into action without end.
🔐
-/
def actuate : ℕ → MarkovState
  | 0 => begin
  | iteration + 1 =>
    let state := actuate iteration
    let (beat, rightBeat, shadow) := observe state
    advance state beat rightBeat shadow

/--
🔐
Surviving `±1`-open centers `r ∈ Finset.range P` with `P.Coprime (r + P - 1)`
and `P.Coprime (r + 1)`.
🔐
-/
def openCenters (P : ℕ) : Finset ℕ :=
  (Finset.range P).filter (fun r => P.Coprime (r + P - 1) ∧ P.Coprime (r + 1))

private theorem coprime_congr_mod {P a b : ℕ} (h : a ≡ b [MOD P]) :
    P.Coprime a ↔ P.Coprime b := by
  change a % P = b % P at h
  simp only [Nat.Coprime]
  rw [Nat.gcd_rec P a, h, ← Nat.gcd_rec P b]

private theorem coprime_mod_sub_one_iff {P x : ℕ} (hP : 0 < P) :
    P.Coprime (x + P - 1) ↔ P.Coprime (x % P + P - 1) := by
  haveI : NeZero P := ⟨hP.ne'⟩
  refine coprime_congr_mod ?_
  rw [← ZMod.natCast_eq_natCast_iff]
  rw [Nat.cast_sub (by omega), Nat.cast_sub (by omega)]
  simp [ZMod.natCast_mod]

private theorem coprime_mod_add_one_iff {P x : ℕ} :
    P.Coprime (x + 1) ↔ P.Coprime (x % P + 1) := by
  exact coprime_congr_mod ((Nat.mod_modEq x P).symm.add_right 1)

private theorem coprime_mul_sub_one_iff {p P x : ℕ} (hp : 0 < p) (hP : 0 < P) :
    (p * P).Coprime (x + p * P - 1) ↔
      p.Coprime (x + p - 1) ∧ P.Coprime (x % P + P - 1) := by
  rw [Nat.coprime_mul_iff_left]
  haveI : NeZero p := ⟨hp.ne'⟩
  have hp_iff : p.Coprime (x + p * P - 1) ↔ p.Coprime (x + p - 1) := by
    refine coprime_congr_mod ?_
    rw [← ZMod.natCast_eq_natCast_iff]
    rw [Nat.cast_sub (le_add_of_nonneg_of_le (Nat.zero_le x) (Nat.mul_pos hp hP)),
      Nat.cast_sub (by omega)]
    simp
  have hP_iff : P.Coprime (x + p * P - 1) ↔ P.Coprime (x % P + P - 1) := by
    haveI : NeZero P := ⟨hP.ne'⟩
    refine coprime_congr_mod ?_
    rw [← ZMod.natCast_eq_natCast_iff]
    rw [Nat.cast_sub (le_add_of_nonneg_of_le (Nat.zero_le x) (Nat.mul_pos hp hP)),
      Nat.cast_sub (by omega)]
    simp [ZMod.natCast_mod]
  exact ⟨fun ⟨h1, h2⟩ => ⟨hp_iff.mp h1, hP_iff.mp h2⟩,
    fun ⟨h1, h2⟩ => ⟨hp_iff.mpr h1, hP_iff.mpr h2⟩⟩

private theorem lifted_bijective_mod_prime {p P r : ℕ}
    (hp : Nat.Prime p) (hcop : Nat.Coprime p P) :
    Function.Bijective (fun k : Fin p => ((r + k.1 * P : ℕ) : ZMod p)) := by
  haveI : NeZero p := ⟨hp.ne_zero⟩
  have hinj : Function.Injective (fun k : Fin p => ((r + k.1 * P : ℕ) : ZMod p)) := by
    intro k₁ k₂ h
    have hmod : r + k₁.1 * P ≡ r + k₂.1 * P [MOD p] :=
      (ZMod.natCast_eq_natCast_iff _ _ p).mp h
    have hdiff : ∀ {a b : ℕ}, a < p → b < p → a ≤ b →
        r + a * P ≡ r + b * P [MOD p] → a = b := by
      intro a b ha hb hab hab_mod
      have hmul : a * P ≤ b * P := Nat.mul_le_mul_right P hab
      have hsub : (b - a) * P = (r + b * P) - (r + a * P) := by
        rw [Nat.sub_mul]
        omega
      have hdvd : p ∣ (b - a) * P := by
        rw [hsub]
        exact (Nat.modEq_iff_dvd' (Nat.add_le_add_left hmul r)).mp hab_mod
      have hpk : p ∣ b - a := hcop.dvd_of_dvd_mul_right hdvd
      have : b - a = 0 := Nat.eq_zero_of_dvd_of_lt hpk (by omega)
      omega
    rcases Nat.le_total k₁.1 k₂.1 with hle | hle
    · exact Fin.ext (hdiff k₁.2 k₂.2 hle hmod)
    · exact Fin.ext (hdiff k₂.2 k₁.2 hle hmod.symm).symm
  exact (Fintype.bijective_iff_injective_and_card _).mpr ⟨hinj, by simp⟩

private theorem openCenters_card_two {P : ℕ} (hP : 0 < P) (hcop : Nat.Coprime 2 P) :
    (openCenters (2 * P)).card = (openCenters P).card := by
  have hcard : (openCenters (2 * P)).card =
      (((openCenters P) ×ˢ (Finset.univ : Finset (Fin 2))).filter
        (fun rk => 2 ∣ (rk.1 + rk.2.1 * P))).card := by
    refine Finset.card_bij (fun x _ => (x % P, ⟨x / P, Nat.div_lt_of_lt_mul (by
        have hx := (Finset.mem_filter.mp ‹_›).1
        rw [Finset.mem_range] at hx
        simpa [mul_comm] using hx)⟩)) ?_ ?_ ?_
    · intro x hx
      rcases Finset.mem_filter.mp hx with ⟨hx_range, hcopL, hcopR⟩
      rw [Finset.mem_range] at hx_range
      have hx_eq : x % P + (x / P) * P = x := Nat.mod_add_div' x P
      have hP_sub : P.Coprime (x % P + P - 1) :=
        ((coprime_mul_sub_one_iff (by decide) hP).mp hcopL).2
      have hP_add : P.Coprime (x % P + 1) := by
        rw [← coprime_mod_add_one_iff]
        exact (Nat.coprime_mul_iff_left.mp hcopR).2
      have h2_add : Nat.Coprime 2 (x + 1) := (Nat.coprime_mul_iff_left.mp hcopR).1
      have h2_dvd : 2 ∣ (x % P + (x / P) * P) := by
        rw [hx_eq]
        have hnot : ¬ 2 ∣ (x + 1) := fun hd => Nat.Prime.not_dvd_one Nat.prime_two
          (h2_add.symm ▸ Nat.dvd_gcd hd (dvd_refl 2))
        omega
      simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_univ, and_true, openCenters,
        Finset.mem_range]
      exact ⟨⟨Nat.mod_lt x hP, hP_sub, hP_add⟩, h2_dvd⟩
    · intro x₁ hx₁ x₂ hx₂ heq
      have h1 : x₁ % P = x₂ % P := congrArg Prod.fst heq
      have h2 : x₁ / P = x₂ / P := congrArg (fun p => p.2.1) heq
      calc x₁ = P * (x₁ / P) + x₁ % P := (Nat.div_add_mod x₁ P).symm
        _ = P * (x₂ / P) + x₂ % P := by rw [h1, h2]
        _ = x₂ := Nat.div_add_mod x₂ P
    · intro ⟨r, k⟩ hrk
      simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_univ, and_true, openCenters,
        Finset.mem_range] at hrk
      rcases hrk with ⟨⟨hrP, hP_sub, hP_add⟩, h2_dvd⟩
      refine ⟨r + k.1 * P, ?_, ?_⟩
      · have hlt : r + k.1 * P < 2 * P := by
          have hk_le : k.1 + 1 ≤ 2 := k.2
          have hmul : (k.1 + 1) * P ≤ 2 * P := Nat.mul_le_mul_right P hk_le
          rw [Nat.add_mul, one_mul] at hmul
          omega
        have hmodP : (r + k.1 * P) % P = r := by
          rw [Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hrP]
        have h2_sub : Nat.Coprime 2 (r + k.1 * P + 2 - 1) := by
          rw [Nat.prime_two.coprime_iff_not_dvd]
          rcases h2_dvd with ⟨m, hm⟩
          omega
        have h2_add : Nat.Coprime 2 (r + k.1 * P + 1) := by
          rw [Nat.prime_two.coprime_iff_not_dvd]
          rcases h2_dvd with ⟨m, hm⟩
          omega
        simp only [openCenters, Finset.mem_filter, Finset.mem_range]
        refine ⟨hlt, ?_, ?_⟩
        · rw [coprime_mul_sub_one_iff (by decide) hP, hmodP]
          exact ⟨h2_sub, hP_sub⟩
        · rw [Nat.coprime_mul_iff_left]
          exact ⟨h2_add, coprime_mod_add_one_iff.mpr (by simpa [hmodP] using hP_add)⟩
      · apply Prod.ext
        · exact (Nat.add_mul_mod_self_right r k.1 P).trans (Nat.mod_eq_of_lt hrP)
        · ext
          exact (Nat.add_mul_div_right r k.1 hP).trans (by simp [Nat.div_eq_of_lt hrP])
  rw [hcard]
  have hfiber : (((openCenters P) ×ˢ (Finset.univ : Finset (Fin 2))).filter
      (fun rk => 2 ∣ (rk.1 + rk.2.1 * P))).card = (openCenters P).card := by
    refine Finset.card_bij (fun rk _ => rk.1) ?_ ?_ ?_
    · intro ⟨r, k⟩ hrk
      exact (Finset.mem_product.mp (Finset.mem_filter.mp hrk).1).1
    · intro ⟨r₁, k₁⟩ h1 ⟨r₂, k₂⟩ h2 (hr : r₁ = r₂)
      subst hr
      have hd1 : 2 ∣ (r₁ + k₁.1 * P) := (Finset.mem_filter.mp h1).2
      have hd2 : 2 ∣ (r₁ + k₂.1 * P) := (Finset.mem_filter.mp h2).2
      have hP_odd : P % 2 = 1 := by
        have hnd : ¬ 2 ∣ P := fun h => Nat.Prime.not_dvd_one Nat.prime_two
          (hcop.symm ▸ Nat.dvd_gcd h (dvd_refl 2))
        omega
      have hk_eq : k₁ = k₂ := by
        ext
        have h1' : k₁.1 = 0 ∨ k₁.1 = 1 := by have := k₁.2; omega
        have h2' : k₂.1 = 0 ∨ k₂.1 = 1 := by have := k₂.2; omega
        rcases h1' with h1' | h1' <;> rcases h2' with h2' | h2' <;>
          simp [h1', h2'] at hd1 hd2 ⊢ <;> omega
      simp [hk_eq]
    · intro r hr
      by_cases hr2 : r % 2 = 0
      · refine ⟨(r, ⟨0, by decide⟩), ?_, rfl⟩
        simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_univ, and_true]
        exact ⟨hr, by omega⟩
      · refine ⟨(r, ⟨1, by decide⟩), ?_, rfl⟩
        have hP_odd : P % 2 = 1 := by
          have hnd : ¬ 2 ∣ P := fun h => Nat.Prime.not_dvd_one Nat.prime_two
            (hcop.symm ▸ Nat.dvd_gcd h (dvd_refl 2))
          omega
        simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_univ, and_true]
        exact ⟨hr, by omega⟩
  exact hfiber

private theorem openCenters_card_odd_prime {p P : ℕ}
    (hp : Nat.Prime p) (hp3 : 3 ≤ p) (hP : 0 < P) (hcop : Nat.Coprime p P) :
    (openCenters (p * P)).card = (p - 2) * (openCenters P).card := by
  have hcard : (openCenters (p * P)).card =
      (((openCenters P) ×ˢ (Finset.univ : Finset (Fin p))).filter
        (fun rk => p.Coprime (rk.1 + rk.2.1 * P + p - 1) ∧
                   p.Coprime (rk.1 + rk.2.1 * P + 1))).card := by
    refine Finset.card_bij (fun x _ => (x % P, ⟨x / P, Nat.div_lt_of_lt_mul (by
        have hx := (Finset.mem_filter.mp ‹_›).1
        rw [Finset.mem_range] at hx
        simpa [mul_comm] using hx)⟩)) ?_ ?_ ?_
    · intro x hx
      rcases Finset.mem_filter.mp hx with ⟨hx_range, hcopL, hcopR⟩
      rw [Finset.mem_range] at hx_range
      have hx_eq : x % P + (x / P) * P = x := Nat.mod_add_div' x P
      have hP_sub : P.Coprime (x % P + P - 1) :=
        ((coprime_mul_sub_one_iff hp.pos hP).mp hcopL).2
      have hP_add : P.Coprime (x % P + 1) := by
        rw [← coprime_mod_add_one_iff]
        exact (Nat.coprime_mul_iff_left.mp hcopR).2
      have hp_sub : p.Coprime (x % P + (x / P) * P + p - 1) := by
        rw [hx_eq]
        exact ((coprime_mul_sub_one_iff hp.pos hP).mp hcopL).1
      have hp_add : p.Coprime (x % P + (x / P) * P + 1) := by
        rw [hx_eq]
        exact (Nat.coprime_mul_iff_left.mp hcopR).1
      simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_univ, and_true, openCenters,
        Finset.mem_range]
      exact ⟨⟨Nat.mod_lt x hP, hP_sub, hP_add⟩, hp_sub, hp_add⟩
    · intro x₁ hx₁ x₂ hx₂ heq
      have h1 : x₁ % P = x₂ % P := congrArg Prod.fst heq
      have h2 : x₁ / P = x₂ / P := congrArg (fun q => q.2.1) heq
      calc x₁ = P * (x₁ / P) + x₁ % P := (Nat.div_add_mod x₁ P).symm
        _ = P * (x₂ / P) + x₂ % P := by rw [h1, h2]
        _ = x₂ := Nat.div_add_mod x₂ P
    · intro ⟨r, k⟩ hrk
      simp only [Finset.mem_filter, Finset.mem_product, Finset.mem_univ, and_true, openCenters,
        Finset.mem_range] at hrk
      rcases hrk with ⟨⟨hrP, hP_sub, hP_add⟩, hp_sub, hp_add⟩
      refine ⟨r + k.1 * P, ?_, ?_⟩
      · have hlt : r + k.1 * P < p * P := by
          have hk_le : k.1 + 1 ≤ p := k.2
          have hmul : (k.1 + 1) * P ≤ p * P := Nat.mul_le_mul_right P hk_le
          rw [Nat.add_mul, one_mul] at hmul
          omega
        have hmodP : (r + k.1 * P) % P = r := by
          rw [Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hrP]
        simp only [openCenters, Finset.mem_filter, Finset.mem_range]
        refine ⟨hlt, ?_, ?_⟩
        · rw [coprime_mul_sub_one_iff hp.pos hP, hmodP]
          exact ⟨hp_sub, hP_sub⟩
        · rw [Nat.coprime_mul_iff_left]
          exact ⟨hp_add, coprime_mod_add_one_iff.mpr (by simpa [hmodP] using hP_add)⟩
      · apply Prod.ext
        · exact (Nat.add_mul_mod_self_right r k.1 P).trans (Nat.mod_eq_of_lt hrP)
        · ext
          exact (Nat.add_mul_div_right r k.1 hP).trans (by simp [Nat.div_eq_of_lt hrP])
  rw [hcard]
  have hslice : ∀ r : ℕ,
      ((Finset.univ : Finset (Fin p)).filter (fun k =>
        p.Coprime (r + k.1 * P + p - 1) ∧ p.Coprime (r + k.1 * P + 1))).card = p - 2 := by
    intro r
    haveI : NeZero p := ⟨hp.ne_zero⟩
    have hbij := lifted_bijective_mod_prime (r := r) hp hcop
    rcases hbij.2 (1 : ZMod p) with ⟨kL, hkL⟩
    rcases hbij.2 (-1 : ZMod p) with ⟨kR, hkR⟩
    dsimp only at hkL hkR
    have hne : kL ≠ kR := by
      intro heq
      subst heq
      have h12 : (2 : ZMod p) = 0 := by
        have h1 : (1 : ZMod p) = -1 := hkL.symm.trans hkR
        calc (2 : ZMod p) = 1 + 1 := by norm_num
          _ = 1 + (-1) := by rw [← h1]
          _ = 0 := add_neg_cancel 1
      have hd2 : p ∣ 2 := (ZMod.natCast_eq_zero_iff 2 p).mp h12
      have := Nat.le_of_dvd (by decide) hd2
      omega
    have hset : (Finset.univ : Finset (Fin p)).filter (fun k =>
          p.Coprime (r + k.1 * P + p - 1) ∧ p.Coprime (r + k.1 * P + 1)) =
        (Finset.univ.erase kL).erase kR := by
      ext k
      simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_erase,
        hp.coprime_iff_not_dvd]
      have hL_iff : p ∣ (r + k.1 * P + p - 1) ↔ k = kL := by
        rw [← ZMod.natCast_eq_zero_iff, Nat.cast_sub (by omega), Nat.cast_add,
          ZMod.natCast_self, add_zero, Nat.cast_one, sub_eq_zero]
        constructor
        · intro hk
          exact hbij.1 (hk.trans hkL.symm)
        · intro hk
          subst hk
          exact hkL
      have hR_iff : p ∣ (r + k.1 * P + 1) ↔ k = kR := by
        rw [← ZMod.natCast_eq_zero_iff, Nat.cast_add, Nat.cast_one]
        constructor
        · intro hk
          exact hbij.1 ((eq_neg_of_add_eq_zero_left hk).trans hkR.symm)
        · intro hk
          rw [hk]
          change ((r + kR.1 * P : ℕ) : ZMod p) + 1 = 0
          rw [hkR, neg_add_cancel]
      rw [hL_iff, hR_iff]
      tauto
    rw [hset, Finset.card_erase_of_mem (Finset.mem_erase.mpr ⟨hne.symm, Finset.mem_univ kR⟩),
      Finset.card_erase_of_mem (Finset.mem_univ kL), Finset.card_univ, Fintype.card_fin]
    omega
  have hprod : (((openCenters P) ×ˢ (Finset.univ : Finset (Fin p))).filter
      (fun rk => p.Coprime (rk.1 + rk.2.1 * P + p - 1) ∧
                 p.Coprime (rk.1 + rk.2.1 * P + 1))).card =
      (openCenters P).sum (fun r => ((Finset.univ : Finset (Fin p)).filter
        (fun k => p.Coprime (r + k.1 * P + p - 1) ∧ p.Coprime (r + k.1 * P + 1))).card) := by
    rw [Finset.card_filter, Finset.sum_product]
    refine Finset.sum_congr rfl fun r _ => ?_
    rw [Finset.card_filter]
  rw [hprod]
  simp_rw [hslice]
  rw [Finset.sum_const, smul_eq_mul, mul_comm]

/--
## Core Imperator

Markov non-exhaustion (`0 < supply`),
±1 wheel conservation (`supply * period = (openCenters period).card`),
and exact prime coverage of `2 .. iteration + 1`.
-/
theorem prepare_invariants (iteration : ℕ) :
    let step := actuate iteration
    step.t = iteration + 1
      ∧ 0 < step.supply
      ∧ 0 < step.period
      ∧ step.supply * (step.period : ℚ) = ((openCenters step.period).card : ℚ)
      ∧ (∀ p, Nat.Prime p → p ≤ step.t → p ∣ step.period)
      ∧ (∀ p, Nat.Prime p → p ∣ step.period → p ≤ step.t)
      ∧ step.beatAtT = (if Nat.Prime step.t then Core.Beat.primeNode else Core.Beat.composite)
      ∧ step.beatAtTPlus1 =
          (if Nat.Prime (step.t + 1) then Core.Beat.primeNode else Core.Beat.composite) :=
  by induction iteration with
  | zero =>
    refine ⟨
      rfl,                                       -- step count in Lean reflexivity syntax
      by norm_num [actuate, begin],              -- positive supply
      by decide,                                 -- positive period
      by norm_num [actuate, begin, openCenters], -- supply * period = openCenters
      ?_,                                        -- primes divide period
      ?_,                                        -- converse bound
      by decide,                                 -- beatAtT at t = 1
      by decide                                  -- beatAtTPlus1 at t + 1 = 2
    ⟩
    · intro p prime less_or_equal_to_one
      have := prime.two_le
      change p ≤ 1 at less_or_equal_to_one
      omega
    · intro p prime p_divides_one
      exfalso
      exact prime.not_dvd_one p_divides_one
  | succ prev prev_inv =>
    rcases prev_inv with ⟨
      iteration,            -- step count
      supply,               -- positive supply
      period,               -- positive period
      center_conservation,  -- supply * period = openCenters
      prime_divides_period, -- primes divide period
      converse_bound,       -- no prime > t divides period
      beatAtT_eq,           -- beatAtT matches primality at t
      beatAtTPlus1_eq       -- beatAtTPlus1 matches primality at t + 1
    ⟩
    unfold actuate observe
    dsimp only
    have hbeat1 : (actuate prev).beatAtTPlus1 =
        if Nat.Prime (prev + 2) then Core.Beat.primeNode else Core.Beat.composite := by
      simpa [iteration, add_assoc] using beatAtTPlus1_eq
    rw [iteration, hbeat1]
    have hright_iff :
        primeThroughSqrt (prev + 1 + 1 + 1) = true ↔ Nat.Prime (prev + 3) := by
      simpa [add_assoc] using primeThroughSqrt_iff (prev + 1 + 1 + 1)
    by_cases prime_next : Nat.Prime (prev + 2)
    · have shadow_pos :
          0 < (if prev + 2 == 2 then (1 : ℚ) / 2 else (2 : ℚ) / ((prev + 2 : ℕ) : ℚ)) := by
        split_ifs <;> positivity
      simp only [prime_next, ↓reduceIte, advance, iteration, ne_of_gt shadow_pos]
      have shadow_lt_one :
          (if prev + 2 == 2 then (1 : ℚ) / 2 else (2 : ℚ) / ((prev + 2 : ℕ) : ℚ)) < 1 := by
        by_cases h2 : prev + 2 = 2
        · simp [h2]
          norm_num
        · have hb : (prev + 2 == 2) = false := beq_false_of_ne h2
          have hge3 : 3 ≤ prev + 2 := by
            have := prime_next.two_le
            omega
          simp only [hb, Bool.false_eq_true, ↓reduceIte]
          rw [div_lt_one (by positivity)]
          exact_mod_cast (by omega : 2 < prev + 2)

      have not_dvd_period :
        ¬ (prev + 2)
        ∣ (actuate prev).period
        := fun hdvd =>
        absurd (
          converse_bound (prev + 2) prime_next hdvd
        ) (by omega)
      have coprime_period :
        Nat.Coprime
        (prev + 2)
        (actuate prev).period
        :=
        prime_next.coprime_iff_not_dvd.mpr not_dvd_period
      refine ⟨
        trivial,                                           -- step count
        mul_pos (sub_pos.mpr shadow_lt_one) supply,        -- positive supply
        Nat.mul_pos prime_next.pos period,                 -- positive period
        ?_,                                                -- supply * period = openCenters
        ?_,                                                -- primes divide period
        ?_,                                                -- converse bound
        by simp [hbeat1, prime_next], -- beatAtT
        ?_                                                 -- beatAtTPlus1
      ⟩
      · by_cases h2 : prev + 2 = 2
        · have hprev0 : prev = 0 := by omega
          subst hprev0
          simp only [beq_self_eq_true, ↓reduceIte]
          rw [openCenters_card_two period (by simpa using coprime_period)]
          push_cast
          rw [← center_conservation]
          ring
        · have hb : (prev + 2 == 2) = false := beq_false_of_ne h2
          have hge3 : 3 ≤ prev + 2 := by
            have := prime_next.two_le
            omega
          simp only [hb, Bool.false_eq_true, ↓reduceIte]
          rw [openCenters_card_odd_prime prime_next hge3 period coprime_period]
          push_cast [show 2 ≤ prev + 2 by omega]
          rw [← center_conservation]
          have hm0 : ((prev : ℚ) + 2) ≠ 0 := by positivity
          field_simp
          ring
      · intro p hpp hle
        rcases Nat.eq_or_lt_of_le hle with rfl | hlt
        · exact dvd_mul_right _ _
        · exact dvd_mul_of_dvd_right (prime_divides_period p hpp (by omega)) _
      · intro p hpp hdvd
        rcases hpp.dvd_mul.mp hdvd with h1 | h2
        · exact Nat.le_of_dvd prime_next.pos h1
        · exact le_trans (converse_bound p hpp h2) (by omega)
      · by_cases h3 : Nat.Prime (prev + 3) <;> simp [hright_iff, h3]
    · simp only [
        prime_next,
        ↓reduceIte,
        advance,
        iteration
      ]
      refine ⟨
        trivial,                          -- step count
        supply,                           -- positive supply
        period,                           -- positive period
        center_conservation,              -- supply * period = openCenters
        ?_,                               -- primes divide period
        ?_,                               -- converse bound
        by simp [hbeat1, prime_next], -- beatAtT
        ?_                                -- beatAtTPlus1
      ⟩
      · intro p hpp hle
        rcases Nat.eq_or_lt_of_le hle with rfl | hlt
        · exact absurd hpp prime_next
        · exact prime_divides_period p hpp (by omega)
      · intro p hpp hdvd
        exact le_trans (converse_bound p hpp hdvd) (by omega)
      · by_cases h3 : Nat.Prime (prev + 3) <;> simp [hright_iff, h3]

/--
## The Proof

Positive surviving Markov supply (`0 < supply`) forces a non-empty set of
±1-coprime centers in `Finset.range period`, yielding a center `t` (`N < t + 1`)
whose flanks `t - 1` and `t + 1` have least prime factors `> N`.
-/
theorem dialytika_coprime_flanks (N : ℕ) :
    ∃ t : ℕ, N < t + 1 ∧
      Nat.Prime (t - 1).minFac ∧ N < (t - 1).minFac ∧
      Nat.Prime (t + 1).minFac ∧ N < (t + 1).minFac := by
  rcases prepare_invariants N with ⟨
    iteration_eq,         -- step count
    supply_positive,      -- positive supply
    period_positive,      -- positive period
    center_conservation,  -- supply * period = openCenters
    prime_divides_period, -- primes divide period
    _,                    -- converse unused
    _,                    -- beatAtT unused
    _                     -- beatAtTPlus1 unused
  ⟩
  have centers_pos : 0 < (openCenters (actuate N).period).card := by
    exact_mod_cast (
      center_conservation ▸ mul_pos supply_positive
        (by exact_mod_cast period_positive)
        :
        (0 : ℚ) < ((openCenters (actuate N).period).card : ℚ)
    )
  rw [Finset.card_pos] at centers_pos

  -- Unpack existential into witness `residue` and proof `in_centers`.
  rcases centers_pos with ⟨
    residue,
    in_centers
  ⟩

  -- Rewrite `in_centers` in place using `openCenters`, `filter`, and `range` lemmas.
  simp only [
    openCenters,
    Finset.mem_filter,
    Finset.mem_range
  ] at in_centers

  set P := (actuate N).period
  set t := residue + 4 * P

  have hsub : t - 1 = (residue + P - 1) + 3 * P := by
    change residue + 4 * P - 1 = (residue + P - 1) + 3 * P
    omega
  have hadd : t + 1 = (residue + 1) + 4 * P := by
    change residue + 4 * P + 1 = (residue + 1) + 4 * P
    omega

  have hcopL : P.Coprime (t - 1) := by
    rw [hsub]
    exact (Nat.coprime_add_mul_right_right P (residue + P - 1) 3).mpr in_centers.2.1
  have hcopR : P.Coprime (t + 1) := by
    rw [hadd]
    exact (Nat.coprime_add_mul_right_right P (residue + 1) 4).mpr in_centers.2.2

  set factorL := (t - 1).minFac
  set factorR := (t + 1).minFac
  have factorL_prime : Nat.Prime factorL := Nat.minFac_prime (by
    change residue + 4 * P - 1 ≠ 1
    omega)
  have factorR_prime : Nat.Prime factorR := Nat.minFac_prime (by
    change residue + 4 * P + 1 ≠ 1
    omega)
  have factorL_gt : N < factorL := by
    by_contra hle
    exact factorL_prime.not_dvd_one
      (hcopL.symm ▸ Nat.dvd_gcd (Nat.minFac_dvd _) (
        prime_divides_period factorL factorL_prime (by omega)
      ))
  have factorR_gt : N < factorR := by
    by_contra hle
    exact factorR_prime.not_dvd_one
      (hcopR.symm ▸ Nat.dvd_gcd (Nat.minFac_dvd _) (
        prime_divides_period factorR factorR_prime (by omega)
      ))
  have h_t_gt : N < t + 1 := by
    have hle : factorR ≤ t + 1 := Nat.minFac_le (by
      change 0 < residue + 4 * P + 1
      omega)
    omega
  exact ⟨
    t,
    h_t_gt,
    factorL_prime,
    factorL_gt,
    factorR_prime,
    factorR_gt
  ⟩

end PrimeDialytika

end Core
