import Core.SharedIndex
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Analysis.SpecialFunctions.Complex.Arg

/-!
# A predetermined chord on the launched word

A global radial test for the actual physical launch. Precision and
relative frequency are set by the same half turn before the input
is presented. No selection of a subpacket or thresholding a real
reading occurs in the definition.
-/

namespace Core.RadialGate

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Core.TerminalBand Finset Filter Topology

noncomputable section



def chord (f : Stream) (k : ℕ) : ℝ :=
    Real.sin ((readout f k : ℝ) / scale (width k) * Real.pi)

def energy (f : Stream) (k : ℕ) : ℝ := ((width k : ℝ) * chord f k)^2

theorem closed (f : Stream) (k : ℕ) (paid : scale (width k) ∣ readout f k) :
    energy f k = 0 := by
  obtain ⟨m,ext⟩ := paid
  have pos : 0 < (scale (width k):ℝ) := by
    exact_mod_cast (Nat.factorial_pos (width k+1))
  rw [energy,chord,ext,Nat.cast_mul,mul_div_cancel_left₀ _ pos.ne',
      Real.sin_nat_mul_pi,mul_zero,zero_pow (by decide)]

theorem quiet (k : ℕ) (deep : 5 ≤ k) : energy shadow k = 0 :=
  closed _ _ (control k deep).1

/-- Unit harmonic. Both ends of the integral cell are allowed.
The lower bound concerns the circular displacement. -/
theorem slope (x w : ℝ) (positive : 0 < w) (left : 1 ≤ w*x)
    (right : w*x+1 ≤ w) :
    4 ≤ (w*Real.sin (x*Real.pi))^2 := by
  have lit : 2 ≤ w*Real.sin (x*Real.pi) := by
    have piece (t : ℝ) (lo : 1 ≤ w*t) (hi : t ≤ 1/2) :
        2 ≤ w*Real.sin (t*Real.pi) := by
      have ok : 0 ≤ t := le_of_lt (pos_of_mul_pos_right (by linarith : 0 < w*t) positive.le)
      have angle := Real.mul_le_sin (by positivity : 0 ≤ t*Real.pi)
        (by nlinarith [Real.pi_pos] : t*Real.pi ≤ Real.pi/2)
      rw [show (2:ℝ)/Real.pi*(t*Real.pi)=2*t by field_simp] at angle
      nlinarith [mul_le_mul_of_nonneg_left angle positive.le]
    rcases le_total x (1/2) with near|far
    · exact piece x left near
    have sign : Real.sin ((1-x)*Real.pi) = Real.sin (x*Real.pi) := by
      rw [sub_mul,one_mul,Real.sin_pi_sub]
    rw [← sign]
    apply piece _ (by linarith) (by linarith)
  nlinarith

theorem priced (k : ℕ) (deep : 5 ≤ k) (unpaid : ¬scale (width k) ∣ readout speaker k) :
    4 ≤ energy lower k := by
  obtain ⟨m,left,right⟩ := (exact_phase k deep).mpr unpaid
  let L : ℝ := scale (width k)
  let W : ℝ := width k
  let A : ℝ := readout speaker k
  have posL : 0 < L := by
    unfold L scale
    positivity
  have posW : 0 < W := by
    unfold W width
    positivity
  have lo : W*((m:ℝ)*L)+L ≤ W*A := by unfold W L A; exact_mod_cast left
  have hi : W*A+L ≤ W*(((m:ℝ)+1)*L) := by unfold W L A; exact_mod_cast right
  let x := A/L - m
  have low : 1 ≤ W*x := by
    unfold x
    rw [mul_sub,← mul_div_assoc,le_sub_iff_add_le,le_div_iff₀ posL]
    linarith
  have high : W*x+1 ≤ W := by
    unfold x
    rw [mul_sub,← mul_div_assoc,← le_sub_iff_add_le,sub_le_iff_le_add,div_le_iff₀ posL]
    linarith
  rw [energy,chord,launch_same k deep]
  change 4 ≤ (W * Real.sin (A/L * Real.pi))^2
  have shifted : A/L * Real.pi = x * Real.pi + (m:ℝ)*Real.pi := by unfold x;ring
  rw [shifted,Real.sin_add_nat_mul_pi,← mul_assoc,mul_pow,mul_pow,←pow_mul,mul_comm m,
      pow_mul,neg_one_sq,one_pow]
  simpa [mul_pow] using slope x W posW low high

