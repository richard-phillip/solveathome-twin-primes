import Core.JointAlias

/-!
# Before the +2 contraction: observable digits on the unary head

This theorem uses the existing head with its original binary contact.
The internal two-turn is still available on precisely that same input.
-/
namespace Core.HeadPeriod

open Core.ForwardPhase Core.PrimePowerSubdivision Core.WordPeriod Core.JointPeriod
open Core.UnaryRotor Core.SingleSweep Core.WholeSource Core.PulseLoss Core.SingleScar
open scoped Classical
noncomputable section

def charged (M a b : ℕ) : Prop :=
  ∀ p k : ℕ, Nat.Prime p → p^(k+2) ∣ M → a ≡ b [MOD p^(k+2)]

theorem carry {M a b : ℕ} (h : charged M a b) (t : ℕ) :
    readUnary M (a+t) → readUnary M (b+t) := by
  intro lit p k hp d
  cases k with
  | zero => exact firstDigit _ _
  | succ k => exact (flankChange ((h p k hp d).add_right t)).mp (lit p _ hp d)

theorem unaryPeriod (M s t : ℕ) (h : s ≡ t [MOD M]) :
    readUnary M s → readUnary M t :=
  fun lit p k hp div => (flankChange (h.of_dvd div)).mp (lit p k hp div)

theorem pin {M a b T : ℕ} (pos : 0<M) (h : passes (readUnary M) a b T) :
    charged M a b := by
  obtain ⟨d,r,next⟩ := step pos (unaryPeriod M) h
  intro p k hp sub
  have live : readUnary M p :=
    fun q j hq _ => localFlank_of_prime hq hp
  have pay := track hp (k:=k) (fun _ v => v p (k+1) hp sub) (Nat.ModEq.refl _) live next
  have init := (Nat.modEq_zero_iff_dvd.mpr pay).symm.add_left a
  rw [Nat.add_zero] at init
  exact init.trans (r.of_dvd sub)

def transmits (M a b T : ℕ) [NeZero M] : Prop :=
  ∀ t>T, portValue (turn (head M) (a+t)) = 1 → portValue (turn (head M) (b+t)) = 1

theorem litIff (M v : ℕ) [NeZero M] :
    portValue (turn (head M) v) = 1 ↔ readUnary M v := by
  rw [rotateOne]
  split <;> simp_all

theorem exactOne (M a b T : ℕ) [NeZero M] :
    transmits M a b T ↔ charged M a b := by
  unfold transmits
  simp only [litIff]
  exact ⟨pin (NeZero.pos _),fun h t _ => carry h t⟩

/-- Labels determine a coherent comparison on a cofinal set of clocks.
The lights above T are observed before completing the observation at a turn. -/
def lateHead (x y : Branch) : Prop :=
  ∀ D>0, ∃ M>0, D ∣ M ∧ ∃ T, passes (readUnary M) (x.val M) (y.val M) T

theorem compare (x y : Branch) : lateHead x y ↔ x = y := by
  constructor
  · intro h
    have names (p : ℕ) (hp : Nat.Prime p) (k : ℕ) :
        x.val (p^k) = y.val (p^k) := by
      obtain ⟨M,pos,d,T,tail⟩ := h (p^(k+2)) (pow_pos hp.pos _)
      have agree := (pin pos tail) p k hp d
      have sub : p^k ∣ M := (pow_dvd_pow p (by omega : k≤k+2)).trans d
      exact (x.reduce _ _ (pow_pos hp.pos _) pos sub).symm.trans
        (Eq.trans (agree.of_dvd (pow_dvd_pow p (by omega : k≤k+2)))
          (y.reduce _ _ (pow_pos hp.pos _) pos sub))
    have same : x.val = y.val := by
      funext M
      by_cases pos : 0<M
      · exact fromPowers _ _ M pos (fun p hp _ => names p hp)
      rw [show M=0 by omega,x.zero,y.zero]
    cases x
    cases y
    congr
  · rintro rfl D pos
    exact ⟨D,pos,dvd_refl _,0,fun _ _ => id⟩

/-- These packets are evaluated at the original physical contacts p.
The launch is performed on the entire row before either turn. -/
theorem oneContact (M p k : ℕ) [NeZero M] (hp : Nat.Prime p) (sub : p^(k+2) ∣ M)
    (a b T : ℕ) (h : transmits M a b T) : a ≡ b [MOD p^(k+2)] :=
  ((exactOne _ _ _ _).mp h) _ _ hp sub

end
end Core.HeadPeriod
