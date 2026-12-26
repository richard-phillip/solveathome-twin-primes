import Core.OneOrigin

/-!
# What must remain fixed when one firing is used again

One completed word can answer at every subdivision if the observer
may move inside the old cell between readings. Holding one further
digit instead of holding only the parent removes that replay exactly.
The positive theorem needs just two local readings per comparison,
with no prescribed delay and no global choice of direction.
-/

namespace Core.ReturnCarry

open Polynomial Core.OffsetJet Core.RootRing Core.AngularBranch Core.ForwardPhase
open Core.BranchReceiver Core.TurningPort Core.PhaseContact Core.OneOrigin

noncomputable section

/-- A positive reading goes in here with its launch, order and
absolute viewing direction. It contains no ordinary physical site. -/
structure Visit where
  view : Branch
  stage : ℕ
  clock : ℕ
  start : 2 ≤ clock
  active : direct view stage clock ≠ 0

theorem common_live (x : Branch) (k d : ℕ) :
    direct x k d ≠ 0 ↔ listenAt x k (launched d) ≠ 0 := by
  rw [← out_and_back, mul_ne_zero_iff_left (pow_ne_zero 2 X_ne_zero)]

def holds (a b : Visit) (width : ℕ) : Prop :=
  a.view.val (2 ^ width) = b.view.val (2 ^ width)

def forward (a b : Visit) : Prop := a.stage < b.stage ∧ holds a b (a.stage+1)

def label (v : Visit) (n : ℕ) : Prop :=
  (unroll (launched v.clock)).coeff n ≠ 0 ∧
  n % 2 ^ v.stage = v.view.val (2 ^ v.stage) ∧
  n % 2 ^ (v.stage+1) ≠ v.view.val (2 ^ (v.stage+1))

theorem any_label (v : Visit) : ∃ n, label v n :=
  (located_read _ _ _).mp ((common_live _ _ _).mp v.active)

theorem inherited (v : Visit) {n q : ℕ} (signal : label v n) (smaller : q ≤ v.stage) :
    n % 2 ^ q = v.view.val (2 ^ q) := by
  have div : 2 ^ q ∣ 2 ^ v.stage := pow_dvd_pow 2 smaller
  rw [← v.view.reduce _ _ (by positivity) (by positivity) div,
    ← signal.2.1,Nat.mod_mod_of_dvd _ div]

theorem inherit_view (a b : Visit) {j k : ℕ} (same : holds a b k) (le : j ≤ k) :
    holds a b j := by
  unfold holds at same ⊢
  have div : 2 ^ j ∣ 2 ^ k := pow_dvd_pow 2 le
  rw [← a.view.reduce _ _ (by positivity) (by positivity) div,
    ← b.view.reduce _ _ (by positivity) (by positivity) div,same]

/-- Distinctness holds for every possible choice of a lower emission
from either nonzero response. No signs are estimated. -/
theorem incompatible {a b : Visit} (pass : forward a b)
    {n m : ℕ} (lo : label a n) (hi : label b m) :
    n ≡ m [MOD 2 ^ a.stage] ∧ ¬ n ≡ m [MOD 2 ^ (a.stage+1)] := by
  have head := inherit_view a b pass.2 (Nat.le_succ _)
  constructor
  · show n % 2 ^ a.stage = m % 2 ^ a.stage
    rw [lo.2.1,inherited b hi pass.1.le]
    exact head
  · intro same
    apply lo.2.2
    exact (show n % 2 ^ (a.stage+1) = m % 2 ^ (a.stage+1) from same).trans
      ((inherited b hi pass.1).trans pass.2.symm)

/-- A test requiring only one local refinement comparison past
an arbitrary angular order. Its two sources can coincide. -/
def delayed : Prop :=
  ∀ B : ℕ, ∃ a b : Visit, B < a.stage ∧ forward a b

theorem later {a b : Visit} (next : forward a b) (B : ℕ) (precision : B < a.stage) :
    ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  obtain ⟨m,left⟩ := any_label a
  obtain ⟨n,right⟩ := any_label b
  obtain ⟨same,apart⟩ := incompatible next left right
  by_cases high : B < n
  · exact ⟨n,high,supported b.start right.1⟩
  refine ⟨m,?_,supported a.start left.1⟩
  have room := precision.trans (Nat.lt_pow_self (show 1 < 2 by decide))
  by_contra! small
  change m % (2 ^ a.stage) = n % (2 ^ a.stage) at same
  rw [Nat.mod_eq_of_lt (by omega : m < 2 ^ a.stage),
      Nat.mod_eq_of_lt (by omega : n < 2 ^ a.stage)] at same
  exact apart (same ▸ Nat.ModEq.refl _)

theorem two_observations :
    delayed ↔ ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · intro test B
    obtain ⟨a,b,late,paired⟩ := test B
    exact later paired B late
  · intro unbounded B
    obtain ⟨x,visits⟩ := future_angle.mpr unbounded
    obtain ⟨k,d,late,start,live⟩ := visits B
    obtain ⟨l,e,still,base,again⟩ := visits k
    exact ⟨⟨x,k,d,start,live⟩,⟨x,l,e,base,again⟩,late,still,rfl⟩

