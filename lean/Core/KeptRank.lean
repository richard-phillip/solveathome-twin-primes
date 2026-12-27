import Core.ArmPrice

/-!
# Keeping the native prefix and testing the lost height

The control is a unary operation on the same input in the replay
ring. Its physical products are calibrated even on the two seam rows.
-/
namespace Core.KeptRank

open Core.OffsetJet hiding listen
open Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset
open scoped Real

open Core.TerminalBand Core.SharedIndex Core.RadialGate

open Core.FixedSignal

open Core.ReceiverLift

open Core.PhaseSlice Core.RayIsolation

noncomputable section

open Core.LaunchPrice Core.MarkedWinding Core.ArmPrice

/-- Deletion starts strictly beyond the requested native replay.
No new address or chart is introduced. -/
def keep (h : ℕ) : Stream := fun n ↦
  if n ≤ h then lower n else Core.CommonMinor.erase lower n

theorem agrees (h n : ℕ) (early : n ≤ h) : keep h n = lower n := if_pos early

theorem discarded (h n : ℕ) (past : h < n) :
    keep h n = Core.CommonMinor.erase lower n := if_neg (by omega)

theorem orphan (h n : ℕ) (off : lower n = 0) : keep h n = 0 := by
  by_cases old : n ≤ h
  · exact (agrees _ _ old).trans off
  rw [discarded _ _ (by omega)]
  simp [Core.CommonMinor.erase,off]

theorem internalMatch (h n : ℕ) (enough : 7 ≤ h) :
    keep h n * keep h (n+2) = keep h n * lower (n+2) := by
  by_cases complete : n+2 ≤ h
  · rw [agrees _ _ complete]
  by_cases residual : h < n
  · rw [discarded _ _ residual,discarded _ _ (by omega)]
    have hidden : ∀ a b c : Bit, a*(1-b)*(b*(1-c)) = a*(1-b)*b := by decide
    exact hidden _ _ _
  have previous : n ≤ h := by omega
  have history : 6 ≤ n := by omega
  rw [agrees _ _ previous,discarded _ _ (by omega)]
  by_cases supported : n.Prime
  · by_cases on : (n+2).Prime
    · have off := no_stack n (by omega) supported on
      simp [Core.CommonMinor.erase,lower_calibration n history,
        lower_calibration (n+2) (by omega),lower_calibration (n+2+2) (by omega),
        speaker,off]
    simp [Core.CommonMinor.erase,lower_calibration (n+2) (by omega),speaker,on]
  simp [lower_calibration _ history,speaker,supported]

theorem oldRows (h n : ℕ) (old : n ≤ h) (room : 7 ≤ h) :
    couple (keep h) n = couple lower n := by
  change keep h n * keep h (n+2) = lower n * lower (n+2)
  rw [internalMatch _ n (by omega),agrees h n old]

theorem farRows (h n : ℕ) (past : h < n) :
    couple (keep h) n = 0 := by
  change keep h n * keep h (n+2) = 0
  rw [discarded _ _ past,discarded _ _ (by omega)]
  exact congrFun (mute lower) n

theorem noOutput (h : ℕ) :
    value (keep h) * forward 2 (value (keep h)) = 0 := by
  change value (couple (keep h)) = value 0
  exact (equal _ _).mpr ⟨h+1,fun n beyond ↦ farRows _ n (by omega)⟩

theorem noReceiver (h : ℕ) (χ : Observer) :
    ¬ (χ (turnBy 2 (value (keep h))) = 1 ∧ χ (value (keep h)) = 1) := by
  rintro ⟨l,r⟩
  have empty := congrArg (turnBy 2) (noOutput h)
  rw [map_mul,(round_trip 2 _).2,map_zero] at empty
  have dark := congrArg χ empty
  rw [map_mul,l,r,one_mul,map_zero] at dark
  exact one_ne_zero dark

theorem stillBackward (h d : ℕ) (old : 7 ≤ d) :
    keep h (selected d) = 1 ∧ keep h (selected d+2) = 0 := by
  obtain ⟨late,prime,_,_,miss,_⟩ := chosen d
  have native : lower (selected d) = 1 := by
    rw [lower_calibration _ (by omega)]
    simp [speaker,prime]
  have no : lower (selected d+2) = 0 := by
    rw [lower_calibration _ (by omega)]
    simpa [sample,Core.RayIsolation.mark,Nat.add_comm] using miss
  refine ⟨?_,orphan _ _ no⟩
  by_cases oldRow : selected d ≤ h
  · rw [agrees _ _ oldRow];exact native
  rw [discarded _ _ (by omega)]
  exact erased_launch d old

