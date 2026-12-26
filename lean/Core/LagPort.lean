import Core.ContactRing

/-!
# Move the lag through all orders and connect the actual phase probe

There is a single lower packet. Its upper view multiplies by U².
The upper coefficient port unwinds exactly one triangular correction.
It takes its argument by value, so the wiring can use the lag either
before the bank of angular operators or after selection. An arbitrary
top order can be relabelled once over the integers, attached to the
launch angle, then probed at every prime without another choice.
-/

namespace Core.LagPort

open Polynomial Core.OffsetJet Core.RootRing Core.OrbitTone Core.AngularFocus
open Core.PhaseJet Core.PhaseContact Core.OriginTransfer Core.ForwardPhase

noncomputable section

/-- Upper-row chart. Its input has already traversed the lag. -/
def upper : ℕ → Tape → Tape
  | 0, w => focus 0 w
  | 1, w => focus 1 w
  | j + 2, w => focus (j + 2) w + upper j w

theorem untwist (j : ℕ) (w : Tape) :
    upper j (rotor Bit ^ 2 * w) = rotor Bit ^ 2 * focus j w := by
  induction j using Nat.twoStepInduction with
  | zero => simp [upper, focus]
  | one => exact keep_lag w
  | more i ih _ =>
    have cancel : ∀ a : Tape, a + a = 0 := by
      intro a
      rw [← two_mul, ← Nat.cast_ofNat (R := Tape) (n := 2), CharP.cast_eq_zero _ 2, zero_mul]
    rw [upper, transport, ih, mul_add, add_assoc, cancel, add_zero]

/-- One lifted signal and one hard-wired multiplier. The first
harmonic can be replaced without moving the lag in the source. -/
def output {R : Type*} [Field R] (z : R) (k j : ℕ) (w : Tape) : R :=
  first z (focus j w) k + first z (upper j (rotor Bit ^ 2 * w)) k

theorem before_or_after {R : Type*} [Field R] (z : R) (k j : ℕ) (w : Tape) :
    output z k j w = both z (focus j w) k := by
  rw [output, untwist, mul_comm, both]

/-- Generic input conversion need not transport arbitrary sums of
residue classes. At a final live order the angular time is one
integer monomial before changing to any prime. -/
def recover (v : Tape) : ℤ[X] :=
  ∑ i ∈ (v.comp (rotor Bit)).support, (X : ℤ[X]) ^ i

theorem invert (m : ℕ) : recover (tag 2 m) = X ^ m := by
  have swap : (rotor Bit).comp (rotor Bit) = X := by
    have two : (1 : Tape) + 1 = 0 := by
      rw [one_add_one_eq_two, ← Nat.cast_ofNat (R := Tape) (n := 2), CharP.cast_eq_zero _ 2]
    rw [rotor, add_comp, one_comp, X_comp, ← add_assoc, two, zero_add]
  rw [recover, tag, pow_comp, swap]
  simp

/-- Restore the launch origin once, over the integers. -/
def atom (d j : ℕ) : ℤ[X] := X ^ (2 ^ d) * recover (focus j (packet d))

theorem label {d j : ℕ} (live : focus j (packet d) ≠ 0)
    (last : ∀ i > j, focus i (packet d) = 0) :
    atom d j = X ^ (2 ^ d + j) := by
  rw [atom, (located _ live last).2, invert, pow_add]

theorem all_charts {d j : ℕ} (live : focus j (packet d) ≠ 0)
    (last : ∀ i > j, focus i (packet d) = 0)
    (p : ℕ) :
    feed p (atom d j) = tag p (2 ^ d + j) ∧
    feed p (atom d j * X ^ 2) = feed p (atom d j) * rotor (ZMod p) ^ 2 := by
  rw [label live last, ← pow_add, pure_time, pure_time, translate]
  exact ⟨rfl,rfl⟩

theorem true_offset {d j : ℕ} (live : focus j (packet d) ≠ 0)
    (last : ∀ i > j, focus i (packet d) = 0) :
    X ^ (2 ^ d) * recover (upper j (rotor Bit ^ 2 * packet d)) =
      atom d j * X ^ 2 := by
  rw [untwist, (located _ live last).2, mul_comm (rotor Bit ^ 2),
    ← translate, invert, label live last, ← pow_add, ← pow_add, Nat.add_assoc]