def launchRay (f : Stream) (r : ℝ) (k : ℕ) :=
  if 5 ≤ k then energy f k * r^(2^k) else 0

theorem safe {r : ℝ} (zero : 0 ≤ r) (small : r < 1) (f : Stream) :
    Summable (launchRay f r) := by
  have cheap := (summable_pow_mul_geometric_of_norm_lt_one 2
    (r:=r) (by simpa [Real.norm_eq_abs,abs_of_nonneg zero])).mul_left (4:ℝ)
  have clock : Function.Injective (fun k : ℕ ↦ (2^k:ℕ)) :=
      (pow_right_strictMono₀ (by decide : (1:ℕ) < 2)).injective
  refine Summable.of_nonneg_of_le ?_ ?_ (cheap.comp_injective clock)
  · intro k
    unfold launchRay energy
    split <;> positivity
  · intro k
    change launchRay f r k ≤ 4 * ((↑(2^k:ℕ):ℝ)^2 * r^(2^k))
    rw [launchRay]
    split
    · have size : (width k:ℝ)=2*(↑(2^k:ℕ):ℝ) := by simp [width,pow_succ,mul_comm]
      have lim : (chord f k)^2 ≤ 1 := Real.sin_sq_le_one _
      rw [energy,mul_pow,size,mul_pow,←mul_assoc 4]
      refine mul_le_mul_of_nonneg_right ?_ (by positivity)
      nlinarith [mul_le_mul_of_nonneg_left lim (sq_nonneg (↑(2^k:ℕ):ℝ))]
    positivity

/-- Only one infinite response is required as arithmetic input. -/
def meter (f : Stream) (r : ℝ) := ∑' k, launchRay f r k

theorem rays_zero (f : Stream) (r : ℝ) (k : ℕ) (lo : 0 ≤ r) :
    0 ≤ launchRay f r k := by
  unfold launchRay energy
  split <;> positivity

theorem uncharged :
    ¬Summable (launchRay lower 1) ↔ globalSaving := by
  constructor
  · intro no K
    by_contra! none
    apply no
    apply summable_of_ne_finset_zero (s:=range (K+1))
    intro k notin
    rw [launchRay]
    split
    · rename_i deep
      have settled : scale (width k) ∣ readout lower k := by
        rw [launch_same _ deep]
        by_contra missing
        exact none k (by exact Nat.lt_of_succ_le (le_of_not_gt (mt mem_range.mpr notin))) deep ((exact_phase _ deep).mpr missing)
      rw [closed _ _ settled,zero_mul]
    rfl
  · intro law summable
    have less := (summable.tendsto_atTop_zero.eventually (gt_mem_nhds
      (by norm_num : (0:ℝ) < 4)))
    obtain ⟨base,old⟩ := eventually_atTop.1 less
    obtain ⟨k,high,deep,drop⟩ := law base
    have hit := priced k deep ((exact_phase _ deep).mp drop)
    have cancel := old k high.le
    rw [launchRay,if_pos deep,one_pow,mul_one] at cancel
    exact (not_lt_of_ge hit) cancel

/-- A positive one-sided comparison. Any finite partial sum passes to
the interior at points as close to the boundary as necessary. -/
theorem abel (f : Stream) :
    Tendsto (meter f) (𝓝[<] (1:ℝ)) atTop ↔ ¬ Summable (launchRay f 1) := by
  constructor
  · intro high small
    have clear : Summable (launchRay f 1) := small
    obtain ⟨r,⟨wide,pos⟩,fit⟩ := (((high.eventually
        (eventually_gt_atTop (meter f 1))).and
        ((eventually_gt_nhds (by norm_num : (0:ℝ) < 1)).filter_mono nhdsWithin_le_nhds)).and
        (eventually_mem_nhdsWithin)).exists
    have each (k : ℕ) : launchRay f r k ≤ launchRay f 1 k := by
      rw [launchRay,launchRay]
      split
      · unfold energy
        exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ pos.le fit.le _) (sq_nonneg _)
      exact le_rfl
    exact (not_lt_of_ge ((safe pos.le fit f).tsum_le_tsum each clear)) wide
  · intro no
    have grow := (not_summable_iff_tendsto_nat_atTop_of_nonneg
      (fun n ↦ rays_zero f 1 n (by norm_num))).mp no
    apply tendsto_atTop.2
    intro B
    obtain ⟨m,over⟩ := (grow.eventually (eventually_gt_atTop B)).exists
    have smooth : Continuous (fun r : ℝ ↦ ∑ i ∈ range m, launchRay f r i) := by
      apply continuous_finsetSum
      intro i _
      unfold launchRay
      split <;> fun_prop
    have eventuallyBig := (smooth.continuousAt (x:=1)).eventually
      (lt_mem_nhds over)
    filter_upwards [eventuallyBig.filter_mono nhdsWithin_le_nhds,
      (eventually_gt_nhds (by norm_num : (0:ℝ) < 1)).filter_mono nhdsWithin_le_nhds,
      self_mem_nhdsWithin] with r over lo hi
    exact le_trans over.le ((safe lo.le hi f).sum_le_tsum _
      (fun n _ ↦ rays_zero f r n lo.le))

