import Beat

/-!
# MoireRotate

Stateless operations on cyclic and finite scores. A forward turn by d reads
d beats back. A cyclic lookup wraps d % m places, while a physical scan
requests d extra inputs. A one-based address q uses zero-based index q-1.
-/

namespace BriseSoleil

local notation "ℕ" => Nat

variable {α : Type}

/--
The length of the wrapped prefix, including the coincident-strike case.
-/
def padding (m d : ℕ) : ℕ :=
  d % m

def sourceIndex (m d i : ℕ) : ℕ :=
  (i + (m - padding m d)) % m

def rotate (m d : ℕ) (s : ℕ → α) : ℕ → α :=
  fun i => s (sourceIndex m d i)

/--
Reduction before the turn handles inputs on later cycles, including the seam.
-/
theorem sourceIndex_bounds (m d i : ℕ) (hm : 0 < m) :
    sourceIndex m d i < m :=
  Nat.mod_lt _ hm

def beatAt (s : ℕ → α) (q : ℕ) : α :=
  s (q - 1)

/--
Source interval [a,a+len). Trim the d positions lacking a left partner.
For one-based physical addresses take a ≥ 1.
-/
def validRange (a len d : ℕ) : List ℕ :=
  List.range' (a + d) (len - d)

/--
Pad before clipping. At a=1, d=2 the output runs from 3 through width+2.
-/
def paddedRange (a width d : ℕ) : List ℕ :=
  validRange a (width + d) d

theorem valid_length (a len d : ℕ) :
    (validRange a len d).length = len - d := by
  simp [validRange]

