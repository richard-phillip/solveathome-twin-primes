import Core.WholeSource

/-!
# Exact words on origins with zero first digits

At absolute source times s≥2 the completed word is characterized by
a pairwise coprimality condition. This includes infinite words and
applies at every preassigned launch, on a single branch chosen once.
-/
namespace Core.SourceWord

open Core.ForwardPhase Core.SingleScar Core.MixedClock Core.HistoryControl
open Core.EarlierSelf Core.WholeSource Core.SourceTime Core.PulseLoss
open Core.PrimePowerSubdivision

def aligned (y : Branch) : Prop := ∀ p, Nat.Prime p → y.val p = 0

def writes (y : Branch) (w : ℕ → Prop) : Prop := ∀ s ≥ 2, hits y s ↔ w s

/-- Each ordinary prime belongs to at most one active positive label. -/
def disjointMarks (w : ℕ → Prop) : Prop :=
  ∀ r ≥ 2, w r → ∀ s ≥ 2, w s → ∀ p, Nat.Prime p → p ∣ r → p ∣ s → r=s

theorem necessary (y : Branch) (row : aligned y) (w : ℕ → Prop) (word : writes y w) :
    disjointMarks w := by
  intro r hr lit s hs on p hp d e
  exact onlyOne y p r s hp (by rw [row _ hp,Nat.zero_add]; exact d)
    (by rw [row _ hp,Nat.zero_add];exact e) ((word _ hr).mpr lit) ((word _ hs).mpr on)

noncomputable section
open scoped Classical

def claims (w : ℕ → Prop) (p : ℕ) := ∃ s ≥ 2, w s ∧ p ∣ s

/-- A free component can spend its value at zero, outside the domain. -/
def due (w : ℕ → Prop) (p : ℕ) : ℕ :=
  if h : claims w p then h.choose else 0

theorem owns (w : ℕ → Prop) (good : disjointMarks w) (p s : ℕ)
    (size : 2 ≤ s) (on : w s) (hp : Nat.Prime p) (d : p ∣ s) :
    due w p = s := by
  have h : claims w p := ⟨s,size,on,d⟩
  rw [due,dif_pos h]
  obtain ⟨ok,pays,step⟩ := h.choose_spec
  exact good _ ok pays s size on p hp step d

theorem inClass (w : ℕ → Prop) (p : ℕ) : p ∣ due w p := by
  unfold due
  split
  · next h => exact h.choose_spec.2.2
  · exact dvd_zero p

/-- Compute the entire schedule once. Positive times use only forward
translation on this origin. -/
def component (w : ℕ → Prop) (p : ℕ) := origin (ofNat p) (due w p)

def source (w : ℕ → Prop) := assemble (component w)

theorem docket (w : ℕ → Prop) (p j : ℕ) (hp : Nat.Prime p) :
    (source w).val (p^j)+due w p ≡ p [MOD p^j] := by
  rw [source,installed _ _ hp,component]
  have h := moved (ofNat p) (due w p) _ (pow_pos hp.pos j)
  rw [ofNat_val _ _ (pow_pos hp.pos _)] at h
  exact h.trans (Nat.mod_modEq p _)

theorem zeroDigit (w : ℕ → Prop) : aligned (source w) := by
  intro p hp
  have h := docket w p 1 hp
  rw [pow_one] at h
  have left : p ∣ (source w).val p + due w p :=
    (h.dvd_iff (dvd_refl p)).mpr (dvd_refl p)
  have clean := (Nat.dvd_add_left (inClass w p)).mp left
  exact Nat.eq_zero_of_dvd_of_lt clean ((source w).lt p hp.pos)

theorem issued (w : ℕ → Prop) (good : disjointMarks w) (s : ℕ)
    (size : 2 ≤ s) (lit : w s) : hits (source w) s := by
  intro p k hp
  by_cases div : p ∣ s
  · exact Or.inr (by simpa only [owns w good p s size lit hp div] using docket w p (k+1) hp)
  · have row := (source w).reduce p _ hp.pos (pow_pos hp.pos (k+1))
      (dvd_pow_self p (by omega : k+1 ≠ 0))
    rw [zeroDigit _ _ hp] at row
    exact Or.inl fun pay => div ((Nat.dvd_add_right (Nat.dvd_of_mod_eq_zero row)).mp pay)

theorem redeemed (w : ℕ → Prop) (s : ℕ) (_size : 2 ≤ s) (light : hits (source w) s)
    (p : ℕ) (hp : Nat.Prime p) (pay : p ∣ s) : s = due w p := by
  let k := s+due w p
  have high := Nat.lt_pow_self (n:=k+1) hp.one_lt
  have contact : p ∣ (source w).val p+s := by rw [zeroDigit _ _ hp,Nat.zero_add];exact pay
  have mark := readSelf _ hp contact light k
  have eq := Nat.ModEq.add_left_cancel' _ (mark.trans (docket w p (k+1) hp).symm)
  unfold Nat.ModEq at eq
  rwa [Nat.mod_eq_of_lt (by omega : s < p^(k+1)),
    Nat.mod_eq_of_lt (by omega : due w p < p^(k+1))] at eq

theorem wordLaw (w : ℕ → Prop) (good : disjointMarks w) : writes (source w) w := by
  intro s size
  refine ⟨?_,issued w good s size⟩
  intro light
  obtain ⟨p,hp,pay⟩ := Nat.exists_prime_and_dvd (by omega : s ≠ 1)
  have eq := redeemed w s size light p hp pay
  rw [eq,due]
  split
  · next h => exact h.choose_spec.2.1
  · simp only [due,dif_neg ‹¬ claims w p›] at eq
    omega

theorem exactWord (w : ℕ → Prop) :
    (∃ y, aligned y ∧ writes y w) ↔ disjointMarks w := by
  constructor
  · rintro ⟨y,h,row⟩
    exact necessary _ h _ row
  · exact fun good => ⟨source w,zeroDigit w,wordLaw _ good⟩

theorem byUnaryTail (w : ℕ → Prop) (N : ℕ) (_unit : 1 ≤ N)
    (late : ∀ s > N, Nat.Prime s → ¬ Nat.Prime (s+2) → w s) :
    (∃ y, writes y w) ↔ disjointMarks w := by
  constructor
  · rintro ⟨y,read⟩
    have st : tailOn y N := fun s gt h off => (read _ h.two_le).mpr (late s gt h off)
    exact necessary _ (fun p hp => catchesUnit _ _ _ hp st) _ read
  · intro good
    exact ⟨source w,wordLaw _ good⟩

theorem internalTurn (w : ℕ → Prop) (good : disjointMarks w) (n : ℕ) (start : 2 ≤ n) :
    compatiblePair (advance (source w) n) ↔ w n ∧ w (n+2) := by
  rw [offsetPair,wordLaw w good n start,wordLaw w good (n+2) (by omega)]

end
end Core.SourceWord
