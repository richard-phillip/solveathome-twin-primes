import Core.ReceiverLift
import Mathlib.Data.Nat.Choose.Central
import Mathlib.Data.Nat.Choose.Bounds

/-!
# Height before passing to a real value

Each physical label leaves the frame only at its old origin and its
own transported origin. A common integral binomial budget compares
these labels in one launch. No traffic estimate is used.
-/

namespace Core.LaunchPrice





open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset
open scoped Real


open Core.TerminalBand Core.SharedIndex Core.RadialGate


open Core.FixedSignal

open Core.ReceiverLift

noncomputable section

def floorCost (k : ℕ) := ∏ n ∈ slots k, n

theorem physical_bounds (k n : ℕ) (deep : 7 ≤ k) (row : n ∈ slots k) :
    2^k < n ∧ n+2 < 2*2^k ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  obtain ⟨within,past,high,active⟩ := mem_filter.mp row
  have after := last_labels _ _ _ (by omega : 5 ≤ k) row
    (by rw [←(frame k (by omega)).2];exact mem_range.mp within)
  have prime := prime_row _ _ _ _ row
  have base : Nat.Prime n := by
    have ok := (physical speaker _ past).mp active
    by_contra off
    simp [speaker,off] at ok
  have half : 2^k = 2*2^(k-1) := by
    exact (congrArg (fun j : ℕ ↦ 2^j) (by omega : k=1+(k-1))).trans (by rw [pow_add,pow_one])
  have level : 2^(k-1) ≥ 32 := (frame _ (by omega : 5 ≤ k-1)).1
  have strict : 2^k < n := by
    by_contra! cheap
    by_cases on : n=2^k
    · have two : 2 ∣ n := by exact ⟨_,on.trans half⟩
      have := (Nat.prime_dvd_prime_iff_eq Nat.prime_two base).mp two
      omega
    have inside : n ∈ unpaid speaker (2*2^(k-1)) (k-1) :=
      mem_filter.mpr ⟨mem_range.mpr (by omega),past,by omega,active⟩
    have last := last_labels _ _ _ (by omega : 5 ≤ k-1) inside (by omega)
    omega
  exact ⟨strict,after,base,prime⟩

theorem no_stack (n : ℕ) (late : 3 < n) (low : Nat.Prime n)
    (middle : Nat.Prime (n+2)) : ¬ Nat.Prime (n+2+2) := by
  have free (a : ℕ) (young : 3 < a) (g : Nat.Prime a) : a%3 ≠ 0 := by
    intro yes
    have := (Nat.prime_dvd_prime_iff_eq Nat.prime_three g).mp (Nat.dvd_of_mod_eq_zero yes)
    omega
  intro high
  have one := free n late low
  have two := free _ (by omega : 3 < n+2) middle
  have three := free _ (by omega : 3 < n+2+2) high
  omega

theorem separate (k : ℕ) (deep : 7 ≤ k) :
    Disjoint (slots k) ((slots k).image (fun n ↦ n+2)) := by
  rw [disjoint_left]
  intro i body raised
  obtain ⟨n,old,bind⟩ := mem_image.mp raised
  subst i
  obtain ⟨past,_,a,b⟩ := physical_bounds k n deep old
  have c := (physical_bounds k _ deep body).2.2.2
  have height := (frame k (by omega)).1
  exact no_stack n (by omega) a b c

theorem common_ledger (k : ℕ) (deep : 7 ≤ k) :
    floorCost k * gateMod k ∣ Nat.centralBinom (2^k) := by
  let labels := (slots k).image (fun i ↦ i+2)
  have compare : ∏ n ∈ (slots k) ∪ labels, n = floorCost k * gateMod k := by
    unfold floorCost
    rw [prod_union (separate k deep)]
    have bridge : ∏ n ∈ labels, n = ∏ i ∈ slots k, (i+2) := by
      unfold labels
      rw [prod_image (by intro i _ j _ same;simpa using same)]
    rw [bridge];rfl
  rw [←compare]
  have row : ∀ n ∈ (slots k ∪ labels), 2^k < n ∧ n < 2*2^k ∧ Nat.Prime n := by
    intro n active
    rcases mem_union.mp active with lo|hi
    · obtain ⟨low,high,fresh,_⟩ := physical_bounds _ _ deep lo
      exact ⟨low,by omega,fresh⟩
    obtain ⟨i,inside,rfl⟩ := mem_image.mp hi
    obtain ⟨low,high,_,first⟩ := physical_bounds _ _ deep inside
    exact ⟨by omega,high,first⟩
  apply Finset.prod_primes_dvd
  · exact fun i visible ↦ (row i visible).2.2.prime
  intro p active
  obtain ⟨lo,hi,prime⟩ := row p active
  rw [Nat.centralBinom_eq_two_mul_choose,two_mul]
  have large := Nat.dvd_factorial prime.pos (by omega : p ≤ 2^k+2^k)
  have small (t : ℕ) (lower : t < p) : ¬p ∣ Nat.factorial t := by
    induction t with
    | zero => exact prime.not_dvd_one
    | succ i ih =>
      rw [Nat.factorial_succ,prime.dvd_mul]
      exact not_or.mpr ⟨Nat.not_dvd_of_pos_of_lt (by omega) lower,ih (by omega)⟩
  rw [← Nat.add_choose_mul_factorial_mul_factorial,prime.dvd_mul,prime.dvd_mul] at large
  exact (large.resolve_right (small _ lo)).resolve_right (small _ lo)

