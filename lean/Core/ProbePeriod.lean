import Core.SingleProbe

/-!
# An exact identification law on a set of ordinary joint silences
-/
namespace Core.ProbePeriod

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss
open Core.JointPeriod Core.SingleProbe Core.OutputTrace Core.SingleSweep
open scoped Classical
noncomputable section

theorem zeroFails {p v : ℕ} (hp : Nat.Prime p) (off : p^2 ∣ v) : ¬ port (p^2) v := by
  intro hot
  have req := hot.2 p 1 hp (dvd_refl _)
  have self := req.resolve_left (not_not.mpr
    ((dvd_pow_self p (by decide : 2≠0)).trans off))
  have size : p<p^2 := by rw [pow_two];exact lt_mul_of_one_lt_right hp.pos hp.one_lt
  exact size.not_ge (Nat.le_of_dvd hp.pos
    (Nat.modEq_zero_iff_dvd.mp (self.symm.trans (Nat.modEq_zero_iff_dvd.mpr off))))

theorem digit {M b T p : ℕ} (pos : 0<M) (hp : Nat.Prime p) (odd : p≠2)
    (sub : p^2 ∣ M) (keepOn : test M b T) : p ∣ b := by
  by_contra miss
  have pp := dvd_pow_self p (by decide : 2≠0)
  by_cases up : p ∣ b+2
  · obtain ⟨u,low,aimed⟩ := aim p b hp miss
    rw [Nat.add_comm u b] at aimed
    have high : ¬p ∣ u+2 := by
      intro div
      have q := (Nat.dvd_add_right (pp.trans aimed)).mp
        (show p∣b+u+(2+2) by rw [show b+u+(2+2)=b+2+(u+2) by omega];exact dvd_add up div)
      have bad := hp.dvd_of_dvd_pow (show p∣2^2 from q)
      exact odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp bad)
    exact zeroFails hp aimed (probe pos hp sub keepOn low (Or.inl high)).1
  · obtain ⟨u,low,aimed⟩ := aim p (b+2) hp up
    rw [show u+(b+2)=b+u+2 by omega] at aimed
    have high : ¬p ∣ u+2 := by
      intro div
      have cost := pp.trans aimed
      rw [Nat.add_assoc] at cost
      exact miss ((Nat.dvd_add_left div).mp cost)
    exact zeroFails hp aimed (probe pos hp sub keepOn low (Or.inl high)).2

theorem complete {M b T : ℕ} (pos : 0<M) (keepOn : test M b T) :
    visible M 0 b := by
  constructor
  · intro d
    obtain ⟨t,lt,prime,dead,angle⟩ := deadTranslate T M (M-1) pos (by
      apply Nat.coprime_of_dvd
      intro p hp left right
      apply hp.not_dvd_one
      simpa [show M-(M-1)=1 by omega] using Nat.dvd_sub right left)
    have stub := nativeProjects _ backward_passes M pos
    have lit := gateDescend _ _ _ _ (dvd_refl _) angle.symm stub
    have stay := (keepOn t lt prime dead lit).1.1 d
    have old := lit.1.1 d
    exact (Nat.modEq_zero_iff_dvd.mpr (by omega : 2∣b)).symm
  · intro p k hp odd sub
    have first := digit pos hp odd ((pow_dvd_pow p (by omega : 2≤k+2)).trans sub) keepOn
    have row : p-2+2=p := Nat.sub_add_cancel hp.two_le
    have ok : ¬ p ∣ p-2 := by
      intro h
      have two := (Nat.dvd_add_right h).mp (show p∣p-2+2 by rw [row])
      exact odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp two)
    have hit := (probe pos hp sub keepOn ok (Or.inr row)).2.2 p (k+1) hp (dvd_refl _)
    change localFlank p (k+1) (b+(p-2)+2) at hit
    rw [Nat.add_assoc,row] at hit
    have self := hit.resolve_left (not_not.mpr (dvd_add first (dvd_refl p)))
    have law : b+p ≡ 0+p [MOD p^(k+2)] := by
      rw [Nat.zero_add]
      exact self
    exact (Nat.ModEq.add_right_cancel' p law).symm

/-- A joint comparison at a prime whose translate is *physically dark*.
The same common t moves every frequency and contracts on the same two arms. -/
def silent (M b T : ℕ) [NeZero M] : Prop :=
  ∀ t>T, Nat.Prime t → ¬Nat.Prime (t+2) →
    portRead (rotor M) t = 1 → portRead (rotor M) (b+t) = 1

theorem angularLaw (M b T : ℕ) [NeZero M] :
    silent M b T ↔ visible M 0 b := by
  unfold silent
  simp only [readOne]
  refine ⟨complete (NeZero.pos M),fun h t _ _ _ => ?_⟩
  simpa only [Nat.zero_add] using (every h t).2.mp

theorem extendToAll (M b T : ℕ) [NeZero M] (h : silent M b T) (s : ℕ) :
    portRead (rotor M) s = portRead (rotor M) (b+s) := by
  have h0 := (angular _ _ _ 0).mpr ((angularLaw _ _ _).mp h)
  simpa only [Nat.zero_add] using (fullWord h0 s).2

end
end Core.ProbePeriod