/-- The two signed responses after launch now refer to absolute phase. -/
theorem absolute {R : Type*} [Field R] {p : ℕ} [Fact p.Prime]
    {d j : ℕ} (live : focus j (packet d) ≠ 0) (last : ∀ i > j, focus i (packet d) = 0)
    {z : R} {k : ℕ} (hz : IsPrimitiveRoot z (p ^ (k + 1))) :
    z ^ (2 ^ d + j) * first z (feed p (atom d j)) (k + 1) = z ^ p ∧
    z ^ (2 ^ d + j + 2) * both z (feed p (atom d j)) (k + 1) = z ^ p * (z ^ 2 + 1) := by
  rw [(all_charts live last p).1]
  refine ⟨phase_law hz _, ?_⟩
  rw [pow_add, mul_assoc, paired hz, ← phase_law hz (2 ^ d + j)]
  ring

open Core.ContactRing Core.JetTransport

/-- The end-to-end query is phrased on the instruments themselves.
Each finite observation receives one input, without a site table,
a start-height demand or separate origins at different conductors. -/
def port (value : (p : ℕ) → ℕ → (ZMod p)[X]) : Prop :=
  ∀ S : Finset ℕ, ∀ e : ℕ, ∃ d j : ℕ, 2 ≤ d ∧ focus j (packet d) ≠ 0 ∧
    (∀ i > j, focus i (packet d) = 0) ∧
    ∀ p ∈ S, Nat.Prime p → ∀ i ≤ e, agree (p ^ i) (feed p (atom d j)) (value p i)

theorem only_one_source (v : (p : ℕ) → ℕ → (ZMod p)[X]) :
    port v ↔ meets recorded v := by
  constructor
  · intro supply S e
    obtain ⟨d,j,started,live,last,shared⟩ := supply S e
    refine ⟨2 ^ d + j, ⟨d,j,started,live,last,rfl⟩, ?_⟩
    intro p mem hp i high
    rw [← (all_charts live last p).1]
    exact shared p mem hp i high
  · intro joint S e
    obtain ⟨n,⟨d,j,started,live,last,rfl⟩,shared⟩ := joint S e
    refine ⟨d,j,started,live,last,?_⟩
    intro p mem hp i high
    rw [(all_charts live last p).1]
    exact shared p mem hp i high

/-- This is conditional. An infinite reading of a fixed lower
site fails the tangent at that site's own marked conductor. -/
theorem forward_port :
    (∃ v, port v ∧ tangent v) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  simp only [only_one_source, one_value]

theorem replay_fails {n : ℕ} (sound : recorded n) :
    ¬ tangent (fun p _ ↦ tag p n) := by
  intro live
  apply live n (certified sound).1
  exact (linear (p := n) (n := n)).trans (ZMod.natCast_self n)

/-- If v is alive then each finite observation has a *single* source
which also lies past the requested time. It can retain the original
finite precision, even when the request had precision zero. -/
theorem one_later_source {v : (p : ℕ) → ℕ → (ZMod p)[X]}
    (available : port v) (clean : tangent v) (S : Finset ℕ) (e B : ℕ)
    :
    ∃ d j : ℕ, B < 2 ^ d + j ∧ 2 ≤ d ∧ focus j (packet d) ≠ 0 ∧
      (∀ i > j, focus i (packet d) = 0) ∧
      ∀ p ∈ S, Nat.Prime p → agree (p ^ e) (feed p (atom d j)) (v p e) := by
  obtain ⟨d,j,start,live,last,shared⟩ := available (S ∪ Finset.range (B + 1)) (e + 1)
  let n := 2 ^ d + j
  have record : recorded n := ⟨d,j,start,live,last,rfl⟩
  have prime := (certified record).1
  refine ⟨d,j,?_,start,live,last, fun p mem hp ↦
    shared p (Finset.mem_union_left _ mem) hp e (Nat.le_succ _)⟩
  change B < n
  by_contra! small
  have seen := shared n (Finset.mem_union_right _ (Finset.mem_range.mpr (by omega))) prime 1 (by omega)
  rw [(all_charts live last n).1] at seen
  have hr : 1 < n ^ 1 := by simpa using prime.one_lt
  have bad := (agree_iff _ _).mp seen 1 hr
  have marker : (tag n (2 ^ d + j)).coeff 1 = 0 := (linear (p := n) (n := n)).trans
    (ZMod.natCast_self n)
  exact clean n prime (bad.symm.trans marker)

end
end Core.LagPort
