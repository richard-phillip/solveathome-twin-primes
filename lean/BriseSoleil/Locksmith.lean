import Shadow

/-!
# Locksmith

All inputs are values. The caller supplies the physical center slots,
the certification window and a finite list of permitted signed turns.
-/

namespace BriseSoleil

local notation "ℕ" => Nat

/--
The window is half-open in center coordinates: [lo, hi).
-/
structure Window where
  lo : ℕ
  hi : ℕ
  deriving Repr

/--
For sieve prime p and its successor r, the upper beat q satisfies
p + 2 < q < r². The corresponding center is q - 1.
-/
def Window.front (p r : ℕ) : Window :=
  ⟨p + 2, r * r - 1⟩

theorem front_iff (p r c : ℕ) :
    ((Window.front p r).lo ≤ c ∧ c < (Window.front p r).hi) ↔
      p + 2 < c + 1 ∧ c + 1 < r * r := by
  unfold Window.front
  dsimp only
  omega

namespace Locksmith

/--
Trial division implements Part I.1 with an integer square-root cutoff.
-/
private theorem trial (x : ℕ) :
    (2 ≤ x ∧ ∀ d, d ≤ x.sqrt → 2 ≤ d → ¬ d ∣ x) ↔ Prime x := by
  constructor
  · rintro ⟨size, free⟩
    refine ⟨size, ?_⟩
    intro d div
    by_cases ok : d = 1 ∨ d = x
    · exact ok
    have bound := Nat.le_of_dvd (show 0 < x by omega) div
    obtain ⟨k, eq⟩ := div
    have hd : 2 ≤ d := by
      have nz : d ≠ 0 := by
        intro z
        rw [z, Nat.zero_mul] at eq
        omega
      omega
    have hk : 2 ≤ k := by
      by_cases large : 2 ≤ k
      · exact large
      have := Nat.mul_le_mul_left d (show k ≤ 1 by omega)
      omega
    have big : x.sqrt < d :=
      Nat.lt_of_not_ge fun le => free d le hd ⟨k, eq⟩
    have large : x.sqrt < k :=
      Nat.lt_of_not_ge fun le => free k le hk ⟨d, by rw [eq, Nat.mul_comm]⟩
    have := Nat.mul_le_mul big large
    have := Nat.lt_succ_sqrt x
    omega
  · intro hp
    refine ⟨hp.1, ?_⟩
    intro d small hd div
    rcases hp.2 d div with one | self
    · omega
    subst d
    have sq := Nat.mul_le_mul small small
    have twice := Nat.mul_le_mul_right x hd
    have := Nat.sqrt_le x
    omega

instance primeDec (x : ℕ) : Decidable (Prime x) :=
  decidable_of_iff _ (trial x)

private instance twinDec (t : ℕ) : Decidable (TwinCenter t) :=
  inferInstanceAs (Decidable (Prime (t - 1) ∧ Prime (t + 1)))

/--
Rotate first. Certify both flanks at the destination, retaining the carry.
A negative address has no natural center.
-/
def land (w : Window) (d : Int) (t : ℕ) : Option ℕ :=
  match turned t d with
  | .negSucc _ => none
  | .ofNat c =>
    if w.lo ≤ c ∧ c < w.hi ∧ TwinCenter c then some c else none

def twins (w : Window) (slots : List ℕ) (d : Int) : List ℕ :=
  (slots.filterMap (land w d)).eraseDups

theorem mem_twins {w : Window} {slots : List ℕ} {d : Int} {c : ℕ} :
    c ∈ twins w slots d ↔
      (∃ t ∈ slots, turned t d = (c : Int)) ∧
      w.lo ≤ c ∧ c < w.hi ∧ TwinCenter c := by
  rw [twins, List.mem_eraseDups, List.mem_filterMap]
  constructor
  · rintro ⟨t, member, hit⟩
    unfold land at hit
    cases h : turned t d with
    | negSucc i =>
      rw [h] at hit
      contradiction
    | ofNat x =>
      rw [h] at hit
      dsimp only at hit
      split at hit
      · rename_i clear
        cases hit
        exact ⟨⟨t, member, h⟩, clear⟩
      · contradiction
  · rintro ⟨⟨t, member, eq⟩, clear⟩
    refine ⟨t, member, ?_⟩
    simp [land, eq, clear]

def count (w : Window) (slots : List ℕ) (d : Int) : ℕ :=
  (twins w slots d).length

end Locksmith

/--
Take the first maximum in caller order. Only an empty turn list returns none.
-/
def Locksmith (w : Window) (slots : List ℕ) (allowed : List Int) :
    Option Int :=
  let scores := allowed.map fun d => (d, Locksmith.count w slots d)
  (scores.maxOn? Prod.snd).map Prod.fst

namespace Locksmith

theorem optimal {w : Window} {slots : List ℕ} {allowed : List Int} {d : Int}
    (chosen : Locksmith w slots allowed = some d) :
    d ∈ allowed ∧ ∀ e ∈ allowed, count w slots e ≤ count w slots d := by
  unfold Locksmith at chosen
  obtain ⟨⟨a, score⟩, best, rfl⟩ := Option.map_eq_some_iff.mp chosen
  obtain ⟨b, member, eq⟩ := List.mem_map.mp (List.maxOn?_mem best)
  cases eq
  refine ⟨member, ?_⟩
  intro e he
  have hit : (e, count w slots e) ∈
      allowed.map (fun i => (i, count w slots i)) :=
    List.mem_map.mpr ⟨e, he, rfl⟩
  have bound := List.le_apply_maxOn_of_mem (f := Prod.snd) hit
  rw [List.maxOn_eq_of_maxOn?_eq_some best] at bound
  exact bound

theorem none_iff (w : Window) (slots : List ℕ) (allowed : List Int) :
    Locksmith w slots allowed = none ↔ allowed = [] := by
  cases allowed <;> simp [Locksmith, List.maxOn?_cons]

end Locksmith

-- Absolute destinations, duplicate slots, ties and empty searches.
#guard Locksmith (Window.front 5 7) [24, 30, 42, 54] [0, 12, -12] = some (-12)
#guard Locksmith (Window.front 5 7) [10, 16, 28, 40] [0, -2, 2] = some 2
#guard Locksmith.twins (Window.front 5 7) [6, 12, 12, 18, 30, 42, 60] 0 =
  [12, 18, 30, 42]
#guard Locksmith.twins ⟨12, 18⟩ [12, 18] 0 = [12]
#guard Locksmith.land (Window.front 5 7) 12 12 = none
#guard Locksmith.land (Window.front 5 7) (-18) 12 = none
#guard Locksmith (Window.front 5 7) [12] [6, 0] = some 6
#guard Locksmith (Window.front 5 7) [] [1, -1, 0] = some 1
#guard Locksmith (Window.front 5 7) [12] [] = none

end BriseSoleil