theorem radial :
    Tendsto (meter lower) (𝓝[<] (1:ℝ)) atTop ↔
    ∃ x : Branch, ∃ χ : Observer, over x χ ∧
        χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
        χ (turnBy 2 (value jointAt)) = 1 := by
  rw [abel,uncharged,observer]

theorem zero_test (r : ℝ) : meter shadow r = 0 := by
  have empty : launchRay shadow r = fun _ ↦ 0 := by
    funext k
    rw [launchRay]
    split
    · rw [quiet _ (by assumption),zero_mul]
    rfl
  rw [meter,empty,tsum_zero]

/-- Relative exponent M in the very same dual variable. -/
def signal (f : Stream) (z : ℂ) (k : ℕ) : ℂ :=
  if 5 ≤ k then energy f k * z^(2^k) else 0

def disk (f : Stream) (z : ℂ) := ∑' k, signal f z k

theorem face (f : Stream) (z : ℂ) (k : ℕ) :
    ‖signal f z k‖ = launchRay f ‖z‖ k := by
  rw [signal,launchRay]
  split
  · rw [norm_mul,norm_pow,Complex.norm_real,Real.norm_eq_abs,
      abs_of_nonneg (by unfold energy;positivity)]
  exact norm_zero

theorem inside (f : Stream) (z : ℂ) (small : ‖z‖ < 1) :
    Summable (signal f z) := by
  apply Summable.of_norm
  simp only [face]
  exact safe (norm_nonneg z) small f

theorem along (r : ℝ) : disk lower r = (meter lower r : ℂ) := by
  rw [disk,meter,Complex.ofReal_tsum]
  apply tsum_congr
  intro i
  rw [signal,launchRay]
  split <;> simp

theorem rotated {k : ℕ} (z : ℂ) (d : ℕ) (clock : z ^ (2^d) = 1) (r : ℝ)
    (off : d ≤ k) : signal lower ((r:ℂ)*z) k = signal lower r k := by
  obtain ⟨i,eq⟩ := Nat.exists_eq_add_of_le off
  have unit : z ^ (2^k) = 1 := by rw [eq,pow_add,pow_mul,clock,one_pow]
  rw [signal,signal,mul_pow,unit,mul_one]

def capSum (f : Stream) (d : ℕ) : ℝ := ∑ k ∈ range d, energy f k

theorem near (z : ℂ) (d : ℕ) (clock : z ^ (2^d) = 1)
    (r : ℝ) (pos : 0 ≤ r) (lo : r < 1) :
    meter lower r ≤ ‖disk lower (r*z)‖ + 2*capSum lower d := by
  have root : ‖z‖ = 1 := Complex.norm_eq_one_of_pow_eq_one clock (by positivity)
  have real : ‖(r:ℂ)‖ = r := by simpa using abs_of_nonneg pos
  have small : ‖(r:ℂ)*z‖ = r := by rw [norm_mul,real,root,mul_one]
  have good := inside lower (r:ℂ) (by rwa [real])
  have other := inside lower (r*z) (by rwa [small])
  have tail : (fun m ↦ signal lower r (m+d)) = (fun m ↦ signal lower (r*z) (m+d)) :=
    funext fun m ↦ (rotated z d clock r (k:=m+d) (by omega)).symm
  have cap (a : ℂ) (unit : ‖a‖ ≤ 1) :
      ‖∑ k ∈ range d, signal lower a k‖ ≤ capSum lower d := by
    refine (norm_sum_le _ _).trans (sum_le_sum ?_)
    intro i _
    rw [face,launchRay]
    split
    · exact mul_le_of_le_one_right (sq_nonneg _)
        (pow_le_one₀ (norm_nonneg a) unit)
    exact sq_nonneg _
  have move : disk lower r = (∑ k ∈ range d, signal lower r k) +
      (disk lower (r*z) - ∑ k ∈ range d, signal lower (r*z) k) := by
    unfold disk
    rw [← good.sum_add_tsum_nat_add d,← other.sum_add_tsum_nat_add d,tail]
    rw [add_sub_cancel_left]
  have live := norm_add_le (∑ k ∈ range d, signal lower r k)
       (disk lower (r*z) - ∑ k ∈ range d, signal lower (r*z) k)
  rw [← move,along,Complex.norm_real,Real.norm_eq_abs] at live
  linarith [le_abs_self (meter lower r),cap r (by rw [real];exact lo.le),
    cap (r*z) (by rw [small];exact lo.le),
    norm_sub_le (disk lower (r*z)) (∑ k ∈ range d, signal lower (r*z) k)]

