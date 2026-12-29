import Core.AngularBook

/-!
# One dark origin and arbitrarily late recurring real lower turns

Within each observation row the period, both ports, carries, turn
and branch are shared. The physical lower time and the angular target
can each be queried on the same preinstalled source.
-/
namespace Core.RecurringAlias

open Core.ForwardPhase Core.SourceWord Core.FullSchedule Core.StoredInput
open Core.SourceTime Core.EarlierSelf Core.HistoryControl Core.PrimeShadow
open Core.AngularLimits Core.PulseControl Core.FreshLaunch Core.AngularBook
open Core.PostCutControl Core.SingleScar Core.PulseLoss

/-- Both ports use the same time. Keep the physical prime lower and
its full ordinary self component at every depth. -/
def atLaunch (y : Branch) (n : ℕ) : Prop :=
  nonPair n ∧ compatiblePair (advance y n) ∧
    ∀ j : ℕ, (advance y n).val (n^j) = n % (n^j)

/-- The requests here refer to the genuine ordinary label n. -/
def byTime (y : Branch) : Prop :=
  ∀ M u T, admissible M u → ∃ n > T, atLaunch y n ∧ n ≡ u [MOD M]

/-- The same schedule also caters to actual angular readings, even
on conductors on which the calibrated origin has been altered. -/
def byAngle (y : Branch) : Prop :=
  ∀ M u T, admissible M u → ∃ n > T, atLaunch y n ∧ agree (advance y n) (ofNat u) M

theorem nativeLower (y : Branch) (row : aligned y) (n : ℕ)
    (hp : Nat.Prime n) (live : compatiblePair (advance y n)) :
    ∀ j : ℕ, (advance y n).val (n^j) = n % (n^j) := by
  have fired := ((offsetPair y n).mp live).1
  have old := (retains _ row n hp).mp fired
  intro j
  change (if n^j=0 then 0 else (y.val (n^j)+n)%n^j) = _
  rw [if_neg (pow_pos hp.pos _).ne',old j,Nat.zero_add]

theorem timeBook (H : ℕ) (pos : 0 < H) : byTime (source (fill (required pos))) := by
  intro M u T good
  obtain ⟨n,big,ctrl,rot,low,high⟩ := scheduled pos M u T good
  have both := (completedLaunch _ (disjoint pos) n (by have := ctrl.1;omega)).mpr
    ⟨low,Or.inl high⟩
  exact ⟨n,big,⟨ctrl,both,nativeLower _ (zeroDigit _) _ ctrl.2.1 both⟩,rot⟩

theorem neutralChange (y : Branch) (row : aligned y) (M u : ℕ) (ok : admissible M u)
    (v : ℕ) (same : y.val M+v ≡ u [MOD M]) : admissible M v := by
  have unit (b c : ℕ) (angle : y.val M+b ≡ c [MOD M]) (safe : c.Coprime M) :
      b.Coprime M := by
    apply Nat.coprime_of_dvd
    intro p hp cost d
    have localZero : p ∣ y.val M := by
      apply Nat.dvd_of_mod_eq_zero
      rw [y.reduce p M hp.pos ok.1 d,row p hp]
    have paid := ((angle.dvd_iff d).mp (dvd_add localZero cost))
    exact hp.not_dvd_one (show p ∣ 1 from (Nat.dvd_gcd paid d).trans
      (by rw [safe]))
  refine ⟨ok.1,unit _ _ same ok.2.1,unit _ _ ?_ ok.2.2⟩
  rw [← Nat.add_assoc]
  exact same.add_right _

theorem angular (y : Branch) (row : aligned y) (draw : byTime y) : byAngle y := by
  intro M u T ok
  let v := M-y.val M+u
  have head : y.val M+v ≡ u [MOD M] := by
    unfold v
    rw [← Nat.add_assoc,Nat.add_sub_of_le (y.lt M ok.1).le]
    unfold Nat.ModEq
    rw [Nat.add_mod_left]
  obtain ⟨n,late,good,name⟩ := draw M v T (neutralChange y row M u ok v head)
  refine ⟨n,late,good,exactTape _ _ _ ?_⟩
  change (if M=0 then 0 else (y.val M+n)%M) = _
  rw [if_neg ok.1.ne',ofNat_val _ _ ok.1]
  exact (name.add_left _).trans head

theorem oneOrbit (H : ℕ) (pos : 0 < H) :
    ∃ y : Branch, aligned y ∧ remembers y H ∧ byTime y ∧ byAngle y ∧
      ∀ n B, forwardReading (advance y n) B = 0 := by
  let y := source (fill (required pos))
  have alignedRoot : aligned y := zeroDigit _
  have kept := oldClocks _ (disjoint pos) H (oldPrime pos)
  have stored := timeBook _ pos
  obtain ⟨n,_,ctrl,_,_,on⟩ := scheduled pos 2 1 0 (by unfold admissible;decide)
  exact ⟨y,alignedRoot,kept,stored,angular _ alignedRoot stored,
    newComposite _ (disjoint pos) _ (by omega) on ctrl.2.2⟩

end Core.RecurringAlias
