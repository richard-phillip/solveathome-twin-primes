import Core.NativeEnvelope

/-!
# The complete forward register from a single angular word

The source takes one Fourier transform of the corrected native port.
Do the common rotation and internal turn on those coefficients first.
No two independent phase arguments occur. The readout includes the
last term of the post-cut turn, even on replay at the angular origin.
-/
namespace Core.SingleSweep

open Core.ForwardPhase Core.AngularRake Core.AngularLimits Core.NativeClock Core.NativeEnvelope
open Filter Topology Finset ZMod AddChar

noncomputable section
open scoped Classical

/-- A single angular input, with normalized inverse readout in `portValue`. -/
def rotor (M : ℕ) [NeZero M] (a : ZMod M) : ℂ :=
  (M:ℂ)⁻¹ * ∑ j : ZMod M, if port M j.val then stdAddChar (j*a) else 0

def turn {M : ℕ} [NeZero M] (P : ZMod M → ℂ) (t : ℕ) (a : ZMod M) :=
  P a * stdAddChar (-(t:ZMod M)*a)

def portValue {M : ℕ} [NeZero M] (P : ZMod M → ℂ) : ℂ := ∑ a : ZMod M, P a

/-- Read two registered positions after one common turn. -/
def portRead {M : ℕ} [NeZero M] (P : ZMod M → ℂ) (t : ℕ) : ℂ :=
  portValue (turn P t) * portValue (turn (turn P 2) t)

theorem compose {M : ℕ} [NeZero M] (P : ZMod M → ℂ) (t u : ℕ) :
    turn (turn P u) t = turn P (t+u) := by
  funext a
  simp only [turn,mul_assoc,←map_add_eq_mul,←add_mul,Nat.cast_add]
  rw [add_comm (t:ZMod M),neg_add]

theorem singleOrigin {M : ℕ} [NeZero M] (P : ZMod M → ℂ) (t : ℕ) :
    portRead P t =
      ∑ a : ZMod M, ∑ b : ZMod M, P a * turn P 2 b * stdAddChar (-(t:ZMod M)*(a+b)) := by
  unfold portRead portValue
  rw [Finset.sum_mul]
  refine sum_congr rfl fun a _ => ?_
  rw [Finset.mul_sum]
  refine sum_congr rfl fun b _ => ?_
  rw [mul_add,map_add_eq_mul]
  change P a * stdAddChar (-(t:ZMod M)*a) *
    (turn P 2 b * stdAddChar (-(t:ZMod M)*b)) = _
  ring

theorem restoreWord (M t : ℕ) :
    port M (t%M) ↔ port M t := by
  have h : t%M ≡ t [MOD M] := Nat.mod_mod _ _
  unfold port
  refine and_congr (forall_congr' (fun e => not_congr (h.dvd_iff e))) ?_
  refine forall_congr' fun p => forall_congr' fun k => forall_congr' fun hp =>
    forall_congr' fun d => ?_
  have sm := Nat.ModEq.of_dvd d h
  unfold Core.PrimePowerSubdivision.localFlank
  rw [sm.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))]
  exact or_congr_right ⟨sm.symm.trans,sm.trans⟩

