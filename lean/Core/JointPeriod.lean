import Core.WordPeriod

/-!
# Sharp conductor of the sampled two-port output

On the projected input, equality of every late common sample sees
only parity at two, and sees precisely the full odd components with
at least two digits. Even one-way matching on the tail is enough.
-/
namespace Core.JointPeriod

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.UnaryRotor Core.SingleSweep Core.WordPeriod
open scoped Classical
noncomputable section

def visible (M a b : ℕ) : Prop :=
  (2 ∣ M → a ≡ b [MOD 2]) ∧
  ∀ p k : ℕ, Nat.Prime p → p≠2 → p^(k+2) ∣ M → a ≡ b [MOD p^(k+2)]

theorem plus {a b M : ℕ} (h : visible M a b) (t : ℕ) :
    visible M (a+t) (b+t) :=
  ⟨fun d => (h.1 d).add_right t,fun p k hp odd d => (h.2 p k hp odd d).add_right t⟩

theorem preserve {a b M : ℕ} (h : visible M a b) (lit : port M a) :
    port M b := by
  have odd (d : 2 ∣ M) : ¬2 ∣ b := mt ((h.1 d).dvd_iff (dvd_refl 2)).mpr (lit.1 d)
  refine ⟨odd,?_⟩
  intro p k hp div
  by_cases e : p=2
  · subst p
    exact Or.inl (odd ((dvd_pow_self 2 (by omega : k+1≠0)).trans div))
  cases k with
  | zero => exact firstDigit _ _
  | succ j => exact (flankChange (h.2 p j hp e div)).mp (lit.2 _ _ hp div)

theorem both {a b M : ℕ} (h : visible M a b) (lit : gate M a) : gate M b :=
  ⟨preserve h lit.1,preserve (plus h 2) lit.2⟩

theorem flip {a b M : ℕ} (h : visible M a b) : visible M b a :=
  ⟨fun d => (h.1 d).symm,fun p k hp odd d => (h.2 p k hp odd d).symm⟩

theorem every {a b M : ℕ} (h : visible M a b) (t : ℕ) :
    (port M (a+t) ↔ port M (b+t)) ∧ (gate M (a+t) ↔ gate M (b+t)) :=
  ⟨⟨preserve (plus h t),preserve (plus (flip h) t)⟩,
    ⟨both (plus h t),both (plus (flip h) t)⟩⟩

theorem extract {M a b T : ℕ} (pos : 0<M) (h : passes (gate M) a b T) :
    visible M a b := by
  obtain ⟨d,motion,next⟩ := step pos (fun s t => gateDescend M M s t (dvd_refl _)) h
  have recover (D : ℕ) (sub : D ∣ M) (fixed : D ∣ d) : a ≡ b [MOD D] := by
    have rest := (Nat.modEq_zero_iff_dvd.mpr fixed).symm.add_left a
    rw [Nat.add_zero] at rest
    exact rest.trans (motion.of_dvd sub)
  constructor
  · intro sub
    have lit := nativeProjects _ backward_passes M pos
    have old := lit.1.1 sub
    have new := (next _ lit).1.1 sub
    apply recover 2 sub
    omega
  · intro p k hp odd sub
    obtain ⟨s,lit,tag⟩ := oddContact _ _ _ pos hp odd sub
    exact recover _ sub (track hp (fun _ v => v.1.2 p (k+1) hp sub) tag lit next)

theorem sharp (M a b T : ℕ) (pos : 0<M) :
    passes (gate M) a b T ↔ visible M a b :=
  ⟨extract pos,fun h t _ => (every h t).2.mp⟩

/-- A surviving forward output after a single Fourier sweep. -/
def inclusion (M a b T : ℕ) [NeZero M] : Prop :=
  ∀ t > T, portRead (rotor M) (a+t) = 1 → portRead (rotor M) (b+t) = 1

theorem readOne (M s : ℕ) [NeZero M] :
    portRead (rotor M) s = 1 ↔ gate M s := by
  rw [twoFromOne]
  split <;> simp_all

theorem angular (M a b T : ℕ) [NeZero M] :
    inclusion M a b T ↔ visible M a b := by
  unfold inclusion
  simp only [readOne]
  exact sharp _ _ _ _ (NeZero.pos _)

theorem fullWord {M a b T : ℕ} [NeZero M] (h : inclusion M a b T) (t : ℕ) :
    portValue (turn (rotor M) (a+t)) = portValue (turn (rotor M) (b+t)) ∧
    portRead (rotor M) (a+t) = portRead (rotor M) (b+t) := by
  have result := every ((angular M a b T).mp h) t
  rw [singlePort,singlePort,twoFromOne,twoFromOne,result.1,result.2]
  exact ⟨rfl,rfl⟩

end
end Core.JointPeriod
