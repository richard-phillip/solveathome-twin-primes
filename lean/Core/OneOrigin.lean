import Core.TurningPort

/-!
# Push the angular test through the lag contraction on one raw value

Inside the binary chart the forward site is displaced by U². Outside
it, multiply by the launch mark before comparing the departure
directions. The upstream and downstream placements are identical
even at a turn with carries. The upper aperture is derived from the
same direction. Both physical ports read a single angular source.
-/

namespace Core.OneOrigin

open Polynomial Core.DualOffset Core.OffsetJet Core.RootRing Core.AngularBranch Core.ForwardPhase
open Core.PhaseJet Core.BranchReceiver Core.TurningPort Core.JetAngle Core.JetTransport

noncomputable section

/-- The sign port reverses the upper local clock, so no time shift
is ever applied to a separately selected site. The lag appears once
as the square of the angular unit inside that contraction. -/
def joint (e : ℕ) (lo hi : ℕ → Bit) : Tape :=
  twoViews (2 ^ e) (fun i ↦ C (lo i)) (fun i ↦ C (hi i)) (rotor Bit)

def matchCell (x : Branch) (k m : ℕ) :=
  (∀ i < k, pulse m i = reading x i) ∧ pulse m k ≠ reading x k

/-- Lower and upper projections use a single value and one origin. -/
def aperture (x : Branch) (k s : ℕ) (f : ℕ → Bit) (i : ℕ) : Bit := by
  classical
  exact if matchCell x k (s+i) then f i else 0

theorem common_diagram (x : Branch) (k s i : ℕ) :
    matchCell (advance x 2) k (s + (i + 2)) ↔ matchCell x k (s + i) := by
  rw [← Nat.add_assoc,matchCell,matchCell,splits]

/-- There is a shared lower origin and a common angular view. The
actual companion is created only by the squared angular action. -/
def early (x : Branch) (k s e : ℕ) (f : ℕ → Bit) : Tape :=
  tag 2 s * joint e (aperture x k s f) (aperture (advance x 2) k s f)

def late (x : Branch) (k s e : ℕ) (f : ℕ → Bit) : Tape :=
  side (reading x) k (tag 2 s * response f e)

theorem polar (lo hi : ℕ → Bit) {e : ℕ} (wide : 0 < e)
    (lower : hi 0 = 0) (upper : hi 1 = 0) (n : ℕ) :
    (unroll (joint e lo hi)).coeff n =
      if n + 2 < 2 ^ e then lo n * hi (n + 2) else 0 := by
  have bound : e < 2 ^ e := Nat.lt_pow_self (by decide)
  have two : 2 ≤ 2 ^ e := by omega
  rw [joint,read_views _ _ _ (by simp [lower]) (by simp [upper]) rfl two]
  have flip : (rotor Bit).comp (rotor Bit) = X := by
    simpa only [unroll,tag,pow_one] using unroll_power 1
  rw [unroll,sample,sum_comp,finsetSum_coeff]
  simp only [mul_comp,pow_comp,C_comp,flip,← map_mul,coeff_C_mul_X_pow]
  simp [show n < 2 ^ e - 2 ↔ n + 2 < 2 ^ e by omega]

private theorem relocate (s : ℕ) (w : Tape) :
    unroll (tag 2 s * w) = X ^ s * unroll w := by
  rw [unroll,mul_comp]
  exact congrArg (· * unroll w) (unroll_power s)

theorem pass_through (x : Branch) (k s : ℕ) {e : ℕ} (wide : 0 < e) (f : ℕ → Bit)
    (lo : f 0 = 0) (hi : f 1 = 0) :
    early x k s e f = late x k s e f := by
  classical
  have dark (i : ℕ) (zero : f i = 0) : aperture (advance x 2) k s f i = 0 := by
    simp [aperture,zero]
  have record : unroll (response f e) = listen f e := Core.JetWitness.undo _ _
  have equal : unroll (early x k s e f) = unroll (late x k s e f) := by
    ext n
    have bit : ∀ b c : Bit, (b ≠ 0 ↔ c ≠ 0) → b = c := by decide
    apply bit
    rw [early,late,side_reading,relocate,relocate,record,coeff_X_pow_mul',coeff_X_pow_mul']
    split
    · next room =>
      obtain ⟨m,rfl⟩ := Nat.exists_eq_add_of_le room
      rw [Nat.add_sub_cancel_left,polar _ _ wide (dark 0 lo) (dark 1 hi),digit f lo hi wide]
      have step := common_diagram x k s m
      change _ ↔ _ ∧ matchCell x k (s + m)
      simp only [aperture,step]
      split_ifs <;> simp_all
    · simp
  rw [← twice (early x k s e f),← twice (late x k s e f),equal]

