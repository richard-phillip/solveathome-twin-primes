import Core.OddProbe

/-!
# The signed turn before a phase can wrap

Hold k and its multiplier fixed before asking for a prefix.
The witness launch can cross the next register by an arbitrary amount.
This calculation compares one origin at successive packet lengths,
keeping the transported denominator and the same guard convention.
-/

namespace Core.OpeningArc

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Core.OddProbe Core.PhaseFibre Core.RotorInput
open Finset

noncomputable section

/-- The last input of a prefix is paid into a larger copy of the old
register. There is no new source at the address after the cut. -/
theorem increment (f : Stream) (n k : ℕ) :
    bank f (n+1) k 1 = (n+2) * bank f n k 1 + scale n * (24 * weight k 1 n * charge f n) := by
  unfold bank test
  rw [Finset.sum_range_succ,mul_sum]
  congr 1
  · apply sum_congr rfl
    intro i inside
    have lo := mem_range.mp inside
    have incl : i+2 ∣ (n+1).factorial := Nat.dvd_factorial (by omega) (by omega)
    rw [Nat.factorial_succ (n+1),Nat.mul_div_assoc _ incl,mul_assoc]
  · rw [Nat.factorial_succ (n+1),Nat.mul_div_cancel_left _ (by omega),scale]

/-- Every high responding row at a physical denominator has a signed
charge known modulo one. This holds for *any* lower firing with that
exact nonzero residue. -/
theorem signed_unit {n : ℕ} (later : 2 < n) (lit : witness speaker n) :
    ∃ w : ℕ, charge speaker n + 1 = (n+2)*w := by
  have on := (physical speaker _ later).mp lit
  have a : speaker n = 1 := by
    by_contra off
    simp [witness,charge,off] at lit
  have p : Nat.Prime (n+2) := by
    by_contra dark
    simp [speaker,dark] at on
  have z := (Nat.prime_iff_fac_equiv_neg_one (by omega : n+2 ≠ 1)).mp p
  rw [show n+2-1=n+1 by omega] at z
  rw [charge,if_pos a]
  change n+2 ∣ (n+1).factorial + 1
  rw [← ZMod.natCast_eq_zero_iff,Nat.cast_add,Nat.cast_one,z,neg_add_cancel]

def stepSize (k n : ℕ) := 24 * slope k * weight k 1 n

/-- The real scale is chosen before the division test at any row. -/
theorem flight (k n : ℕ) (depth : 5 ≤ k) (late : 2^k ≤ n+2) :
    3*(n+2) < 8*stepSize k n ∧ 4*stepSize k n ≤ 3*(n+2) := by
  have split : 2^k = 32 * slope k := by
    exact (show 2^k=2^(5+(k-5)) by rw [show 5+(k-5)=k by omega]).trans
      (pow_add 2 5 (k-5))
  have pos : 0 < 2^k := by positivity
  have past : 0 < (n+2)/2^k := Nat.div_pos late pos
  have lo := Nat.div_mul_le_self (n+2) (2^k)
  have high := Nat.mod_lt (n+2) pos
  have rem : n+2 < 2^k*(((n+2)/2^k)+1) := by
    rw [Nat.mul_succ]
    have := Nat.mod_add_div (n+2) (2^k)
    omega
  have paid : 2^k ≤ 2^k*((n+2)/2^k) := Nat.le_mul_of_pos_right _ past
  unfold stepSize weight
  rw [Nat.choose_one_right,show (24:ℕ)*slope k*((n+2)/2^k)=
      24*(slope k*((n+2)/2^k)) by ring]
  rw [mul_comm ((n+2)/2^k)] at lo
  rw [mul_add,mul_one] at rem
  rw [split] at lo rem paid ⊢
  simp only [mul_assoc] at lo rem paid
  omega

theorem reset (f : Stream) (s k m : ℕ) (_deep : 0 < k)
    (paid : scale s ∣ bank f s k 1) : ¬ short f s k m := by
  have low := long_if_clear f s k m paid
  have top : 0 < scale s := Nat.factorial_pos _
  unfold short
  omega

