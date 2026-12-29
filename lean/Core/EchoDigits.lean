import Core.ChargedShadow

/-!
# The signed induced turn and its exact digit cost

On a branch registered at a proposed name use only the second
common time. An orientation of the same joint address is selected
by the sign. All lower and upper rows share the clock quotient.
-/
namespace Core.EchoDigits

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho
open scoped Classical
noncomputable section

/-- The full launch-dependent turn. No subdivisions are visited in sequence. -/
def shot (y : Branch) : Branch where
  val M := if M=0 then 0 else (y.val M+second y M)%M
  zero := rfl
  lt M pos := by rw [if_neg pos.ne']; exact Nat.mod_lt _ pos
  reduce Q M pq pm d := by
    rw [if_neg pq.ne',if_neg pm.ne',Nat.mod_mod_of_dvd _ d]
    exact (reduceRow y pq pm d).add (projects y pq pm d)

/-- Only now read its physical row. -/
theorem paidRow (y : Branch) (M : ℕ) (pos : 0<M) :
    (shot y).val M ≡ y.val M+second y M [MOD M] := by
  change (if M=0 then 0 else _)%M = _
  rw [if_neg pos.ne']
  exact Nat.mod_mod _ _

def debt (M r : ℕ) : Prop :=
  (2 ∣ M → 2 ∣ r) ∧
  ∀ p k : ℕ, Nat.Prime p → p≠2 → p^(k+1) ∣ M → p^k ∣ r

theorem top (y : Branch) {M p k : ℕ} (pm : 0<M) (hp : Nat.Prime p) (odd : p≠2)
    (d : p^(k+1)∣M) :
    (shot y).val M+2 ≡ p*y.val M+p [MOD p^(k+1)] := by
  have label := ((reduceRow beacon (pow_pos hp.pos _) pm d).add_right 2).trans
    (upperSelf p hp odd _)
  exact ((Nat.ModEq.of_dvd d (paidRow y M pm)).add_right 2).trans (by
    rw [upperCount]
    exact (label.mul_right _).add label)

theorem parity (y : Branch) {M : ℕ} (pm : 0<M) (sub : 2∣M) :
    ¬2∣(shot y).val M ↔ 2∣y.val M := by
  have law := Nat.ModEq.of_dvd sub (paidRow y M pm)
  have tag := reduceRow beacon (by decide : 0<2) pm sub
  rw [binaryInput _ allowed] at tag
  have quiet : beacon.val M+1 ≡ 0 [MOD 2] := (tag.add_right 1).trans (by decide)
  have step : second y M ≡ 1 [MOD 2] := (tag.add (quiet.mul_right _)).trans (by simp [Nat.ModEq])
  have eq := law.trans (step.add_left _)
  rw [eq.dvd_iff (dvd_refl 2)]
  omega

private theorem paidAt {p k r x : ℕ} (hp : Nat.Prime p)
    (law : x ≡ p*r+p [MOD p^(k+1)]) :
    localFlank p k x ↔ p^k ∣ r := by
  have d := dvd_pow_self p (by omega : k+1≠0)
  have charge := (law.dvd_iff d).mpr (dvd_add (dvd_mul_right _ _) (dvd_refl _))
  have eq : localFlank p k x ↔ x ≡ p [MOD p^(k+1)] :=
    ⟨fun h => h.resolve_left (not_not.mpr charge),Or.inr⟩
  rw [eq]
  refine ⟨fun g => ?_,fun h => ?_⟩
  · have tie : p*r+p ≡ 0+p [MOD p^(k+1)] := by
      rw [Nat.zero_add]; exact law.symm.trans g
    have paid := Nat.modEq_zero_iff_dvd.mp (Nat.ModEq.add_right_cancel' p tie)
    rw [pow_succ',Nat.mul_dvd_mul_iff_left hp.pos] at paid
    exact paid
  · have tag : p^(k+1) ∣ p*r := by rw [pow_succ']; exact Nat.mul_dvd_mul_left _ h
    simpa only [Nat.zero_add] using law.trans ((Nat.modEq_zero_iff_dvd.mpr tag).add_right p)

private theorem payBack {p k r u x : ℕ} (hp : Nat.Prime p)
    (sum : p^(k+1)∣u+x) (law : u ≡ p*r+p [MOD p^(k+1)]) :
    localFlank p k x ↔ p^k ∣ r+2 := by
  have bill : p^(k+1) ∣ p*r+p+x :=
    ((law.add_right _).dvd_iff (dvd_refl _)).mp sum
  have cost := (dvd_pow_self p (by omega : k+1≠0)).trans bill
  have seen := (Nat.dvd_add_right (dvd_add (dvd_mul_right _ _) (dvd_refl p))).mp cost
  have hold : localFlank p k x ↔ x ≡ p [MOD p^(k+1)] :=
    ⟨fun h => h.resolve_left (not_not.mpr seen),Or.inr⟩
  rw [hold]
  have step : x ≡ p [MOD p^(k+1)] ↔ p^(k+1)∣p*(r+2) := by
    have back : p*r+p+x ≡ 0 [MOD p^(k+1)] := Nat.modEq_zero_iff_dvd.mpr bill
    constructor
    · intro h
      have same := (h.add_left (p*r+p)).symm.trans back
      rw [show p*r+p+p=p*(r+2) by ring] at same
      exact Nat.modEq_zero_iff_dvd.mp same
    · intro d
      have e := Nat.modEq_zero_iff_dvd.mpr d
      rw [show p*(r+2)=p*r+p+p by ring] at e
      exact Nat.ModEq.add_left_cancel' (p*r+p) (back.trans e.symm)
  rw [step,pow_succ',Nat.mul_dvd_mul_iff_left hp.pos]

theorem forwardGate (y : Branch) (M : ℕ) (pm : 0<M) :
    gate M ((shot y).val M) ↔ debt M (y.val M) := by
  let r := (shot y).val M
  have bare (p k : ℕ) (hp : Nat.Prime p) (odd : p≠2) (d : p^(k+1)∣M) :
      p∣r+2 := ((top y pm hp odd d).dvd_iff (dvd_pow_self p
        (by omega : k+1≠0))).mpr (dvd_add (dvd_mul_right _ _) (dvd_refl _))
  constructor
  · intro fire
    exact ⟨fun even => (parity y pm even).mp (fire.1.1 even),
      fun p k hp odd d => (paidAt hp (top y pm hp odd d)).mp (fire.2.2 p k hp d)⟩
  · intro ok
    have low (tag : 2 ∣ M) := (parity y pm tag).mpr (ok.1 tag)
    have high (tag : 2 ∣ M) : ¬2∣r+2 := by have := low tag;unfold r;omega
    refine ⟨⟨low,?_⟩,⟨high,?_⟩⟩
    · intro p k hp d
      have tag := (dvd_pow_self p (by omega : k+1≠0)).trans d
      by_cases e : p=2
      · subst p;exact Or.inl (low tag)
      exact Or.inl (fun lit => e ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp
        ((Nat.dvd_add_right lit).mp (bare p k hp e d))))
    · intro p k hp d
      by_cases e : p=2
      · subst p
        exact Or.inl (high ((dvd_pow_self _ (by omega : k+1≠0)).trans d))
      exact (paidAt hp (top y pm hp e d)).mpr (ok.2 p k hp e d)

theorem backwardGate (y : Branch) (M : ℕ) (pm : 0<M) :
    gate M ((reverse (shot y)).val M) ↔ debt M (y.val M+2) := by
  let u := (shot y).val M
  let r := (reverse (shot y)).val M
  have mirror : M∣u+2+r := by
    rw [show u+2+r=u+(r+2) by omega];exact reflection _ _ pm
  have seen (p k : ℕ) (hp : Nat.Prime p) (odd : p≠2) (d : p^(k+1)∣M) :
      localFlank p k r ↔ p^k ∣ y.val M+2 :=
    payBack hp (d.trans mirror) (top y pm hp odd d)
  have oddRow (h : 2 ∣ M) : ¬2∣r ↔ 2∣y.val M+2 := by
    have km := h.trans mirror
    have hh := parity y pm h
    change (¬2∣u ↔ 2∣y.val M) at hh
    omega
  constructor
  · intro fire
    exact ⟨fun h => (oddRow h).mp (fire.1.1 h),
      fun p k hp odd d => (seen p k hp odd d).mp (fire.1.2 p k hp d)⟩
  · intro ok
    have low (tag : 2 ∣ M) := (oddRow tag).mpr (ok.1 tag)
    have high (tag : 2 ∣ M) : ¬2∣r+2 := by have := low tag;omega
    refine ⟨⟨low,?_⟩,⟨high,?_⟩⟩
    · intro p k hp d
      by_cases e : p=2
      · subst p
        exact Or.inl (low ((dvd_pow_self _ (by omega : k+1≠0)).trans d))
      exact (seen p k hp e d).mpr (ok.2 p k hp e d)
    · intro p k hp d
      have tag := (dvd_pow_self p (by omega : k+1≠0)).trans d
      by_cases e : p=2
      · subst p;exact Or.inl (high tag)
      have own := (top y pm hp e d).dvd_iff (dvd_pow_self _ (by omega : k+1≠0))
      have q : p∣u+2 := own.mpr (dvd_add (dvd_mul_right _ _) (dvd_refl _))
      have touch : p ∣ r := (Nat.dvd_add_right q).mp (tag.trans mirror)
      exact Or.inl (fun lit => e ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp
        ((Nat.dvd_add_right touch).mp lit)))

end
end Core.EchoDigits
