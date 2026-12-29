import Core.FreshLaunch
import Mathlib.Data.Nat.Pairing

/-!
# Book all future lower turns at once

The growing modulus records the disjointness of labels and the old
chart H. Each requested angle is used on its own common physical row.
-/
namespace Core.AngularBook

open Core.FreshLaunch Core.PostCutControl Core.PulseControl
open Core.SourceWord Core.FullSchedule

def ask (i : ℕ) : ℕ × ℕ × ℕ :=
  ((Nat.unpair i).1, Nat.unpair (Nat.unpair i).2)

theorem covers (M a T : ℕ) : ∃ i, ask i = (M,a,T) := by
  exact ⟨Nat.pair M (Nat.pair a T),by simp [ask,Nat.unpair_pair]⟩

noncomputable section
open scoped Classical

def wheel (H : ℕ) (live : 0 < H) : ℕ → {L : ℕ // 0 < L}
  | 0 => ⟨H,live⟩
  | i+1 =>
    let prev := wheel H live i
    let n := (nextLabel prev.val prev.property (ask i)).choose
    have hn : 0 < n := (Nat.zero_le _).trans_lt
      (nextLabel prev.val prev.property (ask i)).choose_spec.1
    ⟨prev.val*(n*(n+2)),Nat.mul_pos prev.property (Nat.mul_pos hn (by omega))⟩

variable {H : ℕ} (live : 0 < H)

def launch (i : ℕ) : ℕ :=
  (nextLabel (wheel H live i).val (wheel H live i).property (ask i)).choose

theorem terms (i : ℕ) :
    (ask i).2.2 < launch live i ∧ nonPair (launch live i) ∧
    (launch live i).Coprime (wheel H live i).val ∧
    (launch live i+2).Coprime (wheel H live i).val ∧
    (admissible (ask i).1 (ask i).2.1 → launch live i ≡ (ask i).2.1 [MOD (ask i).1]) :=
  (nextLabel (wheel H live i).val (wheel H live i).property (ask i)).choose_spec

theorem factor (i : ℕ) :
    (wheel H live (i+1)).val = (wheel H live i).val*(launch live i*(launch live i+2)) := by
  rw [wheel];rfl

theorem nested {i j : ℕ} (le : i ≤ j) : (wheel H live i).val ∣ (wheel H live j).val := by
  induction j,le using Nat.le_induction with
  | base => exact dvd_refl _
  | succ j _ ih =>
    rw [factor]
    exact dvd_mul_of_dvd_left ih _

theorem keeps (i : ℕ) : H ∣ (wheel H live i).val := by
  simpa only [wheel] using nested live (Nat.zero_le i)

theorem priorPair {i j : ℕ} (lt : i < j) :
    launch live i * (launch live i+2) ∣ (wheel H live j).val := by
  apply dvd_trans _ (nested live (show i+1 ≤ j from lt))
  rw [factor]
  exact dvd_mul_left _ _

theorem separate {i j : ℕ} (lt : i < j) :
    (launch live i*(launch live i+2)).Coprime (launch live j*(launch live j+2)) := by
  have useJ := (terms live j).2.2
  exact ((Nat.coprime_mul_iff_left.mpr ⟨useJ.1,useJ.2.1⟩).of_dvd_right (priorPair live lt)).symm

theorem away {i j p : ℕ} (diff : i ≠ j) (hp : Nat.Prime p)
    (d : p ∣ launch live i*(launch live i+2)) (e : p ∣ launch live j*(launch live j+2)) :
    False := by
  have separateRows :
      (launch live i*(launch live i+2)).Coprime (launch live j*(launch live j+2)) := by
    rcases lt_or_gt_of_ne diff with l|r
    · exact separate live l
    · exact (separate live r).symm
  exact hp.not_dvd_one (by simpa only [separateRows] using Nat.dvd_gcd d e)

def required (s : ℕ) : Prop := ∃ i, s = launch live i + 2

theorem disjoint : disjointMarks (required live) := by
  rintro r _ ⟨i,rfl⟩ s _ ⟨j,rfl⟩ p hp l d
  by_cases same : i=j
  · rw [same]
  · exact False.elim (away live same hp (dvd_mul_of_dvd_right l _) (dvd_mul_of_dvd_right d _))

theorem trueLower (i : ℕ) : fill (required live) (launch live i) := by
  have ok := (terms live i).2.1
  refine Or.inr ⟨ok.2.1,?_⟩
  rintro m _ ⟨j,rfl⟩ shared
  by_cases same : i=j
  · subst j
    have h := Nat.le_of_dvd (by decide : 0<2)
      ((Nat.dvd_add_right (dvd_refl _)).mp shared)
    have := ok.1
    omega
  · exact away live same ok.2.1 (dvd_mul_right _ _) (dvd_mul_of_dvd_right shared _)

theorem oldPrime (p : ℕ) (hp : Nat.Prime p) (owned : p ∣ H)
    (m : ℕ) (_ : 2 ≤ m) (on : required live m) (paid : p ∣ m) : p=m := by
  obtain ⟨i,rfl⟩ := on
  have unit := (terms live i).2.2.2.1.of_dvd_right (keeps live i)
  exact False.elim (hp.not_dvd_one (by simpa only [unit] using Nat.dvd_gcd paid owned))

theorem scheduled (M u T : ℕ) (ok : admissible M u) :
    ∃ n > T, nonPair n ∧ n ≡ u [MOD M] ∧ fill (required live) n ∧ required live (n+2) := by
  obtain ⟨i,tag⟩ := covers M u T
  have h := terms live i
  rw [tag] at h
  exact ⟨launch live i,h.1,h.2.1,h.2.2.2.2 ok,trueLower live i,⟨i,rfl⟩⟩

end
end Core.AngularBook
