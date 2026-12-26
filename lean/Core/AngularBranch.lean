import Core.LagPort

/-!
# One recurrent direction in the paired binary response alone

Use the coefficient at angular order 2^k + 2 on a resolved dipole.
The first change among these orders is exactly the subdivision at
which two different emissions separate. No neighbouring levels have
to be active. This yields a single coherent binary direction test
for the existence of later completed responses. The test is open.
-/

namespace Core.AngularBranch

open Polynomial Core.OffsetJet Core.RootRing Core.JetTransport Core.AngularFocus
open Core.PhaseJet Core.PhaseContact Core.LagPort Core.ForwardPhase

noncomputable section

/-- A two-arm angular read after selection and origin attachment. -/
def outputWord (d j : ℕ) : Tape :=
  rotor Bit ^ (2 ^ d) *
    (focus j (packet d) + upper j (rotor Bit ^ 2 * packet d))

theorem arranged {d j : ℕ} (live : focus j (packet d) ≠ 0)
    (last : ∀ i > j, focus i (packet d) = 0) :
    outputWord d j = twoMarks Bit (2 ^ d + j) := by
  rw [outputWord, untwist, (located _ live last).2, twoMarks, tag, pow_add, pow_add]
  ring

/-- Only one requested angular coefficient at a subdivision. -/
def pulse (n k : ℕ) : Bit := (twoMarks Bit n).coeff (2 ^ k + 2)

