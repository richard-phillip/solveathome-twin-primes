import Core.LaunchPrice

/-!
# A signed comparison on the input and its own internal turn

Both readings use the same origin and carry at every launch. Physical
height is registered before deleting any inactive label.
-/
namespace Core.ArmPrice

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset
open scoped Real

open Core.TerminalBand Core.SharedIndex Core.RadialGate

open Core.FixedSignal

open Core.ReceiverLift

open Core.PhaseSlice Core.OffsetJet Core.RayIsolation

noncomputable section

open Core.LaunchPrice Core.MarkedWinding

/-- One guard for the entire frontier, charged only once. -/
def envelope (k : ℕ) := Nat.centralBinom (2^k)
def reserve (n : ℕ) := ∏ i ∈ range n, envelope (7+i)
def purse (n : ℕ) := (placeSize n + 1) * reserve n

theorem guarantee (n : ℕ) :
    2^n * purse n ≤ 4^(placeSize n) := by
  have carry (m : ℕ) : 2^m * (placeSize m+1) ≤ 256 * 16^m := by
    induction m with
    | zero => decide
    | succ i ih =>
      rw [half,pow_succ,pow_succ]
      calc
        _ ≤ 16 * (2 ^ i * (placeSize i + 1)) := by
          have z := Nat.mul_le_mul_left (2^i) (show 2*(2*placeSize i+1) ≤ 16*(placeSize i+1) by omega)
          rw [mul_assoc,mul_left_comm 16]
          exact z
        _ ≤ _ := by rw [mul_comm (16^i) 16,mul_left_comm 256];exact Nat.mul_le_mul_left _ ih
  have balance : 256 * 16^n * reserve n ≤ 4^(placeSize n) := by
    unfold reserve
    induction n with
    | zero => simp only [prod_range_zero,mul_one,pow_zero];decide +kernel
    | succ i before =>
      rw [prod_range_succ,pow_succ,←mul_assoc (256:ℕ),half,show 2*placeSize i=placeSize i+placeSize i by omega,pow_add]
      have account := cap (placeSize i) (Nat.pow_le_pow_right (by decide : 0 < 2) (by omega : 7 ≤ 7+i))
      exact (show _ ≤ _ from by
        rw [mul_mul_mul_comm (256 * 16^i) 16 _ (envelope (7+i))]
        exact Nat.mul_le_mul before account)
  rw [purse,←mul_assoc]
  exact (Nat.mul_le_mul_right _ (carry n)).trans balance

theorem primitive (f : Stream) (k z : ℕ) (deep : 5 ≤ k) :
    scale (width k) ∣ z * readout f k ↔ price f (width k) k ∣ z := by
  have cap (i : ℕ) (small : i ≤ 2) :
      i+2 ∣ z*weight k 1 i * charge f i := by
    rw [mul_assoc,clear_head f k i deep small,mul_zero]
    exact dvd_zero _
  have data : z*readout f k = test f (width k) (fun n ↦ z*weight k 1 n) := by
    unfold readout test
    rw [mul_sum]
    exact sum_congr rfl (fun i _ ↦ by ring)
  rw [data,scale,scalar _ _ _ cap,product_test]
  constructor
  · intro ready n within
    obtain ⟨entry,late,angled,live⟩ := mem_filter.mp within
    have fwd := ready n (mem_range.mp entry) late live
    have resist := (proper_frame f k 1 n (by omega) late live).mpr (by simpa)
    exact ((prime_row _ _ _ _ within).dvd_mul.mp fwd).resolve_right resist
  intro law n inside late live
  by_cases high : 2^k ≤ n+2
  · exact dvd_mul_of_dvd_left (law n (mem_filter.mpr ⟨mem_range.mpr inside,late,high,live⟩)) _
  simp [weight,Nat.div_eq_of_lt (by omega : n+2 < 2^k)]