/-- Transport the reduced price to the two-earlier labels. The payment
is a telescoping endpoint loss strictly smaller than two. -/
theorem travel (S : Finset ℕ) (M Z : ℕ) (start : 2 < M) (ends : M ≤ Z)
    (inside : ∀ n ∈ S, M < n ∧ n+2 ≤ Z ∧ n.Prime) :
    (∏ n ∈ S, (n+2)) * M ≤ Z * (∏ n ∈ S, n) := by
  classical
  induction S using Finset.strongInductionOn generalizing Z
  case _ S prior =>
    by_cases quiet : S = ∅
    · simpa [quiet] using ends
    let i := S.max' (nonempty_iff_ne_empty.mpr quiet)
    have on : i ∈ S := max'_mem _ _
    have active := inside i on
    have old (n : ℕ) (lit : n ∈ S.erase i) : M < n ∧ n+2 ≤ i ∧ n.Prime := by
      obtain ⟨diff,yes⟩ := mem_erase.mp lit
      obtain ⟨lo,_,paid⟩ := inside n yes
      have before : n ≤ i := le_max' S n yes
      obtain ⟨r,rr⟩ := paid.odd_of_ne_two (by omega)
      obtain ⟨a,aa⟩ := active.2.2.odd_of_ne_two (by omega)
      exact ⟨lo,by omega,paid⟩
    have save := prior (S.erase i) (erase_ssubset on) i active.1.le old
    rw [← prod_erase_mul _ _ on,← prod_erase_mul _ (fun n ↦ n) on]
    calc
      _ = (i+2) * ((∏ n ∈ S.erase i,(n+2))*M) := by ring
      _ ≤ Z * (i * (∏ n ∈ S.erase i,n)) := Nat.mul_le_mul active.2.1 save
      _ = _ := by ring

theorem tight (k : ℕ) (deep : 7 ≤ k) :
    gateMod k ≤ 2 * floorCost k := by
  have prior (n : ℕ) (hasLabel : n ∈ slots k) :
      2^k < n ∧ n+2 ≤ 2*2^k ∧ n.Prime := by
    obtain ⟨after,fit,first,_⟩ := physical_bounds _ _ deep hasLabel
    exact ⟨after,fit.le,first⟩
  have norm := travel _ _ _ (by have := (frame k (by omega)).1;omega : 2 < 2^k) (by omega : 2^k ≤ 2*2^k) prior
  rw [mul_comm (2:ℕ) (2^k),mul_assoc] at norm
  exact Nat.le_of_mul_le_mul_left (by rwa [mul_comm] at norm) (by positivity : 0 < 2^k)

theorem cap (N : ℕ) (big : 128 ≤ N) : 16 * Nat.centralBinom N ≤ 4^N := by
  induction N, big using Nat.le_induction with
  | base => decide +kernel
  | succ n _ prior =>
    apply Nat.le_of_mul_le_mul_left _ (Nat.succ_pos n)
    rw [mul_left_comm,Nat.succ_mul_centralBinom_succ,pow_succ]
    nlinarith [Nat.centralBinom_pos n]