theorem scalar (n k : ℕ) : pulse n k = (tag 2 n).coeff (2 ^ k) := by
  rw [pulse, nilpotent_gap, coeff_X_pow_mul', if_pos (Nat.le_add_left 2 (2 ^ k)), Nat.add_sub_cancel]
  rfl

theorem fixed {a b k : ℕ} (same : a ≡ b [MOD 2 ^ (k + 1)]) :
    pulse a k = pulse b k := by
  rw [scalar, scalar]
  have width : 2 ^ k < 2 ^ (k + 1) := by
    rw [pow_succ]
    exact lt_mul_of_one_lt_right (by positivity) (by decide)
  exact (agree_iff _ _).mp ((agreement a b (k + 1) (p := 2)).mpr same) _ width

private theorem half (n k : ℕ) :
    n % 2 ^ (k + 1) = n % 2 ^ k ∨ n % 2 ^ (k + 1) = n % 2 ^ k + 2 ^ k := by
  let M := 2 ^ k
  have pos : 0 < M := by positivity
  rw [pow_succ]
  change n % (M * 2) = n % M ∨ n % (M * 2) = n % M + M
  have low := Nat.mod_mod_of_dvd n (dvd_mul_right M 2)
  have cap := Nat.mod_lt n (show 0 < M * 2 by omega)
  by_cases left : n % (M * 2) < M
  · rw [Nat.mod_eq_of_lt left] at low
    exact Or.inl low
  · rw [Nat.mod_eq_sub_mod (by omega : M ≤ n % (M * 2)),
      Nat.mod_eq_of_lt (by omega : n % (M * 2) - M < M)] at low
    exact Or.inr (by omega)

theorem refine_read {a b k : ℕ} (old : a ≡ b [MOD 2 ^ k]) :
    pulse a k = pulse b k ↔ a ≡ b [MOD 2 ^ (k + 1)] := by
  refine ⟨fun eq ↦ ?_,fixed⟩
  have reduceAt (t : ℕ) : pulse t k = pulse (t % 2 ^ (k + 1)) k :=
    fixed (Nat.mod_mod _ _).symm
  rw [reduceAt a, reduceAt b] at eq
  have residue : a % 2 ^ k = b % 2 ^ k := old
  change a % 2 ^ (k + 1) = b % 2 ^ (k + 1)
  rcases half a k with lo | hi <;> rcases half b k with left | right
  · rw [lo,left,residue]
  · rw [lo,right,residue] at eq
    exact (split_at (R := Bit) (b % 2 ^ k) k eq.symm).elim
  · rw [hi,left,residue] at eq
    exact (split_at (R := Bit) (b % 2 ^ k) k eq).elim
  · rw [hi,right,residue]

theorem word_iff {a b k : ℕ} :
    (∀ i < k, pulse a i = pulse b i) ↔ a ≡ b [MOD 2 ^ k] := by
  constructor
  · intro same
    induction k with
    | zero => simp [Nat.ModEq, Nat.mod_one]
    | succ k ih =>
      exact (refine_read (ih (fun i hi ↦ same i (by omega)))).mp (same k (by omega))
  · intro matchAll i small
    exact fixed (matchAll.of_dvd (pow_dvd_pow 2 small))

/-- Agreement in the sparse readout fixes the entire intervening
jet, not just its sampled coefficients. At the first differing bit
the lag pair remains identical below the predicted impulse. -/
theorem resolution (m n k : ℕ) :
    (∀ i < k, pulse m i = pulse n i) ↔
      agree (2 ^ k + 2) (twoMarks Bit m) (twoMarks Bit n) := by
  rw [word_iff, ← agreement m n k (p := 2), nilpotent_gap, nilpotent_gap]
  change (X : Tape) ^ (2 ^ k) ∣ tag 2 m - tag 2 n ↔
    X ^ (2 ^ k + 2) ∣ X ^ 2 * tag 2 m - X ^ 2 * tag 2 n
  rw [← mul_sub, Nat.add_comm (2 ^ k), pow_add,
    mul_dvd_mul_iff_left (pow_ne_zero _ X_ne_zero)]

theorem angular_departure {m n k : ℕ} (held : ∀ i < k, pulse m i = pulse n i)
    (forked : pulse m k ≠ pulse n k) :
    (∀ i < 2 ^ k + 2, (twoMarks Bit m).coeff i = (twoMarks Bit n).coeff i) ∧
    (twoMarks Bit m).coeff (2 ^ k + 2) ≠ (twoMarks Bit n).coeff (2 ^ k + 2) := by
  exact ⟨(agree_iff _ _).mp ((resolution m n k).mp held),forked⟩

/-- A response word. Only the common angle, the lag port and the
choice of a last live angular order occur in this test. -/
def gives (w : ℕ → Bit) : Prop :=
  ∃ d j : ℕ, 2 ≤ d ∧ focus j (packet d) ≠ 0 ∧
    (∀ i > j, focus i (packet d) = 0) ∧
    ∀ i : ℕ, w i = (outputWord d j).coeff (2 ^ i + 2)

theorem is_word (w : ℕ → Bit) : gives w ↔ ∃ n : ℕ, recorded n ∧ w = pulse n := by
  constructor
  · rintro ⟨d,j,start,live,last,view⟩
    refine ⟨2 ^ d + j, ⟨d,j,start,live,last,rfl⟩, ?_⟩
    funext i
    rw [view, arranged live last, pulse]
  · rintro ⟨n,⟨d,j,start,live,last,rfl⟩,rfl⟩
    refine ⟨d,j,start,live,last, fun i ↦ ?_⟩
    rw [arranged live last, pulse]

/-- One branch has a completed word peeling away arbitrarily far
down its spine. Repeating the same resolved value cannot qualify. -/
def turns (x : ℕ → Bit) : Prop :=
  ∀ B : ℕ, ∃ k : ℕ, B < k ∧ ∃ w, gives w ∧
    (∀ i < k, w i = x i) ∧ w k ≠ x k

/-- The forward implication uses only finite observed coefficients.
Two fresh words in the same deep cylinder have different lifts. -/
theorem from_turns {x : ℕ → Bit} (active : turns x) (B : ℕ) :
    ∃ n : ℕ, B < n ∧ recorded n := by
  obtain ⟨k,late,w,hit,trunk,broken⟩ := active B
  obtain ⟨m,old,rfl⟩ := (is_word w).mp hit
  obtain ⟨l,after,v,next,shared,_⟩ := active k
  obtain ⟨n,new,rfl⟩ := (is_word v).mp next
  have same : m ≡ n [MOD 2 ^ k] := word_iff.mp
    (fun i hi ↦ (trunk i hi).trans (shared i (hi.trans after)).symm)
  have distinct : m ≠ n := by
    rintro rfl
    exact broken (shared k after)
  have big : B < 2 ^ k := late.trans (Nat.lt_pow_self (by decide))
  by_cases far : B < n
  · exact ⟨n,far,new⟩
  · refine ⟨m,?_,old⟩
    by_contra! small
    change m % (2 ^ k) = n % (2 ^ k) at same
    rw [Nat.mod_eq_of_lt (by omega : m < 2 ^ k), Nat.mod_eq_of_lt (by omega : n < 2 ^ k)] at same
    exact distinct same

def reading (x : Branch) (i : ℕ) : Bit := pulse (x.val (2 ^ (i + 1))) i

theorem match_reading (x : Branch) {n k : ℕ}
    (same : n % 2 ^ k = x.val (2 ^ k)) (i : ℕ) (hi : i < k) :
    pulse n i = reading x i := by
  unfold reading
  apply fixed
  show n % 2 ^ (i + 1) = x.val (2 ^ (i + 1)) % 2 ^ (i + 1)
  have div : 2 ^ (i + 1) ∣ 2 ^ k := pow_dvd_pow 2 hi
  rw [Nat.mod_eq_of_lt (x.lt _ (by positivity)),
    ← x.reduce _ _ (by positivity) (by positivity) div, ← same,
    Nat.mod_mod_of_dvd _ div]

theorem later_at_angle {x : Branch} (joint : touches recorded x) (safe : free x)
    (M B : ℕ) (pos : 0 < M) :
    ∃ n : ℕ, B < n ∧ recorded n ∧ n % M = x.val M := by
  have factorial := Nat.factorial_pos B
  have height := Nat.mul_pos factorial pos
  obtain ⟨n,live,label⟩ := joint _ height
  have lower (m : ℕ) (hm : 0 < m) (div : m ∣ B.factorial * M) : n % m = x.val m := by
    have eq := x.reduce m _ hm height div
    rwa [← label, Nat.mod_mod_of_dvd _ div] at eq
  refine ⟨n,?_,live,lower M pos (dvd_mul_left _ _)⟩
  have hp := (certified live).1
  by_contra! early
  have div := Nat.dvd_factorial hp.pos early
  have bad := lower n hp.pos (dvd_mul_of_dvd_left div M)
  rw [Nat.mod_self] at bad
  exact safe n hp bad.symm

theorem limit_turns {x : Branch} (joint : touches recorded x) (safe : free x) :
    turns (reading x) := by
  classical
  intro B
  obtain ⟨n,_,live,near⟩ := later_at_angle joint safe (2 ^ (B + 1)) 0 (by positivity)
  have chooseOne : ∃ m, recorded m ∧ (∀ i < B + 1, pulse m i = reading x i) ∧
      ∃ k : ℕ, pulse m k ≠ reading x k := by
    by_cases same : ∀ k, pulse n k = reading x k
    · obtain ⟨m,larger,hit,again⟩ := later_at_angle joint safe (2 ^ (B + 1)) n (by positivity)
      refine ⟨m,hit,match_reading x again,?_⟩
      by_contra! full
      have equal : n ≡ m [MOD 2 ^ m] :=
        word_iff.mp fun i _ ↦ (same i).trans (full i).symm
      have width : m < 2 ^ m := Nat.lt_pow_self (by decide)
      change n % 2 ^ m = m % 2 ^ m at equal
      rw [Nat.mod_eq_of_lt (larger.trans width), Nat.mod_eq_of_lt width] at equal
      omega
    · push Not at same
      exact ⟨n,live,match_reading x near,same⟩
  obtain ⟨m,atom,deep,changeSomewhere⟩ := chooseOne
  let k := Nat.find changeSomewhere
  have diff : pulse m k ≠ reading x k := Nat.find_spec changeSomewhere
  have high : B < k := by
    by_contra! low
    exact diff (deep k (by omega))
  refine ⟨k, high, pulse m, (is_word _).mpr ⟨m,atom,rfl⟩,?_,diff⟩
  exact fun i hi ↦ of_not_not (Nat.find_min changeSomewhere hi)

/-- Exact binary-only interface. No modulus other than two, no
height variable and no independent arm appear in the left condition. -/
theorem one_direction :
    (∃ x, turns x) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  constructor
  · rintro ⟨x,active⟩
    exact cofinal.mp (from_turns active)
  · intro live
    obtain ⟨x,joint,safe⟩ := one_contact.mpr live
    exact ⟨reading x,limit_turns joint safe⟩

end
end Core.AngularBranch
