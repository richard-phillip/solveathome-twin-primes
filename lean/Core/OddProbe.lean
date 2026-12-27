import Core.SectionTorsion

/-!
# One integral line with a paid origin

The archimedean target and the unit pivot are on the very same
rank-one packet. The offset is odd; it supplies nonvanishing even on
the silent deletion. All readings use the first local order on the
protected two-step turn. No firing is assumed to prove primitivity.
-/

namespace Core.OddProbe

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.CarryTurn
open Core.ProtectedSum Core.ForwardPhase Core.CommonMinor Core.PhaseDebt
open Core.SectionTorsion Finset

noncomputable section

def scale (s : ℕ) := (s+1).factorial

def slope (k : ℕ) := 2^(k-5)

def mark (f : Stream) (s k : ℕ) := slope k * bank f s k 1

/-- The two columns are the physical packet (L,N) and a prescribed
odd-offset column (2h,2m+1) with h a dyadic unit away from 2. -/
def gap (f : Stream) (s k m : ℕ) : ℤ :=
  ((2:ℤ)*m+1)*(scale s : ℤ) - 2*(mark f s k : ℤ)

private lemma odd_box (f : Stream) (s k : ℕ) :
    ∃ H : ℕ, Odd H ∧ scale s ∣ H * bank f s k 1 := by
  let H := ∏ i ∈ range s, (2*i+1)
  have odd : Odd H := by
    unfold H
    clear H
    induction s with
    | zero => exact ⟨0,by simp⟩
    | succ n ih =>
      rw [prod_range_succ]
      exact ih.mul ⟨n,rfl⟩
  refine ⟨H,odd,?_⟩
  let w : ℕ → ℕ := fun n ↦ 24*weight k 1 n
  have replay : ∀ i ≤ 2, i+2 ∣ (H*w i) * charge f i := by
    intro i small
    have pay : i+2 ∣ 24 := by interval_cases i <;> decide
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (dvd_mul_of_dvd_left pay _) _) _
  have agree : H * bank f s k 1 = test f s (fun i ↦ H*w i) := by
    unfold bank test w
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl (fun i _ ↦ by ring)
  rw [agree,scale,(scalar f s _ replay)]
  intro n within late live
  have p : Nat.Prime (n+2) := by
    have on := (physical f n late).mp live
    by_contra off
    simp [speaker,off] at on
  obtain ⟨i,oddRow⟩ := p.odd_of_ne_two (by omega)
  have included : i ∈ range s := mem_range.mpr (by omega)
  apply dvd_mul_of_dvd_left
  have term := Finset.dvd_prod_of_mem (fun j ↦ 2*j+1) included
  exact (show n+2 = 2*i+1 by omega) ▸ term

/-- No hypothesis on a single mixed entry. The same odd line has
nonzero determinant on the live word and the stationary dark word. -/
theorem always_nonzero (f : Stream) (s k m : ℕ) :
    gap f s k m ≠ 0 := by
  obtain ⟨H,odd,gate⟩ := odd_box f s k
  have choose : scale s ∣ H * mark f s k := by
    rw [mark,mul_left_comm]
    exact dvd_mul_of_dvd_right gate _
  obtain ⟨g,cut⟩ := choose
  intro flat
  have same : (2*m+1)*scale s = 2*mark f s k := by
    unfold gap at flat
    exact_mod_cast (sub_eq_zero.mp flat)
  have eq : scale s * ((2*m+1)*H) = scale s * (2*g) := by
    calc
      _ = H *((2*m+1)*scale s) := by ring
      _ = scale s * (2*g) := by rw [same,mul_left_comm,cut];ring
  have fixed := Nat.eq_of_mul_eq_mul_left (Nat.factorial_pos (s+1)) eq
  obtain ⟨h,rewriteH⟩ := odd
  rw [rewriteH] at fixed
  ring_nf at fixed
  omega

/-- A sufficient signed height comparison, evaluated on the unary
bank and two integers. Neither absolute replay nor separate phase
estimates occur in this comparison. -/
def short (f : Stream) (s k m : ℕ) : Prop :=
  2*(gap f s k m).natAbs ≤ scale s