theorem quiet (h k : ℕ) (high : h+2 < 2^k) (deep : 5 ≤ k) :
    angle (keep h) k = 0 := by
  have tail : readout (keep h) k = readout (Core.CommonMinor.erase lower) k := by
    unfold readout test
    refine sum_congr rfl ?_
    intro n _
    by_cases past : h < n
    · rw [charge,charge,discarded h n past]
    simp [weight,Nat.div_eq_of_lt (by omega : n+2 < 2^k)]
  rw [angle,tail]
  exact erased_readout _ deep

theorem finiteRegister (h B : ℕ) (strong : 2 ≤ B) :
    listen (keep h) B = headCost (keep h) B h := by
  have real : listen (keep h) B = headCost (keep h) B h +
      ∑' i, component (keep h) B (i+h) :=
    ((converges _ B strong).sum_add_tsum_nat_add h).symm
  have gone : (fun i ↦ component (keep h) B (i+h)) = fun _ ↦ 0 := by
    funext i
    have top : h+2 < 2^(7+(i+h)) := by
      have := (Nat.lt_two_pow_self (n:=7+(i+h)));omega
    rw [component,quiet _ _ top (by omega),zero_div]
  rw [real,gone,tsum_zero,add_zero]

theorem rationalMixed (h B : ℕ) (strong : 4 ≤ B) :
    listen (keep h) B ∈ Set.range (fun x : ℚ ↦ (x:ℝ)) := by
  have out := positiveBill B h strong
  obtain ⟨u,paid⟩ := shared_register (keep h) B h (by omega)
  refine ⟨(u:ℚ)/scaleBill B h,?_⟩
  push_cast
  rw [finiteRegister _ _ (by omega),div_eq_iff (by positivity),headCost,mul_comm]
  exact paid.symm

theorem headRegister (f g : Stream) (B n : ℕ)
    (rows : ∀ i < width (7+n), f i = g i) :
    headCost f B n = headCost g B n := by
  unfold headCost
  apply sum_congr rfl
  intro i within
  have deep := mem_range.mp within
  have frameOK : width (7+i) ≤ width (7+n) :=
    Nat.pow_le_pow_right (show 0 < 2 by decide) (by omega)
  have same : readout f (7+i) = readout g (7+i) := by
    unfold readout test
    refine sum_congr rfl ?_
    intro j hh
    rw [charge,charge,rows _ ((mem_range.mp hh).trans_le frameOK)]
  rw [component,component,angle,angle,same]

theorem closeness (f g : Stream) (B n : ℕ) (strong : 2 ≤ B)
    (rows : ∀ i < width (7+n), f i = g i) :
    |listen f B - listen g B| ≤ 2 / (receipt B n:ℝ) := by
  have pf := stillDue f B n strong
  have pg := stillDue g B n strong
  rw [headRegister _ _ B n rows] at pf
  exact abs_le.mpr ⟨by linarith [pf.1,pg.2],by linarith [pf.2,pg.1]⟩

theorem bothClose (h B n : ℕ) (strong : 2 ≤ B) (through : width (7+n)+1 ≤ h) :
    |listen (ahead 2 lower) B - listen (ahead 2 (keep h)) B| ≤ 2 / (receipt B n:ℝ) ∧
    |reading B - listen (keep h) B| ≤ 2 / (receipt B n:ℝ) := by
  constructor
  · apply closeness _ _ B n strong
    intro i present
    rw [ahead,ahead,agrees h _ (by omega)]
  change |listen lower B - listen (keep h) B| ≤ _
  exact closeness _ _ B n strong (fun i within ↦ (agrees _ _ (by omega)).symm)

theorem nativeAnchor (h : ℕ) (old : width 7 ≤ h) :
    0 < angle (keep h) 7 := by
  have same : readout (keep h) 7 = readout lower 7 := by
    unfold readout test
    refine sum_congr rfl ?_
    intro j hh
    have inWord := mem_range.mp hh
    rw [charge,charge,agrees h _ (by omega)]
  rw [angle,same]
  have original : 0 < angle lower 7 := by
    rw [fresh _ (by decide),exact_phase _ (by decide),terminal _ _ (by decide)]
    exact ⟨137,by decide,by decide,by decide,by
      rw [physical _ _ (by decide : 2 < 137)]
      decide⟩
  exact original

