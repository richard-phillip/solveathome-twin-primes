import Core.BlockMemory
import Mathlib.Order.Filter.Germ.Basic

/-!
# One angular value with all finite replay removed

Use the completed phase rows with the matching-phase product. Two
streams represent the same value when all but finitely many rows
agree. Thus every completed finite polynomial represents zero. The
unit turn on finite angular inputs becomes an automorphism in the
quotient. The arithmetic question is whether two translates of ONE
specified nonzero input have a nonzero product.
-/

namespace Core.AngularGerm

open Polynomial Filter Core.OffsetJet Core.RootRing Core.BranchReceiver
open Core.PhaseSlice Core.RotorSlice Core.JetAngle Core.BlockMemory

noncomputable section

abbrev RingAtInfinity := Germ (atTop : Filter ℕ) Bit

def value (f : Stream) : RingAtInfinity := f

theorem equal (f g : Stream) :
    value f = value g ↔ ∃ B : ℕ, ∀ n ≥ B, f n = g n := by
  rw [value,value,Germ.coe_eq]
  exact eventually_atTop

theorem survives (f : Stream) :
    value f ≠ 0 ↔ ∀ B : ℕ, ∃ n : ℕ, B < n ∧ f n ≠ 0 := by
  change value f ≠ value 0 ↔ _
  rw [ne_eq,equal]
  simp only [Pi.zero_apply]
  push Not
  exact ⟨fun fresh B ↦ by obtain ⟨n,late,on⟩ := fresh (B+1); exact ⟨n,late,on⟩,
    fun future B ↦ by obtain ⟨n,late,on⟩ := future B; exact ⟨n,late.le,on⟩⟩

theorem finite_packet (w : Tape) : value (fun i ↦ (unroll w).coeff i) = 0 := by
  change value _ = value 0
  exact (equal _ _).mpr ⟨(unroll w).natDegree+1,fun i high ↦ coeff_eq_zero_of_natDegree_lt high⟩

/-- Rotation of the observation origin, after passing to the ring. -/
def forward (h : ℕ) : RingAtInfinity →+* RingAtInfinity where
  toFun v := v.compTendsto (fun i ↦ i+h) (by
    refine tendsto_atTop.2 (fun B ↦ ?_)
    exact (eventually_ge_atTop B).mono (fun i hi ↦ by omega))
  map_one' := rfl
  map_zero' := rfl
  map_mul' v w := by
    induction v,w using Germ.inductionOn₂ with
    | _ f g => rfl
  map_add' v w := by
    induction v,w using Germ.inductionOn₂ with
    | _ f g => rfl

/-- On U labels this operation is multiplication by U^h. -/
def turnBy (h : ℕ) : RingAtInfinity →+* RingAtInfinity where
  toFun v := v.compTendsto (fun i ↦ i-h) (by
    refine tendsto_atTop.2 (fun B ↦ ?_)
    exact (eventually_ge_atTop (B+h)).mono (fun i hi ↦ by omega))
  map_one' := rfl
  map_zero' := rfl
  map_mul' v w := by
    induction v,w using Germ.inductionOn₂ with
    | _ f g => rfl
  map_add' v w := by
    induction v,w using Germ.inductionOn₂ with
    | _ f g => rfl

theorem rows_forward (h : ℕ) (f : Stream) : forward h (value f) = value (ahead h f) := rfl
theorem rows_turn (h : ℕ) (f : Stream) :
    turnBy h (value f) = value (fun j ↦ f (j-h)) := rfl

theorem round_trip (h : ℕ) (v : RingAtInfinity) :
    forward h (turnBy h v) = v ∧ turnBy h (forward h v) = v := by
  induction v using Germ.inductionOn with
  | _ f =>
    change value (fun j ↦ f (j+h-h)) = value f ∧ value (fun j ↦ f (j-h+h)) = value f
    exact ⟨(equal _ _).mpr ⟨0,fun i _ ↦ by simp⟩,
      (equal _ _).mpr ⟨h,fun i hi ↦ by rw [Nat.sub_add_cancel hi]⟩⟩

