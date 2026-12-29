import Core.OneBinary

/-!
# Recover a local joint motion using only ordinary one-port times

One chart, one upper contact, one forward rotation. Every actual turn
observed here has a prime lower label with composite upper translate.
-/
namespace Core.SingleProbe

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss

/-- The permitted test times require no physical joint mark. -/
def test (M b T : ℕ) : Prop :=
  ∀ t>T, Nat.Prime t → ¬ Nat.Prime (t+2) → gate M t → gate M (b+t)

/-- Lower unit at p, upper unit or fully registered upper self.
All other components are supplied by the same backward component,
then a single ordinary prime turn is used for the entire register. -/
theorem probe {M b T p j u : ℕ} (pos : 0<M) (hp : Nat.Prime p) (sub : p^j ∣ M)
    (matchOn : test M b T)
    (lo : ¬p ∣ u) (hi : ¬p ∣ u+2 ∨ u+2=p) :
    gate (p^j) (b+u) := by
  let z := splice p hp backwardUnit (ofNat u)
  have pair : compatiblePair z := by
    intro q k hq
    by_cases same : p=q
    · subst q
      unfold z
      rw [atPrime,ofNat_val _ _ (pow_pos hp.pos _)]
      have row := Nat.mod_modEq u (p^(k+1))
      have d := dvd_pow_self p (by omega : k+1 ≠ 0)
      refine ⟨Or.inl (mt (row.dvd_iff d).mp lo),?_⟩
      rcases hi with free|e
      · exact Or.inl (mt ((row.add_right 2).dvd_iff d).mp free)
      right
      exact (row.add_right 2).trans (by rw [e])
    · have away := hp.coprime_iff_not_dvd.mp ((Nat.coprime_primes hp hq).mpr same)
      unfold z
      rw [offPrime p hp backwardUnit _ _ (pow_pos hq.pos _) (fun hd => away (hp.dvd_of_dvd_pow hd))]
      exact backward_passes q k hq
  have unit : (z.val M).Coprime M := by
    by_contra common
    obtain ⟨q,hq,a,d⟩ := Nat.Prime.not_coprime_iff_dvd.mp common
    have pay := z.reduce q _ hq.pos pos d
    have die : z.val q = 0 := pay.symm.trans (Nat.mod_eq_zero_of_dvd a)
    by_cases same : p=q
    · subst q
      have digit := atPrime p hp backwardUnit (ofNat u) 1
      rw [pow_one,ofNat_val _ _ hp.pos] at digit
      exact lo (Nat.dvd_of_mod_eq_zero (digit.symm.trans die))
    · have away := hp.coprime_iff_not_dvd.mp ((Nat.coprime_primes hp hq).mpr same)
      unfold z at die
      rw [offPrime p hp backwardUnit _ _ hq.pos away] at die
      change q-1=0 at die
      have := hq.two_le
      omega
  obtain ⟨t,late,prime,dark,turn⟩ := deadTranslate T M _ pos unit
  have lit := gateDescend _ _ _ _ (dvd_refl _) turn.symm (nativeProjects _ pair _ pos)
  have moved := matchOn t late prime dark lit
  have name : z.val M ≡ u [MOD p^j] := by
    have row := z.reduce _ _ (pow_pos hp.pos _) pos sub
    unfold z at row
    rwa [atPrime,ofNat_val _ _ (pow_pos hp.pos _)] at row
  exact gateDescend _ _ _ _ sub (((turn.of_dvd sub).trans name).add_left b) moved

/-- If the first digit is nonzero, aim either one of the fixed rows
at residue 0 on the square. Its old lower phase must be a unit. -/
theorem aim (p v : ℕ) (hp : Nat.Prime p) (free : ¬ p∣v) :
    ∃ u, ¬ p∣u ∧ p^2 ∣ u+v := by
  let L := p^2*(v+1)
  have big : v+1 ≤ L := Nat.le_mul_of_pos_left _ (pow_pos hp.pos _)
  have vanish : p^2 ∣ L := dvd_mul_right _ _
  have eq : L-v+v = L := by omega
  refine ⟨L-v,?_,by rw [eq];exact vanish⟩
  intro h
  exact free ((Nat.dvd_add_right h).mp (by
    rw [eq]
    exact (dvd_pow_self p (by decide : 2≠0)).trans vanish))

end Core.SingleProbe
