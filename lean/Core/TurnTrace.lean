import Core.TerminalBand

/-!
# Retaining the physical frequency under a sum of turns

The composite stream is never sampled afresh. A label q has already
been turned and differentiated at the original input address q−2.
Replaying it d times places its original charge at dq. It is not the
charge of a new lower bit at dq−2.
-/

namespace Core.TurnTrace

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.RotorInput Core.PhaseFibre
open Finset

noncomputable section

def row (f : Stream) (k q : ℕ) : ℕ :=
  if 2 ≤ q then weight k 1 (q-2) * charge f (q-2) else 0

def total (f : Stream) (k m : ℕ) : ℕ := ∑ q ∈ m.divisors, row f k q

def limited (f : Stream) (k R m : ℕ) : ℕ :=
  ∑ q ∈ m.divisors, if m/q ≤ R then row f k q else 0

theorem carried (x : Branch) (k j : ℕ) (depth : 0 < k)
    (past : 2 < place x k + 2^k*j) :
    (¬ place x k + 2^k*j + 2 ∣ row speaker k (place x k + 2^k*j+2)) ↔
     1 ≤ j + carry x k ∧
       sectionAt x k speaker j * sectionAt (advance x 2) k speaker (j + carry x k) ≠ 0 := by
  rw [row,if_pos (by omega),Nat.add_sub_cancel]
  exact same_row x k 1 j depth past

theorem wired_row (k q : ℕ) (deep : 5 ≤ k) :
    row lower k q = row speaker k q := by
  unfold row
  have big := (Core.TerminalBand.frame k deep).1
  by_cases late : 6 ≤ q-2
  · simp [charge,lower_calibration (q-2) late]
  simp [weight,Nat.div_eq_of_lt (by omega : q-2+2 < 2^k)]

theorem wire_total (k m : ℕ) (deep : 5 ≤ k) :
    total lower k m = total speaker k m := by
  exact sum_congr rfl (fun q _ ↦ wired_row _ _ deep)

/-- All composite multiples have their full inherited local cost. -/
theorem replay_paid (f : Stream) (k q : ℕ) (large : 4 < q) (off : ¬ q.Prime) :
    q ∣ row f k q := by
  rw [row,if_pos (by omega)]
  apply dvd_mul_of_dvd_right
  unfold charge
  rw [show q-2+1=q-1 by omega]
  split
  · exact composite_charge q large off
  exact dvd_zero _

