import Core.OpeningArc

/-!
# A whole-packet comparison with its replay charge removed

At scale M use the width 2M launch. Keep both final guards. No
prefix may be selected. Every available address, even a dark one,
is allowed to contribute its full possible error in the real bound.
-/

namespace Core.TerminalBand

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Core.OpeningArc Finset

noncomputable section

def width (k : ℕ) := 2^(k+1)

def readout (f : Stream) (k : ℕ) := test f (width k) (weight k 1)

theorem frame (k : ℕ) (deep : 5 ≤ k) :
    32 ≤ 2^k ∧ width k = 2 * 2^k :=
  ⟨Nat.pow_le_pow_right (by decide : 0 < 2) deep,by rw [width,pow_succ,mul_comm]⟩

theorem clear_head (f : Stream) (k n : ℕ) (deep : 5 ≤ k) (low : n ≤ 2) :
    weight k 1 n * charge f n = 0 := by
  have hi := (frame k deep).1
  rw [weight,Nat.choose_one_right,Nat.div_eq_of_lt (by omega),zero_mul]

/-- The section multiplier eliminates replay before applying any
height probe. It already includes the original carry. -/
theorem terminal (f : Stream) (k : ℕ) (deep : 5 ≤ k) :
    (¬scale (width k) ∣ readout f k) ↔
    ∃ n < width k, 2 < n ∧ 2^k ≤ n+2 ∧ witness f n := by
  have old : ∀ i ≤ 2, i+2 ∣ weight k 1 i * charge f i := by
    intro i h
    rw [clear_head f k i deep h]
    exact dvd_zero _
  rw [readout,scale,scalar _ _ _ old]
  push Not
  constructor
  · rintro ⟨n,inside,late,lit,weightOn⟩
    exact ⟨n,inside,late,by simpa using
      (proper_frame f k 1 n (by omega) late lit).mp weightOn,lit⟩
  · rintro ⟨n,inside,late,high,lit⟩
    exact ⟨n,inside,late,lit,(proper_frame f k 1 n (by omega) late lit).mpr (by simpa)⟩

/-- Positive magnitude of a negative displacement modulo one.
In particular the bound on it uses only the single source below. -/
def due (f : Stream) (k n : ℕ) :=
    if n+2 ∣ charge f n then 0 else
      scale (width k)/(n+2) * weight k 1 n

def bill (f : Stream) (k : ℕ) := ∑ n ∈ range (width k), due f k n

theorem clearing (k : ℕ) (deep : 5 ≤ k) :
    scale (width k) ∣ readout speaker k + bill speaker k := by
  unfold readout test bill
  rw [← sum_add_distrib]
  apply Finset.dvd_sum
  intro n hr
  have inside := mem_range.mp hr
  have fit : n+2 ∣ scale (width k) := Nat.dvd_factorial (by omega) (by omega)
  have br : scale (width k) / (n+2) * (n+2) = scale (width k) :=
    Nat.div_mul_cancel fit
  change scale (width k) ∣ scale (width k)/(n+2) * (weight k 1 n * charge speaker n)
    + due speaker k n
  by_cases paid : n+2 ∣ charge speaker n
  · obtain ⟨z,pay⟩ := paid
    rw [due,if_pos (show n+2 ∣ charge speaker n from ⟨z,pay⟩),add_zero,
      pay,mul_left_comm (weight k 1 n),← mul_assoc,br]
    exact dvd_mul_right _ _
  by_cases early : n ≤ 2
  · have hi := (frame k deep).1
    simp [due,weight,Nat.div_eq_of_lt (by omega : n+2 < 2^k)]
  obtain ⟨w,pay⟩ := signed_unit (by omega : 2 < n) paid
  rw [due,if_neg paid,← mul_assoc,← mul_add_one,pay]
  rw [mul_assoc,mul_left_comm (weight k 1 n),← mul_assoc,br]
  exact dvd_mul_right _ _

