import Core.AngularLimits
import Mathlib.Data.Nat.Factorization.Basic

/-!
# One branch with two different local histories

A prime-power component is replaced on the input before the internal
turn. The splice works at every positive conductor, including those
which contain powers of the exceptional prime and other factors.
-/
namespace Core.MixedClock

open Core.ForwardPhase Core.AngularRake Core.AngularLimits
open Core.PrimePowerSubdivision Core.DualOffset Filter Topology

private def Matches (p : ℕ) (x y : Branch) (M t : ℕ) : Prop :=
  (∀ D > 0, D ∣ M → ¬ p ∣ D → t % D = x.val D) ∧
  (∀ k : ℕ, p^k ∣ M → t % (p^k) = y.val (p^k))

private theorem separates (p : ℕ) (hp : Nat.Prime p) (x y : Branch) (M : ℕ)
    (hM : 0 < M) {s t : ℕ} (a : Matches p x y M s) (b : Matches p x y M t) :
    s ≡ t [MOD M] := by
  obtain ⟨e,d,free,rfl⟩ := Nat.exists_eq_pow_mul_and_not_dvd hM.ne' p hp.ne_one
  have hd : 0 < d := Nat.pos_of_dvd_of_pos (dvd_mul_left _ _) hM
  have co := (hp.coprime_iff_not_dvd.mpr free).pow_left e
  exact (Nat.modEq_and_modEq_iff_modEq_mul co).mp
    ⟨(a.2 e (dvd_mul_right _ _)).trans (b.2 e (dvd_mul_right _ _)).symm,
    (a.1 d hd (dvd_mul_left _ _) free).trans (b.1 d hd (dvd_mul_left _ _) free).symm⟩

private theorem rowExists (p : ℕ) (hp : Nat.Prime p) (x y : Branch) (M : ℕ)
    (pos : 0 < M) : ∃ t < M, Matches p x y M t := by
  obtain ⟨e,d,free,rfl⟩ := Nat.exists_eq_pow_mul_and_not_dvd pos.ne' p hp.ne_one
  have hd : 0 < d := Nat.pos_of_dvd_of_pos (dvd_mul_left _ _) pos
  have pp := pow_pos hp.pos e
  have co := hp.coprime_iff_not_dvd.mpr free
  obtain ⟨v,hv,hx⟩ := Nat.chineseRemainder (co.pow_left e) (y.val (p^e)) (x.val d)
  refine ⟨v % (p^e*d),Nat.mod_lt _ pos,?_,?_⟩
  · intro D hD divides avoid
    have f : D ∣ d := (hp.coprime_iff_not_dvd.mpr avoid).symm.pow_right e
      |>.dvd_of_dvd_mul_left divides
    rw [Nat.mod_mod_of_dvd _ divides,← x.reduce D d hD hd f]
    exact Nat.ModEq.of_dvd f hx
  · intro k divides
    have f : p^k ∣ p^e := (co.pow_left k).dvd_of_dvd_mul_right divides
    rw [Nat.mod_mod_of_dvd _ divides,← y.reduce _ _ (pow_pos hp.pos k) pp f]
    exact Nat.ModEq.of_dvd f hv

noncomputable section
open scoped Classical

/-- Replace the entire p component, with no change of row between levels. -/
def splice (p : ℕ) (hp : Nat.Prime p) (x y : Branch) : Branch where
  val M := if pos : 0 < M then (rowExists p hp x y M pos).choose else 0
  zero := by simp
  lt M h := by
    rw [dif_pos h]
    exact (rowExists p hp x y M h).choose_spec.1
  reduce M N hm hn dvd := by
    rw [dif_pos hm,dif_pos hn]
    have h := (rowExists p hp x y N hn).choose_spec.2
    have restricted : Matches p x y M (rowExists p hp x y N hn).choose :=
      ⟨fun q hq f => h.1 q hq (f.trans dvd), fun k f => h.2 k (f.trans dvd)⟩
    have law := separates p hp x y M hm restricted (rowExists p hp x y M hm).choose_spec.2
    unfold Nat.ModEq at law
    exact law.trans (Nat.mod_eq_of_lt (rowExists p hp x y M hm).choose_spec.1)

theorem offPrime (p : ℕ) (hp : Nat.Prime p) (x y : Branch) (M : ℕ)
    (pos : 0 < M) (avoid : ¬ p ∣ M) :
    (splice p hp x y).val M = x.val M := by
  simp only [splice,dif_pos pos]
  have s := (rowExists p hp x y M pos).choose_spec
  exact (Nat.mod_eq_of_lt s.1).symm.trans (s.2.1 M pos (dvd_refl _) avoid)

theorem atPrime (p : ℕ) (hp : Nat.Prime p) (x y : Branch) (k : ℕ) :
    (splice p hp x y).val (p^k) = y.val (p^k) := by
  have pos := pow_pos hp.pos k
  simp only [splice,dif_pos pos]
  have s := (rowExists p hp x y (p^k) pos).choose_spec
  exact (Nat.mod_eq_of_lt s.1).symm.trans (s.2.2 k (dvd_refl _))

theorem splicePair (p : ℕ) (hp : Nat.Prime p) (x y : Branch)
    (hx : compatiblePair x) (hy : compatiblePair y) : compatiblePair (splice p hp x y) := by
  intro q k hq
  by_cases e : p = q
  · subst q
    rw [atPrime]
    exact hy p k hp
  · have miss := hp.coprime_iff_not_dvd.mp ((Nat.coprime_primes hp hq).mpr e)
    rw [offPrime p hp x y _ (pow_pos hq.pos _) (fun bad => miss (hp.dvd_of_dvd_pow bad))]
    exact hx q k hq