theorem faithful (h : ℕ) : Function.Injective (turnBy h) :=
  Function.LeftInverse.injective (show Function.LeftInverse (forward h) (turnBy h)
    from fun v ↦ (round_trip h v).1)

theorem output (f : Stream) :
    turnBy 2 (value (couple f)) = turnBy 2 (value f) * value f := by
  change turnBy 2 (value f * forward 2 (value f)) = _
  rw [map_mul,(round_trip 2 (value f)).2]

/-- Do not quotient each finite packet individually and then try to
take its limit. Each requested row is taken after its guard clears. -/
def runAt (f : Stream) (n : ℕ) :=
  (unroll (response f (n+3))).coeff n

theorem at_height (f : Stream) (lower : f 0 = 0) (upper : f 1 = 0) :
    runAt f = couple f := by
  ext n
  have root : unroll (response f (n+3)) = listen f (n+3) := by
    rw [translated]
    exact twice _
  have wide : n+2 < 2 ^ (n+3) := (Nat.lt_succ_self (n+2)).trans
    (Nat.lt_pow_self (by decide))
  rw [runAt,root,digit _ lower upper (by omega),if_pos wide]
  rfl

def paired (v : RingAtInfinity) : RingAtInfinity := turnBy 2 v * v

theorem one_input (f : Stream) (a : f 0 = 0) (b : f 1 = 0) :
    paired (value f) = turnBy 2 (value (runAt f)) := by
  rw [at_height f a b,output,paired]

theorem joint :
    paired (value speaker) ≠ 0 ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  have check : paired (value speaker) = turnBy 2 (value (couple speaker)) := (output _).symm
  rw [check,map_ne_zero_iff _ (faithful 2),survives]
  simp only [on_source]

/-- Idempotence gives just one universal test value for a turn.
A common nonzero factor need only be exhibited once in this ring. -/
theorem one_value (v : RingAtInfinity) :
    paired v ≠ 0 ↔ ∃ z : RingAtInfinity, z ≠ 0 ∧ z * v = z ∧ z * turnBy 2 v = z := by
  have idem (t : RingAtInfinity) : t * t = t := by
    induction t using Germ.inductionOn with
    | _ f =>
      change value (fun i ↦ f i * f i) = value f
      exact congrArg value (funext fun i ↦ (by decide : ∀ b : Bit, b*b=b) (f i))
  constructor
  · intro live
    refine ⟨paired v,live,?_,?_⟩
    · rw [paired,mul_assoc,idem]
    · rw [paired,mul_right_comm,idem]
  · rintro ⟨z,live,left,right⟩ silent
    apply live
    calc
      z = z * paired v := by rw [paired,← mul_assoc,right,left]
      _ = 0 := by rw [silent,mul_zero]

/-- Finite Boolean feedback on strict future rotations. The auxiliary
readout may be arbitrary and need only work after finitely many rows. -/
def predictable (v : RingAtInfinity) : Prop :=
  ∃ w : ℕ, ∃ F : (Fin w → Bit) → Bit, ∃ f : Stream, value f = v ∧
    v = value (fun n ↦ F (fun i ↦ f (n+i.val+1)))

/-- One positive representative above the last possible exception to
a proposed rule already contradicts that rule. Only the lower arm
is used to produce the forced silent period. -/
theorem no_decoder {f : Stream} (mark : ∀ i, f i ≠ 0 → Nat.Prime i) :
    predictable (value f) ↔ value f = 0 := by
  constructor
  · rintro ⟨w,F,g,matchOld,closed⟩
    obtain ⟨B,same⟩ := (equal _ _).mp matchOld
    obtain ⟨D,rule⟩ := (equal _ _).mp closed
    by_contra live
    obtain ⟨n,big,on⟩ := (survives _).mp live (max B D)
    have law (i : ℕ) : f (n+i) = F (fun j ↦ f (n+(i+j.val+1))) := by
      rw [rule _ (by omega)]
      apply congrArg F
      funext j
      rw [same _ (by omega)]
      congr 1
      omega
    have readBack (i l : ℕ) (rows : ∀ j < w, f (n+(i+j+1)) = f (n+(l+j+1))) :
        f (n+i) = f (n+l) := by
      rw [law i,law l]
      exact congrArg F (funext fun j ↦ rows _ j.isLt)
    obtain ⟨L,pos,again⟩ := reverse_cycle (fun i ↦ f (n+i)) w readBack
    have found := mark n on
    have late := again n
    dsimp only [Nat.add_zero] at late
    have bad := mark (n+L*n) (fun silent ↦ on (late.symm.trans silent))
    exact Nat.not_prime_of_dvd_of_lt (dvd_add (dvd_refl n) (dvd_mul_left n L))
      found.one_lt (Nat.lt_add_of_pos_right (Nat.mul_pos pos found.pos)) bad
  · intro gone
    exact ⟨0,fun _ ↦ 0,f,rfl,gone⟩