theorem excess (m p q : ℕ) (pos : 0 < m) (prime : p.Prime)
    (newRow : q ∈ (p*m).divisors \ m.divisors) : p ∣ q := by
  obtain ⟨whole,miss⟩ := mem_sdiff.mp newRow
  have cut := Nat.dvd_of_mem_divisors whole
  by_contra off
  exact miss (Nat.mem_divisors.mpr
    ⟨(prime.coprime_iff_not_dvd.mpr off).symm.dvd_of_dvd_mul_left cut,pos.ne'⟩)

theorem after_one (m p q : ℕ) (pos : 0 < m) (prime : p.Prime)
    (newRow : q ∈ (p*m).divisors \ m.divisors) (away : q ≠ p) : ¬ q.Prime := by
  intro high
  exact away ((Nat.prime_dvd_prime_iff_eq prime high).mp (excess m p q pos prime newRow)).symm

/-- This is an actual difference of two complete integer launches.
The subtraction is exact before reducing at any prime. -/
theorem subtraction (f : Stream) (k m p : ℕ) (pos : 0 < m) (prime : p.Prime) :
    total f k (p*m) - total f k m =
       ∑ q ∈ (p*m).divisors \ m.divisors, row f k q := by
  have incl : m.divisors ⊆ (p*m).divisors := by
    intro q inside
    exact Nat.mem_divisors.mpr ⟨(Nat.dvd_of_mem_divisors inside).trans (dvd_mul_left _ _),
      (Nat.mul_pos prime.pos pos).ne'⟩
  rw [total,total,← sum_sdiff incl,Nat.add_sub_cancel]

theorem one_prime (f : Stream) (k m p : ℕ) (pos : 0 < m)
    (prime : p.Prime) (high : 4 < p) :
    (p ∣ total f k (p*m) - total f k m) ↔ p ∣ m ∨ p ∣ row f k p := by
  rw [subtraction f k m p pos prime]
  let D := (p*m).divisors \ m.divisors
  have split : p ∈ D ↔ ¬ p ∣ m := by
    simp [D,Nat.mem_divisors,prime.ne_zero,pos.ne',dvd_mul_right]
  have allPaid (q : ℕ) (inside : q ∈ D) (extra : q ≠ p) : p ∣ row f k q := by
    have pp := excess m p q pos prime inside
    have old := Nat.le_of_dvd (Nat.pos_of_dvd_of_pos (Nat.dvd_of_mem_divisors (mem_sdiff.mp inside).1) (Nat.mul_pos prime.pos pos)) pp
    exact pp.trans (replay_paid _ _ _ (by omega) (after_one _ _ _ pos prime inside extra))
  by_cases late : p ∣ m
  · have clear : p ∣ ∑ q ∈ D, row f k q := by
      apply dvd_sum
      intro q inside
      exact allPaid q inside (by rintro rfl;exact (split.mp inside) late)
    exact iff_of_true clear (Or.inl late)
  have paid : p ∣ ∑ q ∈ D.erase p, row f k q :=
    dvd_sum (fun q h ↦ allPaid q (mem_erase.mp h).2 (mem_erase.mp h).1)
  change p ∣ ∑ q ∈ D, row f k q ↔ _
  rw [← add_sum_erase _ _ (split.mpr late),Nat.dvd_add_left paid,or_iff_right late]

/-- A full sum of repetitions, compared at the same clock, cannot
import unsupported debt from any proper old divisor. -/
theorem prime_gate (f : Stream) (k m p : ℕ) (pos : 0 < m)
    (prime : p.Prime) (high : 4 < p) (deep : 0 < k) :
    (¬p ∣ total f k (p*m) - total f k m) ↔
      ¬p ∣ m ∧ 2^k ≤ p ∧ f (p-2) * speaker p ≠ 0 := by
  rw [one_prime f k m p pos prime high,not_or,row,if_pos (by omega)]
  have rowHit : (¬p ∣ weight k 1 (p-2) * charge f (p-2)) ↔
      2^k ≤ p ∧ f (p-2) * speaker p ≠ 0 := by
    have standard := physical f (p-2) (by omega)
    rw [Nat.sub_add_cancel (by omega : 2 ≤ p)] at standard
    by_cases active : witness f (p-2)
    · have check := proper_frame f k 1 (p-2) deep (by omega) active
      rw [Nat.sub_add_cancel (by omega : 2 ≤ p),mul_one] at check
      have unit : ¬p ∣ charge f (p-2) := by
        simpa [witness,Nat.sub_add_cancel (by omega : 2 ≤ p)] using active
      rw [prime.dvd_mul,not_or,check]
      simp [standard.mp active,unit]
    have low : p ∣ charge f (p-2) := by
      unfold witness at active
      rw [Nat.sub_add_cancel (by omega : 2 ≤ p)] at active
      exact not_not.mp active
    exact iff_of_false (fun go ↦ go (dvd_mul_of_dvd_right low _))
      (fun both ↦ active (standard.mpr both.2))
  rw [rowHit]

/-- If a replay bound R is fixed, the new phase is automatically
paid at p. Every surviving term still has p in its physical label. -/
theorem capped_paid (f : Stream) (k m p R : ℕ) (pos : 0 < m)
    (prime : p.Prime) (high : 4 < p) (cap : R < p) (_deep : 0 < k)
    (free : p ∣ row f k p) : p ∣ limited f k R (p*m) := by
  apply dvd_sum
  intro q inside
  split
  · rename_i near
    have fit := Nat.dvd_of_mem_divisors inside
    have valid : 0 < p*m := Nat.mul_pos prime.pos pos
    have fitQ := Nat.pos_of_dvd_of_pos fit valid
    have yes : p ∣ q * (p*m/q) := by rw [Nat.mul_div_cancel' fit];exact dvd_mul_right _ _
    have nontrivial : 0 < p*m/q := Nat.div_pos (Nat.le_of_dvd valid fit) fitQ
    have room : p ∣ q :=
      (prime.dvd_mul.mp yes).resolve_right (Nat.not_dvd_of_pos_of_lt nontrivial (by omega))
    by_cases whole : q=p
    · rw [whole]; exact free
    have composite := fun (hp : Nat.Prime q) ↦ whole
      ((Nat.prime_dvd_prime_iff_eq prime hp).mp room).symm
    have := Nat.le_of_dvd fitQ room
    exact room.trans (replay_paid f k q (by omega) composite)
  exact dvd_zero _

theorem control_paid (k p : ℕ) (high : 4 < p) : p ∣ row shadow k p := by
  rw [row,if_pos (by omega)]
  have free := silent_lift (p-2) (by omega)
  rw [Nat.sub_add_cancel (by omega : 2 ≤ p)] at free
  exact dvd_mul_of_dvd_right free _

theorem control_live : value shadow ≠ 0 := by
  obtain ⟨χ,_,_,_,on,_⟩ := same_character
  intro off
  rw [off,map_zero] at on
  exact zero_ne_one on

theorem old_response (k B : ℕ) : ∃ r > B, 0 < row shadow k r := by
  obtain ⟨n,past,on⟩ := (survives shadow).mp control_live (B+2^k)
  have unary : shadow n = 1 := (by decide : ∀ z : Bit, z ≠ 0 → z=1) _ on
  refine ⟨n+2,lt_trans (lt_of_le_of_lt (Nat.le_add_right _ _) past) (by omega),?_⟩
  rw [row,if_pos (by omega),Nat.add_sub_cancel,charge,if_pos unary,weight,Nat.choose_one_right]
  exact Nat.mul_pos (Nat.div_pos (by omega) (by positivity)) (Nat.factorial_pos _)

theorem kept (f : Stream) (k R r : ℕ) (positive : 0 < r) (head : 0 < R) :
    row f k r ≤ limited f k R r := by
  let part (q : ℕ) := if r/q ≤ R then row f k q else 0
  have first : part r ≤ limited f k R r :=
    single_le_sum (f:=part) (fun i _ ↦ Nat.zero_le _) (Nat.mem_divisors_self _ positive.ne')
  simpa [part,Nat.div_self positive,show 1 ≤ R from head] using first

/-- A genuine term selected above both the section base and any
replay cutoff defeats *each* bounded list 1,…,R at all sufficiently
large primes, on the same deleted input that is quiet at the new row. -/
theorem finite_fails (k R B : ℕ) (deep : 0 < k) (start : 0 < R) :
    ∃ r > B, 0 < r ∧ 0 < limited shadow k R r ∧
       ∀ p : ℕ, p.Prime → 4 < p → R < p → limited shadow k R r < p →
         ¬ limited shadow k R (p*r) ≡ limited shadow k R r [MOD p] := by
  obtain ⟨r,late,on⟩ := old_response k B
  have live := on.trans_le (kept _ _ _ _ (by omega) start)
  refine ⟨r,late,by omega,live,?_⟩
  intro p prime high cap tall
  have paid := capped_paid shadow k r p R (by omega) prime high cap deep (control_paid _ _ high)
  intro same
  have low : limited shadow k R r % p = 0 := by
    rw [← show limited shadow k R (p*r) % p = limited shadow k R r % p from same]
    exact Nat.mod_eq_zero_of_dvd paid
  rw [Nat.mod_eq_of_lt tall] at low
  omega

/-- The completed comparison is globally paid at every prime in the
range, on exactly the same word with the same positive old term. -/
theorem all_quiet (k r p : ℕ) (_deep : 0 < k) (pos : 0 < r)
    (prime : p.Prime) (high : 4 < p) :
    p ∣ total shadow k (p*r) - total shadow k r :=
  (one_prime _ _ _ _ pos prime high).mpr (Or.inr (control_paid k p high))

/-- No increase of local depth above the first comparison can
produce a second arithmetic obstruction. -/
theorem upper_clean (f : Stream) (k m p a : ℕ) (pos : 0 < m)
    (prime : p.Prime) (high : 4 < p) (further : 0 < a) (full : p^a ∣ m) :
    p^(a+1) ∣ total f k (p*m) - total f k m := by
  rw [subtraction _ _ _ _ pos prime]
  apply dvd_sum
  intro q h
  obtain ⟨whole,miss⟩ := mem_sdiff.mp h
  obtain ⟨u,split⟩ := Nat.dvd_of_mem_divisors whole
  have skip : ¬ p ∣ u := by
    rintro ⟨j,eq⟩
    rw [eq,mul_left_comm q] at split
    exact miss (Nat.mem_divisors.mpr
      ⟨⟨j,Nat.eq_of_mul_eq_mul_left prime.pos split⟩,pos.ne'⟩)
  have step : p^(a+1) ∣ q := by
    have room := Nat.mul_dvd_mul_left p full
    rw [← pow_succ',split] at room
    exact (((prime.coprime_iff_not_dvd.mpr skip).pow_left (a+1)).dvd_of_dvd_mul_right room)
  have lit := excess m p q pos prime h
  have hq := Nat.pos_of_dvd_of_pos (Nat.dvd_of_mem_divisors whole) (Nat.mul_pos prime.pos pos)
  have size := Nat.le_of_dvd hq lit
  have other : q ≠ p := by
    intro eq
    rw [eq] at step
    have strict := Nat.pow_lt_pow_right (by omega : 1 < p) (by omega : 1 < a+1)
    rw [pow_one] at strict
    exact Nat.not_dvd_of_pos_of_lt prime.pos strict step
  exact step.trans (replay_paid f k q (by omega) (after_one _ _ _ pos prime h other))

/-- One comparison per depth. Every origin m in a prescribed bounded
panel is tested at once, with no independent rotation for the other arm. -/
def freshAtAll : Prop :=
  ∀ k D : ℕ, 5 ≤ k → ∃ p > D, Nat.Prime p ∧ 4 < p ∧
    ∀ m : ℕ, 0 < m → m ≤ D+1 →
      ¬p ∣ total lower k (p*m) - total lower k m

theorem global_transfer : freshAtAll ↔ awake speaker := by
  rw [awake,one_future_port,survives]
  constructor
  · intro gates B
    obtain ⟨p,large,pr,upper,diff⟩ := gates 5 (B+3) le_rfl
    have hit := diff 1 (by decide) (by omega)
    rw [wire_total _ _ le_rfl,wire_total _ _ le_rfl,prime_gate _ _ _ _ (by omega) pr upper
      (by decide : 0 < 5)] at hit
    exact ⟨p-2,by omega,by
      change speaker (p-2) * speaker (p-2+2) ≠ 0
      rw [Nat.sub_add_cancel (by omega : 2 ≤ p)]
      exact hit.2.2⟩
  · intro cofinal k D deep
    obtain ⟨n,late,hit⟩ := cofinal (D+2^k+5)
    have offset : D + 5 < n := lt_of_le_of_lt
      (Nat.add_le_add_right (Nat.le_add_right D (2^k)) 5) late
    have live : Nat.Prime (n+2) := by
      change speaker n * speaker (n+2) ≠ 0 at hit
      by_contra no
      simp [speaker,no] at hit
    refine ⟨n+2,by omega,live,by omega,?_⟩
    intro m positive close
    rw [wire_total _ _ deep,wire_total _ _ deep,prime_gate _ _ _ _ positive live
      (by omega) (by omega)]
    exact ⟨Nat.not_dvd_of_pos_of_lt positive (by omega),by omega,by
      rw [Nat.add_sub_cancel]
      exact hit⟩

theorem fixed_input :
    freshAtAll ↔ ∃ x : Branch, ∃ χ : Observer, over x χ ∧
       χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
       χ (turnBy 2 (value jointAt)) = 1 := by
  rw [global_transfer,← Core.TerminalBand.endpoint,Core.TerminalBand.observer]

/-- Unbounded apparent failures for every finite completion, including
the direct launch R=1. The fresh physical debt vanishes throughout. -/
theorem countercheck (k R B P : ℕ) (deep : 0 < k) (first : 0 < R) :
    ∃ r > B, ∃ p > P, p.Prime ∧
      ¬limited shadow k R (p*r) ≡ limited shadow k R r [MOD p] ∧
      p ∣ total shadow k (p*r) - total shadow k r := by
  obtain ⟨r,large,pos,_,falseGate⟩ := finite_fails k R B deep first
  obtain ⟨p,late,pr⟩ := Nat.exists_infinite_primes (P+R+limited shadow k R r+5)
  exact ⟨r,large,p,by omega,pr,falseGate p pr (by omega) (by omega) (by omega),
    all_quiet _ _ _ deep pos pr (by omega)⟩

end
end Core.TurnTrace