theorem long_if_clear (f : Stream) (s k m : ℕ) (paid : scale s ∣ bank f s k 1) :
    scale s ≤ (gap f s k m).natAbs := by
  have nonzero := always_nonzero f s k m
  have absPos : 0 < (gap f s k m).natAbs := Int.natAbs_pos.mpr nonzero
  apply Nat.le_of_dvd absPos
  obtain ⟨t,shape⟩ := paid
  have divides : (scale s : ℤ) ∣ gap f s k m := by
    unfold gap mark
    rw [shape,Nat.cast_mul,Nat.cast_mul]
    exact dvd_sub (dvd_mul_left _ _) (dvd_mul_of_dvd_right
      (dvd_mul_of_dvd_right (dvd_mul_right _ _) _) _)
  exact_mod_cast Int.natAbs_dvd_natAbs.mpr divides

theorem silent_long (s k m : ℕ) (deep : 0 < k) :
    scale s ≤ (gap shadow s k m).natAbs :=
  long_if_clear shadow s k m (silent_bank s k 1 deep)

theorem window (f : Stream) (s k m : ℕ) :
    short f s k m ↔ (4*m+1)*scale s ≤ 4 * mark f s k ∧
      4*mark f s k ≤ (4*m+3)*scale s := by
  unfold short gap
  simp only [add_mul,one_mul,mul_assoc]
  omega

def squeezed (f : Stream) : Prop :=
  ∀ K : ℕ, ∃ k d m : ℕ, K < k ∧ 5 ≤ k ∧ short f (2^d) k m

/-- A single strict height saving on a cofinal set of clocks would
suffice. It can arrive arbitrarily late. This is the unproved input. -/
theorem escape_of_height (law : squeezed speaker) :
    ∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
      out speaker (2^k) j = 4 ∧ detector speaker (2^k) j = 4 := by
  change awake speaker
  rw [awake,one_future_port,survives]
  intro B
  obtain ⟨k,d,m,high,base,small⟩ := law (B+2)
  have wide := Nat.lt_two_pow_self (n:=k)
  have mixed : ¬scale (2^d) ∣ bank speaker (2^d) k 1 := by
    intro div
    have bound := long_if_clear _ _ _ m div
    have pos : 0 < scale (2^d) := Nat.factorial_pos _
    unfold short at small
    omega
  obtain ⟨n,past,_,response⟩ := no_replay speaker B (2^d) k 1
    (by omega) (by omega) mixed
  exact ⟨n,past,response⟩

theorem silent_rejects : ¬squeezed shadow := by
  intro law
  obtain ⟨k,d,m,pos,_,small⟩ := law 0
  have high := silent_long (2^d) k m pos
  have lo : 0 < scale (2^d) := Nat.factorial_pos _
  unfold short at small
  omega

/-- Witness that the strict inequality has its own content on a
specified packet. The lit bank of width 64 misses the chosen half arc.
The normalization uses the guards and the guarded ordinal. -/
theorem actual_control :
    ¬ scale 64 ∣ bank speaker 64 5 1 ∧
    4 * mark speaker 64 5 < (4 * (mark speaker 64 5 / scale 64) + 1) * scale 64 := by
  decide +kernel

theorem no_window_at_packet : ¬ ∃ m, short speaker 64 5 m := by
  rintro ⟨m,receipt⟩
  obtain ⟨left,right⟩ := (window _ _ _ _).mp receipt
  let t := mark speaker 64 5 / scale 64
  have small : 4 * mark speaker 64 5 < (4*t+1)*scale 64 := actual_control.2
  have tall : (4*t)*scale 64 ≤ 4 * mark speaker 64 5 := by
    rw [mul_assoc]; exact Nat.mul_le_mul_left 4 (Nat.div_mul_le_self _ _)
  rcases lt_or_ge m t with early|after
  · have pos : 0 < scale 64 := Nat.factorial_pos _
    have strict := Nat.mul_lt_mul_of_pos_right (by omega : 4*m+3 < 4*t) pos
    omega
  · have := Nat.mul_le_mul_right (scale 64) (by omega : 4*t+1 ≤ 4*m+1)
    omega

end
end Core.OddProbe