theorem every_clock (law : globalSaving) (z : ℂ) (d : ℕ)
    (clock : z ^ (2^d) = 1) :
    Tendsto (fun r : ℝ ↦ ‖disk lower (r*z)‖) (𝓝[<] (1:ℝ)) atTop := by
  have huge := (abel lower).mpr (uncharged.mpr law)
  apply tendsto_atTop.2
  intro B
  filter_upwards [huge.eventually (eventually_ge_atTop (B+2*capSum lower d)),
    (eventually_gt_nhds (by norm_num : (0:ℝ) < 1)).filter_mono nhdsWithin_le_nhds,
    self_mem_nhdsWithin] with r growth pos small
  linarith [near z d clock r pos.le small]

theorem finite_budget (off : ¬globalSaving) :
    ∃ C : ℝ, ∀ z : ℂ, ‖z‖ < 1 → ‖disk lower z‖ ≤ C := by
  have low := not_not.mp (mt uncharged.mp off)
  refine ⟨meter lower 1,?_⟩
  intro z near0
  apply (norm_tsum_le_tsum_norm (inside _ _ near0).norm).trans
  refine (inside lower z near0).norm.tsum_le_tsum ?_ low
  intro i
  rw [face,launchRay,launchRay]
  split
  · exact mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (norm_nonneg z) near0.le _) (sq_nonneg _)
  exact le_rfl

theorem approximate (u : ℂ) (unit : ‖u‖ = 1) (e : ℝ) (tiny : 0 < e) :
    ∃ z : ℂ, dist z u < e ∧ ∃ d : ℕ, z^(2^d) = 1 := by
  let a := (u.arg + 2*Real.pi)/(2*Real.pi)
  have good : 0 ≤ a := by
    apply div_nonneg _ (by positivity)
    linarith [Complex.neg_pi_lt_arg u,Real.pi_pos]
  let clock (k : ℕ) := ↑⌊a * (2:ℝ)^k⌋₊ / (2:ℝ)^k
  have trend : Tendsto clock atTop (𝓝 a) := by
    exact (tendsto_nat_floor_mul_div_atTop good).comp
      (tendsto_pow_atTop_atTop_of_one_lt (by norm_num : (1:ℝ) < 2))
  let point (t : ℝ) := Complex.exp ((t:ℂ)*(2*Real.pi*Complex.I))
  have base : point a = u := by
    have circle : Complex.exp ((u.arg:ℂ)*Complex.I) = u := by
      simpa [unit] using Complex.norm_mul_exp_arg_mul_I u
    have pin : (a:ℂ)*(2*Real.pi*Complex.I) =
        (u.arg:ℂ)*Complex.I + 2*Real.pi*Complex.I := by
      unfold a
      push_cast
      field_simp
    unfold point
    rw [pin,Complex.exp_add,Complex.exp_two_pi_mul_I,mul_one,circle]
  have C : Continuous point := by unfold point; fun_prop
  have arrive : Tendsto (point ∘ clock) atTop (𝓝 u) :=
    by simpa [base] using (C.continuousAt (x:=a)).tendsto.comp trend
  obtain ⟨d,fit⟩ := (arrive.eventually (Metric.ball_mem_nhds _ tiny)).exists
  refine ⟨point (clock d),fit,d,?_⟩
  unfold point clock
  rw [← Complex.exp_nat_mul]
  push_cast
  rw [← mul_assoc,mul_div_cancel₀ _ (by norm_num : (2:ℂ)^d ≠ 0),
      Complex.exp_nat_mul_two_pi_mul_I]