theorem exactDue (f : Stream) (k : ℕ) (deep : 5 ≤ k) :
    ∃ n : ℕ, (price f (width k) k:ℝ) * angle f k = n := by
  let L := scale (width k)
  let A := readout f k
  have live := (primitive f k (price f (width k) k) deep).mpr (dvd_refl _)
  have cut : L ∣ price f (width k) k * (A % L) := by
    have tag : price f (width k) k * (A%L) + price f (width k) k * (L*(A/L)) = price f (width k) k*A := by
      rw [←mul_add,Nat.mod_add_div]
    change L ∣ price f (width k) k * A at live
    rw [← tag] at live
    exact (Nat.dvd_add_left (dvd_mul_of_dvd_right (dvd_mul_right _ _) _)).mp live
  obtain ⟨n,e⟩ := cut
  refine ⟨n,?_⟩
  have clear : 0 < (L:ℝ) := by exact_mod_cast Nat.factorial_pos (width k+1)
  rw [angle,←mul_div_assoc,div_eq_iff clear.ne',mul_comm (n:ℝ)]
  exact_mod_cast e


theorem payBand (p M : ℕ) (prime : p.Prime) (lo : M < p) (hi : p ≤ M+M) :
    p ∣ Nat.centralBinom M := by
  rw [Nat.centralBinom_eq_two_mul_choose,two_mul]
  have large := Nat.dvd_factorial prime.pos (by omega : p ≤ M+M)
  have small (t : ℕ) (lower : t < p) : ¬p ∣ Nat.factorial t := by
    induction t with
    | zero => exact prime.not_dvd_one
    | succ i ih =>
      rw [Nat.factorial_succ,prime.dvd_mul]
      exact not_or.mpr ⟨Nat.not_dvd_of_pos_of_lt (by omega) lower,ih (by omega)⟩
  rw [← Nat.add_choose_mul_factorial_mul_factorial,prime.dvd_mul,prime.dvd_mul] at large
  exact (large.resolve_right (small _ lo)).resolve_right (small _ lo)

theorem cover (f : Stream) (i n : ℕ) (prior : i < n) :
    price f (width (7+i)) (7+i) ∣ purse n := by
  induction n with
  | zero => omega
  | succ m ih =>
    rw [purse,reserve,prod_range_succ,half]
    by_cases early : i < m
    · have old := ih early
      rw [purse,reserve] at old
      have step : placeSize m+1 ∣ envelope (7+m) := by
        exact Nat.succ_dvd_centralBinom _
      have pair : (placeSize m+1)*(∏ i ∈ range m, envelope (7+i)) ∣
          (∏ i ∈ range m, envelope (7+i))*envelope (7+m) := by
        rw [mul_comm]
        exact Nat.mul_dvd_mul_left _ step
      exact dvd_mul_of_dvd_right (old.trans pair) _
    have same : i=m := by omega
    subst i
    rw [product_test]
    intro a ha
    have prime := prime_row _ _ _ _ ha
    obtain ⟨within,_,high,_⟩ := mem_filter.mp ha
    have under := mem_range.mp within
    rw [nativeWidth] at under
    change placeSize m ≤ a+2 at high
    by_cases guard : a+2 = 2*placeSize m+1
    · rw [guard];exact dvd_mul_right _ _
    have strict : placeSize m < a+2 := by
      by_contra! back
      have on : 2 ∣ a+2 := by
        rw [le_antisymm back high,placeSize]
        exact dvd_pow_self _ (by omega)
      have eq := (Nat.prime_dvd_prime_iff_eq Nat.prime_two prime).mp on
      have := (frame (7+m) (by omega)).1
      unfold placeSize at *
      omega
    have hit : a+2 ∣ envelope (7+m) := payBand _ _ prime strict (by omega : a+2 ≤ placeSize m + placeSize m)
    exact dvd_mul_of_dvd_right (dvd_mul_of_dvd_right hit _) _

def component (f : Stream) (B i : ℕ) : ℝ := angle f (7+i) / receipt B i

def scaleBill (B n : ℕ) := B^placeSize n * purse n

theorem shared_register (f : Stream) (B n : ℕ) (positive : 0 < B) :
    ∃ t : ℕ, (scaleBill B n:ℝ) * ∑ i ∈ range n, component f B i = t := by
  unfold scaleBill
  rw [Finset.mul_sum]
  have clear (i : ℕ) (hit : i ∈ range n) : ∃ y : ℕ,
      ((B^placeSize n*purse n:ℕ):ℝ) * component f B i = y := by
    obtain ⟨m,phase⟩ := exactDue f (7+i) (by omega)
    obtain ⟨a,clock⟩ := cover f i n (mem_range.mp hit)
    have monotone : placeSize (i+1) ≤ placeSize n :=
      Nat.pow_le_pow_right (by decide) (Nat.add_le_add_left (mem_range.mp hit) 7)
    obtain ⟨r,eq⟩ := pow_dvd_pow B monotone
    have pos : (B:ℝ)^(placeSize (i+1)) ≠ 0 := by positivity
    refine ⟨r*a*m,?_⟩
    rw [clock,eq,component,receipt]
    push_cast at *
    rw [←phase]
    field_simp
  choose row paid using clear
  refine ⟨∑ i ∈ range n, if h : i ∈ range n then row _ h else 0,?_⟩
  rw [Nat.cast_sum]
  exact sum_congr rfl (fun i h ↦ by rw [dif_pos h];exact paid _ h)

def listen (f : Stream) (B : ℕ) := ∑' i, component f B i

def headCost (f : Stream) (B n : ℕ) := ∑ i ∈ range n, component f B i

theorem positiveEntry (f : Stream) (B i : ℕ) : 0 ≤ component f B i := div_nonneg (bounds _ _).1 (by positivity)

theorem dominates (f : Stream) (B n i : ℕ) (base : 2 ≤ B) :
    component f B (i+n) ≤ ((receipt B n:ℝ)⁻¹ * ((1:ℝ)/2)^i) := by
  have pos : 0 < B := by omega
  have allowance : 0 < (receipt B (i+n) : ℝ) := by unfold receipt; positivity
  have floor : 0 < (receipt B n : ℝ) := by unfold receipt; positivity
  have price : (receipt B n:ℝ)*2^i ≤ receipt B (i+n) := by
    exact_mod_cast incrementCost B n i base
  unfold component
  rw [one_div,inv_pow,←mul_inv]
  apply le_trans (div_le_div_of_nonneg_right (bounds _ _).2.le allowance.le)
  rw [← one_div ((receipt B n:ℝ)*2^i)]
  exact one_div_le_one_div_of_le (by positivity) price

theorem converges (f : Stream) (B : ℕ) (base : 2 ≤ B) :
    Summable (component f B) := by
  have check := summable_geometric_two.mul_left ((receipt B 0 : ℝ)⁻¹)
  exact Summable.of_nonneg_of_le (positiveEntry f B) (fun i ↦ by simpa using dominates f B 0 i base) check

theorem stillDue (f : Stream) (B n : ℕ) (base : 2 ≤ B) :
    0 ≤ listen f B - headCost f B n ∧
      listen f B - headCost f B n ≤ 2 / (receipt B n : ℝ) := by
  have tail : listen f B - headCost f B n = ∑' i, component f B (i+n) := by
    rw [listen,headCost,sub_eq_iff_eq_add']
    exact ((converges f B base).sum_add_tsum_nat_add n).symm
  rw [tail]
  have pay : Summable (fun i ↦ component f B (i+n)) := (summable_nat_add_iff _).mpr (converges f _ base)
  refine ⟨tsum_nonneg (fun _ ↦ positiveEntry f _ _),?_⟩
  have two : (∑' i : ℕ, ((1:ℝ)/2)^i) = 2 := by
    rw [tsum_geometric_of_lt_one (by norm_num) (by norm_num)]
    norm_num
  have fort := summable_geometric_two.mul_left (receipt B n:ℝ)⁻¹
  refine le_trans (pay.tsum_le_tsum (dominates f _ _ · base) fort) ?_
  rw [tsum_mul_left,two,div_eq_mul_inv,mul_comm]

theorem signedSaving (B n : ℕ) (base : 4 ≤ B) :
    2^n * scaleBill B n ≤ receipt B n := by
  have prior : 2^n * purse n ≤ B^(placeSize n) :=
    (guarantee n).trans (Nat.pow_le_pow_left base _)
  rw [scaleBill,receipt,half,show 2*placeSize n=placeSize n+placeSize n by omega,
      pow_add,mul_left_comm]
  exact Nat.mul_le_mul_left _ prior

theorem positiveBill (B n : ℕ) (base : 4 ≤ B) : 0 < scaleBill B n := by
  have pos : 0 < B := by omega
  have cap : 0 < reserve n :=
    Finset.prod_pos (fun _ _ ↦ Nat.centralBinom_pos _)
  unfold scaleBill purse
  positivity

theorem narrow (f : Stream) (B n : ℕ) (base : 4 ≤ B) (a : ℤ)
    (late : 4*a.natAbs < 2^n) :
    |(scaleBill B n:ℝ) * ((a:ℝ) * (listen f B - headCost f B n))| < 1/2 := by
  have pos : 0 < B := by omega
  have allowance := positiveBill B n base
  have price : 4*a.natAbs*scaleBill B n < receipt B n :=
    (Nat.mul_lt_mul_of_pos_right late allowance).trans_le (signedSaving B n base)
  have priceR : 4*|(a:ℝ)| * scaleBill B n < receipt B n := by
    have norm : |(a:ℝ)| = a.natAbs := by simp
    rw [norm]
    exact_mod_cast price
  have high : 0 < (receipt B n:ℝ) := by unfold receipt;positivity
  have balance := stillDue f B n (by omega)
  rw [abs_mul,abs_mul,abs_of_nonneg balance.1,abs_of_nonneg (by positivity : 0 ≤ (scaleBill B n:ℝ))]
  have rent := mul_le_mul_of_nonneg_left balance.2
    (show 0 ≤ (scaleBill B n:ℝ) * |(a:ℝ)| by positivity)
  rw [←mul_assoc]
  refine rent.trans_lt ?_
  rw [←mul_div_assoc,div_lt_iff₀ high]
  linarith

/-- A signed cancellation in the tail is permitted. Every sufficiently
late truncation must then share the exact same integer value. -/
theorem jointFloor (f g : Stream) (B n : ℕ) (base : 4 ≤ B) (a b z : ℤ)
    (early : 4*a.natAbs < 2^n) (other : 4*b.natAbs < 2^n)
    (eq : (a:ℝ) * listen f B + b * listen g B = z) :
    (a:ℝ) * headCost f B n + b * headCost g B n = z := by
  have pos : 0 < B := by omega
  have allowance := positiveBill B n base
  obtain ⟨u,h⟩ := shared_register f B n pos
  obtain ⟨v,g0⟩ := shared_register g B n pos
  let delta : ℤ := z * scaleBill B n - (a*u + b*v)
  have transfer : (delta:ℝ) = (scaleBill B n:ℝ) * (a*(listen f B - headCost f B n)) +
      scaleBill B n * (b*(listen g B - headCost g B n)) := by
    unfold delta
    push_cast
    rw [←eq,←h,←g0,headCost,headCost]
    ring
  have under : |(delta:ℝ)| < 1 := by
    rw [transfer]
    refine (abs_add_le _ _).trans_lt ?_
    linarith [narrow f B n base a early,narrow g B n base b other]
  have closed : delta=0 := by
    have whole : |delta| < 1 := by exact_mod_cast under
    have non := abs_lt.mp whole
    omega
  have cross : (scaleBill B n:ℝ) * ((z:ℝ) - (a * headCost f B n + b * headCost g B n)) =
      delta := by
    rw [transfer,←eq]
    ring
  rw [closed,Int.cast_zero] at cross
  exact (sub_eq_zero.mp ((mul_eq_zero.mp cross).resolve_left (by positivity))).symm

theorem sameCharge (f g : Stream) (B n : ℕ) (base : 4 ≤ B) (a b z : ℤ)
    (early : 4*a.natAbs < 2^n) (other : 4*b.natAbs < 2^n)
    (eq : (a:ℝ) * listen f B + b * listen g B = z) :
    (a:ℝ) * angle f (7+n) + b * angle g (7+n) = 0 := by
  have pos : 0 < B := by omega
  have start := jointFloor f g B n base a b z early other eq
  have after := jointFloor f g B (n+1) base a b z
    (early.trans_le (Nat.pow_le_pow_right (by decide) (by omega)))
    (other.trans_le (Nat.pow_le_pow_right (by decide) (by omega))) eq
  rw [headCost,headCost] at start
  rw [headCost,headCost,sum_range_succ,sum_range_succ,component,component] at after
  have zero : ((a:ℝ)*angle f (7+n)+b*angle g (7+n)) / receipt B n = 0 := by
    rw [add_div,mul_div_assoc,mul_div_assoc]
    linarith
  exact (div_eq_zero_iff.mp zero).resolve_right (by unfold receipt;positivity)

/-- Replaying the backward locks, now at the physical end of the same
carried row, forces a prime in the translated price. It cannot occur
in the original price at this launch. -/
theorem endOnly (f : Stream)
    (resonates : ∀ d ≥ 7, f (selected d) = 1)
    (vacant : ∀ n ≥ 6, lower n = 0 → f n = 0) (A N : ℕ) :
    ∃ i ≥ N, ∃ q > A, q.Prime ∧
      q ∣ price (ahead 2 f) (width (7+i)) (7+i) ∧ ¬ q ∣ price f (width (7+i)) (7+i) := by
  have scalePos : 0 < (2:ℕ)^(7+N) := by positivity
  let d := 2^(7+N) + A + 16
  have safeD : 7 ≤ d := by unfold d;omega
  let q := selected d
  let k := stamp q
  let n := q-2
  obtain ⟨late,prime,label,_,_,_⟩ := chosen d
  change d+3 < q at late
  change Nat.Prime q at prime
  have on : n+2=q := by omega
  have far : 7+N ≤ k := Nat.le_log_of_pow_le (by decide) (by unfold d at late; omega)
  have depth : 7 ≤ k := by omega
  obtain ⟨lo,top⟩ := (band_at q k (by omega)).mp rfl
  have within : n < width k := by rw [(frame _ (by omega : 5 ≤ k)).2];omega
  have active : (ahead 2 f) n = 1 := by
    rw [ahead,on]
    exact resonates d (by unfold d;omega)
  have absent : f n = 0 := by
    apply vacant n (by omega)
    rw [lower_calibration _ (by omega)]
    have seam : 3 ∣ n := by
      have three : 3 ∣ q+1 := by
        have giant := (chosen d).2.2.2.2.2
        have hit : 3 ∣ oddBank d := by
          exact Finset.dvd_prod_of_mem (fun i ↦ 2*i+1) (show 1 ∈ range (d+1) from mem_range.mpr (by unfold d;omega))
        exact (dvd_mul_of_dvd_right hit _).trans giant
      omega
    have off : ¬n.Prime := by
      intro primeN
      have := (Nat.prime_dvd_prime_iff_eq Nat.prime_three primeN).mp seam
      omega
    simp [speaker,off]
  have raised : witness (ahead 2 f) n := by
    rw [physical _ _ (by omega),active,one_mul,on]
    simp [speaker,prime]
  have slot : n ∈ unpaid (ahead 2 f) (width k) k :=
    mem_filter.mpr ⟨mem_range.mpr within,by omega,by omega,raised⟩
  refine ⟨k-7,by omega,q,by omega,prime,?_⟩
  rw [Nat.add_sub_cancel' depth]
  refine ⟨by rw [←on];exact (product_test _ _ _ _).mp (dvd_refl _) n slot,?_⟩
  intro clash
  rw [price] at clash
  obtain ⟨j,unpaidRow,shares⟩ := (prime.prime.dvd_finsetProd_iff _).mp clash
  have ident := (Nat.prime_dvd_prime_iff_eq prime (prime_row _ _ _ _ unpaidRow)).mp shares
  have place : j=n := by omega
  subst j
  obtain ⟨_,old,_,resists⟩ := mem_filter.mp unpaidRow
  have live := (physical f n old).mp resists
  simp [absent] at live

theorem reduce (f g : Stream) (k : ℕ) (deep : 5 ≤ k)
    (a b : ℤ) (relation : (a:ℝ)*angle f k + b*angle g k=0) :
    price f (width k) k ∣ a.natAbs * price g (width k) k := by
  let L := scale (width k)
  let H := readout f k
  let D := price g (width k) k
  have positive : 0 < (L:ℝ) := by exact_mod_cast Nat.factorial_pos (width k+1)
  obtain ⟨j,payment⟩ := exactDue g k deep
  have balance : (a:ℝ) * D * (H%L:ℕ) = (-b:ℝ)*j*L := by
    rw [←payment]
    change (a:ℝ) * D * (H%L:ℕ) = -↑b*(D * angle g k)*L
    have div : angle f k * L = (H%L:ℕ) := div_mul_cancel₀ _ positive.ne'
    rw [←div]
    linear_combination (D:ℝ) * L * relation
  have cash : a * (D:ℤ) * ((H%L:ℕ):ℤ) = (-b:ℤ)*j*L := by
    apply (Int.cast_injective (α:=ℝ))
    push_cast
    exact balance
  have settled : (L:ℤ) ∣ a * (D:ℤ) * ((H%L:ℕ):ℤ) := by
    rw [cash]
    exact dvd_mul_left _ _
  have due := Int.natAbs_dvd_natAbs.mpr settled
  simp only [Int.natAbs_mul,Int.natAbs_natCast] at due
  apply (primitive _ _ _ deep).mp
  change L ∣ a.natAbs * D * H
  have late : L ∣ a.natAbs * D * (H%L) + a.natAbs * D * (L*(H/L)) :=
    dvd_add due (dvd_mul_of_dvd_right (dvd_mul_right _ _) _)
  rw [←mul_add,Nat.mod_add_div] at late
  exact late

theorem obstruction (f : Stream) (resonates : ∀ d ≥ 7, f (selected d)=1)
    (vacant : ∀ n ≥ 6, lower n = 0 → f n = 0) (B : ℕ) (base : 4 ≤ B) (a b z : ℤ)
    (eq : (a:ℝ)*listen (ahead 2 f) B + b*listen f B = z) : a=0 := by
  let N := 4*a.natAbs + 4*b.natAbs + 1
  obtain ⟨i,late,q,large,prime,newer,old⟩ := endOnly f resonates vacant a.natAbs N
  have height : N < 2^i := (Nat.lt_two_pow_self (n:=N)).trans_le
    (Nat.pow_le_pow_right (by decide) late)
  have lit := sameCharge (ahead 2 f) f B i base a b z
    (by unfold N at height;omega) (by unfold N at height;omega) eq
  have pays := reduce _ _ _ (by omega) _ _ lit
  have factor := (prime.dvd_mul.mp (newer.trans pays)).resolve_right old
  by_contra nz
  exact (Nat.not_dvd_of_pos_of_lt (Int.natAbs_pos.mpr nz) large) factor

theorem carryIsNative :
    forward 2 (value lower) = value (ahead 2 lower) ∧
    turnBy 2 (value jointAt) = turnBy 2 (value lower) * value lower :=
  ⟨rfl,lamp⟩

theorem backwardPrice (B : ℕ) (base : 4 ≤ B) (a b z : ℤ)
    (eq : (a:ℝ) * listen (ahead 2 lower) B + b * Core.LaunchPrice.reading B = z) :
    a = 0 := by
  apply obstruction lower _ _ B base a b z eq
  · intro d high
    have past := (chosen d).1
    rw [lower_calibration _ (by omega)]
    simp [speaker,(chosen d).2.1]
  · exact fun _ _ yes ↦ yes

theorem erased_launch (d : ℕ) (late : 7 ≤ d) : Core.CommonMinor.erase lower (selected d) = 1 := by
  obtain ⟨old,prime,_,_,rejected,_⟩ := chosen d
  have tail : speaker (selected d+2)=0 := by
    simpa [sample,Core.RayIsolation.mark, Nat.add_comm] using rejected
  simp [Core.CommonMinor.erase,lower_calibration _ (show 6 ≤ selected d by omega),
    lower_calibration _ (show 6 ≤ selected d+2 by omega),speaker,prime,
    show ¬ Nat.Prime (selected d+2) from by
      intro on; simp [speaker,on] at tail]

theorem erased_readout (k : ℕ) (deep : 5 ≤ k) :
    angle (Core.CommonMinor.erase lower) k = 0 := by
  have old := (frame k deep).1
  have same : readout (Core.CommonMinor.erase lower) k = readout shadow k := by
    unfold readout test
    apply sum_congr rfl
    intro i _
    by_cases high : 6 ≤ i
    · have equal : Core.CommonMinor.erase lower i = shadow i := by
        unfold shadow Core.CommonMinor.erase
        rw [lower_calibration _ high,lower_calibration _ (show 6 ≤ i+2 by omega)]
      rw [charge,charge,equal]
    simp [weight,Nat.div_eq_of_lt (by omega : i+2 < 2^k)]
  rw [angle,same]
  exact control_phase k deep

theorem erased_register (B : ℕ) : listen (Core.CommonMinor.erase lower) B = 0 := by
  rw [listen]
  have each : component (Core.CommonMinor.erase lower) B = 0 := by
    funext i
    rw [component,erased_readout (7+i) (by omega),zero_div]
    rfl
  simp [each]

theorem erased_test (B : ℕ) (base : 4 ≤ B) (a b z : ℤ)
    (eq : (a:ℝ) * listen (ahead 2 (Core.CommonMinor.erase lower)) B + b * listen (Core.CommonMinor.erase lower) B = z) :
    a = 0 :=
  obstruction _ erased_launch (fun n _ lost ↦ by simp [Core.CommonMinor.erase,lost]) B base a b z eq

theorem signedCriterion (B : ℕ) (base : 4 ≤ B) :
    (∀ a b z : ℤ, (a:ℝ)*listen (ahead 2 lower) B + b*Core.LaunchPrice.reading B = z →
      a = 0 ∧ b = 0) ↔
    ∃ x : Branch, ∃ χ : Observer, over x χ ∧
      χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
      χ (turnBy 2 (value jointAt)) = 1 := by
  rw [←read_character (B:=B) (by omega)]
  constructor
  · rintro independent ⟨x,cost⟩
    have bond := (independent 0 x.den x.num (by
      change (x:ℝ)=Core.LaunchPrice.reading B at cost
      rw [←cost,Int.cast_zero,zero_mul,zero_add,Int.cast_natCast,Rat.cast_def,mul_comm,
        div_mul_cancel₀ _ (by exact_mod_cast x.den_ne_zero)])).2
    exact x.den_ne_zero (by exact_mod_cast bond)
  intro miss a b z eq
  have old := backwardPrice B base a b z eq
  refine ⟨old,?_⟩
  by_contra fresh
  rw [old,Int.cast_zero,zero_mul,zero_add] at eq
  refine miss ⟨(z:ℚ)/b,?_⟩
  push_cast
  rw [div_eq_iff (by exact_mod_cast fresh : (b:ℝ) ≠ 0),mul_comm]
  exact eq.symm

/-- Absolute signed nonrationality holds also on the muted control.
Only the coefficient of the internal unary calibration needs to be
nonzero for this statement. -/
theorem signedTest (f : Stream) (resonates : ∀ d ≥ 7, f (selected d)=1)
    (vacant : ∀ n ≥ 6, lower n = 0 → f n = 0) (B : ℕ) (base : 4 ≤ B)
    (a b : ℤ) (essential : a≠0) :
    (a:ℝ)*listen (ahead 2 f) B + b*listen f B ∉ Set.range (fun x : ℚ ↦ (x:ℝ)) := by
  rintro ⟨x,eq⟩
  have paid : ((x.den:ℤ)*a:ℤ) = 0 := by
    apply obstruction f resonates vacant B base _ ((x.den:ℤ)*b) x.num
    have account : (x:ℝ) * x.den = x.num := by
      rw [Rat.cast_def,div_mul_cancel₀ _ (by exact_mod_cast x.den_ne_zero)]
    change (x:ℝ) = _ at eq
    rw [eq] at account
    push_cast
    linear_combination account
  exact essential ((mul_eq_zero.mp paid).resolve_left (by exact_mod_cast x.den_ne_zero))

theorem originalTest (B : ℕ) (base : 4 ≤ B) (a b : ℤ) (essential : a≠0) :
    (a:ℝ)*listen (ahead 2 lower) B + b*Core.LaunchPrice.reading B ∉
      Set.range (fun x : ℚ ↦ (x:ℝ)) := by
  apply signedTest lower _ (fun _ _ h ↦ h) B base a b essential
  intro d high
  have past := (chosen d).1
  rw [lower_calibration _ (by omega)]
  simp [speaker,(chosen d).2.1]

theorem deletionResponse (B : ℕ) (base : 4 ≤ B) (a b : ℤ) (essential : a≠0) :
    (a:ℝ)*listen (ahead 2 (Core.CommonMinor.erase lower)) B +
      b*listen (Core.CommonMinor.erase lower) B ∉ Set.range (fun x : ℚ ↦ (x:ℝ)) :=
  signedTest _ erased_launch (fun n _ lost ↦ by simp [Core.CommonMinor.erase,lost])
    B base a b essential

/-- Both transported comparisons can be checked at once by an
observer on the backward unit. Mixed launch success remains an
independent obligation. -/
theorem falseTransfer (B : ℕ) (base : 4 ≤ B) :
    (∀ a b : ℤ, a≠0 → (a:ℝ)*listen (ahead 2 (Core.CommonMinor.erase lower)) B +
       b*listen (Core.CommonMinor.erase lower) B ∉ Set.range (fun x : ℚ ↦ (x:ℝ))) ∧
    listen (Core.CommonMinor.erase lower) B = 0 ∧
    (∃ χ : Observer, over backwardUnit χ ∧ χ (value lower) = 1 ∧
        χ (forward 2 (value lower)) = 0 ∧ χ (value jointAt) = 0) := by
  obtain ⟨χ,_,yes,no,joint,back,_⟩ := one_shadow_observer
  exact ⟨deletionResponse B base,erased_register B,χ,back,yes,no,joint⟩

/- The visible right endpoint really occurs, once as a guard
and once inside the ordinary register. -/
set_option maxRecDepth 4096 in
theorem repeatedGuard (k : ℕ) (two : k=7 ∨ k=8) :
    257 ∣ price (ahead 2 lower) (width k) k ∧ ¬257 ∣ price lower (width k) k := by
  have deep : 7 ≤ k := by omega
  have guard : 255 < width k ∧ 2^k ≤ 255+2 := by
    rcases two with rfl|rfl <;> decide
  have prime : Nat.Prime 257 := by decide
  have live : witness (ahead 2 lower) 255 := by
    rw [physical _ _ (by decide),ahead,lower_calibration (255+2) (by decide)]
    decide
  have row : 255 ∈ unpaid (ahead 2 lower) (width k) k :=
    mem_filter.mpr ⟨mem_range.mpr guard.1,by decide,guard.2,live⟩
  refine ⟨(product_test _ _ _ _).mp (dvd_refl _) 255 row,?_⟩
  intro covered
  rw [price] at covered
  obtain ⟨n,inside,factor⟩ := (prime.prime.dvd_finsetProd_iff _).mp covered
  have eq := (Nat.prime_dvd_prime_iff_eq prime (prime_row _ _ _ _ inside)).mp factor
  have addr : n = 255 := by omega
  subst n
  obtain ⟨_,old,_,unpaidHere⟩ := mem_filter.mp inside
  have on := (physical _ _ old).mp unpaidHere
  rw [lower_calibration _ (by decide)] at on
  exact on (by decide)

set_option maxRecDepth 4096 in
theorem cannotOmitGuard :
    ¬price (ahead 2 lower) (width 7) 7 ∣ reserve 1 := by
  intro settled
  have pays := (repeatedGuard 7 (Or.inl rfl)).1.trans settled
  rw [reserve,prod_range_one,envelope] at pays
  have prime : Nat.Prime 257 := by decide
  have pay : 257 ∣ Nat.factorial (128+128) := by
    rw [←Nat.add_choose_mul_factorial_mul_factorial]
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left pays _) _
  have small (m : ℕ) (bound : m < 257) : ¬ 257 ∣ Nat.factorial m := by
    induction m with
    | zero => exact prime.not_dvd_one
    | succ j ih =>
      rw [Nat.factorial_succ,prime.dvd_mul]
      exact not_or.mpr ⟨Nat.not_dvd_of_pos_of_lt (by omega) bound,ih (by omega)⟩
  exact small (128+128) (by decide) pay

/-- Existence of a floor-level rational obstruction is exactly the
unresolved mixed direction, irrespective of the other direction. -/
theorem pureComparison (B : ℕ) (base : 4 ≤ B) :
    (∃ a b : ℤ, (a ≠ 0 ∨ b ≠ 0) ∧
      (a:ℝ)*listen (ahead 2 lower) B + b * Core.LaunchPrice.reading B ∈
        Set.range (fun x : ℚ ↦ (x:ℝ))) ↔
      Core.LaunchPrice.reading 2 ∈ Set.range (fun x : ℚ ↦ (x:ℝ)) := by
  have joint := read_character (B:=B) (by omega)
  have quarter := read_character (B:=2) le_rfl
  constructor
  · rintro ⟨a,b,leg,paid⟩
    by_cases first : a = 0
    · have on := leg.resolve_left (not_not.mpr first)
      by_contra no
      have clear := (signedCriterion B base).mpr (quarter.mp no)
      obtain ⟨x,eq⟩ := paid
      have h := (clear (x.den*a) (x.den*b) x.num (by
        have rep : (x:ℝ) * x.den = x.num := by
          rw [Rat.cast_def,div_mul_cancel₀ _ (by exact_mod_cast x.den_ne_zero)]
        change (x:ℝ) = _ at eq
        rw [eq] at rep
        push_cast
        linear_combination rep)).2
      exact on ((mul_eq_zero.mp h).resolve_left (by exact_mod_cast x.den_ne_zero))
    exact False.elim ((originalTest B base a b first) paid)
  intro quiet
  have silent : Core.LaunchPrice.reading B ∈ Set.range (fun x : ℚ ↦ (x:ℝ)) :=
    Classical.byContradiction fun unsat ↦ (quarter.mpr (joint.mp unsat)) quiet
  refine ⟨0,1,Or.inr one_ne_zero,?_⟩
  simpa using silent


end
end Core.ArmPrice
