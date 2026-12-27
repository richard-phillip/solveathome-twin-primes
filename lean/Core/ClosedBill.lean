import Core.FixedSignal
import Mathlib.RingTheory.RootsOfUnity.Complex

/-!
# Signed height under a carried primitive

Close the output calibration around the same primitive before
comparing heights. One native radius and no second launch.
-/

namespace Core.ClosedBill



open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset
open scoped Real


open Core.TerminalBand Core.SharedIndex Core.RadialGate


open Core.FixedSignal
noncomputable section

/-- Register bundle fixed before observing the carried address. -/
def register (k : ℕ) := ∏ i ∈ range (width k), (2*i+1)

theorem odd_register (k : ℕ) : Odd (register k) := by
  have law (n : ℕ) : Odd (∏ i ∈ range n, (2*i+1)) := by
    induction n with
    | zero => simp
    | succ i ih =>
      rw [prod_range_succ]
      exact ih.mul ⟨i,rfl⟩
  exact law _

theorem supported (k : ℕ) (_deep : 5 ≤ k) : gateMod k ∣ register k := by
  rw [gateMod,product_test]
  intro n row
  have prime := prime_row _ _ _ _ row
  obtain ⟨inside,late,_⟩ := mem_filter.mp row
  have fit := mem_range.mp inside
  obtain ⟨t,eq⟩ := prime.odd_of_ne_two (by omega)
  have place : t ∈ range (width k) := mem_range.mpr (by omega)
  change n+2 ∣ ∏ i ∈ range (width k), (2*i+1)
  rw [eq]
  exact Finset.dvd_prod_of_mem (fun i ↦ 2*i+1) place

def generator (k : ℕ) :=
  Complex.exp (2 * Real.pi * Complex.I * ((1:ℕ)/(scale (width k)):ℂ))

def phase (f : Stream) (k : ℕ) := generator k ^ readout f k

theorem ground (k : ℕ) :
    IsPrimitiveRoot (generator k) (scale (width k)) :=
  Complex.isPrimitiveRoot_exp_of_coprime 1 _ (Nat.factorial_pos _).ne'
    (Nat.coprime_one_left _)

theorem denominator (k i : ℕ) (deep : 5 ≤ k) :
    phase speaker k ^ i = 1 ↔ gateMod k ∣ i := by
  rw [phase,← pow_mul,(ground k).pow_eq_one_iff_dvd,mul_comm]
  exact unscaled_price k i deep

