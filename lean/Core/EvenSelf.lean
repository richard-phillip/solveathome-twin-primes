import Core.HeadPeriod

/-!
# The historical binary self and reconstruction of the actual row

Register any candidate n once by reversing the common rotation.
A match of all projected joint words identifies every odd component.
One compulsory unary launch at label two on that very origin fixes the rest.
-/
namespace Core.EvenSelf

open Core.ForwardPhase Core.SingleScar Core.HistoryControl Core.UnaryRotor
open Core.PrimePowerSubdivision Core.WordPeriod Core.WholeSource Core.OutputTrace
open Core.SourceTime Core.AngularLimits Core.DualOffset Core.HeadPeriod
open Filter Topology
open scoped Classical

/-- A single observed contact after registration, completed across clocks. -/
def atTwo (y : Branch) : Prop :=
  ∀ D>0, ∃ M>0, D ∣ M ∧ readUnary M (y.val M+2)

theorem through (y : Branch) : atTwo y ↔ hits y 2 := by
  constructor
  · intro h
    obtain ⟨D,pos,stable⟩ := onClocks.mp (rowAgrees y 2)
    obtain ⟨M,pm,d,light⟩ := h D pos
    exact (stable _ pm d).mp light
  · intro h D pos
    obtain ⟨L,pl,stable⟩ := onClocks.mp (rowAgrees y 2)
    exact ⟨D*L,Nat.mul_pos pos pl,dvd_mul_right _ _,(stable _ (Nat.mul_pos pos pl)
      (dvd_mul_left _ _)).mpr h⟩

theorem ordinaryDigit (x : Branch) (n : ℕ) (h : agrees x (ofNat n)) (p : ℕ)
    (hp : Nat.Prime p) (odd : p≠2) : clean (origin x n) p := by
  intro j
  have pos := pow_pos hp.pos j
  have back := moved x n _ pos
  rw [(keep h).2 p hp odd j,ofNat_val _ _ pos] at back
  have law : (origin x n).val (p^j) + n ≡ 0+n [MOD p^j] := by
    rw [Nat.zero_add]
    exact back.trans (Nat.mod_modEq _ _)
  have fix := Nat.ModEq.add_right_cancel' n law
  exact (Nat.mod_eq_of_lt ((origin x n).lt _ pos)).symm.trans
    (Eq.trans fix (Nat.zero_mod _))

theorem binaryZero (x : Branch) (n : ℕ) (h : agrees x (ofNat n)) :
    (origin x n).val 2=0 := by
  have back := moved x n 2 (by decide)
  rw [(keep h).1,ofNat_val _ _ (by decide : 0<2)] at back
  have lim := (origin x n).lt 2 (by decide)
  unfold Nat.ModEq at back
  omega

theorem paysTwo {y : Branch} (parity : y.val 2=0) (hot : hits y 2) : clean y 2 := by
  rintro (_|k)
  · rw [pow_zero]
    exact Nat.lt_one_iff.mp (y.lt 1 (by decide))
  · have pos := pow_pos Nat.prime_two.pos (k+1)
    have sub := y.reduce _ _ Nat.prime_two.pos pos
      (dvd_pow_self 2 (by omega : k+1≠0))
    rw [parity] at sub
    have cost := dvd_add (Nat.dvd_of_mod_eq_zero sub) (dvd_refl _)
    have tag := (hot _ k Nat.prime_two).resolve_left (not_not.mpr cost)
    have h := Nat.ModEq.add_right_cancel' 2
      (tag.trans (show 2 ≡ 0+2 [MOD 2^(k+1)] by rw [Nat.zero_add]))
    exact (Nat.mod_eq_of_lt (y.lt _ pos)).symm.trans (Eq.trans h (Nat.zero_mod _))

theorem byRows (x w : Branch) (rows : ∀ M>0, x.val M = w.val M) : x=w := by
  have same : x.val = w.val := by
    funext M
    by_cases pos : 0<M
    · exact rows M pos
    rw [show M=0 by omega,x.zero,w.zero]
  cases x
  cases w
  congr

theorem atBase (z : Branch) (fixed : ∀ p, Nat.Prime p → clean z p) : z = ofNat 0 := by
  refine byRows _ _ fun M pos => fromPowers _ _ _ pos (fun p hp _ k => ?_)
  rw [fixed p hp k,ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]

theorem reconstruct {x : Branch} {n : ℕ} (h : agrees x (ofNat n)) :
    atTwo (origin x n) ↔ x=ofNat n := by
  constructor
  · intro top
    have paid := paysTwo (binaryZero _ _ h) ((through _).mp top)
    have exactInput := atBase (origin x n) (fun p hp => by
      by_cases e : p=2
      · exact e.symm ▸ paid
      exact ordinaryDigit x n h p hp e)
    rw [←arrives x n,exactInput]
    refine byRows _ _ fun M pos => ?_
    simp [advance,pos.ne',ofNat_val _ _ pos]
  · rintro rfl
    apply (through _).mpr
    intro p k hp
    have pos := pow_pos hp.pos (k+1)
    have back := moved (ofNat n) n _ pos
    rw [ofNat_val _ _ pos] at back
    have same : (origin (ofNat n) n).val (p^(k+1)) + n ≡ 0+n [MOD p^(k+1)] := by
      rw [Nat.zero_add]
      exact back.trans (Nat.mod_modEq _ _)
    exact (flankChange ((Nat.ModEq.add_right_cancel' n same).add_right 2)).mpr
      (localFlank_of_prime hp Nat.prime_two)

theorem physical (x : Branch) (B : ℕ) :
    forwardReading x B=1 ↔
    ∃ n>B, agrees x (ofNat n) ∧ atTwo (origin x n) := by
  rw [(bothOrders _ _).1,forward_iff]
  constructor
  · rintro ⟨n,late,rows⟩
    have eq : x=ofNat n := byRows _ _ (fun M pos =>
      (rows _ pos).trans (ofNat_val _ _ pos).symm)
    have cmp : agrees x (ofNat n) := by
      rw [eq]
      exact (exactHistory _ _).mpr ⟨rfl,fun _ _ _ _ => rfl⟩
    exact ⟨n,late,cmp,(reconstruct cmp).mpr eq⟩
  · rintro ⟨n,late,cmp,head⟩
    rw [(reconstruct cmp).mp head]
    exact ⟨n,late,ofNat_val _⟩

end Core.EvenSelf