theorem earlyBill (f : Stream) (B : ℕ) (large : 2 ≤ B) (hot : 0 < angle f 7) :
    0 < listen f B := by
  have first : 0 < component f B 0 := by
    unfold component receipt
    have active : 0 < angle f (7+0) := hot
    have pos : 0 < B := by omega
    positivity
  exact first.trans_le ((converges _ B large).le_tsum 0 (fun i _ ↦ positiveEntry _ _ _))

def fullRank (f : Stream) (B : ℕ) : Prop :=
  ∀ a b : ℤ, (a:ℝ)*listen (ahead 2 f) B + b * listen f B = 0 → a=0 ∧ b=0

theorem rankTest (f : Stream) (B : ℕ) (base : 4 ≤ B) (positive : 0 < angle f 7)
    (live : ∀ d ≥ 7, f (selected d)=1)
    (void : ∀ n ≥ 6, lower n = 0 → f n = 0) :
    fullRank f B ∧ ∀ a b : ℤ, a≠0 →
      (a:ℝ)*listen (ahead 2 f) B+b*listen f B ∉ Set.range (fun x : ℚ ↦ (x:ℝ)) := by
  have strict := signedTest f live void B base
  refine ⟨?_,strict⟩
  intro a b eq
  have first : a=0 := by
    by_contra bad
    exact strict a b bad ⟨0,by simpa using eq.symm⟩
  rw [first,Int.cast_zero,zero_mul,zero_add] at eq
  have yes := earlyBill f B (by omega) positive
  exact ⟨first,by exact_mod_cast (mul_eq_zero.mp eq).resolve_right yes.ne'⟩

theorem retainedRank (h B : ℕ) (base : 4 ≤ B) (wide : width 7 ≤ h) :
    fullRank (keep h) B ∧ ∀ a b : ℤ, a≠0 →
      (a:ℝ)*listen (ahead 2 (keep h)) B + b*listen (keep h) B ∉ Set.range (fun x : ℚ ↦ (x:ℝ)) :=
  rankTest _ B base (nativeAnchor h wide) (fun d high ↦ (stillBackward h d high).1)
    (fun _ _ zero ↦ orphan h _ zero)

theorem nativeRank (B : ℕ) (base : 4 ≤ B) : fullRank lower B := by
  have first : 0 < angle lower 7 := by
    rw [fresh _ (by decide),exact_phase _ (by decide),terminal _ _ (by decide)]
    exact ⟨137,by decide,by decide,by decide,by
      rw [physical _ _ (by decide : 2 < 137)]
      decide⟩
  refine (rankTest _ B base first ?_ (fun _ _ e ↦ e)).1
  intro d late
  rw [lower_calibration _ (by have := (chosen d).1;omega)]
  simp [speaker,(chosen d).2.1]

/-- An upper prefix calibrator consumes exactly the inherited price
at the physical label q. This is a unary test on the old frame. -/
theorem needAt (f : Stream) (q k : ℕ) (prior : 6 ≤ q)
    (start : 2^k ≤ q) (room : q-2 < width k) (prime : q.Prime) :
    q ∣ price (ahead 2 f) (width k) k ↔ f q ≠ 0 := by
  have anchor : q-2+2 = q := by omega
  constructor
  · intro sees
    rw [price] at sees
    obtain ⟨j,on,shared⟩ := (prime.prime.dvd_finsetProd_iff _).mp sees
    have ident := (Nat.prime_dvd_prime_iff_eq prime (prime_row _ _ _ _ on)).mp shared
    obtain ⟨_,past,_,unpaidRow⟩ := mem_filter.mp on
    have light := (physical _ _ past).mp unpaidRow
    rw [ahead,←ident] at light
    intro mute
    simp [mute] at light
  intro alive
  have goes : witness (ahead 2 f) (q-2) := by
    rw [physical _ _ (by omega),ahead,anchor]
    simpa [speaker,prime] using alive
  have physicalAt : q-2 ∈ unpaid (ahead 2 f) (width k) k :=
    mem_filter.mpr ⟨mem_range.mpr room,by omega,by omega,goes⟩
  have pay := (product_test _ _ _ _).mp (dvd_refl _) _ physicalAt
  rwa [anchor] at pay

