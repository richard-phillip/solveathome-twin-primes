import Core.NativeTurn

/-!
# The mirror cancels algebraic replay before forward restriction

Test the native negative component once, then pass the same discounted
readout on all physical slots. This needs no separate identity list
for the backward sector and no second clock refolding rule.
-/
namespace Core.SignedPacket

open Core.ForwardPhase Core.PrimePowerSubdivision Core.DualOffset Core.NativeClock
open Core.MixedClock Core.Midpoint Core.NativeTurn Core.SingleSweep Core.DiscountSweep
open Core.AngularLimits Core.PhaseLock Filter Topology Finset

noncomputable section
open scoped Classical

theorem darkMirror (n : ℕ) :
    ∀ᶠ M in clocks, ¬gate M (opposite M n) := by
  obtain ⟨p,hp,hit⟩ := Nat.exists_prime_and_dvd (by omega : n+2 ≠ 1)
  let k := n+2+p
  let Q := p^(k+1)
  have high : n+2+p < Q := lt_trans (by omega : n+2+p < k+1)
    (Nat.lt_pow_self hp.one_lt)
  refine onClocks.mpr ⟨Q,pow_pos hp.pos _,?_⟩
  intro M pos div accepted
  have law := div.trans (reflectRow M n pos)
  rw [show n+(opposite M n+2)=n+2+opposite M n by omega] at law
  have visit := ((dvd_pow_self p (by omega : k+1 ≠ 0)).trans law)
  have supplied : p ∣ opposite M n := (Nat.dvd_add_right hit).mp visit
  have self : opposite M n ≡ p [MOD Q] :=
    (accepted.1.2 p k hp div).resolve_left (not_not.mpr supplied)
  have paid : Q ∣ n+2+p :=
    (((Nat.ModEq.refl (n+2)).add self).dvd_iff (dvd_refl Q)).mp law
  exact (not_lt_of_ge (Nat.le_of_dvd (by omega) paid)) high

def counter (M B : ℕ) (r : ℝ) : ℝ :=
  ∑ j ∈ range M, if gate M (opposite M (B+1+j)) then r^(j+1) else 0

def reverseBit (B : ℕ) (r : ℝ) (M j : ℕ) : ℝ :=
  if j < M ∧ gate M (opposite M (B+1+j)) then r^(j+1) else 0

theorem pastZero (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Tendsto (fun M => counter M B r) clocks (𝓝 0) := by
  let g := reverseBit B r
  have coeff (j) : ∀ᶠ M in clocks, g M j = 0 := by
    filter_upwards [darkMirror (B+1+j)] with M fail
    simp [g,reverseBit,fail]
  have nn (M j) : 0 ≤ g M j := by unfold g reverseBit; split <;> positivity
  have cap (M j) : g M j ≤ r^(j+1) := by
    unfold g reverseBit
    split
    · exact le_rfl
    · positivity
  have bare : Summable fun j : ℕ => r^(j+1) := by
    simp only [pow_succ]
    exact (summable_geometric_of_lt_one hr.le cut).mul_right r
  have ok M := Summable.of_nonneg_of_le (nn M) (cap M) bare
  apply tendsto_order.mpr
  constructor
  · intro y neg
    exact Eventually.of_forall fun M => neg.trans_le (by
      unfold counter
      exact Finset.sum_nonneg fun j _ => by split <;> positivity)
  · intro y greater
    have near : ∀ᶠ F in (atTop : Filter (Finset ℕ)),
        (∑' j : ℕ, r^(j+1)) - y < ∑ j ∈ F, r^(j+1) :=
      bare.hasSum.eventually (lt_mem_nhds (sub_lt_self _ greater))
    obtain ⟨D,covered⟩ := near.exists
    have ready : ∀ᶠ M in clocks, ∀ j ∈ D, g M j = 0 :=
      (eventually_all_finset D).mpr fun j _ => coeff j
    filter_upwards [ready] with M hit
    have rem := (bare.sub (ok M)).sum_le_tsum D (fun j _ => sub_nonneg.mpr (cap M j))
    rw [bare.tsum_sub (ok M),Finset.sum_sub_distrib,Finset.sum_eq_zero hit,sub_zero] at rem
    have paid : ∑' j, g M j = counter M B r := by
      rw [counter,tsum_eq_sum (s := range M)]
      · exact sum_congr rfl fun j inside => by simp only [g,reverseBit,mem_range.mp inside,true_and]
      · intro j out
        simp [g,reverseBit,mem_range.mpr.mt out]
    rw [paid] at rem
    linarith

def signed (B M : ℕ) (r : ℝ) : ℂ :=
  if pos : M ≠ 0 then
    letI : NeZero M := ⟨pos⟩
    ∑ j ∈ range M, signal M (B+1+j) * (r:ℂ)^(j+1)
  else 0

theorem signedPacket (B M : ℕ) (pos : 0 < M) (r : ℝ) :
    signed B M r = ((whole B M r-counter M B r : ℝ) : ℂ) := by
  haveI : NeZero M := ⟨pos.ne'⟩
  unfold signed
  rw [dif_pos pos.ne',whole,counter,←sum_sub_distrib,Complex.ofReal_sum]
  refine sum_congr rfl fun j _ => ?_
  rw [signal,twoFromOne,twoFromOne]
  split <;> split <;> simp

/-- The orientation difference kills the reverse arm by a native
self exception at finite precision. Its infinite physical reading
is the unmodified register response. -/
theorem preservedDiscount (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Tendsto (fun M => signed B M r) clocks (𝓝 (glow B r : ℂ)) := by
  have h := (commonPacket B r hr cut).sub (pastZero B r hr cut)
  rw [sub_zero] at h
  apply (Complex.continuous_ofReal.continuousAt.tendsto.comp h).congr'
  filter_upwards [positiveClock] with M pos
  exact (signedPacket B M pos r).symm

def replayWall (x : Branch) (M : ℕ) : Prop :=
  ¬ gate M (opposite M (x.val M))

theorem hiddenReverse (x : Branch) (hx : compatiblePair x) :
    (∀ᶠ M in clocks, replayWall x M) ↔ hasCharge x := by
  constructor
  · intro tail
    obtain ⟨M,pos,bad⟩ := (positiveClock.and tail).exists
    obtain ⟨p,hp,_,touch⟩ := (chargeHere x M pos).mp
      ((antiAlias _ _ _ (reflectRow M _ pos) (nativeProjects _ hx _ pos)).mp bad)
    exact ⟨p,hp,touch⟩
  · intro hold
    filter_upwards [positiveClock,paid x hx hold] with M pos tag
    exact (antiAlias _ _ _ (reflectRow M _ pos) (nativeProjects _ hx _ pos)).mpr tag

theorem zeroReplay (M : ℕ) [NeZero M] :
    signal M (backwardUnit.val M) = 0 := by
  rw [angularDefect _ backward_passes,if_neg (replayZero M (NeZero.pos _))]

theorem mixedLight (B : ℕ) :
    (∀ᶠ M in clocks, replayWall mixed M) ∧
    forwardReading mixed B = 0 :=
  ⟨(hiddenReverse _ mixedPasses).mpr (positiveMixed B).2.1, (positiveMixed B).2.2.2.2.2⟩

end
end Core.SignedPacket
