import Core.SharedArc

/-!
# The one-input turnover about the registered backward midpoint

The reflected examination reads the same packet at the opposite time,
including both common advances. On a live completed register it can fail
only at a charged native self-port that has passed at least a square.
-/
namespace Core.Midpoint

open Core.ForwardPhase Core.AngularRake Core.AngularLimits Core.NativeClock
open Core.SingleSweep Core.SharedArc Core.CommonCrossing Core.PhaseLock
open Core.PrimePowerSubdivision Core.DualOffset Filter Topology
open scoped Classical
noncomputable section

def opposite (M t : ℕ) := (M-((t+2)%M))%M

theorem reflectRow (M t : ℕ) (pos : 0 < M) : M ∣ t+(opposite M t+2) := by
  apply Nat.modEq_zero_iff_dvd.mp
  change (t+(opposite M t+2)) % M = 0 % M
  have h := Nat.mod_lt (t+2) pos
  rw [show t+(opposite M t+2)=t+2+opposite M t by omega,
    opposite,Nat.add_mod_mod,←Nat.mod_add_mod, Nat.add_sub_cancel' h.le,Nat.mod_self,
    Nat.zero_mod]

theorem recoverOpposite {M n x y : ℕ} (_pos : 0 < M) (seen : M ∣ n+(x+2))
    (seen' : M ∣ n+(y+2)) : x ≡ y [MOD M] := by
  apply Nat.ModEq.add_left_cancel' (n+2)
  rw [show n+2+x=n+(x+2) by omega,show n+2+y=n+(y+2) by omega]
  exact (Nat.modEq_zero_iff_dvd.mpr seen).trans (Nat.modEq_zero_iff_dvd.mpr seen').symm

def reverse (x : Branch) : Branch where
  val M := if M=0 then 0 else opposite M (x.val M)
  zero := rfl
  lt M pos := by rw [if_neg pos.ne'];exact Nat.mod_lt _ pos
  reduce M N pos deep div := by
    rw [if_neg pos.ne',if_neg deep.ne']
    have earlier : x.val N ≡ x.val M [MOD M] :=
      (x.reduce M N pos deep div).trans (Nat.mod_eq_of_lt (x.lt M pos)).symm
    have later := (Nat.modEq_zero_iff_dvd.mpr (div.trans (reflectRow N (x.val N) deep)))
    have equation := (earlier.symm.add_right (opposite N (x.val N)+2)).trans later
    have proj := recoverOpposite pos (Nat.modEq_zero_iff_dvd.mp equation)
      (reflectRow M (x.val M) pos)
    unfold Nat.ModEq at proj
    exact proj.trans (Nat.mod_eq_of_lt (Nat.mod_lt _ pos))

theorem reflection (x : Branch) (M : ℕ) (pos : 0 < M) :
    M ∣ x.val M + ((reverse x).val M+2) := by
  simp only [reverse, if_neg pos.ne']
  exact reflectRow M _ pos

private theorem sameBranch {x y : Branch} (w : ∀ M > 0, x.val M = y.val M) :
    x = y := by
  have eq : x.val = y.val := by
    funext M
    cases M with
    | zero => exact x.zero.trans y.zero.symm
    | succ n => exact w _ (Nat.succ_pos _)
  cases x
  cases y
  congr

theorem reverseTwice (x : Branch) : reverse (reverse x) = x := by
  apply sameBranch
  intro M pos
  have a := reflection x M pos
  rw [show x.val M + ((reverse x).val M+2) = (reverse x).val M+(x.val M+2) by omega] at a
  have h := recoverOpposite pos (reflection (reverse x) M pos) a
  unfold Nat.ModEq at h
  rwa [Nat.mod_eq_of_lt ((reverse (reverse x)).lt _ pos),
    Nat.mod_eq_of_lt (x.lt _ pos)] at h

/-- A common movement by t of either orientation is still opposite
when the other representative is transported by the inverse turn. -/
theorem undoTurn (x : Branch) (t : ℕ) :
    advance (reverse (advance x t)) t = reverse x := by
  apply sameBranch
  intro M pos
  let u := (reverse (advance x t)).val M
  have link := reflection (advance x t) M pos
  change M ∣ (if M = 0 then 0 else (x.val M + t)%M) + (u+2) at link
  rw [if_neg pos.ne'] at link
  have raw := Nat.modEq_zero_iff_dvd.mpr link
  unfold Nat.ModEq at raw
  rw [Nat.mod_add_mod,Nat.zero_mod] at raw
  have tag : M ∣ x.val M + (u+t+2) := by
    apply Nat.dvd_of_mod_eq_zero
    rw [show x.val M+(u+t+2) = x.val M+t+(u+2) by omega]
    exact raw
  have e := recoverOpposite pos tag (reflection x M pos)
  change (if M=0 then 0 else (u+t)%M) = (reverse x).val M
  unfold Nat.ModEq at e
  rw [if_neg pos.ne',e,Nat.mod_eq_of_lt ((reverse x).lt _ pos)]

/-- Every slot is observed at the same frequency origin. Flipping the
two-arm acquisition means a function of t, never a freely selected input. -/
def signal (M t : ℕ) [NeZero M] : ℂ :=
  portRead (rotor M) t - portRead (rotor M) (opposite M t)

/-- A visible self mark means a nonunit that has been resolved at
the second precision. Touch on either port suffices for the test. -/
def charged (M t : ℕ) : Prop :=
  ∃ p, Nat.Prime p ∧ p^2 ∣ M ∧ (p ∣ t ∨ p ∣ t+2)

private theorem passReverse {M n m : ℕ} (law : M ∣ n+m) (low : port M n)
    (free : ∀ p, Nat.Prime p → p^2 ∣ M → ¬ p ∣ n) : port M m := by
  have division (p : ℕ) (tag : p ∣ M) (h : p ∣ m) : p ∣ n :=
    (Nat.dvd_add_left h).mp (tag.trans law)
  refine ⟨fun even touched => low.1 even (division 2 even touched),?_⟩
  intro p k hp tower
  by_cases pays : p ∣ m
  · cases k with
    | zero =>
      rw [pow_one] at tower
      refine Or.inr ?_
      rw [pow_one]
      exact pays.modEq_zero_nat.trans (dvd_refl _).modEq_zero_nat.symm
    | succ k =>
      have d : p^2 ∣ M := (pow_dvd_pow p (by omega : 2 ≤ k+1+1)).trans tower
      exact (free p hp d (division p ((dvd_pow_self p (by decide : 2 ≠ 0)).trans d) pays)).elim
  · exact Or.inl pays

/-- At p² a self mark in the two orientations would have to satisfy
p ≡ -p. At two the lower precision is handled by the binary gate. -/
private theorem noDouble {M n m p : ℕ} (law : M ∣ n+m)
    (low : port M n) (high : port M m) (hp : Nat.Prime p)
    (portTag : p^2 ∣ M) (active : p ∣ n) : False := by
  have ht := (dvd_pow_self p (by decide : 2 ≠ 0)).trans portTag
  have odd : p ≠ 2 := by
    intro e
    subst p
    exact low.1 ht active
  have issue : p ∣ m := (Nat.dvd_add_right active).mp (ht.trans law)
  have fast : n ≡ p [MOD p^2] :=
    (low.2 p 1 hp portTag).resolve_left (not_not.mpr active)
  have carried : m ≡ p [MOD p^2] :=
    (high.2 p 1 hp portTag).resolve_left (not_not.mpr issue)
  have tie : p^2 ∣ p+p :=
    ((fast.add carried).dvd_iff (dvd_refl _)).mp (portTag.trans law)
  rw [pow_two,←mul_two] at tie
  have tiny := Nat.dvd_of_mul_dvd_mul_left hp.pos tie
  exact odd ((Nat.dvd_prime_two_le (by decide : Nat.Prime 2) hp.two_le).mp tiny)

theorem antiAlias (M n m : ℕ) (law : M ∣ n+(m+2)) (pass : gate M n) :
    ¬ gate M m ↔ charged M n := by
  have other : M ∣ n+2+m := by rw [show n+2+m = n+(m+2) by omega];exact law
  constructor
  · intro dead
    by_contra empty
    exact dead ⟨passReverse other pass.2 (fun p hp dep hit => empty ⟨p,hp,dep,Or.inr hit⟩),
      passReverse law pass.1 (fun p hp dep hit => empty ⟨p,hp,dep,Or.inl hit⟩)⟩
  · rintro ⟨p,hp,dep,q⟩ turn
    rcases q with lower | upper
    · exact noDouble law pass.1 turn.2 hp dep lower
    · exact noDouble other pass.2 turn.1 hp dep upper

/-- On a compatible input the antisymmetric packet is either zero
or exactly one, with exact native support given by the charged label. -/
theorem angularDefect (x : Branch) (hx : compatiblePair x) (M : ℕ) [NeZero M] :
    signal M (x.val M) = if charged M (x.val M) then 1 else 0 := by
  have pass := nativeProjects x hx M (NeZero.pos M)
  have eq := antiAlias M (x.val M) (opposite M (x.val M))
    (reflectRow _ _ (NeZero.pos M)) pass
  rw [signal,twoFromOne,twoFromOne,if_pos pass]
  by_cases tag : charged M (x.val M)
  · rw [if_pos tag,if_neg (eq.mpr tag),sub_zero]
  · rw [if_neg tag,if_pos (of_not_not (fun no => tag (eq.mp no))),sub_self]

/-- Launch the two arms from one address on the entire compatible net. -/
def hasCharge (x : Branch) : Prop :=
  ∃ p, Nat.Prime p ∧ (p ∣ x.val p ∨ p ∣ x.val p + 2)

theorem chargeHere (x : Branch) (M : ℕ) (pos : 0 < M) :
    charged M (x.val M) ↔
      ∃ p, Nat.Prime p ∧ p^2 ∣ M ∧ (p ∣ x.val p ∨ p ∣ x.val p + 2) := by
  have row {p : ℕ} (hp : Nat.Prime p) (d : p^2 ∣ M) :
      x.val M ≡ x.val p [MOD p] :=
    (x.reduce _ _ hp.pos pos ((dvd_pow_self p (by decide : 2 ≠ 0)).trans d)).trans
      (Nat.mod_eq_of_lt (x.lt _ hp.pos)).symm
  exact exists_congr fun p => and_congr_right fun hp =>
    and_congr_right fun d => or_congr ((row hp d).dvd_iff (dvd_refl _))
      (((row hp d).add_right 2).dvd_iff (dvd_refl _))

end
end Core.Midpoint