/-- A single exceptional prime with all its powers already removes
every ordinary natural representative. -/
theorem spliceEscapes (p : ℕ) (hp : Nat.Prime p) (x : Branch) (B : ℕ) :
    ¬ forward (splice p hp x backwardUnit) B := by
  intro live
  obtain ⟨n,_,rep⟩ := (forward_iff _ _).mp live
  have eq := rep (p^(n+2)) (pow_pos hp.pos _)
  rw [atPrime] at eq
  have big : n+2 < p^(n+2) := Nat.lt_pow_self hp.one_lt
  rw [Nat.mod_eq_of_lt (by omega : n < p^(n+2))] at eq
  change p^(n+2) - 1 = n at eq
  omega

def mixed : Branch := splice 5 (by decide) (ofNat 11) backwardUnit

theorem lowPair : compatiblePair (ofNat 11) := by
  intro p k hp
  rw [ofNat_val _ _ (pow_pos hp.pos _)]
  have h : 11 % (p ^ (k+1)) ≡ 11 [MOD p ^ (k+1)] := Nat.mod_mod _ _
  constructor
  · by_cases div : p ∣ 11
    · have heq := (Nat.dvd_prime_two_le (by decide : Nat.Prime 11) hp.two_le).mp div
      subst p
      exact Or.inr h
    · exact Or.inl (mt (h.dvd_iff (dvd_pow_self _ (by omega : k+1 ≠ 0))).mp div)
  · by_cases div : p ∣ 13
    · have heq := (Nat.dvd_prime_two_le (by decide : Nat.Prime 13) hp.two_le).mp div
      subst p
      exact Or.inr (h.add_right 2)
    · exact Or.inl (mt ((h.add_right 2).dvd_iff (dvd_pow_self _ (by omega : k+1 ≠ 0))).mp div)

theorem mixedPasses : compatiblePair mixed :=
  splicePair 5 (by decide) _ _ lowPair backward_passes

theorem binaryLive (k : ℕ) :
    mixed.val (2^k) = 11 % (2^k) ∧ (advance mixed 2).val (2^k) = 13 % (2^k) := by
  have hp : Nat.Prime 5 := by decide
  have pos : 0 < (2:ℕ)^k := by positivity
  have eq : mixed.val (2^k) = 11 % (2^k) :=
    (offPrime 5 hp _ _ _ pos (fun h => (by decide : ¬5 ∣ 2) (hp.dvd_of_dvd_pow h))).trans
      (ofNat_val _ _ pos)
  refine ⟨eq,?_⟩
  change (if 2^k=0 then 0 else (mixed.val (2^k)+2) % (2^k)) = _
  rw [if_neg pos.ne',eq,Nat.mod_add_mod]

theorem fiveClock : mixed.val 5 = 4 ∧ (advance mixed 2).val 5 = 1 := by
  have h : mixed.val 5 = 4 := atPrime 5 (by decide) (ofNat 11) backwardUnit 1
  refine ⟨h,?_⟩
  change (if (5:ℕ)=0 then 0 else (mixed.val 5+2)%5) = 1
  rw [h]
  decide

theorem binaryEnergy (k : ℕ) (r : ℝ) (hr : 0 < r) :
    energy mixed 10 (2^k) r = r^2 := by
  have pos : 0 < (2:ℕ)^k := by positivity
  have mark := sameRow mixed 10 (2^k) pos
  rw [(binaryLive k).1] at mark
  have eq : 11 + slot mixed 10 (2^k) ≡ 11 + 0 [MOD 2^k] := mark
  have zero := Nat.ModEq.add_left_cancel' 11 eq
  have below : slot mixed 10 (2^k) < 2^k := Nat.mod_lt _ pos
  have same : slot mixed 10 (2^k) = 0 := Nat.eq_zero_of_dvd_of_lt
    (Nat.modEq_zero_iff_dvd.mp zero) below
  rw [exactEnergy _ _ _ pos _ hr,same,zero_add,pow_one]

theorem mixedControl :
    compatiblePair mixed ∧
    Tendsto (fun k : ℕ => released mixed 10 (2^k)) atTop (𝓝 1) ∧
    Tendsto (fun r : ℝ => limUnder atTop (fun k : ℕ => energy mixed 10 (2^k) r))
      (𝓝[<] 1) (𝓝 1) ∧
    (∀ B, forwardReading mixed B = 0 ∧ reversedReading mixed B = 1) := by
  refine ⟨mixedPasses,?_,?_,?_⟩
  · exact tendsto_const_nhds.congr' (Eventually.of_forall fun k =>
      (fixedClock mixed 10 (2^k) (by positivity)).limUnder_eq.symm)
  · refine (leftPower 1).congr' ?_
    filter_upwards [inside] with r hr
    have light : Tendsto (fun k : ℕ => energy mixed 10 (2^k) r) atTop (𝓝 (r^2)) :=
      tendsto_const_nhds.congr' (Eventually.of_forall fun k => (binaryEnergy k r hr.1).symm)
    simpa using light.limUnder_eq.symm
  · exact fun B => ⟨(bothOrders _ _).2.1.mpr (spliceEscapes 5 (by decide) _ B),
      (bothOrders _ _).2.2⟩

end
end Core.MixedClock
