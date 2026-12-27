import Core.RadialGate
import Mathlib.Data.Nat.ChineseRemainder

/-!
# One system of units for every carried packet

Conjugate the reading only after the carried primitive. Never
re-index the input clock or install a fresh +2 value. A physical
unpaid label belongs to only one full-width leading band.
-/

namespace Core.FixedSignal


open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset


open Core.TerminalBand Core.SharedIndex Core.RadialGate

noncomputable section

/-- Agreement is checked on all positive divisors, including powers.
A word in this parameter multiplies a scalar after angular reception. -/
def usable (x : Branch) := ∀ m > 0, Nat.Coprime (x.val m) m

def target (r : ℕ → ℕ) (n x : ℕ) := ∀ p ∈ n.primeFactors, x ≡ r p [MOD p^n.factorization p]

theorem crt_pair (n : ℕ) :
    Set.Pairwise (n.primeFactors:Set ℕ) (Function.onFun Nat.Coprime
      (fun p ↦ p^n.factorization p)) := by
  intro i hi j hj diff
  have di := Nat.prime_of_mem_primeFactors hi
  have dj := Nat.prime_of_mem_primeFactors hj
  exact ((Nat.coprime_primes di dj).mpr diff).pow _ _

theorem unique_read (r : ℕ → ℕ) (n x y : ℕ) (pos : 0 < n)
    (a : target r n x) (b : target r n y) : x ≡ y [MOD n] := by
  have price : (n.primeFactors.toList.map (fun p ↦ p^n.factorization p)).prod = n := by
    rw [prod_map_toList]
    exact (Nat.prod_primeFactors_pow_factorization pos.ne').symm
  have compat := (nodup_toList n.primeFactors).pairwise_of_forall_ne (r:= Function.onFun Nat.Coprime (fun p ↦ p^n.factorization p)) (fun _ x _ y ↦ crt_pair n (mem_toList.mp x) (mem_toList.mp y))
  rw [← price]
  apply (Nat.modEq_list_map_prod_iff compat).mpr
  intro i hi
  have member := mem_toList.mp hi
  exact (a _ member).trans (b _ member).symm

theorem assigned (r : ℕ → ℕ) (n : ℕ) (pos : 0 < n) : ∃ x < n, target r n x := by
  have free : ∀ i ∈ n.primeFactors, i^n.factorization i ≠ 0 :=
    fun i inside ↦ pow_ne_zero _ (Nat.prime_of_mem_primeFactors inside).ne_zero
  let w := Nat.chineseRemainderOfFinset r _ n.primeFactors free (crt_pair n)
  refine ⟨w.val,?_,w.property⟩
  have := Nat.chineseRemainderOfFinset_lt_prod r _ free (crt_pair n)
  rwa [← Nat.prod_primeFactors_pow_factorization pos.ne'] at this

theorem weaken (r : ℕ → ℕ) (n m x : ℕ) (pos : 0 < m) (above : 0 < n)
    (fits : m ∣ n) (ok : target r n x) : target r m x := by
  intro p inside
  have mem := (Nat.mem_primeFactors.mp inside)
  have hit := ok p (Nat.mem_primeFactors.mpr ⟨mem.1,mem.2.1.trans fits,above.ne'⟩)
  have level := (Nat.factorization_le_iff_dvd pos.ne' above.ne').mpr fits p
  exact hit.of_dvd (pow_dvd_pow _ level)

theorem calibrated (r : ℕ → ℕ) (law : ∀ p, Nat.Prime p → ¬p ∣ r p) :
    ∃ x : Branch, usable x ∧ ∀ m > 0, target r m (x.val m) := by
  classical
  let u (m : ℕ) := if pos : 0 < m then Classical.choose (assigned r m pos) else 0
  have one (m : ℕ) (pos : 0 < m) : u m < m ∧ target r m (u m) := by
    unfold u
    rw [dif_pos pos]
    exact Classical.choose_spec (assigned r m pos)
  let x : Branch := {
    val := u
    zero := by simp [u]
    lt := fun m pos ↦ (one m pos).1
    reduce := by
      intro m n pos high head
      have rel := unique_read r m (u n) (u m) pos
        (weaken r _ _ _ pos high head (one n high).2) (one m pos).2
      exact (show u n % m = u m % m from rel).trans (Nat.mod_eq_of_lt (one m pos).1) }
  refine ⟨x,?_,fun m pos ↦ (one m pos).2⟩
  intro m pos
  by_contra off
  obtain ⟨p,prime,a,b⟩ := Nat.Prime.not_coprime_iff_dvd.mp off
  have mem := Nat.mem_primeFactors.mpr ⟨prime,b,pos.ne'⟩
  have extra : p ∣ p^m.factorization p := dvd_pow_self _ (prime.factorization_pos_of_dvd pos.ne' b).ne'
  exact law p prime (((one m pos).2 p mem).dvd_iff extra |>.mp a)

/-- One phase is chosen on each prime component and extended first
to every power, then to every composite clock containing that power. -/
def wordAt (u D : ℕ) (h : ℕ → ℕ) (p : ℕ) : ℕ :=
    if p ∣ D then u else if p ≤ D ∨ p ≤ 2 then 1 else h p

theorem packed_primes (D u : ℕ) (old : 0 < D) (unit : u.Coprime D) (h : ℕ → ℕ)
    (valid : ∀ p, Nat.Prime p → D < p → 2 < p → ¬p ∣ h p) :
    ∃ x : Branch, usable x ∧ x.val D = u % D ∧
      ∀ p : ℕ, p.Prime → D < p → 2 < p →
        ∀ m > 0, p ∣ m → x.val m ≡ h p [MOD p] := by
  have avoid : ∀ p : ℕ, Nat.Prime p → ¬p ∣ wordAt u D h p := by
    intro p prime
    unfold wordAt
    split
    · rename_i included
      intro also
      exact prime.not_dvd_one ((Nat.dvd_gcd also included) |>.trans
        unit.gcd_eq_one.dvd)
    split
    · exact prime.not_dvd_one
    · rename_i other
      exact valid p prime (by omega) (by omega)
  obtain ⟨x,yes,gear⟩ := calibrated (wordAt u D h) avoid
  refine ⟨x,yes,?_,?_⟩
  · have tag : target (wordAt u D h) D u := by
      intro p within
      rw [wordAt,if_pos (Nat.mem_primeFactors.mp within).2.1]
    have modD := unique_read _ D _ _ old (gear D old) tag
    exact (Nat.mod_eq_of_lt (x.lt D old)).symm.trans modD
  intro p prime large later m pos hit
  have away : ¬p ∣ D := Nat.not_dvd_of_pos_of_lt old large
  have localRow := gear m pos p (Nat.mem_primeFactors.mpr ⟨prime,hit,pos.ne'⟩)
  rw [wordAt,if_neg away,if_neg (by omega : ¬(p ≤ D ∨ p ≤ 2))] at localRow
  exact localRow.of_dvd (dvd_pow_self _ (prime.factorization_pos_of_dvd pos.ne' hit).ne')




theorem pack (D u : ℕ) (old : 0 < D) (unit : u.Coprime D) (h : ℕ → ℕ) :
    ∃ x : Branch, usable x ∧ x.val D = u % D ∧
      ∀ p : ℕ, p.Prime → D < p → 2 < p →
        ∀ m > 0, p ∣ m → x.val m ≡ 2^(h (Nat.log 2 p)) [MOD p] := by
  apply packed_primes D u old unit (fun p ↦ 2^(h (Nat.log 2 p)))
  intro p prime _ high hit
  exact (by omega : p ≠ 2) ((Nat.prime_dvd_prime_iff_eq prime Nat.prime_two).mp
    (prime.dvd_of_dvd_pow hit))

def windowValue (A L h : ℕ) := ∃ m : ℕ,
    (4*m+1)*L ≤ 4*(h*A) ∧ 4*(h*A) ≤ (4*m+3)*L

theorem arc_as_phase (A L h : ℕ) : arc A L h ↔ windowValue A L h := by
  simp only [arc,windowValue,mul_assoc]

theorem shifted (A L h t a : ℕ) (gate : a*A = h*A+L*t) (accepted : arc A L h) :
    arc A L a := by
  rw [arc_as_phase] at accepted ⊢
  obtain ⟨j,up,down⟩ := accepted
  refine ⟨j+t,?_⟩
  rw [gate]
  simp only [mul_add,add_mul,mul_assoc,one_mul] at up down ⊢
  rw [mul_comm L t]
  omega

theorem phase_transfer (A L a b : ℕ) (pos : 0 < L) (same : a*A ≡ b*A [MOD L]) :
    arc A L a ↔ arc A L b := by
  have rising (h j : ℕ) (lo : h*A ≤ j*A) (eq : h*A ≡ j*A [MOD L]) :
      arc A L h ↔ arc A L j := by
    obtain ⟨t,exactTurn⟩ := (Nat.modEq_iff_dvd' lo).mp eq
    have late := Nat.sub_eq_iff_eq_add' lo |>.mp exactTurn
    refine ⟨shifted A L h t j late,?_⟩
    rintro ⟨n,first,last⟩
    have high : t ≤ n := by
      by_contra! small
      have cmp := Nat.mul_le_mul_right L (by omega : 4*n+4 ≤ 4*t)
      rw [mul_assoc] at last
      rw [late] at last
      simp only [add_mul,mul_assoc,mul_add] at last cmp
      rw [mul_comm L t] at last
      omega
    refine ⟨n-t,?_⟩
    obtain ⟨m,mixed⟩ := Nat.exists_eq_add_of_le high
    rw [mixed,Nat.add_sub_cancel_left]
    rw [mul_assoc,late,mul_add,mul_comm L t] at first last
    rw [mixed] at first last
    simp only [add_mul,mul_add,one_mul,mul_assoc] at first last ⊢
    omega
  rcases le_total (a*A) (b*A) with low|high
  · exact rising a b low same
  exact (rising b a high same.symm).symm


theorem integer_ledger (k : ℕ) (depth : 5 ≤ k) :
    scale (width k) ∣ price speaker (width k) k * readout speaker k := by
  let a := price speaker (width k) k
  have cap (i : ℕ) (small : i ≤ 2) :
      i+2 ∣ a*weight k 1 i * charge speaker i := by
    rw [mul_assoc,clear_head speaker k i depth small,mul_zero]
    exact dvd_zero _
  have model : a*readout speaker k = test speaker (width k) (fun n ↦ a*weight k 1 n) := by
    unfold readout test
    rw [mul_sum]
    exact sum_congr rfl (fun i _ ↦ by ring)
  change scale (width k) ∣ a*readout speaker k
  rw [model,scale,scalar _ _ _ cap]
  intro n within late live
  by_cases past : 2^k ≤ n+2
  · have row : n ∈ unpaid speaker (width k) k :=
      mem_filter.mpr ⟨mem_range.mpr within,late,past,live⟩
    exact dvd_mul_of_dvd_left ((product_test _ _ _ _).mp (dvd_refl _) n row) _
  rw [weight,Nat.div_eq_of_lt (lt_of_not_ge past)]
  simp

theorem full_signal (k u h : ℕ) (depth : 5 ≤ k) (pinned :
    ∀ n ∈ unpaid speaker (width k) k, u ≡ h [MOD n+2]) :
    u * readout speaker k ≡ h * readout speaker k [MOD scale (width k)] := by
  have grow (a b : ℕ) (rise : a ≤ b)
      (ph : ∀ n ∈ unpaid speaker (width k) k, a ≡ b [MOD n+2]) :
      a * readout speaker k ≡ b * readout speaker k [MOD scale (width k)] := by
    have part : price speaker (width k) k ∣ b-a :=
      (product_test _ _ _ _).mpr (fun i inside ↦ (Nat.modEq_iff_dvd' rise).mp (ph i inside))
    have sum := (integer_ledger k depth).trans (Nat.mul_dvd_mul_right part _)
    rw [Nat.sub_mul] at sum
    exact (Nat.modEq_iff_dvd' (Nat.mul_le_mul_right _ rise)).mpr sum
  rcases le_total u h with old|far
  · exact grow u h old pinned
  exact (grow h u far (fun i atRow ↦ (pinned i atRow).symm)).symm

/-- The phase gate is imposed on the denominator of the one
completed primitive. It is not a character on the raw word. -/
def aligned (x : Branch) (k : ℕ) : Prop :=
  arc (readout speaker k) (scale (width k)) (x.val (scale (width k)))

theorem schedule (k : ℕ) (depth : 5 ≤ k) :
    ∃ i ≤ k, (arc (readout speaker k) (scale (width k)) (2^i) ↔
      ¬ scale (width k) ∣ readout speaker k) := by
  by_cases pay : scale (width k) ∣ readout speaker k
  · exact ⟨0,Nat.zero_le _,iff_of_false (paid_misses _ _ _ (Nat.factorial_pos _) pay) (not_not.mpr pay)⟩
  obtain ⟨i,cap,plot⟩ := (packet_arc _ depth).mpr pay
  exact ⟨i,cap,iff_of_true plot pay⟩

/-- A different character on the scalar fibre may be prescribed at
each disjoint late band. The output is one coherent unit even if
every launch is requested, with the original replay and both guards. -/
theorem uniform (D u : ℕ) (old : 0 < D) (unit : u.Coprime D) :
    ∃ x : Branch, usable x ∧ x.val D = u % D ∧ ∀ k : ℕ, 5 ≤ k → D < 2^k →
      (aligned x k ↔ ¬scale (width k) ∣ readout speaker k) := by
  have choices : ∀ k : ℕ, ∃ i ≤ k, 5 ≤ k →
      (arc (readout speaker k) (scale (width k)) (2^i) ↔
        ¬scale (width k) ∣ readout speaker k) := by
    intro k
    by_cases deep : 5 ≤ k
    · obtain ⟨i,low,done⟩ := schedule k deep
      exact ⟨i,low,fun _ ↦ done⟩
    exact ⟨0,Nat.zero_le _,fun h ↦ False.elim (deep h)⟩
  choose h cap run using choices
  obtain ⟨x,kind,before,tape⟩ := pack _ _ old unit h
  refine ⟨x,kind,before,?_⟩
  intro k depth after
  let L := scale (width k)
  have pos : 0 < L := Nat.factorial_pos _
  have hit (n : ℕ) (row : n ∈ unpaid speaker (width k) k) :
       x.val L ≡ 2^(h k) [MOD n+2] := by
    have label := prime_row _ _ _ _ row
    obtain ⟨entry,late,past,_⟩ := mem_filter.mp row
    have inside := mem_range.mp entry
    have last := last_labels _ _ _ depth row (by rw [← (frame k depth).2];exact inside)
    have logok : Nat.log 2 (n+2) = k :=
      Nat.log_eq_of_pow_le_of_lt_pow past (by rw [pow_succ,mul_comm];exact last)
    have fit : n+2 ∣ L := Nat.dvd_factorial (by omega) (by omega)
    conv_rhs => rw [← logok]
    exact tape _ label (by omega) (by omega) L pos fit
  exact (phase_transfer _ _ _ _ pos (full_signal k _ _ depth hit)).trans (run k depth)

theorem deleted_never (x : Branch) (k : ℕ) (depth : 5 ≤ k) :
    ¬arc (readout shadow k) (scale (width k)) (x.val (scale (width k))) :=
  (control k depth).2 _

/-- No change of an input clock, even a globally compatible one, is
allowed to replace the physical turn. Commutation fixes the unit. -/
theorem no_reclock (x : Branch) (same : ∀ m > 0, 2*x.val m ≡ 2 [MOD m]) :
    x = ofNat 1 := by
  have agree : x.val = (ofNat 1).val := by
    funext m
    by_cases small : m = 0
    · rw [small,x.zero,(ofNat 1).zero]
    have pos : 0 < m := Nat.pos_of_ne_zero small
    have doubled := same (m*2) (by omega)
    rw [mul_comm 2] at doubled
    have adjusted : x.val (m*2)*2 ≡ 1*2 [MOD m*2] := doubled
    have eqM := Nat.ModEq.mul_right_cancel' (by decide : (2:ℕ) ≠ 0) adjusted
    rw [ofNat_val _ _ pos,← x.reduce m (m*2) pos (by omega) (dvd_mul_right _ _)]
    exact eqM
  cases x
  congr 1

def lights (x : Branch) := ∀ D : ℕ, ∃ k > D, 5 ≤ k ∧ aligned x k

theorem lifted (D u : ℕ) (pos : 0 < D) (old : u.Coprime D) :
    ∃ x : Branch, usable x ∧ x.val D = u % D ∧ (lights x ↔ globalSaving) := by
  obtain ⟨x,active,before,act⟩ := uniform D u pos old
  refine ⟨x,active,before,?_⟩
  have high (k : ℕ) (late : D < k) : D < 2^k :=
    late.trans (Nat.lt_two_pow_self (n:=k))
  constructor
  · intro law K
    obtain ⟨k,late,deep,fire⟩ := law (D+K)
    exact ⟨k,by omega,deep,(exact_phase _ deep).mpr ((act _ deep (high _ (by omega))).mp fire)⟩
  · intro law K
    obtain ⟨k,late,deep,cut⟩ := law (D+K)
    exact ⟨k,by omega,deep,(act _ deep (high _ (by omega))).mpr ((exact_phase _ deep).mp cut)⟩

theorem no_phantom (x : Branch) : lights x → globalSaving := by
  intro late K
  obtain ⟨k,past,deep,seen⟩ := late K
  refine ⟨k,past,deep,(exact_phase _ deep).mpr ?_⟩
  exact fun paid ↦ paid_misses _ _ _ (Nat.factorial_pos _) paid seen

def all_starts : Prop :=
  ∀ D u : ℕ, 0 < D → u.Coprime D → ∃ x : Branch, usable x ∧ x.val D = u%D ∧ lights x

theorem every_old_address : all_starts ↔ globalSaving := by
  constructor
  · intro law
    obtain ⟨x,_,_,late⟩ := law 1 1 one_pos (by decide)
    exact no_phantom _ late
  · intro saving D u old ready
    obtain ⟨x,ok,start,tail⟩ := lifted D u old ready
    exact ⟨x,ok,start,tail.mpr saving⟩

theorem one_fibre :
    all_starts ↔ ∃ x : Branch, ∃ χ : Observer, over x χ ∧
       χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
       χ (turnBy 2 (value jointAt)) = 1 := by
  rw [every_old_address,observer]

def firstDial (x : Branch) (k : ℕ) : ℝ :=
  Real.sin ((x.val (scale (width k)) : ℝ) * readout lower k /
    scale (width k) * Real.pi)^2

theorem full_price (x : Branch) (k : ℕ) (deep : 5 ≤ k) (hit : aligned x k) :
    1 ≤ 4 * firstDial x k := by
  obtain ⟨m,lo,hi⟩ := hit
  let L : ℝ := scale (width k)
  let A : ℝ := (x.val (scale (width k)) : ℝ) * readout speaker k
  have pos : 0 < L := by unfold L scale;positivity
  have h : (4*(m:ℝ)+1)*L ≤ 4*A := by unfold L A; exact_mod_cast (by
    rwa [← mul_assoc] : (4*m+1)*scale (width k) ≤ 4*(x.val (scale (width k))*readout speaker k))
  have j : 4*A ≤ (4*(m:ℝ)+3)*L := by unfold L A; exact_mod_cast (by
    rwa [← mul_assoc] : 4*(x.val (scale (width k))*readout speaker k) ≤ (4*m+3)*scale (width k))
  let t := A/L - m
  have lowerEnd : 1 ≤ 4*t := by
    rw [show 4*t=4*A/L-4*m by unfold t;ring,
        le_sub_iff_add_le,le_div_iff₀ pos]
    linarith
  have higherEnd : 4*t+1 ≤ 4 := by
    rw [show 4*t=4*A/L-4*m by unfold t;ring,← le_sub_iff_add_le,sub_le_iff_le_add,div_le_iff₀ pos]
    linarith
  have price := slope t 4 (by norm_num) lowerEnd higherEnd
  rw [firstDial,launch_same k deep]
  change 1 ≤ 4 * Real.sin (A/L * Real.pi)^2
  have shifted : A/L * Real.pi = t * Real.pi + (m:ℝ)*Real.pi := by unfold t;ring
  rw [shifted,Real.sin_add_nat_mul_pi,mul_pow,←pow_mul,mul_comm m,pow_mul,neg_one_sq,one_pow,one_mul]
  rw [mul_pow] at price
  linarith

theorem backward_control (D : ℕ) (pos : 0 < D) : ∃ x : Branch,
    usable x ∧ x.val D = backwardUnit.val D ∧ (lights x ↔ globalSaving) := by
  have ready : Nat.Coprime (D-1) D := by
    rw [Nat.coprime_iff_gcd_eq_one]
    have m := Nat.gcd_dvd_left (D-1) D
    have l := Nat.gcd_dvd_right (D-1) D
    have paid := Nat.dvd_sub l m
    rw [show D-(D-1) = 1 by omega] at paid
    exact Nat.dvd_one.mp paid
  obtain ⟨x,u,showOld,live⟩ := lifted D (D-1) pos ready
  exact ⟨x,u,showOld.trans (Nat.mod_eq_of_lt (by omega)),live⟩

theorem unscaled_price (k z : ℕ) (deep : 5 ≤ k) :
    scale (width k) ∣ z * readout speaker k ↔ price speaker (width k) k ∣ z := by
  have cap (i : ℕ) (small : i ≤ 2) :
      i+2 ∣ z*weight k 1 i * charge speaker i := by
    rw [mul_assoc,clear_head speaker k i deep small,mul_zero]
    exact dvd_zero _
  have data : z*readout speaker k = test speaker (width k) (fun n ↦ z*weight k 1 n) := by
    unfold readout test
    rw [mul_sum]
    exact sum_congr rfl (fun i _ ↦ by ring)
  rw [data,scale,scalar _ _ _ cap,product_test]
  constructor
  · intro ready n within
    obtain ⟨entry,late,angled,live⟩ := mem_filter.mp within
    have fwd := ready n (mem_range.mp entry) late live
    have resist := (proper_frame speaker k 1 n (by omega) late live).mpr (by simpa)
    exact ((prime_row _ _ _ _ within).dvd_mul.mp fwd).resolve_right resist
  intro law n inside late live
  by_cases high : 2^k ≤ n+2
  · exact dvd_mul_of_dvd_left (law n (mem_filter.mpr ⟨mem_range.mpr inside,late,high,live⟩)) _
  simp [weight,Nat.div_eq_of_lt (by omega : n+2 < 2^k)]

def gateMod (k : ℕ) := price speaker (width k) k

def blockUnit (k : ℕ) := (readout speaker k).gcd (scale (width k))

theorem physical_mod (k : ℕ) (deep : 5 ≤ k) :
    scale (width k) / blockUnit k = gateMod k := by
  have turns (z : ℕ) := (reduced (scale (width k)) (readout speaker k) z
    (Nat.factorial_pos _)).symm.trans (unscaled_price k z deep)
  exact Nat.dvd_antisymm ((turns _).mpr (dvd_refl _)) ((turns _).mp (dvd_refl _))

theorem smallest (k : ℕ) (deep : 5 ≤ k) :
    ∃ h : ℕ, h.Coprime (gateMod k) ∧
      h * readout speaker k ≡ blockUnit k [MOD scale (width k)] := by
  haveI : NeZero (gateMod k) := ⟨(price_pos _ _ _).ne'⟩
  let b := readout speaker k / blockUnit k
  have kind : b.Coprime (gateMod k) := by
    rw [← physical_mod _ deep]
    exact Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_right _ (Nat.factorial_pos _))
  let v := ZMod.unitOfCoprime b kind
  let h := (↑v⁻¹ : ZMod (gateMod k)).val
  have rescale : h*b ≡ 1 [MOD gateMod k] := by
    apply (ZMod.natCast_eq_natCast_iff _ _ _).mp
    rw [Nat.cast_mul,Nat.cast_one,ZMod.natCast_zmod_val]
    exact Units.inv_mul v
  refine ⟨h,Nat.coprime_of_mul_modEq_one b rescale,?_⟩
  have live := rescale.mul_right' (blockUnit k)
  have normalize : gateMod k * blockUnit k = scale (width k) := by
    rw [← physical_mod _ deep,blockUnit]
    exact Nat.div_mul_cancel (Nat.gcd_dvd_right _ _)
  have trim : b * blockUnit k = readout speaker k := by
    unfold b blockUnit
    exact Nat.div_mul_cancel (Nat.gcd_dvd_left _ _)
  rw [normalize,mul_assoc,trim,one_mul] at live
  exact live

theorem small_misses (k : ℕ) (deep : 5 ≤ k) (h : ℕ)
    (quiet : h*readout speaker k ≡ blockUnit k [MOD scale (width k)]) :
    ¬arc (readout speaker k) (scale (width k)) h := by
  by_cases paid : scale (width k) ∣ readout speaker k
  · exact paid_misses _ _ _ (Nat.factorial_pos _) paid
  have debt : price speaker (width k) k ≠ 1 := by
    intro yes
    apply paid
    rw [←one_mul (readout speaker k),unscaled_price _ _ deep,yes]
  have row : (unpaid speaker (width k) k).Nonempty := by
    by_contra! empty
    simp [price,empty] at debt
  obtain ⟨n,active⟩ := row
  have threshold := (mem_filter.mp active).2.2.1
  have old := (frame k deep).1
  have full := Nat.le_of_dvd (price_pos _ _ _)
    ((product_test _ _ _ _).mp (dvd_refl _) n active)
  have big : 32*blockUnit k ≤ scale (width k) := by
    have mono := Nat.mul_le_mul_right (blockUnit k) (by change 32 ≤ price speaker (width k) k;omega : 32 ≤ gateMod k)
    rw [←physical_mod _ deep,blockUnit,Nat.div_mul_cancel (Nat.gcd_dvd_right _ _)] at mono
    exact mono
  have pos : 0 < scale (width k) := Nat.factorial_pos _
  have tiny : blockUnit k < scale (width k) := by omega
  change (h*readout speaker k) % scale (width k) = blockUnit k % scale (width k) at quiet
  rw [Nat.mod_eq_of_lt tiny] at quiet
  intro lit
  obtain ⟨m,lo,hi⟩ := (arc_as_phase _ _ _).mp lit
  have upper := Nat.mod_add_div (h*readout speaker k) (scale (width k))
  let t := (h*readout speaker k)/scale (width k)
  have relation : h*readout speaker k=t*scale (width k)+blockUnit k := by
    rw [quiet,mul_comm] at upper
    exact (by rw [add_comm]; exact upper.symm)
  by_cases ahead : m < t
  · have lift := Nat.mul_le_mul_right (scale (width k)) (by omega : 4*m+4 ≤ 4*t)
    simp only [add_mul,mul_assoc] at lift hi
    omega
  have lift := Nat.mul_le_mul_right (scale (width k)) (by omega : t ≤ m)
  rw [add_mul,one_mul,mul_assoc] at lo
  omega

/-- A unit calibrated to the least positive residue at every price.
Both lifted units can start from the very same old constraints. -/
theorem quiet_word (D u : ℕ) (old : 0 < D) (free : u.Coprime D) :
    ∃ x : Branch, usable x ∧ x.val D = u % D ∧ ∀ k : ℕ, 5 ≤ k → D < 2^k →
      (x.val (scale (width k))*readout speaker k ≡ blockUnit k [MOD scale (width k)]) ∧
       ¬aligned x k := by
  have chooseOnce : ∀ k : ℕ, ∃ i : ℕ, i.Coprime (gateMod k) ∧ (5 ≤ k →
      i * readout speaker k ≡ blockUnit k [MOD scale (width k)]) := by
    intro k
    by_cases late : 5 ≤ k
    · obtain ⟨i,unit,small⟩ := smallest _ late
      exact ⟨i,unit,fun _ ↦ small⟩
    exact ⟨1,Nat.coprime_one_left _,fun high ↦ False.elim (late high)⟩
  choose h units tight using chooseOnce
  let lift (k : ℕ) := if 5 ≤ k then h k else 1
  let pick (p : ℕ) := if p ∣ gateMod (Nat.log 2 p) then lift (Nat.log 2 p) else 1
  have allowed (p : ℕ) (ip : Nat.Prime p) (_ : D < p) (_ : 2 < p) :
      ¬p ∣ pick p := by
    unfold pick
    split
    · rename_i dark
      intro dangerous
      have hazard : (lift (Nat.log 2 p)).Coprime (gateMod (Nat.log 2 p)) := by
        unfold lift
        split
        · exact units _
        exact Nat.coprime_one_left _
      exact ip.not_dvd_one ((Nat.dvd_gcd dangerous dark).trans hazard.gcd_eq_one.dvd)
    exact ip.not_dvd_one
  obtain ⟨x,sure,gearOld,gear⟩ := packed_primes D u old free pick allowed
  refine ⟨x,sure,gearOld,?_⟩
  intro k depth after
  let L := scale (width k)
  have pos : 0 < L := Nat.factorial_pos _
  have hit (n : ℕ) (row : n ∈ unpaid speaker (width k) k) :
       x.val L ≡ h k [MOD n+2] := by
    have label := prime_row _ _ _ _ row
    obtain ⟨entry,late,past,_⟩ := mem_filter.mp row
    have inside := mem_range.mp entry
    have last := last_labels _ _ _ depth row (by rw [← (frame k depth).2];exact inside)
    have logok : Nat.log 2 (n+2) = k :=
      Nat.log_eq_of_pow_le_of_lt_pow past (by rw [pow_succ,mul_comm];exact last)
    have fit : n+2 ∣ L := Nat.dvd_factorial (by omega) (by omega)
    have matchP := gear _ label (by omega) (by omega) L pos fit
    have split : n+2 ∣ gateMod k := (product_test _ _ _ _).mp (dvd_refl _) n row
    simp only [pick,logok,if_pos split,lift,if_pos depth] at matchP
    exact matchP

  have sets := full_signal k _ _ depth hit
  have minPhase := sets.trans (tight k depth)
  exact ⟨minPhase,small_misses k depth _ minPhase⟩

end
end Core.FixedSignal