/-- Every single-arm rotation is nonzero in the quotient. The input
and its translates cannot be synthesized by a finite feedback bank. -/
theorem input_live : value speaker ≠ 0 := by
  apply (survives speaker).mpr
  intro B
  obtain ⟨n,height,ok⟩ := Nat.exists_infinite_primes (B+1)
  exact ⟨n,height,by simp [speaker,ok]⟩

theorem input_free : ¬ predictable (value speaker) := by
  apply mt (no_decoder (f := speaker) ?_).mp input_live
  intro i active
  by_contra fail
  exact active (by simp [speaker,fail])

theorem coupled_test :
    ¬ predictable (value (runAt speaker)) ↔ paired (value speaker) ≠ 0 := by
  have low : speaker 0 = 0 := by unfold speaker; decide
  have next : speaker 1 = 0 := by unfold speaker; decide
  have growth : value (couple speaker) ≠ 0 ↔ paired (value speaker) ≠ 0 := by
    unfold paired
    rw [← output speaker,map_ne_zero_iff _ (faithful 2)]
  rw [at_height speaker low next,no_decoder (fun i on ↦ ((on_source i).mp on).1)]
  exact growth

/-- The current nonzero class supplies arbitrarily late rows in a
specified translated bank, with one row for each requested comparison.
It does not force intersection with the untranslated bank. -/
theorem input_rotates (h : ℕ) : turnBy h (value speaker) ≠ 0 :=
  (map_ne_zero_iff _ (faithful h)).mpr input_live

/-- An infinite binary comb with an isolated added turn. Both arms
survive with a common finite firing. Its completed product is zero. -/
def testComb (n : ℕ) : Bit := if n = 5 ∨ (3 ≤ n ∧ n % 4 = 3) then 1 else 0

theorem singleton :
    testComb 3 * testComb 5 ≠ 0 ∧
      value testComb ≠ 0 ∧ turnBy 2 (value testComb) ≠ 0 ∧ paired (value testComb) = 0 := by
  have alive : value testComb ≠ 0 := by
    apply (survives _).mpr
    intro B
    exact ⟨4*B+3,by omega,by simp [testComb,show 3 ≤ 4*B+3 by omega]⟩
  refine ⟨by decide,alive,(map_ne_zero_iff _ (faithful 2)).mpr alive,?_⟩
  change turnBy 2 (value testComb) * value testComb = value 0
  rw [rows_turn]
  change value (fun i ↦ testComb (i-2) * testComb i) = value 0
  refine (equal _ _).mpr ⟨8,fun i late ↦ ?_⟩
  simp only [Pi.zero_apply,testComb]
  split_ifs <;> first | omega | simp

/-- The public arithmetic target and the tail comparison performed
on the actual angular ring values are equivalent. -/
theorem common_value_iff :
    (∃ z : RingAtInfinity, z ≠ 0 ∧ z * value speaker = z ∧
      z * turnBy 2 (value speaker) = z) ↔
    ∃ x : Core.ForwardPhase.Branch, ∀ B : ℕ, ∃ k d : ℕ, B < k ∧
      traceAt x k d ≠ traceAt x (k+1) d := by
  rw [← one_value,joint,nonterminal]

end
end Core.AngularGerm