theorem spikes (H N : ℕ) (far : value jointAt ≠ 0) :
    ∃ i ≥ N, ∃ q > H+N, q.Prime ∧
      q ∣ price (ahead 2 lower) (width (7+i)) (7+i) ∧
      ¬ q ∣ price (ahead 2 (keep H)) (width (7+i)) (7+i) := by
  obtain ⟨q,old,high⟩ := (survives jointAt).mp far (H+2^(7+N)+16)
  have pos : 0 < 2^(7+N) := by positivity
  have amount := Nat.lt_two_pow_self (n:=7+N)
  have large : 7 ≤ q := by omega
  rw [single_origin _ (by omega)] at high
  obtain ⟨active,engaged⟩ := mul_ne_zero_iff.mp high
  have prime : q.Prime := by
    rw [lower_calibration _ (by omega)] at active
    by_contra nope
    simp [speaker,nope] at active
  let k := stamp q
  have tall : 7+N ≤ k := Nat.le_log_of_pow_le (by decide) (by omega)
  obtain ⟨small,highEnd⟩ := (band_at q k (by omega)).mp rfl
  have bound : q-2 < width k := by rw [(frame _ (by omega : 5 ≤ k)).2];omega
  have cut : keep H q = 0 := by
    rw [discarded _ _ (by omega)]
    have unit : lower (q+2)=1 :=
      (by decide : ∀ r : Bit, r ≠ 0 → r=1) _ engaged
    simp [Core.CommonMinor.erase,unit]
  refine ⟨k-7,by omega,q,by omega,prime,?_⟩
  rw [Nat.add_sub_cancel' (show 7 ≤ k by omega),needAt _ _ _ (by omega) small bound prime,
    needAt _ _ _ (by omega) small bound prime]
  exact ⟨active,not_not.mpr cut⟩

theorem liveEscape (H B : ℕ) (base : 4 ≤ B) (far : value jointAt ≠ 0)
    (a b : ℤ) (essential : a≠0) :
    (a:ℝ)*listen (ahead 2 lower) B + b*listen (ahead 2 (keep H)) B ∉
      Set.range (fun x : ℚ ↦ (x:ℝ)) := by
  rintro ⟨x,signed⟩
  let A := (x.den:ℤ)*a
  let C := (x.den:ℤ)*b
  have carried : (A:ℝ)*listen (ahead 2 lower) B + C*listen (ahead 2 (keep H)) B = x.num := by
    have paid : (x:ℝ)*x.den = x.num := by
      rw [Rat.cast_def,div_mul_cancel₀ _ (by exact_mod_cast x.den_ne_zero)]
    change (x:ℝ) = _ at signed
    rw [signed] at paid
    unfold A C
    push_cast
    linear_combination paid
  let N := H+A.natAbs+4*A.natAbs+4*C.natAbs+1
  have nz : A ≠ 0 := mul_ne_zero (by exact_mod_cast x.den_ne_zero) essential
  obtain ⟨i,after,q,beyond,prime,active,quiet⟩ := spikes H N far
  have high : N < 2^i := (Nat.lt_two_pow_self (n:=N)).trans_le
    (Nat.pow_le_pow_right (by decide) after)
  have row := sameCharge _ _ B i base A C x.num
    (by unfold N at high;omega) (by unfold N at high;omega) carried
  have due := reduce _ _ _ (by omega) _ _ row
  have debt := (prime.dvd_mul.mp (active.trans due)).resolve_right quiet
  exact Nat.not_dvd_of_pos_of_lt (Int.natAbs_pos.mpr nz) (by unfold N at beyond;omega) debt

def inert (h : ℕ) : Prop := ∀ q > h, jointAt q = 0

theorem exactCut (h q : ℕ) (wide : 7 ≤ h) (past : h < q) :
    keep h q = lower q ↔ jointAt q = 0 := by
  rw [discarded _ _ past,Core.CommonMinor.erase,single_origin _ (by omega)]
  exact (by decide : ∀ a b : Bit, a * (1-b)=a ↔ a*b=0) _ _

theorem frozen (h : ℕ) (wide : 7 ≤ h) (no : inert h) :
    keep h = lower := by
  funext q
  by_cases past : h < q
  · exact (exactCut _ _ wide past).mpr (no _ past)
  exact agrees _ _ (by omega)

def displacement (B h : ℕ) :=
    |listen (ahead 2 lower) B - listen (ahead 2 (keep h)) B|