theorem spare_bit (k : ℕ) (deep : 7 ≤ k) :
    2 * gateMod k ≤ 2^(2^k) := by
  have high : 128 ≤ 2^k := Nat.pow_le_pow_right (by decide : 0 < 2) deep
  have money := Nat.le_of_dvd (Nat.centralBinom_pos _) (common_ledger k deep)
  have cheap := Nat.mul_le_mul_right (gateMod k) (tight k deep)
  have value := cap _ high
  have bound : (2*gateMod k)^2 ≤ (2^(2^k))^2 := by
    rw [←pow_mul,show (2^k)*2=2*2^k by omega,pow_mul,show (2:ℕ)^2=4 by rfl]
    nlinarith
  exact le_of_pow_le_pow_left₀ (by decide : 2 ≠ 0) (by positivity) bound

/-- Fractional part of a unary positive Hasse reading at the current
launch relative to the old base. -/
def angle (f : Stream) (k : ℕ) : ℝ :=
   ((readout f k % scale (width k) : ℕ) : ℝ) / scale (width k)

theorem bounds (f : Stream) (k : ℕ) : 0 ≤ angle f k ∧ angle f k < 1 := by
  have near := Nat.mod_lt (readout f k) (show 0 < scale (width k) from Nat.factorial_pos _)
  rw [angle]
  have clear : 0 < (scale (width k):ℝ) := by exact_mod_cast Nat.factorial_pos (width k+1)
  exact ⟨by positivity,(div_lt_one clear).mpr (by exact_mod_cast near)⟩

theorem fresh (k : ℕ) (deep : 5 ≤ k) :
    0 < angle lower k ↔ fixed (readout speaker k) (scale (width k)) (width k) := by
  rw [exact_phase _ deep,angle,launch_same _ deep]
  have Lpos : 0 < (scale (width k):ℝ) := by exact_mod_cast Nat.factorial_pos (width k+1)
  rw [lt_div_iff₀ Lpos,zero_mul,Nat.cast_pos,Nat.pos_iff_ne_zero,ne_eq,
    Nat.dvd_iff_mod_eq_zero]

theorem phase_price (k : ℕ) (deep : 5 ≤ k) :
    ∃ n : ℕ, (gateMod k:ℝ) * angle lower k = n := by
  let L := scale (width k)
  let A := readout speaker k
  have live := integer_ledger k deep
  have cut : L ∣ gateMod k * (A % L) := by
    have tag : gateMod k * (A%L) + gateMod k * (L*(A/L)) = gateMod k*A := by
      rw [←mul_add,Nat.mod_add_div]
    change L ∣ gateMod k * A at live
    rw [← tag] at live
    exact (Nat.dvd_add_left (dvd_mul_of_dvd_right (dvd_mul_right _ _) _)).mp live
  obtain ⟨n,e⟩ := cut
  refine ⟨n,?_⟩
  have clear : 0 < (L:ℝ) := by exact_mod_cast Nat.factorial_pos (width k+1)
  rw [angle,launch_same k deep,←mul_div_assoc,div_eq_iff clear.ne',mul_comm (n:ℝ)]
  exact_mod_cast e

/-- Full receipt width for the launch at section 7+i. In particular
nothing in the schedule can depend on the eventual silence pattern. -/
def placeSize (i : ℕ) := 2^(7+i)

def accumulated (n : ℕ) := ∏ i ∈ range n, gateMod (7+i)

theorem half (n : ℕ) : placeSize (n+1) = 2*placeSize n := by
  rw [placeSize,placeSize,←Nat.add_assoc,pow_succ,mul_comm]

theorem nativeWidth (n : ℕ) : width (7+n) = 2*placeSize n := by
  exact (frame _ (by omega : 5 ≤ 7+n)).2

theorem paid_schedule (n : ℕ) :
    2^n * accumulated n ≤ 2^(placeSize n) := by
  unfold accumulated
  induction n with
  | zero => simp; exact Nat.one_le_pow _ _ (by decide)
  | succ i before =>
    rw [prod_range_succ,pow_succ,mul_mul_mul_comm,half,show 2*placeSize i=placeSize i+placeSize i by omega,pow_add]
    have account := spare_bit (7+i) (by omega)
    exact Nat.mul_le_mul before account

theorem old_cost (n : ℕ) : 0 < accumulated n := by
  exact Finset.prod_pos (fun _ _ ↦ price_pos _ _ _)

def receipt (B i : ℕ) := B ^ placeSize (i+1)

def entry (B i : ℕ) : ℝ := angle lower (7+i) / receipt B i

def weightOf (B n : ℕ) := B^placeSize n * accumulated n

theorem prefix_register (B n : ℕ) (positive : 0 < B) :
    ∃ t : ℕ, (weightOf B n:ℝ) * ∑ i ∈ range n, entry B i = t := by
  unfold weightOf
  rw [Finset.mul_sum]
  have clear (i : ℕ) (hit : i ∈ range n) : ∃ y : ℕ,
      ((B^placeSize n*accumulated n:ℕ):ℝ) * entry B i = y := by
    obtain ⟨m,phase⟩ := phase_price (7+i) (by omega)
    obtain ⟨a,clock⟩ := Finset.dvd_prod_of_mem (fun i ↦ gateMod (7+i)) hit
    have monotone : placeSize (i+1) ≤ placeSize n :=
      Nat.pow_le_pow_right (by decide) (Nat.add_le_add_left (mem_range.mp hit) 7)
    obtain ⟨r,eq⟩ := pow_dvd_pow B monotone
    have pos : (B:ℝ)^(placeSize (i+1)) ≠ 0 := by positivity
    refine ⟨r*a*m,?_⟩
    rw [accumulated,clock,eq,entry,receipt]
    push_cast at *
    rw [←phase]
    field_simp
  choose row paid using clear
  refine ⟨∑ i ∈ range n, if h : i ∈ range n then row _ h else 0,?_⟩
  rw [Nat.cast_sum]
  exact sum_congr rfl (fun i h ↦ by rw [dif_pos h];exact paid _ h)

def reading (B : ℕ) := ∑' i, entry B i

def snip (B n : ℕ) := ∑ i ∈ range n, entry B i

theorem nonneg (B i : ℕ) : 0 ≤ entry B i := div_nonneg (bounds _ _).1 (by positivity)

theorem incrementCost (B n i : ℕ) (base : 2 ≤ B) :
    receipt B n * 2^i ≤ receipt B (i+n) := by
  have trend : ∀ t : ℕ, placeSize (n+1)+t ≤ placeSize (t+n+1) := by
    intro t
    induction t with
    | zero => simp
    | succ j smaller =>
      rw [Nat.succ_add,show (j+n).succ=j+n+1 by rfl]
      have price := half (j+n+1)
      have cost : 0 < placeSize (j+n+1) := by unfold placeSize;positivity
      omega
  have cmp := Nat.pow_le_pow_right (by omega : 0 < B) (trend i)
  rw [pow_add] at cmp
  exact (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left base _)).trans cmp

