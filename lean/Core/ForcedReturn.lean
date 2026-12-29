import Core.FiniteLights

/-!
# Two joint readings on one angular source

The first common time is the fixed probe. The next time is forced from
that probe and the already registered launch. It has no chosen digit.
The upper observation in both contractions is internal to the same head.
-/
namespace Core.ForcedReturn

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open Core.InitialContact Core.JointPeriod Core.FixedContact Core.HistoryControl Core.AngularLimits
open Core.ContactEcho Core.SilentOrder Core.EvenSelf
open scoped Classical
noncomputable section

/-- The register is always launched from y. This is an additional
common observation time computed from y. It is left unreduced. -/
def second (y : Branch) (M : ℕ) : ℕ := beacon.val M+(beacon.val M+1)*y.val M

theorem projects (y : Branch) {D M : ℕ} (pd : 0<D) (pm : 0<M) (sub : D ∣ M) :
    second y M ≡ second y D [MOD D] := by
  have e := reduceRow beacon pd pm sub
  exact e.add ((e.add_right 1).mul (reduceRow y pd pm sub))

/-- The registered horizontal row also projects with its full carry.
Both ports on each refinement inherit this identical carry. -/
theorem carried (y : Branch) {D M : ℕ} (pd : 0<D) (pm : 0<M) (d : D∣M) :
    ∀ r : ℕ, y.val M + second y M+r ≡ y.val D + second y D+r [MOD D] :=
  fun r => ((reduceRow y pd pm d).add (projects y pd pm d)).add_right r

theorem upperCount (y : Branch) (M : ℕ) :
    y.val M+second y M+2 = (beacon.val M+2)*y.val M + (beacon.val M+2) := by
  unfold second
  ring

def shiftedLight (y : Branch) (M : ℕ) : Prop := gate M (y.val M+second y M)

def twinSample (y : Branch) : Prop :=
  ∀ D>0, ∃ M>0, D∣M ∧ 4∣M ∧ oneLight y M ∧ shiftedLight y M

/-- The shared upper on the second launch is a multiple of p.
At p squared, the self contact forces the original digit back to zero. -/
theorem firstPaid {M p : ℕ} {y : Branch} (pos : 0<M) (hp : Nat.Prime p) (odd : p≠2)
    (sub : p^2 ∣ M) (lit : shiftedLight y M) : p∣y.val M := by
  have row := reduceRow beacon (pow_pos hp.pos 2) pos sub
  have contact := (row.add_right 2).trans (upperSelf p hp odd 2)
  have move : y.val M + second y M+2 ≡ p*y.val M+p [MOD p^2] := by
    rw [upperCount]
    exact (contact.mul_right _).add contact
  have d := dvd_pow_self p (by decide : 2≠0)
  have cost := (move.dvd_iff d).mpr (dvd_add (dvd_mul_right _ _) (dvd_refl _))
  have seen := lit.2.2 p 1 hp sub
  have own := seen.resolve_left (not_not.mpr cost)
  have same : p*y.val M+p ≡ 0+p [MOD p^2] := by
    rw [Nat.zero_add]
    exact move.symm.trans own
  have full := Nat.modEq_zero_iff_dvd.mp (Nat.ModEq.add_right_cancel' p same)
  rw [pow_two] at full
  exact (Nat.mul_dvd_mul_iff_left hp.pos).mp full

theorem twoJoint (y : Branch) (M : ℕ) (pos : 0<M) :
    (oneLight y M ∧ shiftedLight y M) ↔ visible M 0 (y.val M) := by
  constructor
  · rintro ⟨first,after⟩
    have law : quietOdd y M := by
      intro p hp odd sub bright
      have base := firstPaid pos hp odd sub after
      have req := first.2.2 p 1 hp sub
      have posP := pow_pos hp.pos 2
      have own := ((reduceRow beacon posP pos sub).add_right 2).trans (upperSelf p hp odd 2)
      have step : y.val M+beacon.val M+2 ≡ y.val M+p [MOD p^2] := by
        rw [Nat.add_assoc];exact own.add_left _
      have d := dvd_pow_self p (by decide : 2≠0)
      have price := (step.dvd_iff d).mpr (dvd_add base (dvd_refl _))
      have reset := req.resolve_left (not_not.mpr price)
      have zero := Nat.ModEq.add_right_cancel' p (show y.val M+p ≡ 0+p [MOD p^2] by
        rw [Nat.zero_add];exact step.symm.trans reset)
      have rest := (y.reduce _ M posP pos sub).symm.trans (Eq.trans zero (Nat.zero_mod _))
      apply baseRest p hp.two_le
      unfold awake at *
      rw [ofNat_val _ _ posP,Nat.zero_mod,←rest]
      exact bright
    exact (identify _ _ pos).mp ⟨law,first⟩
  · intro law
    refine ⟨((identify _ _ pos).mpr law).2,?_⟩
    have h : visible M 0 ((beacon.val M+2)*y.val M) :=
      ⟨fun d => by simpa using (law.1 d).mul_left (beacon.val M+2),
      fun p k hp odd d => by simpa using (law.2 p k hp odd d).mul_left (beacon.val M+2)⟩
    have lit := (every h (beacon.val M)).2.mp (by
      rw [Nat.zero_add]
      exact nativeProjects _ allowed M pos)
    unfold shiftedLight second
    rwa [show y.val M + (beacon.val M + (beacon.val M+1)*y.val M) =
      (beacon.val M+2)*y.val M+beacon.val M by ring]

end
end Core.ForcedReturn
