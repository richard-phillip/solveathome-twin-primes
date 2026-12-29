import Core.MixedClock
import Mathlib.Data.Nat.Prime.Infinite

/-!
# One escaped input can copy every clock over any fixed finite prime set

The turn, section and rake are read from one input. We can demand all
precisions over a chosen product H, or all conductors not containing p.
The copy is made before any origin, cutoff, row action or readout is chosen.
-/
namespace Core.PrimeShadow

open Core.ForwardPhase Core.AngularRake Core.AngularLimits Core.MixedClock
open Filter Topology
noncomputable section

/-- One clock reads the time, the two physical ports and the actual quotient
created by the +2 turn. Even moduli 1 and 2 keep the correct quotient. -/
def tape (x : Branch) (M t : ℕ) : ℕ × ℕ × ℕ × ℕ :=
  let y := advance x t
  (y.val M, (advance y 2).val M, (y.val M + 2) / M, (x.val M + t) / M)

/-- All observations on this conductor, with arbitrary shared turns,
cutoffs, character weights in the rake and the same physical carry. -/
def agree (x y : Branch) (M : ℕ) : Prop :=
  x.val M = y.val M ∧
  ∀ t : ℕ, tape x M t = tape y M t ∧ ∀ B : ℕ,
    slot (advance x t) B M = slot (advance y t) B M ∧
    (∀ r : ℝ, energy (advance x t) B M r = energy (advance y t) B M r) ∧
    (∀ (_ : NeZero M) (z : ℂ),
      rake (advance x t) B M z = rake (advance y t) B M z)

theorem exactTape (x y : Branch) (M : ℕ) (eq : x.val M = y.val M) :
    agree x y M := by
  refine ⟨eq,?_⟩
  intro t
  have he : (advance x t).val M = (advance y t).val M := by simp only [advance,eq]
  refine ⟨by simp only [tape,advance,eq],fun B => ?_⟩
  refine ⟨by simp only [slot,he],?_,?_⟩
  · intro r
    by_cases hp : 0 < M
    · haveI : NeZero M := ⟨hp.ne'⟩
      simp only [energy,dif_pos hp,oneTurn,slot,he]
    · simp [energy,hp]
  · intro inst z
    simp only [oneTurn,slot,he]

/-- A whole input survives both tests and has no ordinary forward
address, yet no clock away from a single prescribed prime sees a change. -/
theorem unobservedPrime (x : Branch) (hx : compatiblePair x) (p : ℕ) (hp : Nat.Prime p) :
    ∃ y : Branch, compatiblePair y ∧ (∀ B, forwardReading y B = 0) ∧
      (∀ B, reversedReading y B = 1) ∧
      (∀ M > 0, ¬ p ∣ M → agree x y M) ∧
      (∀ k : ℕ, y.val (p^k) = p^k - 1) := by
  refine ⟨splice p hp x backwardUnit, splicePair p hp _ _ hx backward_passes,
    fun B => (bothOrders _ _).2.1.mpr (spliceEscapes p hp x B),
    fun B => (bothOrders _ _).2.2,?_,fun k => atPrime p hp x backwardUnit k⟩
  intro M pos miss
  exact exactTape _ _ _ (offPrime p hp x backwardUnit M pos miss).symm

/-- H can contain any prescribed finite set of conductor primes.
The hidden branch is independent of both depth and motion. -/
theorem shadow (x : Branch) (hx : compatiblePair x) (H : ℕ) (pos : 0 < H) :
    ∃ y : Branch, compatiblePair y ∧ (∀ B, forwardReading y B = 0) ∧
    ∀ k M : ℕ, 0 < M → M ∣ H^k → agree x y M := by
  obtain ⟨p,big,hp⟩ := Nat.exists_infinite_primes (H+1)
  obtain ⟨y,hy,esc,_,keep,_⟩ := unobservedPrime x hx p hp
  refine ⟨y,hy,esc,?_⟩
  intro k M hM d
  apply keep M hM
  intro seen
  have h := hp.dvd_of_dvd_pow (seen.trans d)
  exact (not_lt_of_ge (Nat.le_of_dvd pos h)) big

/-- A positive alarm at x is certified on a fixed prime family if
every admissible input agreeing there, even at arbitrary powers and
after every common turn, keeps the alarm. -/
def stable (A : Branch → Prop) : Prop :=
  ∀ x, compatiblePair x → A x → ∃ H > 0, ∀ y, compatiblePair y →
    (∀ k M : ℕ, 0 < M → M ∣ H^k → agree x y M) → A y

theorem noAlarm (B : ℕ) (A : Branch → Prop) (localTest : stable A)
    (sound : ∀ x, compatiblePair x → A x → forwardReading x B = 1) :
    ∀ x, compatiblePair x → ¬ A x := by
  intro x hx h
  obtain ⟨H,pos,law⟩ := localTest x hx h
  obtain ⟨y,hy,zero,eq⟩ := shadow x hx H pos
  exact zero_ne_one ((zero B).symm.trans (sound y hy (law y hy eq)))

/-- All finite-conductor approaches can agree exactly in the limit
while their physical readings disagree. -/
theorem sequenceShadow (x : Branch) (hx : compatiblePair x) :
    ∃ y : ℕ → Branch,
      (∀ n, compatiblePair (y n) ∧ ∀ B, forwardReading (y n) B = 0) ∧
      ∀ H > 0, ∀ᶠ n in atTop, ∀ k M : ℕ, 0 < M → M ∣ H^k → agree x (y n) M := by
  choose y pass lost keep using
    (fun n : ℕ => shadow x hx (n+1).factorial (Nat.factorial_pos _))
  refine ⟨y, fun n => ⟨pass n,lost n⟩,?_⟩
  intro H hH
  filter_upwards [eventually_ge_atTop H] with n hn
  intro k M hM divides
  exact keep n k M hM (divides.trans (pow_dvd_pow_of_dvd
    (Nat.dvd_factorial hH (show H ≤ n+1 by omega)) k))

/-- Even an alarm test on all levels of a fixed finite family may
include the whole binary and odd launch history. -/
theorem notStableAtEleven :
    ¬ stable (fun x => forwardReading x 10 = 1) := by
  intro test
  have h := noAlarm 10 _ test (fun _ _ a => a) (ofNat 11) lowPair
  exact h ((bothOrders (ofNat 11) 10).1.mpr
    ((forward_iff _ _).mpr ⟨11,by decide,ofNat_val 11⟩))

end
end Core.PrimeShadow