theorem open_at_seed (n k : ℕ) (depth : 5 ≤ k) (late : 2 < n)
    (row : 2^k ≤ n+2) (fresh : witness speaker n)
    (silent : scale n ∣ bank speaker n k 1) :
    ∃ m : ℕ, short speaker (n+1) k m := by
  obtain ⟨w,label⟩ := signed_unit late fresh
  obtain ⟨prior,bound⟩ := silent
  obtain ⟨small,large⟩ := flight k n depth row
  let z := slope k * prior + stepSize k n * w
  have encoded : mark speaker (n+1) k + stepSize k n * scale n = z*scale (n+1) := by
    rw [mark,increment,bound,show scale (n+1) = (n+2) * scale n from Nat.factorial_succ _]
    calc
      _ = slope k * prior * ((n+2)*scale n) +
          stepSize k n * (charge speaker n + 1)*scale n := by unfold stepSize;ring
      _ = z*((n+2)*scale n) := by rw [label];unfold z;ring
  have pos := Nat.factorial_pos (n+1)
  change 0 < scale n at pos
  have rise := Nat.mul_lt_mul_of_pos_right small pos
  have upper := Nat.mul_le_mul_right (scale n) large
  rw [mul_assoc,mul_assoc,← (show scale (n+1) = (n+2) * scale n from Nat.factorial_succ _)] at rise upper
  have tag : 0 < z := by
    by_contra! off
    rw [show z = 0 by omega,zero_mul] at encoded
    omega
  obtain ⟨m,mk⟩ := Nat.exists_eq_succ_of_ne_zero tag.ne'
  refine ⟨m,(window _ _ _ _).mpr ?_⟩
  rw [mk,Nat.succ_mul] at encoded
  simp only [Nat.add_mul,Nat.one_mul,mul_assoc]
  have pay : 0 < scale (n+1) := Nat.factorial_pos _
  omega

/-- The test is applied to a prefix of one sufficiently wide angular
guarded word. The prefix can be chosen, the origin and harmonic cannot. -/
def access (f : Stream) :=
    ∀ k : ℕ, 5 ≤ k → ∃ s m : ℕ, short f s k m

theorem trigger (k : ℕ) (deep : 5 ≤ k)
    (supply : ∃ n, 2 < n ∧ 2^k ≤ n+2 ∧ witness speaker n) :
    ∃ s m, short speaker s k m := by
  classical
  let z := Nat.find supply
  obtain ⟨late,high,pulse⟩ := Nat.find_spec supply
  have old : scale z ∣ bank speaker z k 1 := by
    by_contra live
    obtain ⟨i,inside,past,tall,lit⟩ := (one_bank _ _ _ _ (by omega : 0 < k)).mp live
    exact Nat.find_min supply inside ⟨past,by simpa using tall,lit⟩
  obtain ⟨m,angle⟩ := open_at_seed z k deep late high pulse old
  exact ⟨z+1,m,angle⟩

theorem prefix_iff : access speaker ↔ awake speaker := by
  rw [awake,one_future_port,survives]
  constructor
  · intro receivers B
    obtain ⟨s,m,small⟩ := receivers (B+5) (by omega)
    have no : ¬scale s ∣ bank speaker s (B+5) 1 :=
      fun paid ↦ reset _ _ _ m (by omega) paid small
    have tall := Nat.lt_two_pow_self (n:=B+5)
    obtain ⟨n,late,_,live⟩ := no_replay speaker B s (B+5) 1 (by omega) (by omega) no
    exact ⟨n,late,live⟩
  · intro awakeTail k deep
    obtain ⟨n,late,seen⟩ := awakeTail (2^k+2)
    have steep := Nat.lt_two_pow_self (n:=k)
    exact trigger k deep ⟨n,by omega,by omega,(physical speaker n (by omega)).mpr seen⟩

/-- The first prefix to enter the fixed window is exactly the first
unpaid physical denominator beyond the moving base. -/
def opening (k n : ℕ) : Prop :=
  (∃ m, short speaker (n+1) k m) ∧ ∀ s ≤ n, ¬ ∃ m, short speaker s k m