theorem prefixMatches (f g : Stream) (B n : ℕ) (base : 4 ≤ B)
    (early : 8 < 2^n)
    (tight : |listen f B - listen g B| < 1 / (2*(scaleBill B n:ℝ))) :
    headCost f B n = headCost g B n := by
  have positive : 0 < B := by omega
  obtain ⟨u,fu⟩ := shared_register f B n positive
  obtain ⟨v,gv⟩ := shared_register g B n positive
  have fair := positiveBill B n base
  have scaleNow : 0 < (scaleBill B n:ℝ) := by positivity
  have lean (h : Stream) : |(scaleBill B n:ℝ)*(listen h B - headCost h B n)| < 1/4 := by
    have stop := narrow h B n base 2 (by simpa using early)
    norm_num [←mul_assoc] at stop
    rw [abs_mul,abs_of_pos scaleNow]
    linarith
  have upper : |(scaleBill B n:ℝ)*(listen f B-listen g B)| < 1/2 := by
    rw [abs_mul,abs_of_pos scaleNow]
    rw [lt_div_iff₀ (by positivity)] at tight
    linarith
  have pending : |(u:ℝ)-v| < 1 := by
    rw [←fu,←gv]
    unfold headCost at *
    rw [abs_lt]
    obtain ⟨x,y⟩ := abs_lt.mp (lean f)
    obtain ⟨z,w⟩ := abs_lt.mp (lean g)
    obtain ⟨a,b⟩ := abs_lt.mp upper
    constructor <;> linarith
  have same : u=v := by
    obtain ⟨lo,hi⟩ := abs_lt.mp pending
    have high : (u:ℝ) < v+1 := by linarith
    have low : (v:ℝ) < u+1 := by linarith
    have up : u < v+1 := by exact_mod_cast high
    have down : v < u+1 := by exact_mod_cast low
    omega
  exact mul_left_cancel₀ scaleNow.ne' (fu.trans ((by rw [same] : (u:ℝ)=v).trans gv.symm))

theorem billStep (B n : ℕ) (base : 4 ≤ B) :
    scaleBill B n ≤ scaleBill B (n+1) := by
  have growth : B^placeSize n ≤ B^placeSize (n+1) := by
    rw [half]
    exact Nat.pow_le_pow_right (by omega) (by omega)
  apply Nat.mul_le_mul growth
  rw [purse,purse,half,reserve,reserve,prod_range_succ]
  have big : 1 ≤ envelope (7+n) := Nat.centralBinom_pos _
  exact Nat.mul_le_mul (by omega) (Nat.le_mul_of_pos_right _ big)