theorem singlePort (M t : ℕ) [NeZero M] :
    portValue (turn (rotor M) t) = if port M t then 1 else 0 := by
  have pos := NeZero.pos M
  have cancel (q : ZMod M) : ∑ a, stdAddChar (q*a) = if q=0 then (M:ℂ) else 0 := by
    by_cases hz : q=0
    · simp [hz,map_zero_eq_one,ZMod.card]
    rw [if_neg hz]
    exact sum_eq_zero_of_ne_one (isPrimitive_stdAddChar M hz)
  have same (j : ZMod M) : j + -(t:ZMod M) = 0 ↔ j = (t:ZMod M) := by
    rw [← sub_eq_add_neg,sub_eq_zero]
  unfold portValue turn rotor
  simp only [mul_assoc,←Finset.mul_sum]
  conv_lhs =>
    arg 2
    simp only [Finset.sum_mul,ite_mul,zero_mul,← map_add_eq_mul,←add_mul]
    rw [Finset.sum_comm]
    simp only [←Finset.sum_ite]
  have resolved (j : ZMod M) : (∑ a : ZMod M, stdAddChar ((j + -(t:ZMod M))*a)) =
      (if j=(t:ZMod M) then (M:ℂ) else 0) := by
    rw [cancel]; simp only [same]
  trans (M:ℂ)⁻¹ * ∑ j : ZMod M, if port M j.val then
      (if j=(t:ZMod M) then (M:ℂ) else 0) else 0
  · apply congrArg (fun w : ℂ => (M:ℂ)⁻¹ * w)
    apply Finset.sum_congr rfl
    intro j _
    split
    · exact resolved j
    · exact Finset.sum_const_zero
  by_cases good : port M t
  · have tag : ∀ j : ZMod M,
        (if port M j.val then if j = (t:ZMod M) then (M:ℂ) else 0 else 0) =
          (if j=(t:ZMod M) then (M:ℂ) else 0) := by
      intro j
      by_cases eq : j=(t:ZMod M)
      · subst j
        simp only [ZMod.val_natCast,restoreWord M t,good,ite_true]
      · simp [eq]
    simp only [tag,sum_ite_eq',mem_univ,ite_true,good]
    have nz : (M:ℂ) ≠ 0 := by exact_mod_cast pos.ne'
    exact inv_mul_cancel₀ nz
  · have tag (j : ZMod M) :
        (if port M j.val then if j=(t:ZMod M) then (M:ℂ) else 0 else 0) = 0 := by
      by_cases eq : j=(t:ZMod M)
      · subst j
        rw [ZMod.val_natCast,restoreWord M t,if_neg good]
      · simp [eq]
    simp [tag,good]

theorem twoFromOne (M t : ℕ) [NeZero M] :
    portRead (rotor M) t = if gate M t then 1 else 0 := by
  rw [portRead,compose,singlePort,singlePort]
  unfold gate Core.DualOffset.pairWith Core.DualOffset.shift
  by_cases q : port M t <;> simp [q]

/-- This form is angular until after the common phase pairing. -/
def packet (M B : ℕ) [NeZero M] (r : ℝ) : ℂ :=
  ∑ a : ZMod M, ∑ b : ZMod M, rotor M a * turn (rotor M) 2 b *
    ∑ j ∈ range M, stdAddChar (-(↑(B+1+j : ℕ) : ZMod M)*(a+b)) * (r:ℂ)^(j+1)

/-- All occupied coefficients are read, exactly once, before refinement. -/
def whole (B M : ℕ) (r : ℝ) : ℝ :=
  ∑ j ∈ range M, if gate M (B+1+j) then r^(j+1) else 0

theorem packetWord (M B : ℕ) [NeZero M] (r : ℝ) :
    packet M B r = (whole B M r : ℂ) := by
  trans ∑ j ∈ range M, portRead (rotor M) (B+1+j) * (r:ℂ)^(j+1)
  · unfold packet
    simp only [Finset.mul_sum,←mul_assoc]
    conv_lhs =>
      arg 2
      ext a
      rw [Finset.sum_comm]
    rw [Finset.sum_comm]
    refine sum_congr rfl fun j _ => ?_
    rw [singleOrigin,Finset.sum_mul]
    exact sum_congr rfl fun a _ => (Finset.sum_mul _ _ _).symm
  · rw [whole, Complex.ofReal_sum]
    refine sum_congr rfl fun j _ => ?_
    rw [twoFromOne]
    split <;> simp

/-- Moving the second input independently would let a live self-row
bypass a silent translated physical row. Both values below use the
same launch, with a correct and an omitted turn. -/
theorem omittedTurn :
    portValue (turn (rotor 25) 23) * portValue (turn (rotor 25) 23) = 1 ∧
      portRead (rotor 25) 23 = 0 := by
  have lower : port 25 23 := by
    refine ⟨by decide,?_⟩
    intro p k hp h
    exact Core.PrimePowerSubdivision.localFlank_of_prime hp (by decide)
  have clash : ¬ gate 25 23 := by
    intro yes
    have bad := yes.2.2 5 1 (by decide) (by decide)
    exact (by unfold Core.PrimePowerSubdivision.localFlank; decide : ¬ Core.PrimePowerSubdivision.localFlank 5 1 25) bad
  rw [singlePort,twoFromOne,if_pos lower,if_neg clash,one_mul]
  exact ⟨rfl,rfl⟩

end
end Core.SingleSweep