theorem in_packet (k N : ℕ) (deep : 5 ≤ k) :
    (∃ s ≤ N, ∃ m, short speaker s k m) ↔ ¬scale N ∣ bank speaker N k 1 := by
  classical
  constructor
  · rintro ⟨s,le,m,angle⟩
    have act : ¬scale s ∣ bank speaker s k 1 :=
      fun paid ↦ reset _ _ _ _ (by omega) paid angle
    obtain ⟨i,stop,rest⟩ := (one_bank speaker s k 1 (by omega)).mp act
    apply (one_bank speaker N k 1 (by omega)).mpr
    exact ⟨i,by omega,rest⟩
  · intro act
    have supply := (one_bank _ _ _ _ (by omega : 0 < k)).mp act
    let z := Nat.find supply
    obtain ⟨inside,late,high,pulse⟩ := Nat.find_spec supply
    have familiar : scale z ∣ bank speaker z k 1 := by
      by_contra live
      obtain ⟨i,before,past,tall,lit⟩ := (one_bank _ _ _ _ (by omega : 0 < k)).mp live
      exact Nat.find_min supply before ⟨by unfold z at *;omega,past,tall,lit⟩
    exact ⟨z+1,inside,open_at_seed z k deep late (by simpa [z] using high) pulse familiar⟩

theorem exact_opening (k n : ℕ) (deep : 5 ≤ k) :
    opening k n ↔ scale n ∣ bank speaker n k 1 ∧
      2 < n ∧ 2^k ≤ n+2 ∧ witness speaker n := by
  constructor
  · rintro ⟨⟨m,small⟩,past⟩
    have paid : scale n ∣ bank speaker n k 1 := by
      by_contra major
      obtain ⟨s,le,active⟩ := (in_packet k n deep).mpr major
      exact past s le active
    have high := (in_packet k (n+1) deep).mp ⟨n+1,le_rfl,m,small⟩
    obtain ⟨i,before,late,tall,lit⟩ := (one_bank _ _ _ _ (by omega : 0 < k)).mp high
    have same : i = n := by
      by_contra different
      exact ((one_bank speaker n k 1 (by omega)).mpr ⟨i,by omega,late,tall,lit⟩) paid
    subst i
    exact ⟨paid,late,by simpa using tall,lit⟩
  · rintro ⟨paid,late,tall,lit⟩
    exact ⟨open_at_seed n k deep late tall lit paid,
      fun s le phase ↦ (in_packet k n deep).mp ⟨s,le,phase⟩ paid⟩

/-- The witness above all requests can be chosen before any positive
cutoff is supplied. Its values are unchanged by finite replay. -/
theorem same_chi :
    access speaker ↔ ∃ x : Branch, ∃ χ : Observer, over x χ ∧
       χ (value lower) = 1 ∧ χ (forward 2 (value lower)) = 1 ∧
       χ (value jointAt) = 1 := by
  have rel : value lower = value speaker :=
    (equal _ _).mpr ⟨6,fun n hn ↦ lower_calibration n hn⟩
  rw [prefix_iff,awake,one_future_port,
     show value (couple speaker) ≠ 0 ↔ ∃ x : Branch, reads x 1 1 by
       rw [fourth,joint,survives]
       simp only [Core.PhaseSlice.on_source]]
  constructor
  · rintro ⟨x,obs,drift,left,right⟩
    rw [← rel] at left right
    exact ⟨x,obs,drift,left,right,by rw [wired,map_mul,left,right,mul_one]⟩
  · rintro ⟨x,obs,drift,left,right,_⟩
    rw [rel] at left right
    exact ⟨x,obs,drift,left,right⟩