theorem on_circle (f : Stream) (k : ℕ) : ‖phase f k‖ = 1 := by
  rw [phase,norm_pow,Complex.norm_eq_one_of_pow_eq_one (ground k).pow_eq_one (Nat.factorial_pos _).ne',one_pow]

def circuit (z : ℂ) (j : ℕ) : ℂ :=
  ∏ i ∈ range j, (1+z^(2^i))

theorem telescope (z : ℂ) (j : ℕ) :
    (1-z)*circuit z j = 1-z^(2^j) := by
  unfold circuit
  induction j with
  | zero => simp
  | succ j ih =>
    rw [prod_range_succ,← mul_assoc,ih,pow_succ,pow_mul]
    ring

theorem close_paid (j : ℕ) : circuit 1 j = 2^j := by
  simp [circuit,one_add_one_eq_two]

theorem close_unpaid (z : ℂ) (j : ℕ) (move : z≠1) (back : z^(2^j)=z) :
    circuit z j = 1 := by
  apply mul_left_cancel₀ (sub_ne_zero.mpr (Ne.symm move))
  rw [telescope,back,mul_one]

theorem closure (z : ℂ) (D : ℕ) (primeToTwo : Nat.Coprime 2 D) (order : z^D=1) :
    z^(2^D.totient) = z := by
  have t := Nat.ModEq.pow_totient primeToTwo
  have p : 1 ≤ 2^D.totient := by exact Nat.one_le_pow _ _ (by decide)
  obtain ⟨m,period⟩ := (Nat.modEq_iff_dvd' p).mp t.symm
  rw [Nat.sub_eq_iff_eq_add' p] at period
  rw [period,pow_add,pow_mul,order,pow_one,one_pow,mul_one]

theorem total_order (k : ℕ) (deep : 5 ≤ k) : (phase speaker k)^(register k)=1 :=
  (denominator _ _ deep).mpr (supported k deep)

/-- The budget is declared independently of arithmetic activity. -/
def steps (k : ℕ) := (register k).totient

theorem direct_cost (k : ℕ) (deep : 5 ≤ k) :
    circuit (phase speaker k) (steps k) = if gateMod k = 1 then 2^steps k else 1 := by
  have base : phase speaker k=1 ↔ gateMod k=1 := by
    simpa using denominator k 1 deep
  split
  · rename_i lit
    rw [base.mpr lit,close_paid]
  · rename_i cut
    exact close_unpaid _ _ (fun clear ↦ cut (base.mp clear)) (closure _ _
      (odd_register k).coprime_two_left (total_order _ deep))

theorem quiet_total (k j : ℕ) (deep : 5 ≤ k) :
    circuit (phase shadow k) j = 2^j := by
  have pay := (control k deep).1
  have base := (ground k).pow_eq_one_iff_dvd (readout shadow k)
  rw [phase,base.mpr pay,close_paid]

theorem carrier_jump (k : ℕ) (deep : 5 ≤ k) :
    32 ≤ gateMod k ∨ gateMod k=1 := by
  by_cases none : unpaid speaker (width k) k = ∅
  · simp [gateMod,price,none]
  obtain ⟨n,seat⟩ := nonempty_iff_ne_empty.mpr none
  have large := (frame k deep).1
  have extra := (mem_filter.mp seat).2.2.1
  have upper := Nat.le_of_dvd (price_pos _ _ _) ((product_test _ _ _ _).mp (dvd_refl _) n seat)
  exact Or.inl ((large.trans extra).trans upper)

theorem small_circuit (z : ℂ) (d : ℕ) (fee : 4 ≤ (2:ℝ)^d * ‖1-z‖) (unit : ‖z‖ = 1) :
    2*‖circuit z d‖ ≤ (2:ℝ)^d := by
  have bill := congrArg norm (telescope z d)
  rw [norm_mul] at bill
  have bound : ‖1-z^(2^d)‖ ≤ 2 := by
    have look := norm_sub_le (1:ℂ) (z^(2^d))
    rw [norm_one,norm_pow,unit,one_pow] at look
    exact look.trans (by norm_num)
  have pos : 0 < ‖1-z‖ := by
    by_contra! off
    rw [show ‖1-z‖=0 by linarith [norm_nonneg (1-z)],mul_zero] at fee
    norm_num at fee
  exact le_of_mul_le_mul_left (by nlinarith) pos

theorem actual_gate (k : ℕ) (deep : 5 ≤ k)
    (unpaidRow : ¬ scale (width k) ∣ readout speaker k) :
    4 ≤ (width k:ℝ) * ‖1-phase speaker k‖ := by
  let a := (readout speaker k:ℝ)/scale (width k)*Real.pi
  have glow : 4 ≤ ((width k:ℝ)*Real.sin a)^2 := by
    have check := priced k deep unpaidRow
    rwa [energy,chord,launch_same k deep] at check
  have positive : 0 < (width k:ℝ) := by unfold width;positivity
  have spin : phase speaker k = Complex.exp ((↑(2*a):ℂ)*Complex.I) := by
    rw [phase,generator,←Complex.exp_nat_mul]
    congr 1
    unfold a
    push_cast
    ring
  have gap : ‖1-phase speaker k‖^2 = 4*(Real.sin a)^2 := by
    rw [←Complex.normSq_eq_norm_sq,Complex.normSq_sub,Complex.normSq_eq_norm_sq (phase speaker k),
      on_circle,Complex.normSq_one,one_mul,Complex.conj_re,spin,Complex.exp_ofReal_mul_I_re,
      Real.sin_sq_eq_half_sub]
    ring
  have price : ((width k:ℝ)*‖1-phase speaker k‖)^2 ≥ 16 := by
    rw [mul_pow,gap]
    rw [mul_pow] at glow
    linarith
  nlinarith [show 0 ≤ (width k:ℝ)*‖1-phase speaker k‖ by positivity]

theorem shortcut (k : ℕ) (deep : 5 ≤ k) :
    2*‖circuit (phase speaker k) (k+1)‖ ≤ (width k:ℝ) ↔ gateMod k ≠ 1 := by
  have sign : phase speaker k = 1 ↔ gateMod k = 1 := by simpa using denominator k 1 deep
  have pay : phase speaker k=1 ↔ scale (width k) ∣ readout speaker k :=
    (ground _).pow_eq_one_iff_dvd _
  rw [ne_eq,←sign,pay]
  constructor
  · intro saving paid
    rw [pay.mpr paid,close_paid,norm_pow,show ‖(2:ℂ)‖ = 2 by norm_num,width,Nat.cast_pow,
        Nat.cast_ofNat] at saving
    linarith [show 0 < (2:ℝ)^(k+1) by positivity]
  intro fresh
  have fee := actual_gate k deep fresh
  rw [width,Nat.cast_pow,Nat.cast_ofNat] at fee ⊢
  exact small_circuit _ _ fee (on_circle _ _)

def stack (z : ℂ) (N : ℕ) := ∏ i ∈ range N, (1+z^i)

theorem mod_pow (z : ℂ) (D : ℕ) (base : z^D=1) (i : ℕ) :
    z ^ (i % D) = z ^ i := by
  conv_rhs => rw [← Nat.mod_add_div i D]
  rw [pow_add,pow_mul,base,one_pow,mul_one]

theorem reindex (D : ℕ) (yes : Odd D) (g : ℕ → ℂ) :
    (∏ i ∈ range D, g (2*i%D)) = ∏ i ∈ range D, g i := by
  have odd := yes.coprime_two_right
  obtain ⟨n,oddD⟩ := yes
  refine Finset.prod_nbij (fun i ↦ 2*i%D) ?_ ?_ ?_ (fun _ _ ↦ rfl)
  · intro i _
    exact mem_range.mpr (Nat.mod_lt _ (by omega))
  · intro i a j b eq
    have restored := Nat.ModEq.cancel_left_of_coprime odd (show 2*i ≡ 2*j [MOD D] from eq)
    change i%D=j%D at restored
    rwa [Nat.mod_eq_of_lt (mem_range.mp a),Nat.mod_eq_of_lt (mem_range.mp b)] at restored
  intro t tag
  have prior := mem_range.mp tag
  by_cases even : t%2=0
  · exact ⟨t/2,mem_range.mpr (by omega),by
      change 2*(t/2)%D=t
      rw [show 2*(t/2)=t by omega,Nat.mod_eq_of_lt prior]⟩
  refine ⟨(t+D)/2,mem_range.mpr (by omega),?_⟩
  change 2*((t+D)/2)%D=t
  rw [show 2*((t+D)/2)=t+D by omega,Nat.add_mod_right,Nat.mod_eq_of_lt prior]

def line (z : ℂ) (i : ℕ) := if i=0 then (1:ℂ) else 1-z^i

theorem whole_price (z : ℂ) (D : ℕ) (odd : Odd D)
    (order : ∀ i, z^i=1 ↔ D ∣ i) : stack z D = 2 := by
  have on : 0 < D := by obtain ⟨i,eq⟩ := odd;omega
  have close : z^D = 1 := (order D).mpr (dvd_refl _)
  have good : ∏ i ∈ range D, line z i ≠ 0 := by
    apply prod_ne_zero_iff.mpr
    intro i fit
    rw [line]
    split
    · exact one_ne_zero
    rename_i away
    exact sub_ne_zero.mpr (fun h ↦ Nat.not_dvd_of_pos_of_lt
      (Nat.pos_of_ne_zero away) (mem_range.mp fit) ((order _).mp h.symm))
  have row (i : ℕ) (fit : i ∈ range D) :
      (1+z^i)*line z i = (if i=0 then (2:ℂ) else 1)*line z (2*i%D) := by
    by_cases old : i=0
    · simp [old,line];norm_num
    have late : 2*i%D ≠ 0 := by
      intro low
      have := odd.coprime_two_right.dvd_of_dvd_mul_left (Nat.dvd_of_mod_eq_zero low)
      exact Nat.not_dvd_of_pos_of_lt (Nat.pos_of_ne_zero old) (mem_range.mp fit) this
    rw [if_neg old,one_mul,line,line,if_neg old,if_neg late,mod_pow z D close,
        mul_comm 2 i,pow_mul]
    ring
  apply mul_right_cancel₀ good
  rw [stack,← prod_mul_distrib,prod_congr rfl row,prod_mul_distrib,reindex D odd]
  simp [on]

theorem repeat_stack (z : ℂ) (D B : ℕ) (ok : z^D=1) :
    stack z (D*B) = (stack z D)^B := by
  induction B with
  | zero => simp [stack]
  | succ b old =>
    rw [Nat.mul_succ,stack,prod_range_add,pow_succ]
    change stack z (D*b) * _ = _
    rw [old]
    congr 1
    exact prod_congr rfl fun i _ ↦ by rw [pow_add,pow_mul,ok,one_pow,one_mul]

theorem full_stack (k d : ℕ) (deep : 5 ≤ k) :
    stack (phase speaker k) (register k) =
      (2:ℂ) ^ (register k / (receiver speaker (width k) k d).ker.index) := by
  rw [colength _ _ _ _ (by omega : 0 < k)]
  have odd := (odd_register k).coprime_two_left.of_dvd_right (supported k deep)
  have start := whole_price (phase speaker k) (gateMod k)
    odd.odd_of_left (fun i ↦ denominator k i deep)
  have base : phase speaker k ^ gateMod k = 1 :=
    (denominator k _ deep).mpr (dvd_refl _)
  have copy := repeat_stack (phase speaker k) (gateMod k) (register k/gateMod k) base
  rw [Nat.mul_div_cancel' (supported k deep),start] at copy
  exact copy

theorem zero_frame (k : ℕ) (deep : 5 ≤ k) :
    stack (phase shadow k) (register k) = (2:ℂ)^(register k) := by
  have base := (ground k).pow_eq_one_iff_dvd (readout shadow k)
  simp [phase,base.mpr (control k deep).1,stack,one_add_one_eq_two]

def strictVolume :=
  ∀ B : ℕ, ∃ k > B, 5 ≤ k ∧
    ‖stack (phase speaker k) (register k)‖ < (2:ℝ)^(register k)

theorem frame_drop (k d : ℕ) (deep : 5 ≤ k) :
    ‖stack (phase speaker k) (register k)‖ < (2:ℝ)^(register k) ↔
        (receiver speaker (width k) k d).ker.index ≠ 1 := by
  have good := odd_register k
  have register_pos : 0 < register k := by
    obtain ⟨r,exactR⟩ := good
    omega
  rw [full_stack k d deep,norm_pow,show ‖(2:ℂ)‖ = 2 by norm_num,
      colength _ _ _ _ (by omega : 0 < k)]
  constructor
  · intro smaller fee
    simp [fee] at smaller
  · intro uneven
    have fresh : 1 < gateMod k := lt_of_le_of_ne (price_pos _ _ _) (Ne.symm uneven)
    exact pow_lt_pow_right₀ (show 1 < (2:ℝ) by norm_num) (Nat.div_lt_self register_pos fresh)

theorem excess_frame : strictVolume ↔ awake speaker := by
  rw [← escape_at_either_width (fun _ ↦ 0)]
  unfold strictVolume
  apply forall_congr'
  intro B
  apply exists_congr
  intro k
  exact and_congr_right fun _ ↦ and_congr_right fun deep ↦ by
    rw [← (frame k deep).2]
    exact frame_drop k _ deep

theorem source_height :
    (∀ B : ℕ, ∃ k > B, 5 ≤ k ∧
       2*‖circuit (phase speaker k) (k+1)‖ ≤ (width k:ℝ)) ↔ strictVolume := by
  unfold strictVolume
  refine forall_congr' fun B ↦ exists_congr fun k ↦
    and_congr_right fun _ ↦ and_congr_right fun deep ↦ ?_
  rw [shortcut _ deep,frame_drop k 0 deep,colength _ _ _ _ (by omega : 0 < k)]
  rfl

/-- Re-sectioning after a frequency multiplication is not the scalar
operation just calibrated. At the base precision all the primitive
denominators would come back, including any genuine new one. -/
def folded (f : Stream) (k : ℕ) :=
  test f (width k) (fun n ↦ (2^k*(n+2))/2^k)

def fragment (f : Stream) (k : ℕ) :=
  test f (width k) (fun n ↦ (n+2)%2^k)

theorem whole_turn (f : Stream) (k : ℕ) :
    scale (width k) ∣ folded f k := by
  unfold folded test scale
  apply Finset.dvd_sum
  intro i belongs
  have fit := Nat.dvd_factorial (by omega : 0 < i+2)
    (by have := mem_range.mp belongs;omega : i+2 ≤ width k +1)
  simp only [Nat.mul_div_cancel_left _ (by positivity : 0 < 2^k)]
  rw [← mul_assoc,Nat.div_mul_cancel fit]
  exact dvd_mul_right _ _

theorem paid_seam (f : Stream) (k : ℕ) :
    folded f k = fragment f k + 2^k * readout f k := by
  unfold folded fragment readout test
  rw [mul_sum,←sum_add_distrib]
  apply sum_congr rfl
  intro n _
  simp only [Nat.mul_div_cancel_left _ (by positivity : 0 < 2^k),weight,Nat.choose_one_right]
  generalize (charge f n) = c
  generalize (n+2) = q
  have pay := Nat.mod_add_div q (2^k)
  have prime := congrArg (fun i ↦ (width k+1).factorial/q * (i*c)) pay
  simp only [add_mul,mul_add] at prime
  linear_combination -prime

theorem cost_of_change (k : ℕ) (deep : 5 ≤ k) :
    scale (width k) ∣ fragment speaker k ↔ scale (width k) ∣ readout speaker k := by
  have real := whole_turn speaker k
  rw [paid_seam] at real
  have cross : scale (width k) ∣ fragment speaker k ↔
       scale (width k) ∣ 2^k*readout speaker k := by
    constructor
    · intro paid
      exact (Nat.dvd_add_right paid).mp real
    intro paid
    exact (Nat.dvd_add_left paid).mp real
  have odd := (odd_register k).coprime_two_left.of_dvd_right (supported k deep)
  rw [cross,unscaled_price _ _ deep,← one_mul (readout speaker k),unscaled_price k 1 deep]
  exact ⟨fun m ↦ (Nat.dvd_gcd (dvd_refl _) m).trans (odd.symm.pow_right k).gcd_eq_one.dvd,
    fun u ↦ u.trans (one_dvd _)⟩

end
end Core.ClosedBill