/-- Unbounded in the disk at every boundary address. In particular
a continuous continuation at even one point would imply silence. -/
def wall (f : Stream) : Prop :=
    ∀ u : ℂ, ‖u‖ = 1 → ∀ e : ℝ, 0 < e → ∀ C : ℝ, ∃ z : ℂ,
      ‖z‖ < 1 ∧ dist z u < e ∧ C < ‖disk f z‖

theorem whole_circle : wall lower ↔ globalSaving := by
  constructor
  · intro live
    by_contra fail
    obtain ⟨cap,bound⟩ := finite_budget fail
    obtain ⟨z,inside,_,loud⟩ := live 1 norm_one 1 one_pos cap
    exact not_lt_of_ge (bound z inside) loud
  · intro law u unit e tiny C
    obtain ⟨z,close,d,clock⟩ := approximate u unit e tiny
    have unitZ : ‖z‖ = 1 := Complex.norm_eq_one_of_pow_eq_one clock (by positivity)
    have smooth : Continuous (fun r : ℝ ↦ dist ((r:ℂ)*z) u) := by fun_prop
    have small := smooth.continuousAt (x:=1) |>.eventually (gt_mem_nhds (by simpa using close))
    have growth := every_clock law z d clock
    obtain ⟨r,⟨⟨improve,nearby⟩,right⟩,left⟩ :=
      ((((growth.eventually (eventually_gt_atTop C)).and
        (small.filter_mono nhdsWithin_le_nhds)).and
        (eventually_mem_nhdsWithin)).and
        ((eventually_gt_nhds (by norm_num : (0:ℝ) < 1)).filter_mono nhdsWithin_le_nhds)).exists
    refine ⟨(r:ℂ)*z,?_,nearby,improve⟩
    rw [norm_mul,Complex.norm_real,Real.norm_eq_abs,abs_of_pos left,unitZ,mul_one]
    exact right

theorem boundary_receiver :
    wall lower ↔ ∃ x : Branch, ∃ χ : Observer, over x χ ∧
       χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
       χ (turnBy 2 (value jointAt)) = 1 := by
  rw [whole_circle,observer]

/-- The unscaled response before taking the second difference.
Only unit frequencies of the unary first order are observed. -/
def plain (f : Stream) (r : ℝ) (k : ℕ) :=
    if 5 ≤ k then (chord f k)^2 * r^(2^k) else 0

def curve (f : Stream) (r : ℝ) : ℝ := ∑' k, plain f r k

def lever (r : ℝ) (k : ℕ) := ∑ i ∈ range (2^k), r^i

def bend (f : Stream) (r : ℝ) (k : ℕ) :=
    4 * plain f r k * (lever r k)^2

def stress (f : Stream) (r : ℝ) : ℝ :=
    4 * (curve f r - 2*curve f (r^2) + curve f (r^3)) / (1-r)^2

theorem bounded_read (f : Stream) {r : ℝ} (lo : 0 ≤ r) (hi : r < 1) :
    Summable (plain f r) := by
  have rows := (summable_geometric_of_lt_one lo hi)
  have subset := (pow_right_strictMono₀ (by decide : (1:ℕ)<2)).injective
  refine Summable.of_nonneg_of_le ?_ ?_ (rows.comp_injective subset)
  · intro i
    unfold plain
    split <;> positivity
  · intro k
    change plain f r k ≤ r ^ (2^k)
    rw [plain]
    split
    · exact mul_le_of_le_one_left (by positivity) (Real.sin_sq_le_one _)
    positivity

theorem finite_lever (r : ℝ) (lo : 0 ≤ r) (hi : r ≤ 1) (k : ℕ) :
    0 ≤ lever r k ∧ lever r k ≤ (↑(2^k:ℕ):ℝ) := by
  constructor
  · unfold lever
    positivity
  simpa [lever] using (sum_le_sum (s:=range (2^k)) (fun i _ ↦ pow_le_one₀ lo hi (n:=i)))

theorem small_bend (f : Stream) {r : ℝ} (lo : 0 ≤ r) (hi : r ≤ 1) (k : ℕ) :
    0 ≤ bend f r k ∧ bend f r k ≤ launchRay f r k := by
  have ⟨nonneg,bound⟩ := finite_lever r lo hi k
  rw [bend,plain,launchRay]
  split
  · have scaled : (width k:ℝ)=2*(↑(2^k:ℕ):ℝ) := by simp [width,pow_succ,mul_comm]
    constructor
    · positivity
    rw [energy,scaled]
    calc
      _ ≤ 4*((chord f k)^2*r^2^k) * (↑(2^k:ℕ):ℝ)^2 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ nonneg bound _) (by positivity)
      _ = _ := by ring
  simp

