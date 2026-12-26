import Core.PhaseFibre

/-!
# Closing the wiring from one integer rotor to the common observer

At each height d construct a single angular word from the integer
rotor to exponent 2^d. All binary sections, both readouts and the
infinite-value ring are obtained from that one launch family.
At a seam the translated observation may be taken on the old or new
word. Its actual bit is identical. The survival of the coupled value
is open.
-/

namespace Core.RotorInput

open Polynomial Core.OffsetJet Core.RootRing Core.PhaseJet Core.JetAngle
open Core.PhaseSlice Core.RotorSlice Core.BranchReceiver Core.AngularGerm
open Core.ForwardPhase Core.PhaseFibre Core.OneOrigin

noncomputable section

/-- The only input to the angular receiver. All local frames are
read from one power. Each subdivision is obtained just by squaring. -/
def initial (d : ℕ) : ℤ[X] := rotor ℤ ^ (2 ^ d)

theorem square_input (d : ℕ) : initial (d+1) = (initial d)^2 := by
  rw [initial,initial,pow_succ,← pow_mul]

def oneArm (d : ℕ) : Stream := emit (3 * 2 ^ d).sqrt (initial d)

def word (d : ℕ) : Tape := source (oneArm d) (d+1)

/-- Reading the lagged packet requires one word at this launch. -/
theorem packet_on_word (d : ℕ) : overlap 2 (word d) = packet d := by
  rw [word,contract_once _ (by simp [oneArm,emit]) (by simp [oneArm,emit]) (by omega)]
  rfl

def launchAt (n : ℕ) := Nat.log 2 (n-2)

def lower (n : ℕ) : Bit :=
  (unroll (word (launchAt n))).coeff (n - 2 ^ launchAt n)

def jointAt (n : ℕ) : Bit :=
  (unroll (launched (launchAt n))).coeff n

private theorem clock (n : ℕ) (ready : 6 ≤ n) :
    2 ≤ launchAt n ∧ 2 ^ launchAt n + 2 ≤ n ∧ n + 2 < 3 * 2 ^ launchAt n := by
  have low : 2 ^ launchAt n ≤ n-2 := Nat.pow_log_le_self _ (by omega)
  have high : n-2 < 2 ^ (launchAt n + 1) := Nat.lt_pow_succ_log_self (by decide) _
  have deep : 2 ≤ launchAt n := by
    by_contra! small
    have short := Nat.pow_le_pow_right (by decide : 0 < 2)
      (show launchAt n + 1 ≤ 2 by omega)
    omega
  have wide := Nat.pow_le_pow_right (by decide : 0 < 2) deep
  rw [pow_succ] at high
  exact ⟨deep,by omega,by omega⟩

private theorem calibrated {d n : ℕ} (start : 2 ≤ d)
    (low : 2 ^ d + 2 ≤ n) (high : n < 3 * 2 ^ d) :
    (unroll (word d)).coeff (n - 2 ^ d) = speaker n := by
  let s := 2 ^ d
  have room : 4 ≤ s := Nat.pow_le_pow_right (by decide : 0 < 2) start
  have above : (3*s).sqrt < s := Nat.sqrt_lt.mpr
    (Nat.mul_lt_mul_of_pos_right (by omega) (by positivity))
  have two : 2 ≤ (3*s).sqrt := Nat.le_sqrt.mpr (by omega)
  have top : n - 2 ^ d < 2 ^ (d+1) := by rw [pow_succ]; omega
  have view : entry (3*s).sqrt (rotor ℤ ^ s) (n-s) ↔ Nat.Prime n := by
    rw [open_iff above two,Nat.add_sub_of_le (show s ≤ n by omega)]
    constructor
    · intro clearAll
      refine Nat.prime_def_le_sqrt.mpr ⟨by omega,?_⟩
      intro t ht small dvd
      obtain ⟨q,hq,div⟩ := Nat.exists_prime_and_dvd (by omega : t ≠ 1)
      have under := (Nat.le_of_dvd (by omega : 0 < t) div).trans small
      exact clearAll q hq (under.trans (Nat.sqrt_le_sqrt high.le)) (div.trans dvd)
    · intro prime p hp small div
      exact Nat.not_prime_of_dvd_of_lt div hp.one_lt (by omega) prime
  classical
  rw [word,source_row,if_pos top]
  change emit (3*s).sqrt (rotor ℤ ^ s) (n-s) = speaker n
  simp [emit,show 2 ≤ n-s by omega,view,speaker]