theorem cost (f : Stream) (k n : ℕ) (inside : n < width k) :
    (n+2) * due f k n ≤ scale (width k) * ((n+2)/2^k) := by
  have fit : n+2 ∣ scale (width k) := Nat.dvd_factorial (by omega) (by omega)
  rw [due,weight,Nat.choose_one_right]
  split
  · simp
  · rw [← mul_assoc,Nat.mul_div_cancel' fit]

/-- Split a length 2H section into two H rows and charge the
extra two addresses even when their turn is actually dark. -/
theorem guard_cap (L H : ℕ) (large : 16 ≤ H) (g : ℕ → ℕ)
    (price : ∀ n < 4*H, (n+2) * g n ≤ L * ((n+2)/(2*H))) :
    12 * (∑ n ∈ range (4*H), g n) ≤ 11*L := by
  have cap (n : ℕ) (fit : n < 4*H) : 2*H*g n ≤ L := by
    have fit2 := price n fit
    have lower := Nat.div_mul_le_self (n+2) (2*H)
    let t := (n+2)/(2*H)
    by_cases clear : t=0
    · change (n+2)*g n ≤ L*t at fit2
      rw [clear,mul_zero] at fit2
      have : g n = 0 := by
        rw [Nat.add_mul] at fit2
        omega
      simp [this]
    have bound : t*(2*H*g n) ≤ t*L := by
      rw [← mul_assoc]
      exact (Nat.mul_le_mul_right _ lower).trans (by simpa [t,mul_comm] using fit2)
    exact Nat.le_of_mul_le_mul_left bound (Nat.pos_of_ne_zero clear)
  have zero : ∑ i ∈ range (2*H-2), g i = 0 := by
    apply sum_eq_zero
    intro i hi
    have := mem_range.mp hi
    have h := price i (by omega)
    rw [Nat.div_eq_of_lt (by omega : i+2 < 2*H),mul_zero,Nat.add_mul] at h
    omega
  have early : ∑ i ∈ range H, 2*H*g (2*H-2+i) ≤ H*L := by
    simpa using (Finset.sum_le_sum (s:=range H) (fun i h ↦
      cap (2*H-2+i) (by have := mem_range.mp h;omega)))
  have later : ∑ i ∈ range H, 3*H*g (2*H-2+H+i) ≤ H*L := by
    have item (i : ℕ) (hi : i ∈ range H) :
        3*H*g (2*H-2+H+i) ≤ L := by
      have := mem_range.mp hi
      let n := 2*H-2+H+i
      have h := price n (by unfold n;omega)
      have t : (n+2)/(2*H) = 1 := by
        apply Nat.div_eq_of_lt_le (by unfold n;omega) (by unfold n;omega)
      rw [t,mul_one] at h
      exact (Nat.mul_le_mul_right (g n) (by unfold n;omega : 3*H ≤ n+2)).trans h
    simpa using (Finset.sum_le_sum item)
  rw [← mul_sum] at early later
  have tail := Nat.mul_le_mul_left 6 (cap (4*H-2) (by omega))
  have last := Nat.mul_le_mul_left 6 (cap (4*H-1) (by omega))
  rw [show 4*H=(2*H-2+H+H)+1+1 by omega,sum_range_succ,sum_range_succ,
      sum_range_add _ _ H,sum_range_add _ _ H,zero,zero_add]
  rw [show 2*H-2+H+H=4*H-2 by omega,show 4*H-2+1=4*H-1 by omega]
  apply Nat.le_of_mul_le_mul_left _ (by omega : 0 < H)
  have extra := Nat.mul_le_mul_right L large
  nlinarith only [early,later,tail,last,extra]

/-- Uniform bound for every nonnegative source charge. -/
theorem no_wrap (f : Stream) (k : ℕ) (deep : 5 ≤ k) :
    12 * bill f k ≤ 11 * scale (width k) := by
  obtain ⟨large,old⟩ := frame k deep
  let H := 2^(k-1)
  have split : 2^k = 2*H := by
    unfold H
    exact (congrArg (fun a : ℕ ↦ 2^a) (show k=1+(k-1) by omega)).trans
      (by rw [pow_add,pow_one])
  have len : width k = 4*H := by omega
  have price (i : ℕ) (inside : i < 4*H) :
      (i+2)*due f k i ≤ scale (width k) * ((i+2)/(2*H)) := by
    rw [← split]
    exact cost f k i (by omega)
  have ok := guard_cap (scale (width k)) H (by omega) (due f k) price
  unfold bill
  conv_lhs => rw [len]
  exact ok

/-- A single scalar at a harmonic fixed in advance of the launch. -/
def arc (A L h : ℕ) : Prop :=
    ∃ m : ℕ, (4*m+1)*L ≤ 4*h*A ∧ 4*h*A ≤ (4*m+3)*L

theorem paid_misses (A L h : ℕ) (pos : 0 < L) (paid : L ∣ A) : ¬arc A L h := by
  obtain ⟨z,eq⟩ := paid
  rintro ⟨m,lo,hi⟩
  rw [eq,show 4*h*(L*z) = (4*(h*z))*L by ring] at lo hi
  have := Nat.le_of_mul_le_mul_right lo pos
  have := Nat.le_of_mul_le_mul_right hi pos
  omega

/-- A frame of preselected powers reaches a fixed half window.
The choice of a successful index can wait for the completed packet. -/
theorem magnify (A L b k : ℕ) (deep : 5 ≤ k)
    (shape : L ∣ A+b) (pos : 0 < L) (thin : 12*b ≤ 11*L)
    (penny : L ≤ width k * b) :
    ∃ i ≤ k, arc A L (2^i) := by
  classical
  have start := (frame k deep).1
  have someIndex : ∃ i : ℕ, L ≤ 4*2^i*b := by
    refine ⟨k,?_⟩
    rw [width,pow_succ,mul_comm (2^k)] at penny
    rw [mul_assoc] at penny ⊢
    omega
  let i := Nat.find someIndex
  have lo : L ≤ 4 * 2^i * b := Nat.find_spec someIndex
  have lim : i ≤ k := by
    apply Nat.find_min' someIndex
    rw [width,pow_succ,mul_comm (2^k)] at penny
    rw [mul_assoc] at penny ⊢
    omega
  obtain ⟨w,clear⟩ := shape
  have yes : 0 < w := by
    by_contra! zero
    rw [show w=0 by omega,mul_zero] at clear
    have nil : b = 0 := by omega
    rw [nil,mul_zero] at penny
    omega
  obtain ⟨m,eq⟩ := Nat.exists_eq_succ_of_ne_zero yes.ne'
  rw [eq,mul_comm L,Nat.succ_mul] at clear
  by_cases top : 4*b ≤ 3*L
  · have hi : 4*2^i*b ≤ 3*L := by
      by_cases low : i=0
      · rw [low,pow_zero,mul_one]
        exact top
      have off : ¬ L ≤ 4 * 2^(i-1) * b := Nat.find_min someIndex (by omega : i-1 < i)
      rw [show i=i-1+1 by omega,pow_succ]
      rw [show 4*(2^(i-1)*2)*b = 2*(4*2^(i-1)*b) by ring]
      omega
    have up : 0 < 2^i := by positivity
    obtain ⟨p,eqp⟩ := Nat.exists_eq_succ_of_ne_zero up.ne'
    refine ⟨i,lim,2^i*m+p,?_⟩
    have scaled : 2^i*A + 2^i*b = 2^i*(m*L) + 2^i*L := by
      rw [← mul_add,← mul_add,clear]
    have v : 4*2^i*A = 4*(2^i*A) := by ring
    rw [mul_assoc] at lo hi
    rw [add_mul,add_mul,one_mul,v]
    have conv : 4*(2^i*m+p)*L = 4*(2^i*(m*L)) + 4*(p*L) := by ring
    have topLine : 2^i*L=p*L+L := by rw [eqp,Nat.succ_mul]
    rw [conv]
    omega
  by_cases almost : 8*b ≤ 7*L
  · refine ⟨1,by omega,2*m,?_⟩
    simp only [pow_one,add_mul,one_mul,mul_assoc]
    omega
  refine ⟨2,by omega,4*m,?_⟩
  norm_num [add_mul,mul_assoc]
  omega

/-- The phase starts at a real distance at least one packet unit
from zero. Even a witness on the final guard would pay this much. -/
theorem resolution (k : ℕ) (deep : 5 ≤ k) (lit : ¬scale (width k) ∣ readout speaker k) :
    scale (width k) ≤ width k * bill speaker k := by
  obtain ⟨n,inside,_,high,lit⟩ := (terminal speaker k deep).mp lit
  have costOne : due speaker k n ≤ bill speaker k :=
    Finset.single_le_sum (f:=due speaker k) (fun i _ ↦ Nat.zero_le _) (mem_range.mpr inside)
  apply le_trans _ (Nat.mul_le_mul_left _ costOne)
  have fit : n+2 ∣ scale (width k) := Nat.dvd_factorial (by omega) (by omega)
  have divisor := Nat.mul_div_cancel' fit
  have pos := (frame k deep).1
  have q := (frame k deep).2
  unfold witness at lit
  rw [due,if_neg lit,weight,Nat.choose_one_right,← mul_assoc,mul_right_comm (width k)]
  conv_lhs => rw [← divisor]
  apply Nat.mul_le_mul_right
  by_cases low : n+2 < width k
  · have := Nat.div_pos high (by omega)
    exact le_trans (by omega : n+2 ≤ width k)
      (Nat.le_mul_of_pos_right _ this)
  · have old : 2 ≤ (n+2)/2^k := (Nat.le_div_iff_mul_le (by omega)).mpr (by omega)
    have := Nat.mul_le_mul_left (width k) old
    omega

/-- A uniform dyadic frame is equivalent to nontriviality at the
terminal sample. Only the width is read in choosing the frame. -/
theorem packet_arc (k : ℕ) (deep : 5 ≤ k) :
    (∃ i ≤ k, arc (readout speaker k) (scale (width k)) (2^i)) ↔
       ¬scale (width k) ∣ readout speaker k := by
  constructor
  · rintro ⟨i,_,shorter⟩ paid
    exact paid_misses _ _ _ (Nat.factorial_pos _) paid shorter
  · intro lit
    exact magnify _ _ (bill speaker k) k deep (clearing k deep)
      (Nat.factorial_pos _) (no_wrap speaker k deep) (resolution k deep lit)

/-- One fixed harmonic suffices when the required saving is explicit
in physical launch units. This uses the completed endpoint. -/
def fixed (A L W : ℕ) : Prop :=
    ∃ m : ℕ, W * (m*L) + L ≤ W * A ∧ W * A + L ≤ W * ((m+1)*L)

theorem simple (A L W b : ℕ) (pos : 0 < L) (wide : 12 ≤ W)
    (clear : L ∣ A+b) (thin : 12*b ≤ 11*L) :
    fixed A L W ↔ L ≤ W*b := by
  obtain ⟨z,tag⟩ := clear
  constructor
  · rintro ⟨m,lo,hi⟩
    have bottom : m < z := by
      by_contra! back
      have := Nat.mul_le_mul_right L back
      rw [mul_comm L] at tag
      rw [← tag] at this
      have here := Nat.mul_le_mul_left W this
      rw [mul_add] at here
      omega
    have cmp := Nat.mul_le_mul_left W (Nat.mul_le_mul_right L bottom)
    rw [mul_comm L] at tag
    rw [← tag,mul_add,show m.succ = m+1 by rfl] at cmp
    omega
  · intro big
    have live : 0 < b := Nat.pos_of_mul_pos_left (by omega : 0 < W*b)
    have h : z ≠ 0 := by
      intro zero
      rw [zero,mul_zero] at tag
      omega
    obtain ⟨m,eq⟩ := Nat.exists_eq_succ_of_ne_zero h
    rw [eq,mul_comm L,Nat.succ_mul] at tag
    have payment := Nat.mul_le_mul_right (L-b) wide
    have big2 : L ≤ W*(L-b) := by omega
    have price : W*b + L ≤ W*L := by
      rw [Nat.mul_sub] at big2
      omega
    refine ⟨m,?_⟩
    have hold := congrArg (fun t ↦ W*t) tag
    simp only [mul_add,add_mul,one_mul] at hold ⊢
    omega

theorem exact_phase (k : ℕ) (deep : 5 ≤ k) :
    fixed (readout speaker k) (scale (width k)) (width k) ↔
       ¬scale (width k) ∣ readout speaker k := by
  have := frame k deep
  rw [simple _ (scale (width k)) (width k) (bill speaker k) (Nat.factorial_pos _) (by omega)
      (clearing k deep) (no_wrap _ _ deep)]
  constructor
  · intro lower paid
    have free := (Nat.dvd_add_right paid).mp (clearing k deep)
    have snug := no_wrap speaker k deep
    have base : 0 < scale (width k) := Nat.factorial_pos _
    have positive : 0 < bill speaker k := Nat.pos_of_mul_pos_left (base.trans_le lower)
    have := Nat.le_of_dvd positive free
    omega
  · exact resolution k deep

/-- The missing real input may be asked at delayed endpoints with
no preassigned firing frequency. -/
def globalSaving : Prop :=
  ∀ K : ℕ, ∃ k : ℕ, K < k ∧ 5 ≤ k ∧
    fixed (readout speaker k) (scale (width k)) (width k)

theorem endpoint : globalSaving ↔ awake speaker := by
  rw [awake,one_future_port,survives]
  constructor
  · intro law B
    obtain ⟨k,late,deep,cut⟩ := law (B+2)
    have high := Nat.lt_two_pow_self (n:=k)
    obtain ⟨n,_,past,big,response⟩ :=
      (terminal speaker _ deep).mp ((exact_phase _ deep).mp cut)
    exact ⟨n,by omega,(physical _ _ past).mp response⟩
  · intro law K
    obtain ⟨n,past,spark⟩ := law (2^(K+6)+6)
    have late : 2 < n := lt_trans (show 2 < 2^(K+6)+6 from
      lt_of_lt_of_le (by decide : 2 < 6) (Nat.le_add_left _ _)) past
    have seed : ∃ i : ℕ, n+2 < 2^(i+1) :=
      ⟨n+2,lt_trans (Nat.lt_succ_self _) (Nat.lt_two_pow_self (n:=n+2+1))⟩
    let k := Nat.find seed
    have roof : n+2 < 2^(k+1) := Nat.find_spec seed
    have large : K+6 < k+1 := by
      by_contra! off
      have := Nat.pow_le_pow_right (by decide : 0 < 2) off
      omega
    have rel : 2^k ≤ n+2 := by
      have off := Nat.find_min seed (by omega : k-1 < k)
      rw [show k-1+1=k by omega] at off
      omega
    refine ⟨k,by omega,by omega,(exact_phase k (by omega)).mpr
      ((terminal speaker k (by omega)).mpr ⟨n,by unfold width;omega,by omega,rel,?_⟩)⟩
    exact (physical _ _ (by omega)).mpr spark

theorem observer :
    globalSaving ↔ ∃ x : Branch, ∃ χ : Observer, over x χ ∧
       χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
       χ (turnBy 2 (value jointAt)) = 1 := by
  rw [endpoint,← prefix_iff,internal_turn]

theorem control (k : ℕ) (deep : 5 ≤ k) :
    scale (width k) ∣ readout shadow k ∧
      ∀ h, ¬ arc (readout shadow k) (scale (width k)) h := by
  have paid : scale (width k) ∣ readout shadow k := by
    by_contra fire
    obtain ⟨n,_,late,_,lit⟩ := (terminal shadow k deep).mp fire
    exact lit (silent_lift n late)
  exact ⟨paid,fun h ↦ paid_misses _ _ _ (Nat.factorial_pos _) paid⟩

/-- The coefficient word may be read directly at its native lower
origin. Replay would be the only discrepancy. -/
theorem launch_same (k : ℕ) (deep : 5 ≤ k) :
    readout lower k = readout speaker k := by
  have big := (frame k deep).1
  unfold readout test
  apply sum_congr rfl
  intro i _
  by_cases past : 6 ≤ i
  · simp only [charge,lower_calibration _ past]
  simp [weight,Nat.div_eq_of_lt (by omega : i+2 < 2^k)]

theorem guarded_arc (k : ℕ) (deep : 5 ≤ k) :
    (∃ i ≤ k, arc (readout lower k) (scale (width k)) (2^i)) ↔
    ∃ n < width k, 2^k ≤ n+2 ∧ lower n * lower (n+2) ≠ 0 := by
  rw [launch_same k deep,packet_arc k deep,terminal speaker k deep]
  have big := (frame k deep).1
  apply exists_congr
  intro n
  by_cases tall : 2^k ≤ n+2
  · rw [physical speaker n (by omega),lower_calibration _ (by omega),
        lower_calibration (n+2) (by omega)]
    simp only [tall,show 2 < n by omega,true_and]
  simp [tall]

theorem earlier_control :
    arc (readout speaker 5) (scale 64) 8 ∧ ¬ arc (readout speaker 5) (scale 64) 1 ∧
      ¬ ∃ m, short speaker 64 5 m := by
  have one : 4*(readout speaker 5)+scale 64 >
      4*(readout speaker 5/scale 64)*scale 64 + 4*scale 64 := by decide +kernel
  have under := Nat.div_mul_le_self (readout speaker 5) (scale 64)
  refine ⟨⟨8*readout speaker 5 / scale 64,by decide +kernel⟩,?_,no_window_at_packet⟩
  rintro ⟨m,start,finish⟩
  by_cases high : m ≤ readout speaker 5 / scale 64
  · have := Nat.mul_le_mul_right (scale 64) high
    simp only [add_mul,mul_assoc,one_mul] at one finish
    omega
  have pos : 0 < scale 64 := Nat.factorial_pos _
  have over := (Nat.div_lt_iff_lt_mul pos).mp (lt_of_not_ge high)
  have cmp := Nat.mul_lt_mul_of_pos_left over (by decide : 0 < 4)
  rw [add_mul,one_mul,mul_assoc] at start
  rw [show (4:ℕ)*1=4 by rfl] at start
  exact (not_le_of_gt cmp) (Nat.le_trans (Nat.le_add_right _ _) start)

end
end Core.TerminalBand