theorem difference (f : Stream) (r : ℝ) (lo : 0 ≤ r) (hi : r < 1) :
    stress f r = ∑' k, bend f r k := by
  let A := (bounded_read f lo hi).hasSum
  let B := (bounded_read f (pow_nonneg lo 2) (pow_lt_one₀ lo hi (by decide : (2:ℕ) ≠ 0))).hasSum
  let C := (bounded_read f (pow_nonneg lo 3) (pow_lt_one₀ lo hi (by decide : (3:ℕ) ≠ 0))).hasSum
  have all := (((A.sub (B.mul_left 2)).add C).mul_left 4).div_const ((1-r)^2)
  symm
  suffices rowwise : ∀ i : ℕ, bend f r i =
      4 * (plain f r i - 2*plain f (r^2) i + plain f (r^3) i) / (1-r)^2 by
    exact (all.congr_fun rowwise).tsum_eq
  intro i
  apply (eq_div_iff (by positivity : (1-r)^2 ≠ 0)).mpr
  have leverValue : lever r i * (1-r) = 1 - r^(2^i) := by
    rw [lever]
    have geo := geom_sum_mul r (2^i)
    linear_combination -geo
  rw [bend,mul_assoc,← mul_pow,leverValue,plain,plain,plain]
  split
  · rw [pow_right_comm r 2,pow_right_comm r 3]
    ring
  ring

theorem restored (f : Stream) (k : ℕ) :
    bend f 1 k = launchRay f 1 k := by
  rw [bend,lever,plain,launchRay]
  split
  · have scaled : (width k:ℝ)=2*(↑(2^k:ℕ):ℝ) := by simp [width,pow_succ,mul_comm]
    simp only [one_pow,sum_const,card_range,nsmul_eq_mul,mul_one,energy,scaled]
    push_cast
    ring
  simp

theorem fixed_lens : Tendsto (stress lower) (𝓝[<] (1:ℝ)) atTop ↔ globalSaving := by
  constructor
  · intro loud
    apply uncharged.mp
    apply (abel lower).mp
    apply tendsto_atTop.2
    intro B
    filter_upwards [loud.eventually (eventually_ge_atTop B),
      (eventually_gt_nhds (by norm_num : (0:ℝ)<1)).filter_mono nhdsWithin_le_nhds,
      self_mem_nhdsWithin] with r burst lo hi
    have fin := safe lo.le hi lower
    have active := Summable.of_nonneg_of_le (fun k ↦ (small_bend lower lo.le hi.le k).1)
      (fun k ↦ (small_bend lower lo.le hi.le k).2) fin
    rw [difference lower r lo.le hi] at burst
    exact burst.trans (active.tsum_le_tsum (fun k ↦ (small_bend _ lo.le hi.le k).2) fin)
  · intro law
    have grow := (not_summable_iff_tendsto_nat_atTop_of_nonneg
      (fun n ↦ rays_zero lower 1 n (by norm_num))).mp (uncharged.mpr law)
    apply tendsto_atTop.2
    intro B
    obtain ⟨m,over⟩ := (grow.eventually (eventually_gt_atTop B)).exists
    have smooth : Continuous (fun r : ℝ ↦ ∑ i ∈ range m, bend lower r i) := by
      apply continuous_finsetSum
      intro i _
      unfold bend plain lever
      split <;> fun_prop
    simp only [← restored] at over
    have big := (smooth.continuousAt (x:=1)).eventually (lt_mem_nhds over)
    filter_upwards [big.filter_mono nhdsWithin_le_nhds,
      (eventually_gt_nhds (by norm_num : (0:ℝ)<1)).filter_mono nhdsWithin_le_nhds,
      self_mem_nhdsWithin] with r burst lo hi
    have active := Summable.of_nonneg_of_le (fun k ↦ (small_bend lower lo.le hi.le k).1)
      (fun k ↦ (small_bend lower lo.le hi.le k).2) (safe lo.le hi lower)
    rw [difference _ r lo.le hi]
    exact burst.le.trans (active.sum_le_tsum _ (fun n _ ↦ (small_bend _ lo.le hi.le n).1))

theorem direct_turn :
    Tendsto (stress lower) (𝓝[<] (1:ℝ)) atTop ↔ ∃ x : Branch, ∃ χ : Observer, over x χ ∧
       χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
       χ (turnBy 2 (value jointAt)) = 1 := by
  rw [fixed_lens,observer]

end
end Core.RadialGate