import Core.PhaseSlice
import Mathlib.Algebra.Polynomial.Expand

/-!
# Descent and reassembly entirely inside the angular ring

A section is a polynomial again. Inflate at the retained angle to get
back the old projector exactly. After the two-step turn, stripping the
retained phase leaves a power of the same unit, with exponent equal
to the carry. In particular there is no second input polynomial.
-/

namespace Core.RotorSlice

open Polynomial Core.OffsetJet Core.RootRing Core.BranchReceiver Core.ForwardPhase
open Core.TurningPort Core.AngularBranch Core.PhaseSlice Core.JetAngle

noncomputable section

def shrink (r k : ℕ) (w : Tape) : Tape :=
  unroll (Polynomial.contract (2 ^ k) (divX^[r] (unroll w)))

theorem row (r k j : ℕ) (w : Tape) :
    (unroll (shrink r k w)).coeff j = (unroll w).coeff (r + 2 ^ k*j) := by
  rw [shrink,twice,coeff_contract (by positivity)]
  have step (p : Tape) (n m : ℕ) : (divX^[m] p).coeff n = p.coeff (m+n) := by
    induction m generalizing n with
    | zero => simp
    | succ m ih =>
      rw [Function.iterate_succ_apply',coeff_divX,ih,show m+(n+1)=m+1+n by omega]
  rw [step,mul_comm j]

def chart (x : Branch) (k : ℕ) (w : Tape) := shrink (place x k) k w

/-- The input is the angular value of the repeated-root instrument. -/
theorem same_rows (x : Branch) (k j : ℕ) (f : Stream)
    (a : f 0 = 0) (b : f 1 = 0) {d : ℕ} (start : 0 < d)
    (room : place x k + 2 ^ k*j + 2 < 2 ^ d) :
    (unroll (chart x k (response f d))).coeff j = sectionAt x k (couple f) j := by
  rw [chart,row,from_jet x k j f a b start room]

theorem nested (x : Branch) (k h : ℕ) (w : Tape) :
    chart x (k+h) w =
      shrink (place x (k+h) / 2 ^ k) h (chart x k w) := by
  apply Function.LeftInverse.injective (show Function.LeftInverse unroll unroll from twice)
  ext j
  simp only [chart]
  have hold := Nat.mod_add_div (place x (k+h)) (2 ^ k)
  rw [first_child x k _ (Nat.le_add_right _ _)] at hold
  rw [row,row,row,mul_add,← add_assoc,hold,pow_add,mul_assoc]

/-- A compressed angular polynomial still carries the whole parent
cell. Expansion acts on the angular variable itself. -/
theorem unfold_chart (x : Branch) (k : ℕ) (w : Tape) :
    along (reading x) k w =
      tag 2 (place x k) * Polynomial.expand Bit (2 ^ k) (chart x k w) := by
  have tilt (v : Tape) : unroll (Polynomial.expand Bit (2 ^ k) v) =
      Polynomial.expand Bit (2 ^ k) (unroll v) := by
    rw [Polynomial.expand_eq_comp_X_pow,unroll,unroll,comp_assoc,
      Polynomial.expand_eq_comp_X_pow,comp_assoc,pow_comp,X_comp,subdivide,
      rotor,add_comp,one_comp,X_comp]
  have law (a b : Bit) : (a ≠ 0 ↔ b ≠ 0) → a = b := by revert a b; decide
  apply Function.LeftInverse.injective (show Function.LeftInverse unroll unroll from twice)
  ext j
  apply law
  rw [along_reading,cylinder]
  have undo (v : Tape) : unroll (tag 2 (place x k) * v) = X ^ place x k * unroll v := by
    rw [unroll,mul_comp]
    exact congrArg (· * unroll v) (unroll_power _)
  have fit : place x k < 2 ^ k := x.lt _ (by positivity)
  rw [undo,tilt,coeff_X_pow_mul']
  change (unroll w).coeff j ≠ 0 ∧ j % 2 ^ k = place x k ↔ _
  by_cases same : j % 2 ^ k = place x k
  · have eq := Nat.mod_add_div j (2 ^ k)
    rw [same] at eq
    have room : place x k ≤ j := by omega
    rw [if_pos room,show j - place x k = 2 ^ k * (j/2 ^ k) by omega,
        coeff_expand_mul' (by positivity),chart,row,eq]
    simp [same]
  · split
    · next room =>
      rw [coeff_expand (by positivity),if_neg]
      · simp [same]
      · rintro ⟨z,e⟩
        apply same
        rw [show j = place x k + 2 ^ k*z by omega,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt fit]
    · simp [same]

/-- Both sides below are angular polynomials at the new scale. -/
theorem turn (x : Branch) (k : ℕ) (w : Tape) :
    chart (advance x 2) k (rotor Bit ^ 2 * w) =
      rotor Bit ^ (carry x k) * chart x k w := by
  have shifted := along_shift x 2 k w
  rw [unfold_chart,unfold_chart] at shifted
  have sum : place (advance x 2) k + 2 ^ k * carry x k = place x k + 2 := by
    simpa [place,advance,carry] using Nat.mod_add_div (place x k + 2) (2 ^ k)
  have tagRule : tag 2 2 * tag 2 (place x k) =
      tag 2 (place (advance x 2) k) * Polynomial.expand Bit (2 ^ k) (rotor Bit ^ carry x k) := by
    have high : Polynomial.expand Bit (2 ^ k) (rotor Bit) = rotor Bit ^ (2 ^ k) := by
      rw [subdivide,rotor,map_add,map_one,Polynomial.expand_X]
    rw [map_pow,high,← pow_mul,tag,tag,tag,← pow_add,← pow_add,sum,add_comm]
  change tag 2 (place (advance x 2) k) *
    Polynomial.expand Bit (2 ^ k) (chart (advance x 2) k (rotor Bit ^ 2 * w)) =
    tag 2 2 * (tag 2 (place x k) * Polynomial.expand Bit (2 ^ k) (chart x k w)) at shifted
  rw [← mul_assoc,tagRule,mul_assoc,← map_mul] at shifted
  have nz : tag 2 (place (advance x 2) k) ≠ 0 := by
    have base : rotor Bit ≠ 0 := by
      intro h
      have body := congrArg (fun p : Tape ↦ p.coeff 1) h
      simp [rotor,coeff_one] at body
    exact pow_ne_zero _ base
  exact Polynomial.expand_injective (by positivity : 0 < 2 ^ k)
    (mul_left_cancel₀ nz shifted)

/-- Displace one angular value before pairing equal phase labels.
The quotient drops the common turn and restores the lower phase. -/
def overlap (h : ℕ) (w : Tape) : Tape :=
  ∑ j ∈ (unroll w).support, C ((unroll w).coeff j * (unroll w).coeff (j+h)) * tag 2 j

theorem observe (w : Tape) (h j : ℕ) :
    (unroll (overlap h w)).coeff j = (unroll w).coeff j * (unroll w).coeff (j+h) := by
  have take (n : ℕ) : (tag 2 n).comp (rotor Bit) = X ^ n := unroll_power _
  unfold overlap unroll
  simp only [sum_comp,mul_comp,C_comp,take,finsetSum_coeff,coeff_C_mul_X_pow]
  rw [Finset.sum_eq_single j]
  · simp
  · intro i _ diff
    simp [Ne.symm diff]
  · intro outside
    simp [Polynomial.notMem_support_iff.mp outside]

/-- If the input is a finite angular polynomial, descent through the
actual contraction is exact with no guard or low-row hypothesis. -/
theorem commute (x : Branch) (k : ℕ) (w : Tape) (j : ℕ) :
    (unroll (chart x k (overlap 2 w))).coeff j =
      (unroll (chart x k w)).coeff j *
      (unroll (chart (advance x 2) k w)).coeff (j + carry x k) := by
  rw [chart,row,observe]
  exact congrFun (transport x k (fun n ↦ (unroll w).coeff n)) j |>.trans
    (by simp only [Pi.mul_apply,ahead,sectionAt,cut,chart,row])

/-- In the rotor basis shrink by a whole number of turns and
multiply matching phases. -/
def samePhase (v w : Tape) : Tape :=
  ∑ j ∈ (unroll v).support, C ((unroll v).coeff j * (unroll w).coeff j) * tag 2 j

theorem read_phase (v w : Tape) (j : ℕ) :
    (unroll (samePhase v w)).coeff j = (unroll v).coeff j * (unroll w).coeff j := by
  have take (n : ℕ) : (tag 2 n).comp (rotor Bit) = X ^ n := unroll_power _
  unfold samePhase unroll
  simp only [sum_comp,mul_comp,C_comp,take,finsetSum_coeff,coeff_C_mul_X_pow]
  rw [Finset.sum_eq_single j]
  · simp
  · intro i _ diff
    simp [Ne.symm diff]
  · intro outside
    simp [Polynomial.notMem_support_iff.mp outside]

/-- Actual multiplication by the angular unit, followed by contraction.
Division is exact even when a bit carry crosses every retained place. -/
theorem one_turn (w : Tape) (h : ℕ) :
    samePhase (rotor Bit ^ h * w) w = rotor Bit ^ h * overlap h w := by
  have slide (a : Tape) : unroll (rotor Bit ^ h * a) = X ^ h * unroll a := by
    rw [unroll,mul_comp]
    exact congrArg (· * unroll a) (unroll_power h)
  apply Function.LeftInverse.injective (show Function.LeftInverse unroll unroll from twice)
  ext i
  rw [read_phase,slide,slide,coeff_X_pow_mul',coeff_X_pow_mul']
  split
  · next room =>
    rw [observe,Nat.sub_add_cancel room]
  · rw [zero_mul]

/-- A whole reading can be subdivided before the turn. The product on
the right uses the old lower and the transported upper chart of w. -/
theorem turn_then_pair (x : Branch) (k : ℕ) (w : Tape) :
    samePhase (chart (advance x 2) k (rotor Bit ^ 2 * w))
      (chart (advance x 2) k w) =
      rotor Bit ^ carry x k * chart x k (overlap 2 w) := by
  rw [turn]
  have move (v : Tape) :
      unroll (rotor Bit ^ carry x k * v) = X ^ carry x k * unroll v := by
    rw [unroll,mul_comp]
    exact congrArg (· * unroll v) (unroll_power _)
  apply Function.LeftInverse.injective (show Function.LeftInverse unroll unroll from twice)
  ext i
  rw [read_phase,move,move,coeff_X_pow_mul',coeff_X_pow_mul']
  split
  · next wide =>
    rw [commute,Nat.sub_add_cancel wide]
  · rw [zero_mul]

/-- The common source from the original receiver is an angular tape.
The last two guard rows at the far end come from zero extension. -/
def source (f : Stream) (d : ℕ) : Tape :=
  ∑ i ∈ Finset.range (2 ^ d), C (f i) * tag 2 i

theorem source_row (f : Stream) (d i : ℕ) :
    (unroll (source f d)).coeff i = if i < 2 ^ d then f i else 0 := by
  have take (n : ℕ) : (tag 2 n).comp (rotor Bit) = X ^ n := unroll_power _
  simp only [unroll,source,sum_comp,mul_comp,C_comp,take,finsetSum_coeff,coeff_C_mul_X_pow]
  simp

/-- One multiplication, then one contraction. No input for the
upper row is accepted by this identity. -/
theorem contract_once (f : Stream) (a : f 0 = 0) (b : f 1 = 0) {d : ℕ} (start : 0 < d) :
    overlap 2 (source f d) = response f d := by
  apply Function.LeftInverse.injective (show Function.LeftInverse unroll unroll from twice)
  have back : unroll (response f d) = listen f d := by
    rw [translated]
    exact twice _
  ext i
  rw [observe,source_row,source_row,back,digit f a b start]
  split_ifs <;> simp_all
  omega

theorem carried_response (x : Branch) (k : ℕ) (f : Stream)
    (a : f 0 = 0) (b : f 1 = 0) {d : ℕ} (start : 0 < d) (j : ℕ) :
    let w := source f d
    (unroll (chart x k (response f d))).coeff j =
      (unroll (chart x k w)).coeff j *
      (unroll (chart (advance x 2) k w)).coeff (j + carry x k) := by
  rw [← contract_once f a b start]
  exact commute _ _ _ _

/-- A zero carry stays zero under every further subdivision. -/
theorem stays_zero (x : Branch) {k : ℕ} (off : carry x k = 0) (h : ℕ) :
    carry x (k+h) = 0 := by
  have early : place x k + 2 < 2 ^ k := by
    have eq := Nat.mod_add_div (place x k + 2) (2 ^ k)
    rw [show (place x k + 2) / 2 ^ k = 0 from off,mul_zero,add_zero] at eq
    exact eq ▸ Nat.mod_lt _ (by positivity)
  let Q := 2 ^ k
  let M := 2 ^ (k+h)
  let r := place x (k+h)
  have fit : r < M := x.lt _ (by positivity)
  have block : Q ∣ M := pow_dvd_pow 2 (by omega)
  have old : r % Q + 2 < Q := by
    simp only [r,Q,first_child x k _ (Nat.le_add_right k h)]
    exact early
  have same := Nat.mod_add_div r Q
  have gap : Q * (r / Q) < M :=
    (Nat.mul_div_le r Q).trans_lt fit
  have next : Q * (r / Q + 1) ≤ M := by
    obtain ⟨c,eq⟩ := block
    rw [eq] at gap ⊢
    exact Nat.mul_le_mul_left _ (Nat.lt_of_mul_lt_mul_left gap)
  rw [mul_add,mul_one] at next
  exact Nat.div_eq_of_lt (show r+2 < M by omega)

/-- After the initial turn one fixed local multiplier suffices on
the entire remaining ray. This statement applies to every w. -/
theorem settled (x : Branch) :
    ∃ K c : ℕ, 0 < K ∧ c ≤ 1 ∧ ∀ k ≥ K, ∀ w : Tape,
      chart (advance x 2) k (rotor Bit ^ 2 * w) =
        rotor Bit ^ c * chart x k w := by
  by_cases drop : ∃ k : ℕ, 0 < k ∧ carry x k = 0
  · obtain ⟨k,positive,gone⟩ := drop
    refine ⟨k,0,positive,by decide,fun l later w ↦ ?_⟩
    obtain ⟨h,rfl⟩ := Nat.exists_eq_add_of_le later
    rw [turn,stays_zero x gone h]
  · refine ⟨1,1,by decide,by decide,fun l later w ↦ ?_⟩
    have fixed : carry x l = 1 :=
      Nat.le_antisymm (carry_small x later) (Nat.pos_of_ne_zero (fun e ↦ drop ⟨l,later,e⟩))
    rw [turn,fixed]

/-- Remove the scalar at the angular root. This also discards the
constant row after translation, since the kernel is the constants. -/
theorem forget_constant {a b : Tape} (same : divX a = divX b) :
    divX (unroll a) = divX (unroll b) := by
  have decompose (w : Tape) :
      divX (unroll w) = divX ((divX w).comp (rotor Bit) * rotor Bit) := by
    conv => lhs; rw [← divX_mul_X_add w]
    rw [unroll,add_comp,mul_comp,X_comp,C_comp,divX_add,divX_C,add_zero]
  rw [decompose,decompose b,same]

/-- A residual state is the entire family of angular polynomials,
modulo the constant. Each family member is a finite observation. -/
def traceAt (x : Branch) (k d : ℕ) : Tape :=
  divX (chart x k (response speaker (d+1)))

theorem one_difference (x : Branch) {k h : ℕ} (more : 0 < h)
    (seed : (tail x k (couple speaker)).Nonempty) :
    ∃ d, traceAt x k d ≠ traceAt x (k+h) d := by
  obtain ⟨d,j,start,pos,room,held,lost⟩ := finite_difference x more seed
  obtain ⟨e,rfl⟩ := Nat.exists_eq_succ_of_ne_zero start.ne'
  obtain ⟨i,rfl⟩ := Nat.exists_eq_succ_of_ne_zero pos.ne'
  refine ⟨e,fun same ↦ held ?_⟩
  have eq := congrArg (fun p : Tape ↦ p.coeff i) (forget_constant same)
  simp only [coeff_divX,chart,row] at eq
  exact eq.trans lost

theorem stopped {x : Branch} {k : ℕ} (gone : ¬ (tail x k (couple speaker)).Nonempty)
    (d : ℕ) : traceAt x k d = 0 := by
  have dark : divX (unroll (chart x k (response speaker (d+1)))) = 0 := by
    ext j
    rw [coeff_divX,chart,row,coeff_zero,translated]
    change (unroll (unroll (listen speaker (d+1)))).coeff _ = 0
    rw [twice]
    apply not_ne_iff.mp
    intro bright
    exact gone ⟨j+1,Nat.succ_pos _,(on_source _).mpr ((decoded (Nat.succ_pos d) _).mp bright).2⟩
  have isC := divX_eq_zero_iff.mp dark
  have reverse := congrArg unroll isC
  rw [twice] at reverse
  simp only [unroll,C_comp] at reverse
  unfold traceAt
  rw [reverse,divX_C]

/-- A single comparison of complete angular states is a termination
test. The seed at the parent is allowed to have been observed once.
Comparing just one finite truncation would invalidate the converse. -/
theorem repeats_iff (x : Branch) {k h : ℕ} (more : 0 < h) :
    traceAt x k = traceAt x (k+h) ↔ traceAt x k = 0 := by
  constructor
  · intro eq
    funext d
    apply stopped
    intro seed
    obtain ⟨j,diff⟩ := one_difference x more seed
    exact diff (congrFun eq j)
  · intro flat
    have empty : ¬ (tail x k (couple speaker)).Nonempty := by
      rintro ⟨j,positive,live⟩
      obtain ⟨i,rfl⟩ := Nat.exists_eq_succ_of_ne_zero positive.ne'
      let d := place x k + 2 ^ k * (i+1) + 2
      have room : place x k + 2 ^ k*(i+1) + 2 < 2 ^ (d+1) :=
        (Nat.lt_pow_self (by decide : 1 < 2)).trans_le
          (Nat.pow_le_pow_right (by decide : 0 < 2) (Nat.le_succ d))
      have zero := congrFun flat d
      have low : speaker 0 = 0 := by unfold speaker; decide
      have next : speaker 1 = 0 := by unfold speaker; decide
      have test := same_rows x k (i+1) speaker low next (Nat.succ_pos d) room
      have silent := congrArg (fun p : Tape ↦ p.coeff i)
        (forget_constant (show divX (chart x k (response speaker (d+1))) = divX 0 by
          rw [divX_zero]; exact zero))
      simp only [coeff_divX,unroll,zero_comp,coeff_zero] at silent
      exact live (test.symm.trans silent)
    rw [flat]
    symm
    funext d
    apply stopped
    intro deep
    obtain ⟨j,pos,signal⟩ := deep
    rw [compose x k h _] at signal
    exact empty ⟨_,Nat.add_pos_right _ (Nat.mul_pos (by positivity : 0 < 2 ^ h) pos),signal⟩

/-- Each one finite instrument expires. A clock family cannot be
replaced by a single representative at any fixed precision. -/
theorem guard_expires (x : Branch) (k d : ℕ) (late : d+1 ≤ k) :
    traceAt x k d = 0 := by
  let w := chart x k (response speaker (d+1))
  have silent : divX (unroll w) = 0 := by
    ext i
    rw [coeff_divX]
    have past := (Nat.pow_le_pow_right (by decide : 0 < 2) late).trans
      ((Nat.le_mul_of_pos_right _ (Nat.succ_pos i)).trans (Nat.le_add_left (2 ^ k * (i+1)) (place x k)))
    have quiet : unroll (response speaker (d+1)) = listen speaker (d+1) := by
      rw [translated]
      exact twice _
    rw [show w = shrink (place x k) k (response speaker (d+1)) by rfl,row,quiet,coeff_zero]
    exact not_ne_iff.mp (fun on ↦ (not_lt.mpr (past.trans (Nat.le_add_right _ 2)))
      ((decoded (Nat.succ_pos d) _).mp on).1)
  have sheet := congrArg unroll (divX_eq_zero_iff.mp silent)
  rw [twice] at sheet
  change divX w = 0
  rw [sheet,unroll,C_comp,divX_C]

/-- The observation time may be chosen after the refinement. Each
witness is one positive angular difference on one input, at any
further response height. Existence of such a direction remains open. -/
theorem nonterminal :
    (∃ x : Branch, ∀ B : ℕ, ∃ k d : ℕ, B < k ∧
      traceAt x k d ≠ traceAt x (k+1) d) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨x,fresh⟩ B
    obtain ⟨k,d,late,diff⟩ := fresh B
    have above : (tail x k (couple speaker)).Nonempty := by
      by_contra silent
      have flat : traceAt x k = 0 := funext (stopped silent)
      exact diff (congrFun ((repeats_iff x (k := k) (h := 1) (by decide)).mpr flat) d)
    obtain ⟨m,tall,_,hit⟩ := (pick x k _).mp above
    exact ⟨m,late.trans_le ((Nat.lt_pow_self (by decide : 1 < 2)).le.trans tall),
      (on_source m).mp hit⟩
  · intro late
    obtain ⟨x,distinct⟩ := unique_trace.mpr late
    refine ⟨x,fun B ↦ ?_⟩
    obtain ⟨d,changeAt⟩ := one_difference x (k := B+1) (h := 1) (by decide)
      ((no_repetition x).mp distinct _)
    exact ⟨B+1,d,Nat.lt_succ_self _,changeAt⟩

end
end Core.RotorSlice