theorem valid_iff (a len d q : ℕ) :
    q ∈ validRange a len d ↔ a + d ≤ q ∧ q < a + len := by
  rw [validRange, List.mem_range']
  simp only [Nat.one_mul]
  constructor
  · rintro ⟨i, hi, he⟩
    omega
  · intro h
    exact ⟨q - (a + d), by omega, by omega⟩

theorem padded_width (a width d : ℕ) :
    (paddedRange a width d).length = width := by
  simp [paddedRange, validRange]

theorem padded_sources (a width d q : ℕ) (h : q ∈ paddedRange a width d) :
    a ≤ q - d ∧ q - d < a + width ∧ q < a + width + d := by
  have := (valid_iff _ _ _ _).mp h
  omega

theorem sourceIndex_eq (m d i : ℕ) (hm : 0 < m) (hd : d ≤ i) :
    sourceIndex m d i = (i - d) % m := by
  have h := Nat.mod_add_div d m
  have lt := Nat.mod_lt d hm
  unfold sourceIndex padding
  rw [show i + (m - d % m) = i - d + m * (d / m + 1) by
        rw [Nat.mul_add, Nat.mul_one]; omega, Nat.add_mul_mod_self_left]

def scan (s : ℕ → α) (a width d : ℕ) : List α :=
  (paddedRange a width d).map (beatAt s)

theorem scan_width (s : ℕ → α) (a width d : ℕ) :
    (scan s a width d).length = width := by
  simp [scan, padded_width]

/--
Move the chosen center to residue zero. Retain the turn and its carry.
-/
structure Turn where
  shift : ℕ
  cycle : ℕ
  residue : ℕ
  deriving DecidableEq, Repr

def align (m t : ℕ) : Turn :=
  let d := (m - t % m) % m
  ⟨d, (t + d) / m, (t + d) % m⟩

def recover (m : ℕ) (a : Turn) : ℕ :=
  a.residue + m * a.cycle - a.shift

theorem align_to_zero (m t : ℕ) (hm : 0 < m) :
    (align m t).residue = 0 := by
  have h := Nat.mod_add_div t m
  have lt := Nat.mod_lt t hm
  change (t + (m - t % m) % m) % m = 0
  rw [Nat.add_mod_mod]
  rw [show t + (m - t % m) = m * (t / m + 1) by rw [Nat.mul_add, Nat.mul_one]; omega]
  exact Nat.mul_mod_right _ _

theorem recover_align (m t : ℕ) :
    recover m (align m t) = t := by
  unfold recover align
  dsimp only
  rw [Nat.mod_add_div, Nat.add_sub_cancel]

/--
The static mask turn and the carried address refer to the same source slot.
-/
theorem read_turn (m t : ℕ) (hm : 0 < m) (s : ℕ → α) :
    rotate m (align m t).shift s (t + (align m t).shift) = s (t % m) := by
  unfold rotate
  rw [sourceIndex_eq _ _ _ hm (by omega), Nat.add_sub_cancel]

/-!
## Beat status and stateless folds
-/

namespace Beat

/--
Read the low bit independently of the certification bit.
-/
@[simp]
def isRest (a : Beat) : Bool :=
  (a.bits &&& 0b01#2) == 0b01#2

/--
A fold leaves a gap precisely when both inputs are open.
-/
@[simp]
def fold (a b : Beat) : Beat :=
  if a.isRest && b.isRest then complexRest else hit

theorem fold_eq_complexRest_iff (a b : Beat) :
    fold a b = complexRest ↔
      (a = complexRest ∨ a = primeRest) ∧ (b = complexRest ∨ b = primeRest) := by
  cases a <;> cases b <;> decide

theorem fold_eq_hit_iff (a b : Beat) :
    fold a b = hit ↔
      ¬ ((a = complexRest ∨ a = primeRest) ∧ (b = complexRest ∨ b = primeRest)) := by
  cases a <;> cases b <;> decide

theorem fold_comm (a b : Beat) :
    fold a b = fold b a := by
  cases a <;> cases b <;> decide

theorem fold_states (a b : Beat) :
    fold a b = .hit ∨ fold a b = .complexRest := by
  unfold fold
  split <;> simp

end Beat

abbrev Score :=
  ℕ → Beat

def fold (a b : Score) : Score :=
  fun i => Beat.fold (a i) (b i)

theorem rotate_fold (m d : ℕ) (a b : Score) :
    rotate m d (fold a b) = fold (rotate m d a) (rotate m d b) :=
  rfl

def factor (p : ℕ) : Score :=
  fun i => if p ∣ i + 1 then .hit else .complexRest

/--
Fold the upper mask with its rotated copy. The two flanks are two apart.
-/
def dual (p : ℕ) : Score :=
  fold (factor p) (rotate p 2 (factor p))

def step (acc : Score) (p : ℕ) : Score :=
  fold acc (dual p)

def wheel : ℕ → Score
  | 0 => fun _ => .complexRest
  | n + 1 => step (wheel n) (n + 2)

theorem rotated_factor (p d i : ℕ) (hp : 0 < p) (hd : d ≤ i) :
    rotate p d (factor p) i = factor p (i - d) := by
  unfold rotate factor
  rw [sourceIndex_eq p d i hp hd]
  simp only [Nat.dvd_iff_mod_eq_zero, Nat.mod_add_mod]

theorem dual_clear (p t : ℕ) (hp : 2 ≤ p) (ht : 2 ≤ t) :
    dual p t = .complexRest ↔ ¬ p ∣ t + 1 ∧ ¬ p ∣ t - 1 := by
  unfold dual fold
  rw [rotated_factor _ _ _ (by omega) ht, Beat.fold_eq_complexRest_iff]
  simp only [factor, show t - 2 + 1 = t - 1 by omega]
  split <;> split <;> simp_all

theorem dual_states (p t : ℕ) :
    dual p t = .hit ∨ dual p t = .complexRest :=
  Beat.fold_states _ _

theorem wheel_states (n i : ℕ) :
    wheel n i = .hit ∨ wheel n i = .complexRest := by
  cases n with
  | zero => exact Or.inr rfl
  | succ n => exact Beat.fold_states _ _

/-!
## Range, carry and fold checks
-/

example : validRange 1 5 1 = [2,3,4,5] := by
  decide

example : validRange 1 5 2 = [3,4,5] := by
  decide

example : validRange 1 1 2 = [] := by
  decide

example : paddedRange 1 0 2 = [] := by
  decide

example : paddedRange 1 3 1 = [2,3,4] := by
  decide

example : paddedRange 1 3 2 = [3,4,5] := by
  decide

example : padding 2 2 = 0 := by
  decide

example : padding 5 12 = 2 := by
  decide

example : sourceIndex 5 2 0 = 3 ∧ sourceIndex 5 2 1 = 4 := by
  decide

example : align 30 30 = ⟨0, 1, 0⟩ ∧ align 30 29 = ⟨1, 1, 0⟩ := by
  decide

example : (align 30 90).shift = 0 ∧ recover 30 (align 30 90) = 90 := by
  decide

example : scan (dual 2) 1 2 2 = [.complexRest, .hit] := by
  decide

example : ((paddedRange 1 30 2).filter fun q => beatAt (wheel 4) q == .complexRest)
    = [13, 19, 31] := by decide

end BriseSoleil
