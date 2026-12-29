import Core.PositiveLaunch

/-!
# Failure of every fixed finite positive-only replacement

Here the proposed name is fixed, genuinely prime and physically
upper-dark. The accepting survivor and its one origin are fixed too.
Changing the conductor, even through all powers, does not require a new
answer to any positive test. A negative initial observation can reject it.
-/
namespace Core.FiniteLights

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open Core.InitialContact Core.JointPeriod Core.FixedContact Core.HistoryControl Core.AngularLimits
open Core.ContactEcho Core.SilentOrder Core.EvenSelf Core.JointAlias Core.LaunchCollection
open Core.PositiveLaunch Finset
open scoped Classical
noncomputable section

/-- A lower label is purchased independently of all future conductors. -/
theorem roomFor (S : Finset Branch) (B W : ℕ) :
    ∃ n>B, Nat.Prime n ∧ ¬ Nat.Prime (n+2) ∧
    spare (insert (ofNat n) (insert (ofNat 0) S)) n ∧ ∀ p, Nat.Prime p → p ∣ n+2 → W+2<p := by
  let L := W+2+2*(S.card+2)
  let H := L.factorial
  have ph : 0<H := Nat.factorial_pos _
  have free : (H-1).Coprime H := by
    apply Nat.coprime_of_dvd
    intro p hp l r
    apply hp.not_dvd_one
    simpa [show H-(H-1)=1 by omega] using Nat.dvd_sub r l
  obtain ⟨n,late,hp,dark,name⟩ := deadTranslate B H _ ph free
  have law (p : ℕ) (pr : Nat.Prime p) (d : p ∣ n+2) : L<p := by
    by_contra! early
    have pay := Nat.dvd_factorial pr.pos early
    have first := ((name.add_right 2).dvd_iff pay).mp d
    have extra := Nat.dvd_sub first pay
    rw [show H-1+2-H=1 by omega] at extra
    exact pr.not_dvd_one extra
  refine ⟨n,late,hp,dark,?_,fun _ h d => by have := law _ h d;unfold L at this;omega⟩
  intro p pr d
  have old := card_insert_le (ofNat n) (insert (ofNat 0) S)
  have extra := card_insert_le (ofNat 0) S
  have size := law p pr d
  unfold L at size
  omega

theorem siren {S : Finset Branch} {n p : ℕ} (clear : spare S n) (slot : ofNat n ∈ S)
    (hp : Nat.Prime p) (bill : p∣n+2) : awake (source S n) p := by
  have free := (effect _ _ clear _ slot p hp.pos p hp (dvd_refl _) bill).2
  rw [ofNat_val _ _ hp.pos,Nat.add_assoc] at free
  have top := ((Nat.mod_modEq n p).add_right 2).dvd_iff (dvd_refl p)
  exact unitAlarm _ _ _ hp.pos hp (dvd_refl _) (fun d => free (dvd_add d (top.mpr bill)))

/-- The old input and every prior square from the chosen family can
be retained. Every test uses its own full coherent turn and +2
relative to the single launch y, all the way to completion. -/
theorem falseLamp (S : Finset Branch) (B W : ℕ) :
    ∃ n>B, Nat.Prime n ∧ ¬ Nat.Prime (n+2) ∧ ∃ y : Branch,
      compatiblePair (advance y n) ∧ (∀ b, forwardReading (advance y n) b = 0) ∧
      (∀ p, Nat.Prime p → p≤W+2 → clean y p) ∧ atTwo y ∧
      (∀ z∈S, copies y z) ∧
      (∀ z∈S, compatiblePair z → ∀ M, ∀ _ : NeZero M, 4 ∣ M →
        portRead (turn (head M) (y.val M)) (z.val M)=1) ∧
      (∃ p>W+2, Nat.Prime p ∧ p ∣ n+2 ∧ awake y p) := by
  obtain ⟨n,late,hp,dead,clear,above⟩ := roomFor S B W
  let A := insert (ofNat n) (insert (ofNat 0) S)
  let y := source A n
  have tag : ofNat n∈A := mem_insert_self _ _
  have pair := candidate clear hp tag
  have old (p : ℕ) (prime : Nat.Prime p) (tiny : p≤W+2) : clean y p :=
    intact _ _ _ prime (fun d => tiny.not_gt (above _ prime d))
  have light (z : Branch) (ok : z∈S) : copies y z :=
    ports clear z (mem_insert_of_mem (mem_insert_of_mem ok))
  obtain ⟨p,pr,bill⟩ := Nat.exists_prime_and_dvd (by omega : n+2≠1)
  refine ⟨n,late,hp,dead,y,pair,dark y n dead pair (old 2 Nat.prime_two (by omega)),
    old,?_,light,fun z inc both M _ look => positive (light z inc) both M look,
    p,above p pr bill,pr,bill,siren clear tag pr bill⟩
  apply (through _).mpr
  intro q k hq
  by_cases eq : q=2
  · subst q
    rw [old 2 Nat.prime_two (by omega),Nat.zero_add]
    exact localFlank_of_prime hq Nat.prime_two
  have pos := pow_pos hq.pos (k+1)
  have avoid : ¬q∣2 := fun d => eq ((Nat.dvd_prime_two_le Nat.prime_two hq.two_le).mp d)
  by_cases pay : q∣n+2
  · have zeroIn : ofNat 0 ∈ A := mem_insert_of_mem (mem_insert_self _ _)
    have charged := (effect _ _ clear _ zeroIn _ pos q hq
      (dvd_pow_self _ (by omega : k+1≠0)) pay).2
    rw [ofNat_val _ _ pos,Nat.zero_mod,Nat.add_zero] at charged
    exact Or.inl charged
  rw [show y.val _=0 from intact _ _ _ hq pay _,Nat.zero_add]
  exact Or.inl avoid

end
end Core.FiniteLights
