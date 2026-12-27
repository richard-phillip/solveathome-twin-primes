import Core.ClosedBill

/-!
# A detector at a prescribed launch character

Read one lift of the entire output clock, including every changing test.
The same map reads every launch in the surviving branch of the replay
quotient. It neither chooses a new packet for each test nor displaces
the input turn.
-/

namespace Core.ReceiverLift




open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset
open scoped Real


open Core.TerminalBand Core.SharedIndex Core.RadialGate


open Core.FixedSignal

open Core.ClosedBill Filter
noncomputable section

def probe (p : ℕ → ℕ) (law : Tendsto p atTop atTop) : RingAtInfinity →+* RingAtInfinity where
  toFun x := x.compTendsto p law
  map_one' := rfl
  map_zero' := rfl
  map_mul' x y := by
    induction x,y using Germ.inductionOn₂ with
    | _ f g => rfl
  map_add' x y := by
    induction x,y using Germ.inductionOn₂ with
    | _ f g => rfl

def stamp (q : ℕ) := Nat.log 2 q

theorem band_at (q k : ℕ) (pos : 0 < q) :
    stamp q = k ↔ 2^k ≤ q ∧ q < 2*2^k := by
  constructor
  · intro eq
    rw [← eq,stamp]
    exact ⟨Nat.pow_log_le_self 2 pos.ne',by
      rw [mul_comm,←pow_succ]; exact Nat.lt_pow_succ_log_self (by decide) _⟩
  · rintro ⟨low,top⟩
    exact Nat.log_eq_of_pow_le_of_lt_pow low (by rw [pow_succ,mul_comm];exact top)

theorem grows : Tendsto stamp atTop atTop := by
  apply tendsto_atTop.mpr
  intro B
  filter_upwards [eventually_ge_atTop (2^B)] with q valid
  exact Nat.le_log_of_pow_le (by decide) valid

def pull := probe stamp grows

/-- Activity mask on the moving launch axis, computed from one
physical scalar. -/
def flag (f : Stream) (k : ℕ) : Bit :=
  if scale (width k) ∣ readout f k then 0 else 1

def beacon := value (flag lower)

def origin := turnBy 2 (value jointAt)

theorem lamp :
    origin = turnBy 2 (value lower) * value lower := by
  rw [origin,wired,map_mul,(round_trip 2 _).2]

def spot (q : ℕ) : Bit := chargeBit (q-2)
  where chargeBit (i : ℕ) := couple speaker i

theorem registered : origin = value spot := by
  rw [origin,wired,lower_value]
  rfl

def slots (k : ℕ) := unpaid speaker (width k) k

theorem roof (k n : ℕ) (late : 5 ≤ k) (hit : n ∈ slots k) :
    stamp (n+2) = k ∧ spot (n+2) = 1 ∧ 2^k ≤ n+2 ∧ n+2 < width k := by
  obtain ⟨inside,old,beyond,lit⟩ := mem_filter.mp hit
  have prior := mem_range.mp inside
  have last := last_labels _ _ _ late hit (by rw [←(frame k late).2];exact prior)
  have active := (physical speaker n old).mp lit
  rw [spot, Nat.add_sub_cancel]
  refine ⟨(band_at _ _ (by omega)).mpr ⟨beyond,last⟩,?_,beyond,by rw [(frame k late).2];exact last⟩
  exact (by decide : ∀ a : Bit, a ≠ 0 → a = 1) _ active

theorem back (q : ℕ) (large : 0 < q) (depth : 5 ≤ stamp q) (lit : spot q = 1) :
    q-2 ∈ slots (stamp q) := by
  obtain ⟨first,bound⟩ := (band_at q (stamp q) large).mp rfl
  have deep := frame (stamp q) depth
  have old : 2 < q-2 := by omega
  apply mem_filter.mpr
  refine ⟨mem_range.mpr (by omega),old,by omega,(physical _ _ old).mpr ?_⟩
  change couple speaker (q-2) ≠ 0
  exact ne_zero_of_eq_one lit