theorem ceiling (B n i : ℕ) (base : 2 ≤ B) :
    entry B (i+n) ≤ ((receipt B n:ℝ)⁻¹ * ((1:ℝ)/2)^i) := by
  have pos : 0 < B := by omega
  have allowance : 0 < (receipt B (i+n) : ℝ) := by unfold receipt; positivity
  have floor : 0 < (receipt B n : ℝ) := by unfold receipt; positivity
  have price : (receipt B n:ℝ)*2^i ≤ receipt B (i+n) := by
    exact_mod_cast incrementCost B n i base
  unfold entry
  rw [one_div,inv_pow,←mul_inv]
  apply le_trans (div_le_div_of_nonneg_right (bounds _ _).2.le allowance.le)
  rw [← one_div ((receipt B n:ℝ)*2^i)]
  exact one_div_le_one_div_of_le (by positivity) price

theorem recap (B : ℕ) (base : 2 ≤ B) :
    Summable (entry B) := by
  have check := summable_geometric_two.mul_left ((receipt B 0 : ℝ)⁻¹)
  exact Summable.of_nonneg_of_le (nonneg B) (fun i ↦ by simpa using ceiling B 0 i base) check

theorem rest (B n : ℕ) (base : 2 ≤ B) :
    0 ≤ reading B - snip B n ∧
      reading B - snip B n ≤ 2 / (receipt B n : ℝ) := by
  have tail : reading B - snip B n = ∑' i, entry B (i+n) := by
    rw [reading,snip,sub_eq_iff_eq_add']
    exact ((recap B base).sum_add_tsum_nat_add n).symm
  rw [tail]
  have pay : Summable (fun i ↦ entry B (i+n)) := (summable_nat_add_iff _).mpr (recap _ base)
  refine ⟨tsum_nonneg (fun _ ↦ nonneg _ _),?_⟩
  have two : (∑' i : ℕ, ((1:ℝ)/2)^i) = 2 := by
    rw [tsum_geometric_of_lt_one (by norm_num) (by norm_num)]
    norm_num
  have fort := summable_geometric_two.mul_left (receipt B n:ℝ)⁻¹
  refine le_trans (pay.tsum_le_tsum (ceiling _ _ · base) fort) ?_
  rw [tsum_mul_left,two,div_eq_mul_inv,mul_comm]

theorem settled_from (B n : ℕ) (base : 2 ≤ B) :
    reading B = snip B n ↔ ∀ i ≥ n, angle lower (7+i) = 0 := by
  have shift := (recap _ base).sum_add_tsum_nat_add n
  have view : reading B = snip B n + ∑' i, entry B (i+n) := shift.symm
  rw [view]
  have pos : 0 < B := by omega
  constructor
  · intro endNow i old
    have finished := add_eq_left.mp endNow
    have lift : Summable (fun j ↦ entry B (j+n)) := (summable_nat_add_iff _).mpr (recap _ base)
    by_contra off
    have live : 0 < angle lower (7+i) :=
      lt_of_le_of_ne (bounds _ _).1 (Ne.symm off)
    have tiny : 0 < entry B i := by
      unfold entry receipt
      positivity
    have receive := lift.le_tsum (i-n) (fun m _ ↦ nonneg _ _)
    rw [Nat.sub_add_cancel old,finished] at receive
    exact (not_le_of_gt tiny) receive
  intro tail
  have paid : (fun j ↦ entry B (j+n)) = fun _ ↦ 0 := by
    funext i
    rw [entry,tail (i+n) (by omega),zero_div]
  rw [paid,tsum_zero,add_zero]

theorem price_saving (B n : ℕ) (base : 2 ≤ B) :
    2^n * weightOf B n ≤ receipt B n := by
  have prior : 2^n * accumulated n ≤ B^(placeSize n) :=
    (paid_schedule n).trans (Nat.pow_le_pow_left base _)
  rw [weightOf,receipt,half,show 2*placeSize n=placeSize n+placeSize n by omega,
      pow_add,mul_left_comm]
  exact Nat.mul_le_mul_left _ prior

/-- Every unreplayed register, irrespective of the length of the
preceding silence, obeys the same strict small real remainder rule. -/
theorem stop_cost (B n d : ℕ) (base : 2 ≤ B) (late : d < 2^n) :
    (d:ℝ) * weightOf B n * (reading B - snip B n) < 2 := by
  have pos : 0 < B := by omega
  have first : d * weightOf B n < receipt B n := by
    have margin : 0 < weightOf B n := Nat.mul_pos (by positivity) (old_cost n)
    exact lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_right late margin) (price_saving _ _ base)
  have price : (d:ℝ) * weightOf B n < receipt B n := by exact_mod_cast first
  have pull := mul_le_mul_of_nonneg_left (rest B n base).2
    (by positivity : (0:ℝ) ≤ (d:ℝ)*weightOf B n)
  have pay : 0 < (receipt B n : ℝ) := by unfold receipt; positivity
  refine pull.trans_lt ?_
  rw [← mul_div_assoc,div_lt_iff₀ pay]
  linarith

theorem common_wall (B n d : ℕ) (base : 2 ≤ B) (late : 2*d < 2^n) (a : ℤ)
    (positive : 0 < d) (coherent : reading B * d = a) : reading B = snip B n := by
  have pos : 0 < B := by omega
  have cap : 0 < weightOf B n := Nat.mul_pos (by positivity) (old_cost _)
  have up : (0:ℝ) < weightOf B n := by exact_mod_cast cap
  obtain ⟨t,stamp⟩ := prefix_register B n pos
  have first := stop_cost B n (2*d) base late
  rw [Nat.cast_mul,Nat.cast_ofNat] at first
  have lower := (rest B n base).1
  have total : (d:ℝ) * weightOf B n * (reading B-snip B n) =
      (a:ℝ)*weightOf B n - d*(t:ℝ) := by
    rw [← coherent, ← stamp,snip]
    ring
  have bottom := mul_nonneg (show 0 ≤ (d:ℝ)*weightOf B n by positivity) lower
  have h : ((a:ℤ)*(weightOf B n:ℤ)-(d:ℤ)*t : ℤ) < 1 := by
    have fresh : (a:ℝ)*(weightOf B n:ℝ)-d*(t:ℝ) < 1 := by
      linarith
    exact_mod_cast fresh
  have h' : (a:ℝ)*weightOf B n - d*(t:ℝ) ≤ 0 := by
    exact_mod_cast (show ((a:ℤ)*(weightOf B n:ℤ)-(d:ℤ)*t : ℤ) ≤ 0 by omega)
  have tiny : (d:ℝ) * weightOf B n * (reading B-snip B n) = 0 := by linarith
  exact sub_eq_zero.mp ((mul_eq_zero.mp tiny).resolve_left (by positivity))

/-- No rational system of any positive price survives in the
presence of arbitrary late detector returns. -/
theorem one_reading (B : ℕ) (base : 2 ≤ B) :
    reading B ∉ Set.range (fun x : ℚ ↦ (x:ℝ)) ↔ globalSaving := by
  constructor
  · intro separate K
    by_contra! stopTail
    have cap : reading B = snip B K := by
      apply (settled_from B _ base).mpr
      intro i past
      have clear := stopTail (7+i) (by omega) (by omega)
      exact le_antisymm (not_lt.mp (mt (fresh _ (by omega)).mp clear)) (bounds _ _).1
    have pos : 0 < B := by omega
    obtain ⟨t,cost⟩ := prefix_register B K pos
    have bottom : 0 < weightOf B K := Nat.mul_pos (by positivity) (old_cost _)
    have huge : 0 < (weightOf B K:ℝ) := by exact_mod_cast bottom
    apply separate
    refine ⟨(t:ℚ)/(weightOf B K:ℚ),?_⟩
    push_cast
    rw [cap,div_eq_iff huge.ne',mul_comm]
    exact cost.symm
  · rintro late ⟨x,eq⟩
    change (x:ℝ) = reading B at eq
    have declare : reading B * x.den = x.num := by
      rw [← eq,Rat.cast_def,div_mul_cancel₀ _ (by exact_mod_cast x.den_ne_zero)]
    let n := 2*x.den+1
    have top : 2*x.den < 2^n := lt_trans (Nat.lt_succ_self _) Nat.lt_two_pow_self
    have covered := (settled_from B n base).mp
      (common_wall B n x.den base top x.num x.den_pos declare)
    obtain ⟨k,far,eligible,openArea⟩ := late (n+7)
    have chargeNow := (fresh k eligible).mpr openArea
    rw [show k=7+(k-7) by omega] at chargeNow
    exact (not_lt_of_ge (covered (k-7) (by omega)).le) chargeNow

theorem read_character (B : ℕ) (base : 2 ≤ B) :
    reading B ∉ Set.range (fun x : ℚ ↦ (x:ℝ)) ↔
    ∃ x : Branch, ∃ χ : Observer, over x χ ∧
      χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
      χ (turnBy 2 (value jointAt)) = 1 := by
  rw [one_reading _ base,observer]

theorem control_phase (k : ℕ) (deep : 5 ≤ k) : angle shadow k = 0 := by
  rw [angle,Nat.mod_eq_zero_of_dvd (control k deep).1,Nat.cast_zero,zero_div]

/-- The result is uniform in the old launch budget and the base.
No replay limit from another radius has been inserted. -/
theorem same_capture {B C : ℕ} (b : 2 ≤ B) (c : 2 ≤ C) (x : ℚ)
    (once : (x:ℝ) = reading B)
    (k : ℕ) (ask : 2*x.den < 2^k) :
    reading C = snip C k := by
  have badge : reading B * x.den = x.num := by
    rw [←once,Rat.cast_def,div_mul_cancel₀ _ (by exact_mod_cast x.den_ne_zero)]
  have clear := common_wall B k x.den b ask x.num x.den_pos badge
  exact (settled_from _ _ c).mpr ((settled_from _ _ b).mp clear)

/-- A short rational clearing cannot arrive before every expensive
launch. It gives an effective terminal cutoff if it exists. -/
theorem radius_cost (B d : ℕ) (base : 2 ≤ B) (r : ℤ) (den : 0 < d)
    (bound : reading B * d = r) (n : ℕ) (jump : 0 < angle lower (7+n)) :
    2^n ≤ 2*d := by
  by_contra! under
  exact (not_lt_of_ge (((settled_from B n base).mp
    (common_wall B n d base under r den bound)) n le_rfl).le) jump

/-- The arithmetic response is recorded in the ordinary relative
launch coordinate at the interior point one quarter. -/
theorem ordinary_quarter (n : ℕ) :
    entry 2 n = angle lower (7+n) * ((1:ℝ)/4)^placeSize n := by
  rw [entry,receipt,half,pow_mul,one_div,inv_pow,show (2:ℕ)^2=4 by rfl,div_eq_mul_inv]
  norm_num

end
end Core.LaunchPrice