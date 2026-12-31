import Primorial

/-!
# BriseSoleil

At each primorial, rotate first and certify the physical destinations.
Locksmith chooses a maximum over a finite search at that stage.
-/

namespace BriseSoleil

local notation "ℕ" => Nat

/--
Part II. One stateless search at the fold from p to r.
-/
def pick (p r : ℕ) : Option Int :=
  let m := primorial p
  let w := Window.front p r
  Locksmith w (slots m) (turns w m)

/--
The selected turn has a certified twin in the effective range.
-/
def Success (p r : ℕ) : Prop :=
  ∃ d, pick p r = some d ∧
    ∃ c, c ∈ Locksmith.twins (Window.front p r) (slots (primorial p)) d

/--
If the maximum is empty, every permitted turn is empty.
Conversely, one hit on any turn forces a hit on the chosen turn.
-/
theorem success_iff (p r : ℕ) :
    Success p r ↔ Rotation p r := by
  constructor
  · rintro ⟨d, chosen, hit⟩
    exact ⟨d, (Locksmith.optimal chosen).1, hit⟩
  · rintro ⟨e, allowed, c, hit⟩
    have available : pick p r ≠ none := by
      intro empty
      exact List.ne_nil_of_mem allowed ((Locksmith.none_iff _ _ _).mp empty)
    obtain ⟨d, chosen⟩ := Option.ne_none_iff_exists'.mp available
    have bound := (Locksmith.optimal chosen).2 e allowed
    refine ⟨d, chosen, List.exists_mem_of_length_pos ?_⟩
    exact Nat.lt_of_lt_of_le (List.length_pos_of_mem hit) bound

/--
For every primorial p# with next prime r, the chosen turn must land
at least one twin center in the effective range.

Open step: derive a contradiction from the absence of a twin there.
-/
theorem each_primorial (p r : ℕ) (stage : Next p r) :
    Success p r := by
  rw [success_iff]
  apply Classical.byContradiction
  intro blocked
  have covered : ∀ c, p + 2 < c + 1 → c + 1 < r * r → ¬ TwinCenter c := by
    intro c lo hi twin
    exact blocked ((rotation_iff p r).mpr ⟨c, lo, hi, twin⟩)
  sorry

-- At 2# a shift of +2 carries the open slot 2 to the twin center 4.
#guard pick 2 3 = some 2
#guard Locksmith.twins (Window.front 2 3) (slots (primorial 2)) 2 = [4]
#guard slots (primorial 5) = [12, 18, 30]
#guard pick 5 7 = some 0

end BriseSoleil