/-- The science interface has one origin and a single polynomial
word, even at the entry to the repeated-root contraction. -/
def enterAt (x : Branch) (k s e T : ℕ) (v : ℤ[X]) : Tape :=
  early x k s e (emit T v)

theorem at_source (x : Branch) (k s T : ℕ) {e : ℕ} (wide : 0 < e) (v : ℤ[X]) :
    enterAt x k s e T v = side (reading x) k (tag 2 s * response (emit T v) e) := by
  apply pass_through x k s wide
  · simp [emit]
  · simp [emit]

def direct (x : Branch) (k d : ℕ) : Tape :=
  let s := 2 ^ d
  enterAt x k s (d + 1) (3 * s).sqrt (rotor ℤ ^ s)

theorem out_and_back (x : Branch) (k d : ℕ) :
    X ^ 2 * direct x k d = listenAt x k (launched d) := by
  rw [direct, one_read]
  exact congrArg (X ^ 2 * ·) (at_source x k _ _ (Nat.succ_pos d) _)

/-- The directional departure condition can be evaluated at the
inlet of the actual coupling. This is still conditional on activity. -/
theorem future_angle :
    (∃ x : Branch, ∀ B : ℕ, ∃ k d : ℕ, B < k ∧ 2 ≤ d ∧ direct x k d ≠ 0) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  rw [← paired_direction]
  simp only [departs,← out_and_back,mul_ne_zero_iff_left (pow_ne_zero 2 (X_ne_zero (R := Bit)))]

/-- The same polynomial can be selected by orienting just one view,
either one, or both together. Both projections are still derived from
the one source word before the clock. -/
theorem either_side (x : Branch) (k s : ℕ) {e : ℕ} (wide : 0 < e) (f : ℕ → Bit)
    (low : f 0 = 0) (next : f 1 = 0) :
    let a := aperture x k s f
    let b := aperture (advance x 2) k s f
    joint e a b = joint e a f ∧ joint e a b = joint e f b := by
  classical
  have protect (i : ℕ) (zero : f i = 0) : aperture (advance x 2) k s f i = 0 := by
    simp [aperture,zero]
  have same (u v : Tape) (h : unroll u = unroll v) : u = v := by
    rw [← twice u,← twice v,h]
  have view (m : ℕ) :
      aperture (advance x 2) k s f (m + 2) =
        if matchCell x k (s + m) then f (m + 2) else 0 := by
    simp only [aperture,common_diagram]
  dsimp only
  constructor
  · apply same
    ext m
    rw [polar _ _ wide (protect 0 low) (protect 1 next),
        polar _ _ wide low next,view]
    simp only [aperture]
    split_ifs <;> simp_all
  · apply same
    ext m
    rw [polar _ _ wide (protect 0 low) (protect 1 next),
        polar _ _ wide (protect 0 low) (protect 1 next),view]
    simp only [aperture]
    split_ifs <;> simp_all

/-- The independent comparison control: giving the upper arm the
unrotated lower direction extinguishes every departure at positive
order. Even a real source would be suppressed by this wiring. -/
theorem unturned_is_dark (x : Branch) (k s : ℕ) (pos : 0 < k) {e : ℕ} (wide : 0 < e)
    (f : ℕ → Bit) (low : f 0 = 0) (next : f 1 = 0) :
    joint e (aperture x k s f) (aperture x k s f) = 0 := by
  classical
  have protect (i : ℕ) (zero : f i = 0) : aperture x k s f i = 0 := by
    simp [aperture,zero]
  have impossible (m : ℕ) (lower : matchCell x k (s + m))
      (upper : matchCell x k (s + (m + 2))) : False := by
    have eq : ∀ i < k+1, pulse (s + m) i = pulse (s + (m + 2)) i := by
      intro i hi
      rcases lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt | rfl
      · exact (lower.1 i lt).trans (upper.1 i lt).symm
      · have flip : ∀ a b c : Bit, a ≠ c → b ≠ c → a = b := by decide
        exact flip _ _ _ lower.2 upper.2
    have same := (word_iff.mp eq).of_dvd (pow_dvd_pow 2 (by omega : 2 ≤ k+1))
    change (s+m) % 4 = (s + (m+2)) % 4 at same
    omega
  let w := joint e (aperture x k s f) (aperture x k s f)
  have blank : unroll w = 0 := by
    ext n
    dsimp only [w]
    rw [polar _ _ wide (protect 0 low) (protect 1 next),coeff_zero]
    unfold aperture
    split_ifs <;> first | exact (impossible n (by assumption) (by assumption)).elim | simp
  change w = 0
  rw [← twice w,blank]
  exact zero_comp

end
end Core.OneOrigin