theorem chamberTest (f g : Stream) (B i : ℕ) (base : 4 ≤ B) (early : 8 < 2^i)
    (cheap : |listen f B - listen g B| < 1 / (2*(scaleBill B (i+1):ℝ))) :
    angle f (7+i) = angle g (7+i) := by
  have x := positiveBill B i base
  have y := positiveBill B (i+1) base
  have head := prefixMatches f g B i base early (cheap.trans_le
    (one_div_le_one_div_of_le (by positivity) (by exact_mod_cast Nat.mul_le_mul_left 2 (billStep B i base))))
  have nx := prefixMatches f g B (i+1) base
    (early.trans_le (Nat.pow_le_pow_right (by decide) (by omega))) cheap
  rw [headCost,headCost] at head
  rw [headCost,headCost,sum_range_succ,sum_range_succ,head] at nx
  have chargeNow := add_left_cancel nx
  rw [component,component] at chargeNow
  have pos : 0 < B := by omega
  exact (div_left_inj' (by unfold receipt;positivity)).mp chargeNow

theorem stillSpike (h B q : ℕ) (base : 4 ≤ B) (old : width 10 ≤ h)
    (past : h < q) (lit : jointAt q ≠ 0) :
    1 / (2*(scaleBill B (stamp q-7+1):ℝ)) ≤ displacement B h := by
  have oldCost : 2^11 ≤ h := old
  have wide : 7 ≤ h := by omega
  by_contra! cheap
  rw [single_origin _ (by omega)] at lit
  obtain ⟨active,engaged⟩ := mul_ne_zero_iff.mp lit
  have prime : q.Prime := by
    rw [lower_calibration _ (by omega)] at active
    by_contra nope
    simp [speaker,nope] at active
  let k := stamp q
  have tall : 11 ≤ k := Nat.le_log_of_pow_le (by decide) (by omega)
  obtain ⟨small,highEnd⟩ := (band_at q k (by omega)).mp rfl
  have bound : q-2 < width k := by rw [(frame _ (by omega : 5 ≤ k)).2];omega
  have cut : keep h q = 0 := by
    rw [discarded _ _ (by omega)]
    have unit : lower (q+2)=1 :=
      (by decide : ∀ r : Bit, r ≠ 0 → r=1) _ engaged
    simp [Core.CommonMinor.erase,unit]
  have required := (needAt lower q k (by omega) small bound prime).mpr active
  have quiet := mt (needAt (keep h) q k (by omega) small bound prime).mp (not_not.mpr cut)
  have late : 8 < 2^(k-7) :=
    (show 8 < 2^4 by decide).trans_le (Nat.pow_le_pow_right (by decide) (by omega))
  have same := chamberTest (ahead 2 lower) (ahead 2 (keep h)) B (k-7) base late cheap
  rw [Nat.add_sub_cancel' (by omega : 7 ≤ k)] at same
  have relation : ((1:ℤ):ℝ) * angle (ahead 2 lower) k +
      ((-1:ℤ):ℝ) * angle (ahead 2 (keep h)) k = 0 := by simp [same]
  have pays := reduce _ _ k (by omega) _ _ relation
  simp only [Int.natAbs_one,one_mul] at pays
  exact quiet (required.trans pays)

/-- If a future coefficient has a different physical label, a
strictly late real equality of the two controls is impossible.
This does not assume any later activation after that coefficient. -/
theorem stillSeparate (h B : ℕ) (base : 4 ≤ B) (old : width 10 ≤ h) :
    listen (ahead 2 lower) B = listen (ahead 2 (keep h)) B ↔ inert h := by
  have oldCost : 2^11 ≤ h := old
  have wide : 7 ≤ h := by omega
  constructor
  · intro equalBill q past
    by_contra lit
    have strong : listen (ahead 2 lower) B = listen (ahead 2 (keep h)) B := equalBill
    have live := stillSpike h B q base old past lit
    unfold displacement at live
    rw [strong,sub_self,abs_zero] at live
    have bay := positiveBill B (stamp q-7+1) base
    exact (not_le_of_gt (show 0 < 1/(2*(scaleBill B (stamp q-7+1):ℝ)) by positivity)) live
  intro no
  rw [frozen _ wide no]

/-- This comparison is between two unary calibrations. The
right-hand register uses the *same* fixed control at all heights. -/
theorem affineGap (h B : ℕ) (wide : 7 ≤ h) (base : 4 ≤ B) :
    listen (ahead 2 lower) B - listen (ahead 2 (keep h)) B ∉
      Set.range (fun x : ℚ ↦ (x:ℝ)) ↔ value jointAt ≠ 0 := by
  constructor
  · intro irr stopped
    obtain ⟨K,law⟩ := (equal _ _).mp (show value jointAt = value 0 from stopped)
    let R := K+h+7
    have stop : inert R := fun q past ↦ law q (by unfold R at past;omega)
    have same := frozen R (by unfold R;omega) stop
    have eventual : ∀ n > R, lower n = keep h n := by
      intro n high
      have matchNow := congrFun same n
      rw [discarded R n high] at matchNow
      have out : keep h n = Core.CommonMinor.erase lower n := discarded h n (by unfold R at high;omega)
      rw [out];exact matchNow.symm
    have clipped : ∀ i ≥ R,
        component (ahead 2 lower) B i = component (ahead 2 (keep h)) B i := by
      intro i past
      have identical : readout (ahead 2 lower) (7+i) = readout (ahead 2 (keep h)) (7+i) := by
        unfold readout test
        refine sum_congr rfl ?_
        intro j _
        by_cases head : j+2 ≤ R
        · have budget := Nat.lt_two_pow_self (n:=7+i)
          simp [weight,Nat.div_eq_of_lt (by omega : j+2 < 2^(7+i))]
        rw [charge,charge,ahead,ahead,←eventual _ (by omega)]
      rw [component,component,angle,angle,identical]
    have pos : 0 < B := by omega
    obtain ⟨u,eu⟩ := shared_register (ahead 2 lower) B R pos
    obtain ⟨v,ev⟩ := shared_register (ahead 2 (keep h)) B R pos
    have cut (f : Stream) : listen f B = headCost f B R + ∑' i,component f B (i+R) :=
      ((converges _ B (by omega)).sum_add_tsum_nat_add R).symm
    have tail : (fun i ↦ component (ahead 2 lower) B (i+R)) =
        fun i ↦ component (ahead 2 (keep h)) B (i+R) := funext fun i ↦ clipped _ (by omega)
    have clear := positiveBill B R base
    apply irr
    refine ⟨((u:ℚ)-v)/scaleBill B R,?_⟩
    push_cast
    rw [cut,cut,tail,add_sub_add_right_eq_sub,div_eq_iff (by positivity),mul_comm,mul_sub,
      headCost,headCost,eu,ev]
  intro far
  have claim := liveEscape h B base far 1 (-1) one_ne_zero
  simpa [sub_eq_add_neg] using claim

theorem budgetWindow (B h i : ℕ) (base : 2 ≤ B) (wide : 7 ≤ h)
    (breach : 2 / (receipt B i:ℝ) < displacement B h) :
    ∃ n, h < n ∧ n < width (7+i)+2 ∧
      jointAt n ≠ 0 := by
  by_contra! dead
  have kept : ∀ n < width (7+i), ahead 2 lower n = ahead 2 (keep h) n := by
    intro n inside
    rw [ahead,ahead]
    by_cases near : n+2 ≤ h
    · rw [agrees _ _ near]
    have native := (exactCut h (n+2) wide (by omega)).mpr (dead _ (by omega) (by omega))
    exact native.symm
  exact (not_le_of_gt breach) (closeness _ _ _ _ base kept)

theorem smallRadius (B : ℕ) (base : 2 ≤ B) (t : ℝ) (strict : 0 < t) :
    ∃ i, 2/(receipt B i:ℝ) < t := by
  obtain ⟨i,high⟩ := exists_nat_gt ((2:ℝ)/t)
  have more : i ≤ placeSize (i+1) := by
    have enough := Nat.lt_two_pow_self (n:=7+(i+1))
    unfold placeSize
    omega
  have room : i ≤ receipt B i := by
    exact more.trans ((Nat.lt_two_pow_self (n:=placeSize (i+1))).le.trans
      (Nat.pow_le_pow_left base _))
  have fee : (2:ℝ)/t < receipt B i := high.trans_le (by exact_mod_cast room)
  have early : 0 < B := by omega
  refine ⟨i,?_⟩
  rw [div_lt_iff₀ (by unfold receipt;positivity),mul_comm]
  exact (div_lt_iff₀ strict).mp fee

theorem singleComparison (B : ℕ) (base : 4 ≤ B) :
    (∀ h ≥ width 10, 0 < displacement B h) ↔
      ∃ x : Branch, ∃ χ : Observer, over x χ ∧
        χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
        χ (turnBy 2 (value jointAt)) = 1 := by
  have ident : value jointAt = value (couple speaker) := by
    rw [wired,lower_value]
    rfl
  rw [←Core.OpeningArc.internal_turn,Core.OpeningArc.prefix_iff,awake,one_future_port,←ident]
  constructor
  · intro transfers
    apply (survives jointAt).mpr
    intro r
    let h := width 10+r
    have room : width 10 ≤ h := by omega
    have high : 7 ≤ h := le_trans (by decide : 7 ≤ width 10) room
    obtain ⟨i,buy⟩ := smallRadius B (by omega) _ (transfers h room)
    obtain ⟨n,past,_,on⟩ := budgetWindow B h i (by omega) high buy
    exact ⟨n,by omega,on⟩
  intro fires h after
  have head : 7 ≤ h := le_trans (by decide : 7 ≤ width 10) after
  have strong := (affineGap h B head base).mpr fires
  rw [displacement,abs_pos]
  intro zero
  exact strong ⟨0,by simp [zero]⟩

/-- Thresholds can be nested without moving the launch origin. -/
theorem exactResidual (B : ℕ) (base : 4 ≤ B) :
    (∀ h ≥ width 10, listen (ahead 2 lower) B = listen (ahead 2 (keep h)) B) ↔
      (∀ q > width 10, jointAt q = 0) := by
  constructor
  · intro identical
    exact (stillSeparate _ _ base le_rfl).mp (identical _ le_rfl)
  intro stopped h large
  exact (stillSeparate _ _ base large).mpr (fun q past ↦ stopped q (by omega))

/-- A strict numerical bound at a single prefix buys a specific
complete pair of arm values. It is not assumed at all prefixes. -/
theorem physicallyBilled (B h i : ℕ) (base : 2 ≤ B) (wide : 7 ≤ h)
    (breach : 2 / (receipt B i:ℝ) < displacement B h) :
    ∃ n, h < n ∧ n < width (7+i)+2 ∧ lower n=1 ∧ lower (n+2)=1 := by
  obtain ⟨n,late,cap,on⟩ := budgetWindow B h i base wide breach
  rw [single_origin _ (by omega)] at on
  obtain ⟨a,b⟩ := mul_ne_zero_iff.mp on
  have bit : ∀ r : Bit, r≠0 → r=1 := by decide
  exact ⟨n,late,cap,bit _ a,bit _ b⟩

theorem sameShadow (h : ℕ) :
    value (keep h) = value lower * (1 - forward 2 (value lower)) := by
  change value (keep h) = value (Core.CommonMinor.erase lower)
  exact (equal _ _).mpr ⟨h+1,fun n late ↦ discarded h n (by omega)⟩

/-- One old character works for all histories simultaneously. -/
theorem sameOldCharacter :
    ∃ χ : Observer, over backwardUnit χ ∧ χ (value lower) = 1 ∧
      χ (forward 2 (value lower)) = 0 ∧
      ∀ h : ℕ, χ (value (keep h)) = 1 ∧ χ (forward 2 (value (keep h))) = 0 := by
  obtain ⟨χ,_,on,off,_,back,_⟩ := one_shadow_observer
  refine ⟨χ,back,on,off,?_⟩
  intro h
  have payment : χ (value (keep h)) = 1 := by
    rw [sameShadow,map_mul,map_sub,map_one,on,off,sub_zero,mul_one]
  have quiet := congrArg χ (noOutput h)
  rw [map_mul,payment,one_mul,map_zero] at quiet
  exact ⟨payment,quiet⟩

/-- At each radius the native two heights can already detect any
homogeneous relation. Every requested old profile of this comparison
also admits a control with the very same homogeneous rank. -/
theorem finiteRankMiss (B n : ℕ) (base : 4 ≤ B) :
    fullRank lower B ∧ ∃ h > n,
      (∀ j ≤ n, keep h j = lower j ∧ couple (keep h) j = couple lower j) ∧
      fullRank (keep h) B ∧
      listen (keep h) B ∈ Set.range (fun r : ℚ ↦ (r:ℝ)) ∧
      (∀ χ : Observer, ¬(χ (turnBy 2 (value (keep h)))=1 ∧ χ (value (keep h))=1)) ∧
      displacement B h ≤ 2 / (receipt B n:ℝ) ∧
      |reading B - listen (keep h) B| ≤ 2 / (receipt B n:ℝ) := by
  let h := n + width (7+n) + width 7 + 7
  have close := bothClose h B n (by omega) (by unfold h;omega)
  refine ⟨nativeRank B base,h,by unfold h;omega,?_,
      (retainedRank h B base (by unfold h;omega)).1,rationalMixed h B base,
      noReceiver h,close.1,close.2⟩
  intro j row
  exact ⟨agrees h j (by unfold h;omega),oldRows h j (by unfold h;omega) (by unfold h;omega)⟩

/-- An irrational affine difference at just one prescribed old
cut is equivalent to survival of the true charged row in the dual. -/
theorem oneCutAffine (h B : ℕ) (base : 4 ≤ B) (wide : 7 ≤ h) :
    listen (ahead 2 lower) B - listen (ahead 2 (keep h)) B ∉
      Set.range (fun x : ℚ ↦ (x:ℝ)) ↔
    ∃ z : RingAtInfinity, z ≠ 0 ∧ z * value lower = z ∧
        z * turnBy 2 (value lower) = z := by
  rw [affineGap _ _ wide base,common_input,←launch_read]

/-- The integer probe buys an actual carried response at a
relative depth larger than any prescribed replay. -/
theorem relativeBuy (B h r bound : ℕ) (base : 4 ≤ B) (after : width 10 ≤ h)
    (bill : 0 < displacement B (h+2^r*(bound+1))) :
    ∃ i j : ℕ, bound < j ∧ ∃ x : Branch,
      h < place x r + 2^r*j ∧ place x r + 2^r*j < width (7+i)+2 ∧
      sectionAt x r lower j *
        sectionAt (advance x 2) r lower (j+carry x r) = 1 := by
  have old : 7 ≤ h := le_trans (by decide : 7 ≤ width 10) after
  obtain ⟨i,rupture⟩ := smallRadius B (by omega) _ bill
  obtain ⟨n,far,top,on,lit⟩ := physicallyBilled B _ i (by omega) (by omega) rupture
  have ample : 0 < (2:ℕ)^r := by positivity
  have div : bound+1 ≤ n/2^r := (Nat.le_div_iff_mul_le ample).mpr (by rw [mul_comm];omega)
  let x : Branch := Core.ForwardPhase.ofNat n
  have original : place x r + 2^r*(n/2^r) = n := by
    unfold place x
    rw [Core.ForwardPhase.ofNat_val _ _ ample,Nat.mod_add_div]
  refine ⟨i,n/2^r,div,x,?_,?_,?_⟩
  · rw [original];omega
  · rw [original];exact top
  change (sectionAt x r lower * ahead (carry x r) (sectionAt (advance x 2) r lower)) (n/2^r) = 1
  rw [←transport]
  change couple lower (place x r + 2^r*(n/2^r)) = 1
  rw [original,couple,Pi.mul_apply,ahead,on,lit,mul_one]


end
end Core.KeptRank