theorem price_live (k : ℕ) (deep : 5 ≤ k) :
    flag lower k = 1 ↔ (slots k).Nonempty := by
  rw [flag,launch_same _ deep]
  by_cases paid : scale (width k) ∣ readout speaker k
  · rw [if_pos paid]
    apply iff_of_false zero_ne_one
    rintro ⟨n,hit⟩
    obtain ⟨inside,old,high,on⟩ := mem_filter.mp hit
    exact (terminal _ _ deep).mpr ⟨n,mem_range.mp inside,old,high,on⟩ paid
  rw [if_neg paid]
  obtain ⟨n,inside,old,tall,live⟩ := (terminal _ _ deep).mp paid
  exact iff_of_true rfl ⟨n,mem_filter.mpr ⟨mem_range.mpr inside,old,tall,live⟩⟩

def above (β χ : Observer) := ∀ g : RingAtInfinity, χ (pull g) = β g

def safe (χ : Observer) :=
    χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧ χ origin = 1

def selector (v : ℕ → ℕ) : Prop :=
    (∀ k : ℕ, 5 ≤ k → (slots k).Nonempty → v k - 2 ∈ slots k) ∧
    ∀ k : ℕ, 5 ≤ k → 2^k ≤ v k ∧ v k < width k

theorem fallback (i : ℕ → ℕ) : ∃ v, selector v ∧
    ∀ k : ℕ, 5 ≤ k → (slots k).Nonempty → i k ∈ slots k → v k = i k+2 := by
  classical
  let v (k : ℕ) := if i k ∈ slots k then i k+2 else
                   if h : (slots k).Nonempty then (slots k).min' h + 2 else 2^k
  refine ⟨v,⟨?_,?_⟩,?_⟩
  · intro k _ openPacket
    unfold v
    split
    · simp [*]
    rw [Nat.add_sub_cancel]
    exact min'_mem _ _
  · intro k large
    unfold v
    split
    · rename_i on
      exact (roof _ _ large on).2.2
    split
    · rename_i lit
      exact (roof _ _ large (min'_mem _ lit)).2.2
    have a := frame k large
    omega
  intro k _ _ boom
  simp [v,boom]

theorem waiting (u : ℕ → ℕ) (leg : selector u) :
    Tendsto u atTop atTop := by
  apply tendsto_atTop.mpr
  intro B
  filter_upwards [eventually_ge_atTop (B+5)] with k past
  exact (show B ≤ 2^k by have := Nat.lt_two_pow_self (n:=k);omega).trans (leg.2 k (by omega)).1

theorem replay_gate (u : ℕ → ℕ) (leg : selector u) :
    ∀ g : RingAtInfinity, probe u (waiting u leg) (pull g) = g := by
  intro g
  induction g using Germ.inductionOn with
  | _ f =>
    change value (fun k ↦ f (stamp (u k))) = value f
    apply (equal _ _).mpr
    refine ⟨5,?_⟩
    intro i big
    have code := leg.2 i big
    rw [(frame _ big).2] at code
    rw [(band_at _ _ (by have := (frame _ big).1;omega : 0 < u i)).mpr code]

def port (β : Observer) (u : ℕ → ℕ) (label : selector u) : Observer :=
    β.comp (probe u (waiting u label))

theorem returns_all (β : Observer) (u : ℕ → ℕ) (label : selector u) :
    above β (port β u label) := by
  intro v
  exact congrArg β (replay_gate u label v)

theorem pair_at (χ : Observer) : safe χ ↔ χ origin = 1 := by
  refine ⟨fun gate ↦ gate.2.2,fun fire ↦ ?_⟩
  have top := fire
  rw [lamp,map_mul] at top
  exact ⟨(by decide : ∀ a b : Bit, a*b=1 → a=1) _ _ top,
    (by decide : ∀ a b : Bit, a*b=1 → b=1) _ _ top,fire⟩

theorem on_path (u : ℕ → ℕ) (label : selector u) :
    probe u (waiting u label) origin = beacon := by
  rw [registered]
  change value (fun k ↦ spot (u k)) = value (flag lower)
  refine (equal _ _).mpr ⟨5,?_⟩
  intro k deep
  have high := (frame k deep).1
  have roofed := label.2 k deep
  by_cases gate : (slots k).Nonempty
  · have live := (roof _ _ deep (label.1 _ deep gate)).2.1
    rw [Nat.sub_add_cancel (by omega : 2 ≤ u k)] at live
    exact live.trans ((price_live k deep).mpr gate).symm
  have returns : stamp (u k) = k := by
    rw [(frame _ deep).2] at roofed
    exact (band_at _ _ (by omega)).mpr roofed
  have first : spot (u k) ≠ 1 := by
    intro discharge
    refine gate ⟨u k-2,?_⟩
    have cost := back (u k) (by omega) (by omega) discharge
    rwa [returns] at cost
  exact (by decide : ∀ a b : Bit, a ≠ 1 → b ≠ 1 → a=b) _ _ first
    (mt (price_live _ deep).mp gate)

theorem pull_under : origin * pull beacon = origin := by
  rw [registered]
  change value (fun q ↦ spot q * flag lower (stamp q)) = value spot
  refine (equal _ _).mpr ⟨32,?_⟩
  intro q high
  have depth : 5 ≤ stamp q := Nat.le_log_of_pow_le (by decide) high
  by_cases on : spot q = 1
  · rw [(price_live _ depth).mpr ⟨q-2,back _ (by omega) depth on⟩,mul_one]
  rw [show spot q=0 from (by decide : ∀ t : Bit, t≠1 → t=0) _ on,zero_mul]

theorem all_lift (β : Observer) :
    β beacon = 1 ↔ ∃ χ : Observer, above β χ ∧ safe χ := by
  constructor
  · intro busy
    obtain ⟨u,tag,_⟩ := fallback (fun _ ↦ 0)
    refine ⟨port β u tag,returns_all _ _ _,(pair_at _).mpr ?_⟩
    exact (congrArg β (on_path u tag)).trans busy
  rintro ⟨χ,across,live⟩
  have h := congrArg χ pull_under
  rw [map_mul,live.2.2,one_mul,across] at h
  exact h

def clash (k : ℕ) : Bit :=
  if ∃ a ∈ slots k, ∃ b ∈ slots k, a≠b then 1 else 0

theorem lift_agrees (β χ : Observer) (transit : above β χ) (live : safe χ)
    (only : β (value clash)=0) (u : ℕ → ℕ) (label : selector u) :
    χ = port β u label := by
  have drop (v : RingAtInfinity) :
      χ (origin * (1-pull (value clash)) * v) = χ v := by
    rw [map_mul,map_mul,live.2.2,map_sub,map_one,transit,only,sub_zero,one_mul,one_mul]
  have shape (v : RingAtInfinity) :
       origin * (1-pull (value clash)) * v =
       origin * (1-pull (value clash)) * pull (probe u (waiting u label) v) := by
    induction v using Germ.inductionOn with
    | _ f =>
      rw [registered]
      change value (fun q ↦ spot q * (1-clash (stamp q)) * f q) =
        value (fun q ↦ spot q * (1-clash (stamp q)) * f (u (stamp q)))
      refine (equal _ _).mpr ⟨32,?_⟩
      intro q high
      have depth : 5 ≤ stamp q := Nat.le_log_of_pow_le (by decide) high
      by_cases fired : spot q = 1
      · have item := back q (by omega) depth fired
        have picked := label.1 (stamp q) depth ⟨_,item⟩
        by_cases same : q-2 = u (stamp q)-2
        · have hi := (label.2 (stamp q) depth).1
          have far : 32 ≤ 2^(stamp q) := (frame _ depth).1
          rw [show u (stamp q) = q by omega]
        have pair : clash (stamp q) = 1 :=
          if_pos ⟨_,item,_,picked,same⟩
        simp [pair]
      have none := (by decide : ∀ t : Bit, t ≠ 1 → t=0) _ fired
      simp [none]
  apply RingHom.ext
  intro w
  change χ w = β (probe u (waiting u label) w)
  rw [← drop w,shape w,drop,transit]

theorem two_outputs (β : Observer) (unit : β (value clash) = 1) :
    ∃ χ ψ : Observer, above β χ ∧ safe χ ∧ above β ψ ∧ safe ψ ∧ χ ≠ ψ := by
  classical
  let pick (k : ℕ) := ∃ a ∈ slots k, ∃ b ∈ slots k, a ≠ b
  have freedom : ∀ k : ℕ, ∃ i j, pick k → i ∈ slots k ∧ j ∈ slots k ∧ i ≠ j := by
    intro k
    by_cases chosen : pick k
    · obtain ⟨i,here,j,there,diff⟩ := chosen
      exact ⟨i,j,fun _ ↦ ⟨here,there,diff⟩⟩
    exact ⟨0,0,fun bad ↦ (chosen bad).elim⟩
  choose a b hit using freedom
  obtain ⟨u,left,yes⟩ := fallback a
  obtain ⟨v,right,no⟩ := fallback b
  let χ := port β u left
  let ψ := port β v right
  have bright : β beacon=1 := by
    have paid : value clash * beacon = value clash := by
      change value (fun k ↦ clash k * flag lower k) = value clash
      apply (equal _ _).mpr
      refine ⟨5,?_⟩
      intro k deep
      rw [clash]
      split
      · rename_i lit
        obtain ⟨i,active,_⟩ := lit
        rw [(price_live _ deep).mpr ⟨i,active⟩,mul_one]
      rw [zero_mul]
    have h := congrArg β paid
    rwa [map_mul,unit,one_mul] at h
  refine ⟨χ,ψ,returns_all _ _ _,(pair_at _).mpr ((congrArg β (on_path _ left)).trans bright),
    returns_all _ _ _,(pair_at _).mpr ((congrArg β (on_path _ right)).trans bright),?_⟩
  let changeable : Stream := fun q ↦ if q=u (stamp q) then 1 else 0
  have code : value clash * probe v (waiting v right) (value changeable) = 0 := by
    change value (fun i ↦ clash i * changeable (v i)) = value 0
    apply (equal _ _).mpr
    refine ⟨5,?_⟩
    intro k deep
    change _ = 0
    by_cases part : pick k
    · obtain ⟨old,far,diff⟩ := hit k part
      have alive : (slots k).Nonempty := ⟨_,old⟩
      have move := (roof k _ deep far).1
      rw [no k deep alive far]
      unfold changeable
      rw [move]
      simp [yes k deep alive old,Ne.symm diff]
    simp [clash,show ¬∃ a ∈ slots k, ∃ b ∈ slots k, a≠b from part]
  have empty := congrArg β code
  rw [map_mul,unit,one_mul,map_zero] at empty
  have hot : χ (value changeable) = 1 := by
    change β (probe u (waiting u left) (value changeable)) = 1
    have onBranch : probe u (waiting u left) (value changeable) = 1 := by
      change value (fun k ↦ changeable (u k)) = value 1
      apply (equal _ _).mpr
      refine ⟨5,?_⟩
      intro i ready
      have inside := left.2 i ready
      rw [(frame i ready).2] at inside
      have a := (frame i ready).1
      unfold changeable
      rw [(band_at _ _ (by omega : 0 < u i)).mpr inside,if_pos rfl]
      rfl
    rw [onBranch,map_one]
  intro same
  rw [same] at hot
  exact zero_ne_one (empty.symm.trans hot)

theorem unique_or_split (β : Observer) (lit : β beacon = 1) :
    (∃! χ : Observer, above β χ ∧ safe χ) ↔ β (value clash) = 0 := by
  constructor
  · intro solo
    by_contra other
    obtain ⟨χ,ψ,a,b,c,d,notSame⟩ :=
      two_outputs β ((by decide : ∀ t : Bit, t ≠ 0 → t=1) _ other)
    exact notSame (solo.unique ⟨a,b⟩ ⟨c,d⟩)
  · intro single
    obtain ⟨u,left,_⟩ := fallback (fun _ ↦ 0)
    exact ⟨port β u left,⟨returns_all _ _ _,(pair_at _).mpr
      ((congrArg β (on_path _ left)).trans lit)⟩,fun χ f ↦ lift_agrees _ _ f.1 f.2 single _ left⟩

/-- Every moving row test is evaluated at the carried origin by the
very same packet character. The bank uses one finite intersection
inside each physical label before asking for an observer. -/
def receives (F : ℕ → Stream) (K A : ℕ) : Prop :=
  ∃ n ∈ slots K, ∀ i ≤ A, F i (n+2) = 1

open scoped Classical in
def row_gate (F : ℕ → Stream) (A : ℕ) : RingAtInfinity :=
  value (fun k ↦ if receives F k A then 1 else 0)

def depthLaw (β : Observer) (F : ℕ → Stream) : Prop :=
  ∀ A, β (row_gate F A) = 1

theorem purchase (F : ℕ → Stream) (A : ℕ) :
    origin * (∏ i ∈ range (A+1), value (F i)) * pull (row_gate F A) =
        origin * (∏ i ∈ range (A+1), value (F i)) := by
  classical
  have shape : ∀ r : ℕ, ∏ i ∈ range r, value (F i) =
      value (fun q ↦ ∏ i ∈ range r, F i q) := by
    intro r
    induction r with
    | zero => simp; rfl
    | succ m old =>
      rw [prod_range_succ,old]
      change value (fun j ↦ (∏ i ∈ range m, F i j) * F m j) = _
      simp only [prod_range_succ]
  rw [registered,shape,row_gate]
  change value (fun q ↦ spot q * (∏ i ∈ range (A+1), F i q) *
      (if receives F (stamp q) A then 1 else 0)) =
    value (fun q ↦ spot q * (∏ i ∈ range (A+1), F i q))
  refine (equal _ _).mpr ⟨32,?_⟩
  intro q high
  by_cases shared : spot q * (∏ i ∈ range (A+1), F i q) = 0
  · rw [shared,zero_mul]
  have just := mul_ne_zero_iff.mp shared
  have marked := (by decide : ∀ t : Bit, t≠0 → t=1) _ just.1
  have whole : receives F (stamp q) A := by
    refine ⟨q-2,back q (by omega) (Nat.le_log_of_pow_le (by decide) high) marked,?_⟩
    intro i fit
    rw [Nat.sub_add_cancel (by omega : 2 ≤ q)]
    exact (by decide : ∀ t : Bit, t≠0 → t=1) _
      ((prod_ne_zero_iff.mp just.2) i (mem_range.mpr (by omega)))
  rw [if_pos whole,mul_one]

theorem built_from (β : Observer) (F : ℕ → Stream) (law : depthLaw β F) :
    ∃ u : ℕ → ℕ, ∃ path : selector u,
       safe (port β u path) ∧ ∀ i, port β u path (value (F i)) = 1 := by
  classical
  let level (k : ℕ) := (range (k+1)).filter fun A ↦ receives F k A
  let rank (k : ℕ) := (insert 0 (level k)).max' (by simp)
  have optimal (k : ℕ) : ∃ i, receives F k (rank k) →
      i ∈ slots k ∧ ∀ d ≤ rank k, F d (i+2)=1 := by
    by_cases openAt : receives F k (rank k)
    · obtain ⟨i,lit⟩ := openAt
      exact ⟨i,fun _ ↦ lit⟩
    exact ⟨0,fun lit ↦ (openAt lit).elim⟩
  choose a active using optimal
  obtain ⟨u,leg,select⟩ := fallback a
  have honour (j : ℕ) :
      row_gate F j * probe u (waiting u leg) origin = row_gate F j ∧
      row_gate F j * probe u (waiting u leg) (value (F j)) = row_gate F j := by
    rw [registered]
    suffices evidence : ∀ h : Stream, (∀ k : ℕ, 5 ≤ k → j ≤ k →
        receives F k j → h (u k) = 1) →
        row_gate F j * probe u (waiting u leg) (value h) = row_gate F j by
      have fromRow (k : ℕ) (deep : 5 ≤ k) (ready : j ≤ k) (old : receives F k j) :
          u k = a k+2 ∧ a k ∈ slots k ∧ F j (a k+2)=1 := by
        have high : j ≤ rank k :=
          le_max' _ j (mem_insert_of_mem (mem_filter.mpr ⟨mem_range.mpr (by omega),old⟩))
        have still : receives F k (rank k) := by
          have body := max'_mem (insert 0 (level k)) (by simp)
          rcases mem_insert.mp body with start|above
          · have base : rank k=0 := start
            rwa [show rank k=j by omega]
          exact (mem_filter.mp above).2
        obtain ⟨on,tags⟩ := active k still
        exact ⟨select k deep ⟨_,on⟩ on,on,tags j high⟩
      constructor
      · apply evidence
        intro k deep ready old
        obtain ⟨eq,on,_⟩ := fromRow k deep ready old
        rw [eq]
        exact (roof k _ deep on).2.1
      apply evidence
      intro k deep ready old
      obtain ⟨eq,_,ok⟩ := fromRow k deep ready old
      rwa [eq]
    intro h pay
    rw [row_gate]
    change value (fun k ↦ (if receives F k j then 1 else 0)*h (u k)) =
      value (fun k ↦ if receives F k j then 1 else 0)
    refine (equal _ _).mpr ⟨j+5,?_⟩
    intro k big
    split
    · rename_i ok
      rw [pay k (by omega) (by omega) ok,mul_one]
    rw [zero_mul]
  have claim (j : ℕ) (b : RingAtInfinity)
      (pin : row_gate F j * probe u (waiting u leg) b = row_gate F j) :
      port β u leg b = 1 := by
    have exactPay := congrArg β pin
    rwa [map_mul,law j,one_mul] at exactPay
  exact ⟨u,leg,(pair_at _).mpr (claim _ _ (honour 0).1),fun i ↦ claim _ _ (honour i).2⟩

theorem all_clocks (β : Observer) (F : ℕ → Stream) :
    depthLaw β F ↔
    ∃ χ : Observer, above β χ ∧ safe χ ∧ ∀ i, χ (value (F i))=1 := by
  constructor
  · intro compatible
    obtain ⟨u,path,result,ok⟩ := built_from _ _ compatible
    exact ⟨port _ _ path,returns_all _ _ _,result,ok⟩
  rintro ⟨χ,direct,ok,same⟩ A
  have tally := congrArg χ (purchase F A)
  rw [map_mul,map_mul,ok.2.2,direct,map_prod] at tally
  simpa only [same,prod_const_one,one_mul] using tally

/-- Prescription on the actual output ray at each requested
resolution, including requests made after any finite replay. -/
theorem named_direction (β : Observer) (x : Branch) :
    depthLaw β (fun i q ↦ if q % (i+1) = x.val (i+1) then 1 else 0) ↔
      ∃ χ : Observer, above β χ ∧ safe χ ∧ over x χ := by
  rw [all_clocks]
  refine exists_congr fun χ ↦ and_congr_right fun _ ↦ and_congr_right fun _ ↦ ?_
  constructor
  · intro requested M pos
    obtain ⟨i,tag⟩ := Nat.exists_eq_succ_of_ne_zero pos.ne'
    rw [tag]
    exact requested i
  exact fun everywhere i ↦ everywhere (i+1) (by omega)

theorem deletion_stays_dark (χ : Observer) :
    χ (turnBy 2 (value shadow) * value shadow) = 0 := by
  rw [←output,show value (couple shadow) = 0 by rw [shadow,mute]; rfl,map_zero,map_zero]

theorem split_from_index (k : ℕ) (deep : 5 ≤ k) :
    clash k=1 ↔ width k < gateMod k := by
  classical
  constructor
  · intro conflict
    rw [clash] at conflict
    split at conflict
    · rename_i proof
      obtain ⟨i,a,j,b,diff⟩ := proof
      have all : ({i,j}:Finset ℕ) ⊆ slots k := by
        intro l hit
        simp only [mem_insert,mem_singleton] at hit
        rcases hit with rfl|rfl <;> assumption
      have row : (i+2)*(j+2) ∣ gateMod k := by
        have cut := Finset.prod_dvd_prod_of_subset {i,j} (slots k) (fun m ↦ m+2) all
        rw [prod_insert (show i ∉ ({j}:Finset ℕ) by simp [diff]),prod_singleton] at cut
        exact cut
      have level : 2^k ≤ i+2 := (roof _ _ deep a).2.2.1
      have next : 2^k ≤ j+2 := (roof _ _ deep b).2.2.1
      have large := Nat.mul_le_mul level next
      have := frame k deep
      change width k < price speaker (width k) k
      exact lt_of_lt_of_le (by nlinarith : width k < (i+2)*(j+2))
        (Nat.le_of_dvd (price_pos _ _ _) row)
    exact (zero_ne_one conflict).elim
  intro great
  rw [clash]
  apply if_pos
  by_contra same
  by_cases live : (slots k).Nonempty
  · obtain ⟨n,on⟩ := live
    have single : slots k = {n} := by
      ext j
      rw [mem_singleton]
      exact ⟨fun h ↦ Classical.byContradiction fun bad ↦ same ⟨_,h,_,on,bad⟩,fun eq ↦ eq.symm ▸ on⟩
    change width k < ∏ i ∈ slots k, (i+2) at great
    rw [single,prod_singleton] at great
    exact (not_lt_of_ge great.le) (roof _ _ deep on).2.2.2
  have away := Finset.not_nonempty_iff_eq_empty.mp live
  change width k < ∏ i ∈ slots k, (i+2) at great
  rw [away,prod_empty] at great
  have := frame k deep
  omega

def crowded : RingAtInfinity :=
  value (fun k ↦ if width k < gateMod k then 1 else 0)

theorem cost_splits : crowded = value clash := by
  rw [crowded]
  refine (equal _ _).mpr ⟨5,?_⟩
  intro k deep
  simp only [←split_from_index _ deep]
  exact (by decide : ∀ b : Bit, (if b=1 then (1:Bit) else 0) = b) _

theorem sole_or_multiple (β : Observer) (active : β beacon=1) :
    (∃! χ : Observer, above β χ ∧ safe χ) ↔ β crowded = 0 := by
  rw [cost_splits,unique_or_split _ active]

/-- Projection on launch time alone has no information about position
inside the moving band. The one-row request separates these lifts. -/
theorem moving_test (β : Observer)
    (u : ℕ → ℕ) (path : selector u) (mask : ℕ → ℕ → Bit) :
    port β u path (value (fun q ↦ mask (stamp q) q)) = β (value (fun k ↦ mask k (u k))) := by
  change β (value (fun k ↦ mask (stamp (u k)) (u k))) = _
  apply congrArg β
  refine (equal _ _).mpr ⟨5,?_⟩
  intro k plenty
  have full := path.2 k plenty
  have below := frame k plenty
  rw [below.2] at full
  rw [(band_at _ _ (by omega : 0 < u k)).mpr full]

/-- A scalar price never produces a mixed reading through the mask
with all turns erased at their common origin. -/
theorem deletion_law (v : RingAtInfinity) (χ : Observer) :
    χ (v * (turnBy 2 (value shadow) * value shadow)) = 0 := by
  rw [map_mul,deletion_stays_dark,mul_zero]

/-- A finite full launch really can contain distinct replay choices
with different physical endpoint registrations. -/
theorem finite_disagreement :
    41 ∈ slots 5 ∧ 59 ∈ slots 5 ∧ clash 5 = 1 ∧
      stamp 43 = 5 ∧ stamp 61 = 5 ∧ (43:ℕ)%8 ≠ 61%8 := by
  have early : 41 ∈ slots 5 := by
    rw [slots,unpaid,mem_filter,mem_range]
    change 41 < width 5 ∧ 2 < 41 ∧ 2^5 ≤ 41+2 ∧ witness speaker 41
    rw [physical _ _ (by decide : 2 < 41)]
    decide
  have late : 59 ∈ slots 5 := by
    rw [slots,unpaid,mem_filter,mem_range]
    change 59 < width 5 ∧ 2 < 59 ∧ 2^5 ≤ 59+2 ∧ witness speaker 59
    rw [physical _ _ (by decide : 2 < 59)]
    decide
  exact ⟨early,late,if_pos ⟨41,early,59,late,by decide⟩,
    (roof 5 41 le_rfl early).1,(roof 5 59 le_rfl late).1,by decide⟩

end
end Core.ReceiverLift