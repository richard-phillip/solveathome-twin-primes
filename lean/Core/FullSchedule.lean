import Core.StoredInput

/-!
# All mandatory deletions, and only those

Start with any proposal of lower releases. Install every ordinary
prime release still free to be transmitted. The same completed word
supplies the launch mark and its internal two-turn translation.
-/
namespace Core.FullSchedule

open Core.ForwardPhase Core.EarlierSelf Core.SourceTime Core.SourceWord
open Core.StoredInput Core.SingleScar Core.AngularLimits

def freeAt (A : ℕ → Prop) (p : ℕ) : Prop :=
  ∀ m ≥ 2, A m → ¬ p ∣ m

def fill (A : ℕ → Prop) (s : ℕ) : Prop :=
  A s ∨ Nat.Prime s ∧ freeAt A s

theorem allowed (A : ℕ → Prop) (paid : disjointMarks A) :
    disjointMarks (fill A) := by
  intro r hr u s hs v p hp l d
  rcases u with a|⟨pr,no⟩ <;> rcases v with b|⟨ps,off⟩
  · exact paid _ hr a _ hs b _ hp l d
  · have same := (Nat.dvd_prime_two_le ps hp.two_le).mp d
    exact False.elim (off _ hr a (same ▸ l))
  · have same := (Nat.dvd_prime_two_le pr hp.two_le).mp l
    exact False.elim (no _ hs b (same ▸ d))
  · exact ((Nat.dvd_prime_two_le pr hp.two_le).mp l).symm.trans
      ((Nat.dvd_prime_two_le ps hp.two_le).mp d)

/-- The true cost of a schedule is indexed by the displaced unary
prime labels. Every one is compulsory and the set suffices. -/
theorem kept (A : ℕ → Prop) (p : ℕ) (hp : Nat.Prime p) (paid : disjointMarks A) :
    fill A p ↔ ∀ m ≥ 2, A m → p ∣ m → p=m := by
  constructor
  · rintro (prim|⟨_,old⟩) m h on pay
    · exact paid _ hp.two_le prim _ h on _ hp (dvd_refl _) pay
    · exact False.elim (old m h on pay)
  · intro forced
    by_cases now : A p
    · exact Or.inl now
    · exact Or.inr ⟨hp,fun m h lit pay => now ((forced _ h lit pay).symm ▸ lit)⟩

theorem installedWord (A : ℕ → Prop) (paid : disjointMarks A) :
    aligned (source (fill A)) ∧ writes (source (fill A)) (fill A) ∧
    ∀ p, Nat.Prime p →
      (hits (source (fill A)) p ↔ ∀ m ≥ 2, A m → p ∣ m → p=m) :=
  ⟨zeroDigit _,wordLaw _ (allowed _ paid),fun p hp =>
    (wordLaw _ (allowed _ paid) p hp.two_le).trans (kept _ p hp paid)⟩

theorem oldClocks (A : ℕ → Prop) (paid : disjointMarks A) (H : ℕ)
    (protect : ∀ p, Nat.Prime p → p ∣ H → ∀ m ≥ 2, A m → p ∣ m → p=m) :
    remembers (source (fill A)) H := by
  have marks := installedWord _ paid
  exact (memory _ marks.1 H).mpr fun p hp d => (marks.2.2 _ hp).mpr (protect _ hp d)

theorem newComposite (A : ℕ → Prop) (paid : disjointMarks A)
    (s : ℕ) (start : 2 ≤ s) (light : A s) (fake : ¬ Nat.Prime s) :
    ∀ n B, forwardReading (advance (source (fill A)) n) B = 0 := by
  obtain ⟨p,hp,d⟩ := Nat.exists_prime_and_dvd (by omega : s ≠ 1)
  have pass := installedWord _ paid
  apply darkOrbit _ pass.1 p hp
  intro old
  exact fake (((pass.2.2 p hp).mp old _ start light d) ▸ hp)

theorem completedLaunch (A : ℕ → Prop) (paid : disjointMarks A) (n : ℕ) (start : 2 ≤ n) :
    compatiblePair (advance (source (fill A)) n) ↔ fill A n ∧ fill A (n+2) :=
  internalTurn _ (allowed _ paid) n start

end Core.FullSchedule