theorem lower_calibration (n : ℕ) (ready : 6 ≤ n) : lower n = speaker n := by
  obtain ⟨early,mark,endAt⟩ := clock n ready
  exact calibrated early mark (by omega)

/-- The translated arm may straddle a change of source precision.
The common launch and the independently requested upper row agree. -/
theorem seam (n : ℕ) (ready : 6 ≤ n) :
    (unroll (word (launchAt n))).coeff (n - 2 ^ launchAt n + 2) = lower (n+2) := by
  obtain ⟨early,mark,endAt⟩ := clock n ready
  rw [lower_calibration _ (by omega),show n-2^launchAt n+2=n+2-2^launchAt n by omega]
  exact calibrated early (by omega) endAt

theorem single_origin (n : ℕ) (ready : 6 ≤ n) :
    jointAt n = lower n * lower (n+2) := by
  obtain ⟨early,mark,endAt⟩ := clock n ready
  have agree : unroll (launched (launchAt n)) =
      X ^ (2 ^ launchAt n) * unroll (overlap 2 (word (launchAt n))) := by
    rw [packet_on_word,launched,unroll,mul_comp]
    exact congrArg (· * unroll (packet (launchAt n))) (unroll_power _)
  rw [jointAt,agree,coeff_X_pow_mul',if_pos (by omega),observe,seam n ready]
  rfl

/-- The chart operation is applied to the original input word just
once at this launch. Both arms receive their labels and carry here. -/
theorem in_chart (x : Branch) (k d j : ℕ) :
    (unroll (chart x k (packet d))).coeff j =
      (unroll (chart x k (word d))).coeff j *
      (unroll (chart (advance x 2) k (word d))).coeff (j + carry x k) := by
  rw [← packet_on_word]
  exact commute _ _ _ _

theorem lower_value : value lower = lowerRow :=
  (equal _ _).mpr ⟨6,lower_calibration⟩

/-- The infinite ring is wired to exactly the same angular family.
There is no second launch parameter. -/
theorem wired : value jointAt = value lower * forward 2 (value lower) := by
  change value jointAt = value (couple lower)
  exact (equal _ _).mpr ⟨6,single_origin⟩

theorem angular_pair : paired (value lower) = turnBy 2 (value jointAt) := by
  rw [paired,wired,map_mul,(round_trip 2 _).2]

theorem launch_read :
    value jointAt ≠ 0 ↔ ∀ B : ℕ, ∃ n, B < n ∧
      (unroll (launched (launchAt n))).coeff n ≠ 0 := survives _

/-- This is the one requested multiplication at a fixed direction.
The proof identifies its meaning. Success is still open. -/
theorem one_word_test (x : Branch) :
    reads x 1 1 ↔
      ∃ L : RingAtInfinity →+ Bit, L 1 = 1 ∧
        (∀ M, 0 < M → ∀ z, L (gate x M * z) = L z) ∧
        L (value lower) = 1 ∧ L (forward 2 (value lower)) = 1 ∧
        L (value jointAt) = 1 := by
  rw [wired,lower_value,local_lift]
  unfold turnedRow lowerRow
  exact exists_congr fun L ↦ and_congr_right fun _ ↦ and_congr_right fun _ ↦
    and_congr_right fun live ↦ and_congr_right fun turned ↦ by rw [live,turned,one_mul]

/-- One dual value is sufficient exactly in the finite-replay
quotient and with both fixed-point identities. This statement
involves the original angular tapes alone. -/
theorem common_input :
    (∃ z : RingAtInfinity, z ≠ 0 ∧ z * value lower = z ∧
      z * turnBy 2 (value lower) = z) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ (unroll (launched (launchAt n))).coeff n ≠ 0 := by
  rw [← one_value,angular_pair,← launch_read,map_ne_zero_iff _ (faithful 2)]

/-- A linear measurement in one direction that succeeds at one
specific contraction has a multiplicative replacement in that same
direction. The existence of such a successful reading is open. -/
theorem same_receiver :
    (∃ x : Branch, ∃ L : RingAtInfinity →+ Bit, L 1 = 1 ∧
      (∀ M, 0 < M → ∀ z, L (gate x M * z) = L z) ∧
      L (value lower) = 1 ∧ L (forward 2 (value lower)) = 1 ∧
      L (value jointAt) = 1) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ (unroll (launched (launchAt n))).coeff n ≠ 0 := by
  have exactTurn : turnBy 2 (value jointAt) = paired (value speaker) := by
    rw [← angular_pair,lower_value]
  simp only [← one_word_test]
  rw [fourth,← exactTurn,map_ne_zero_iff _ (faithful 2),launch_read]

/-- Link the same input to the physical reading for calibration. -/
theorem arithmetic :
    value jointAt ≠ 0 ↔ ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  have compare := angular_pair
  rw [lower_value] at compare
  rw [← Core.AngularGerm.joint,show paired (value speaker) = turnBy 2 (value jointAt) from compare,
    map_ne_zero_iff _ (faithful 2)]

/-- At the turn crossing from launch three to four, row eleven
of word three and row three of word four carry the same upper bit.
The simultaneous response at the old origin is actually live. -/
theorem crossing :
    launchAt 17 = 3 ∧ launchAt 19 = 4 ∧
    (unroll (word 3)).coeff 11 = (unroll (word 4)).coeff 3 ∧
    (unroll (launched 3)).coeff 17 = 1 := by
  have low : launchAt 17 = 3 := by decide
  have next : launchAt 19 = 4 := by decide
  have read := seam 17 (by decide)
  have hit := single_origin 17 (by decide)
  rw [lower_calibration _ (by decide),lower_calibration _ (by decide)] at hit
  rw [jointAt,low] at hit
  have on17 : speaker 17 = 1 := by unfold speaker; decide
  have on19 : speaker 19 = 1 := by unfold speaker; decide
  rw [on17,on19,one_mul] at hit
  unfold lower at read
  rw [low,next] at read
  exact ⟨low,next,read,hit⟩

/-- The uncoupled actual input is already a nonzero element beyond
finite replay. Its companion follows from invertibility of the turn. -/
theorem both_inputs :
    value lower ≠ 0 ∧ turnBy 2 (value lower) ≠ 0 := by
  have live : value lower ≠ 0 := by rw [lower_value]; exact input_live
  exact ⟨live,(map_ne_zero_iff _ (faithful 2)).mpr live⟩

/-- The false positive applies to the original words on the actual
input at the backward unit, even with every phase constraint retained.
The statement concerns this additive readout alone. -/
theorem receiver_control :
    ∃ L : RingAtInfinity →+ Bit, L 1 = 1 ∧
      (∀ M, 0 < M → ∀ z, L (gate backwardUnit M * z) = L z) ∧
      L (value lower) = 1 ∧ L (forward 2 (value lower)) = 1 ∧ L (value jointAt) = 0 := by
  obtain ⟨L,normed,gates,a,b,jointOff,_⟩ := false_light backwardUnit backward_ok
  rw [wired,lower_value]
  exact ⟨L,normed,gates,a,b,jointOff⟩

end
end Core.RotorInput