/-- Rebase once to the upper label. The dual map acts on every
test in the ring, including every clock gate. -/
theorem internal_turn :
    access speaker ↔ ∃ x : Branch, ∃ χ : Observer, over x χ ∧
       χ (turnBy 2 (value lower)) = 1 ∧ χ (value lower) = 1 ∧
       χ (turnBy 2 (value jointAt)) = 1 := by
  rw [same_chi]
  constructor
  · rintro ⟨x,obs,drift,l,r,t⟩
    refine ⟨advance x 2,obs.comp (Core.AngularGerm.forward 2),?_,?_,r,?_⟩
    · intro M pos
      change obs (Core.AngularGerm.forward 2 _) = 1
      rw [pull_gate x M 2 pos,drift M pos]
    · change obs (Core.AngularGerm.forward 2 _) = 1
      rw [(round_trip 2 _).1,l]
    · change obs (Core.AngularGerm.forward 2 _) = 1
      rw [(round_trip 2 _).1,t]
  · rintro ⟨x,obs,_,l,r,t⟩
    rw [← same_chi]
    apply prefix_iff.mpr
    rw [awake,one_future_port]
    intro off
    have ident : value jointAt = value (couple speaker) := by
      rw [wired,lower_value]
      rfl
    rw [ident,off,map_zero,map_zero] at t
    exact zero_ne_one t

/-- Read both physical receivers in every launch containing an open
prefix. If the origin fires, the old reading and the upper turn at
the last firing are read at the same relative order. -/
theorem prefix_echo (k d s m : ℕ) (deep : 5 ≤ k)
    (fit : s ≤ 2^d) (small : short speaker s k m) :
    ∃ j, 2^k ≤ j+2 ∧ j < 2^d ∧
      out lower (2^d) j = 4 ∧ detector lower (2^d) j = 4 := by
  have hit := (in_packet k s deep).mp ⟨s,le_rfl,m,small⟩
  obtain ⟨n,before,_,late,lit⟩ := (one_bank _ _ _ _ (by omega : 0 < k)).mp hit
  rw [mul_one] at late
  have threshold : 32 ≤ 2^k := Nat.pow_le_pow_right (by decide : 0 < 2) deep
  have live := (physical speaker n (by omega)).mp lit
  have actual : couple lower n ≠ 0 := by
    change lower n * lower (n+2) ≠ 0
    rw [lower_calibration _ (by omega),lower_calibration _ (by omega)]
    exact live
  obtain ⟨j,past,high,both⟩ := shared_echo lower d n (by omega) (by omega) actual
  exact ⟨j,by omega,high,both⟩

/-- One prefix and both receivers belong to the same guarded launch.
There is no prescribed bound on how late its width may be. -/
theorem one_launch :
    access speaker ↔ ∀ B D k : ℕ, 5 ≤ k → ∃ d s m j : ℕ,
      D < d ∧ s ≤ 2^d ∧ short speaker s k m ∧ B < j ∧ j < 2^d ∧
      out lower (2^d) j = 4 ∧ detector lower (2^d) j = 4 := by
  constructor
  · intro law B D k deep
    obtain ⟨s,m,small⟩ := law k deep
    have law2 := prefix_iff.mp law
    rw [awake,one_future_port] at law2
    have ident : value jointAt = value (couple speaker) := by
      rw [wired,lower_value]
      rfl
    rw [← ident,← rotor_future] at law2
    obtain ⟨d,j,late,_,past,fit,both⟩ := law2 (B+s) D
    exact ⟨d,s,m,j,late,by omega,small,by omega,fit,both⟩
  · intro law k deep
    obtain ⟨d,s,m,j,_,_,shorter,_⟩ := law 0 0 k deep
    exact ⟨s,m,shorter⟩

/-- The prefix witness can vanish from the terminal window even
under the true common launch. -/
theorem first_control :
    opening 5 41 ∧ ¬ ∃ m, short speaker 64 5 m := by
  rw [exact_opening _ _ le_rfl]
  refine ⟨?_,no_window_at_packet⟩
  unfold witness
  decide +kernel

theorem rejected : ¬access shadow := by
  intro law
  obtain ⟨s,m,lit⟩ := law 5 le_rfl
  exact reset _ _ _ m (by decide : 0 < 5) (silent_bank s 5 1 (by decide)) lit

end
end Core.OpeningArc