/-- A fixed seed in a region together with a true one-step transfer
on that region is sufficient. This does not assume any bounded delay.
Producing such a nonempty region on completed input is open. -/
theorem one_seed {A : Visit → Prop} (begin : ∃ a, A a)
    (deliver : ∀ a, A a → ∃ b, A b ∧ forward a b) :
    ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  apply two_observations.mp
  have grows (i : ℕ) : ∃ a, A a ∧ i ≤ a.stage := by
    induction i with
    | zero =>
      obtain ⟨a,seed⟩ := begin
      exact ⟨a,seed,Nat.zero_le _⟩
    | succ i ih =>
      obtain ⟨a,mark,tall⟩ := ih
      obtain ⟨b,keep,step⟩ := deliver a mark
      exact ⟨b,keep,tall.trans_lt step.1⟩
  intro B
  obtain ⟨a,info,late⟩ := grows (B+1)
  obtain ⟨b,_,next⟩ := deliver a info
  exact ⟨a,b,late,next⟩

/-- A single actual label would defeat the variant which retains only
the old parent. The calibration may approach this seed indefinitely
while giving arbitrarily detailed live feeds. -/
theorem fake_lift {w : Tape} {m : ℕ} (atom : (unroll w).coeff m ≠ 0) (k : ℕ) :
    let x := ofNat (m + 2 ^ k)
    x.val (2 ^ k) = m % 2 ^ k ∧ listenAt x k w ≠ 0 ∧
      x.val (2 ^ (k+1)) ≠ m % 2 ^ (k+1) := by
  have old : m % 2 ^ k = (ofNat (m + 2 ^ k)).val (2 ^ k) := by
    rw [ofNat_val _ _ (by positivity),Nat.add_mod_right]
  have fresh : (ofNat (m + 2 ^ k)).val (2 ^ (k+1)) ≠ m % 2 ^ (k+1) := by
    rw [ofNat_val _ _ (by positivity)]
    intro same
    exact split_at (R := Bit) m k (fixed same)
  exact ⟨old.symm, (located_read _ _ _).mpr ⟨m,atom,old,Ne.symm fresh⟩, fresh⟩

/-- The counterexample is a genuine completed common input, not a
test response chosen freely at each order. Its clock never changes. -/
theorem replay :
    (∀ k : ℕ, ∃ x : Branch, x.val (2 ^ k) = 17 % (2 ^ k) ∧ direct x k 3 ≠ 0) ∧
    (∀ x : Branch, ∃ B : ℕ, ∀ k > B, direct x k 3 = 0) := by
  constructor
  · intro k
    have old := Core.AngularPilot.two_origins.1
    have lamp := fake_lift old k
    exact ⟨ofNat (17 + 2 ^ k),lamp.1,(common_live _ _ _).mpr lamp.2.1⟩
  · intro x
    obtain ⟨B,gone⟩ := spent x (launched 3)
    refine ⟨B,fun k hk ↦ ?_⟩
    by_contra active
    exact (common_live x k 3).mp active (gone k hk)

/-- The mismatching row is a measurement of the actual paired marks.
It distinguishes any two labels allowed by these readings. -/
theorem separator {a b : Visit} (step : forward a b)
    {m n : ℕ} (left : label a m) (right : label b n) :
    (∀ j < 2 ^ a.stage + 2, (twoMarks Bit m).coeff j = (twoMarks Bit n).coeff j) ∧
      (twoMarks Bit m).coeff (2 ^ a.stage + 2) ≠
      (twoMarks Bit n).coeff (2 ^ a.stage + 2) := by
  obtain ⟨old,apart⟩ := incompatible step left right
  exact angular_departure (word_iff.mpr old) (fun h ↦ apart ((refine_read old).mp h))

/-- Even if the whole sequence, with no missing orders, is required
to hold each previous parent, one site supplies a perpetual replay. -/
theorem parent_only :
    ∃ f : ℕ → Visit, (∀ i, (f i).stage = i ∧ (f i).clock = 3 ∧ label (f i) 17) ∧
      ∀ i j, i < j → holds (f i) (f j) i ∧ ¬ holds (f i) (f j) (i+1) := by
  have atom := Core.AngularPilot.two_origins.1
  let f : ℕ → Visit := fun i ↦
    ⟨ofNat (17 + 2 ^ i), i, 3, by decide, (common_live _ _ _).mpr (fake_lift atom i).2.1⟩
  have signal (i : ℕ) : label (f i) 17 :=
    ⟨atom,(fake_lift atom i).1.symm,Ne.symm (fake_lift atom i).2.2⟩
  refine ⟨f,fun i ↦ ⟨rfl,rfl,signal i⟩,?_⟩
  intro i j lt
  constructor
  · exact (signal i).2.1.symm.trans (inherited _ (signal j) lt.le)
  · intro together
    exact (signal i).2.2 ((inherited _ (signal j) lt).trans together.symm)

end
end Core.ReturnCarry
