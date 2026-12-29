import Core.SourceWord

/-!
# Calibrated storage on an old clock

On an aligned origin, transmitting the prime labels of one chart is
equivalent to agreement of that origin with the ordinary one on all
powers of the chart, at all common turns, with both carries.
-/
namespace Core.StoredInput

open Core.ForwardPhase Core.SingleScar Core.EarlierSelf Core.HistoryControl
open Core.SourceTime Core.WholeSource Core.SourceWord Core.PulseLoss
open Core.PrimeShadow Core.PhaseLock Core.EchoTest Core.AngularLimits

def remembers (y : Branch) (H : ℕ) : Prop :=
  ∀ j M : ℕ, 0 < M → M ∣ H^j → agree y (ofNat 0) M

theorem retains (y : Branch) (fixed : aligned y) (p : ℕ) (hp : Nat.Prime p) :
    hits y p ↔ clean y p := by
  constructor
  · intro on
    rintro (_|j)
    · rw [pow_zero]; exact Nat.lt_one_iff.mp (y.lt 1 (by decide))
    have touch : p ∣ y.val p+p := by rw [fixed _ hp,Nat.zero_add]
    have h := Nat.ModEq.add_right_cancel' p ((readSelf y hp touch on j).trans
      (show p ≡ 0+p [MOD p^(j+1)] by rw [Nat.zero_add]))
    exact (Nat.mod_eq_of_lt (y.lt _ (pow_pos hp.pos _))).symm.trans (Eq.trans h (Nat.zero_mod _))
  · intro free q k hq
    by_cases same : q=p
    · subst q;rw [free]; exact Or.inr (by rw [Nat.zero_add])
    have row := y.reduce q _ hq.pos (pow_pos hq.pos (k+1))
      (dvd_pow_self q (by omega : k+1 ≠ 0))
    rw [fixed q hq] at row
    exact Or.inl (fun d => same ((Nat.dvd_prime_two_le hp hq.two_le).mp
      ((Nat.dvd_add_right (Nat.dvd_of_mod_eq_zero row)).mp d)))

theorem memory (y : Branch) (fixed : aligned y) (H : ℕ) :
    remembers y H ↔ ∀ p, Nat.Prime p → p ∣ H → hits y p := by
  constructor
  · intro same p hp div
    apply (retains _ fixed _ hp).mpr
    intro j
    have hit := (same j (p^j) (pow_pos hp.pos _) (pow_dvd_pow_of_dvd div _)).1
    rw [hit,ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]
  · intro old k M pos d
    apply exactTape
    apply fromPowers _ _ M pos
    intro p hp div j
    have owed := hp.dvd_of_dvd_pow (div.trans d)
    rw [(retains y fixed p hp).mp (old _ hp owed) j,ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]

theorem onChart (w : ℕ → Prop) (H : ℕ) :
    (∃ y, aligned y ∧ writes y w ∧ remembers y H) ↔
      disjointMarks w ∧ ∀ p, Nat.Prime p → p ∣ H → w p := by
  constructor
  · rintro ⟨y,fixed,read,same⟩
    exact ⟨necessary _ fixed _ read,fun p hp d => (read _ hp.two_le).mp
      ((memory _ fixed H).mp same p hp d)⟩
  · rintro ⟨good,old⟩
    exact ⟨source w,zeroDigit w,wordLaw _ good,
      (memory _ (zeroDigit w) H).mpr fun p hp d => (wordLaw _ good _ hp.two_le).mpr (old p hp d)⟩

/-- A real translated address on an aligned source occurs exactly for
the ordinary origin. This includes all nonnegative addresses. -/
theorem address (y : Branch) (fixed : aligned y) (n m : ℕ)
    (atM : physical (advance y n) m) : m=n ∧ physical y 0 := by
  have agreeP (p : ℕ) (hp : Nat.Prime p) : n ≡ m [MOD p] := by
    have a := atM p hp.pos
    change (if p=0 then 0 else (y.val p+n)%p) = m%p at a
    rwa [if_neg hp.pos.ne',fixed p hp,Nat.zero_add] at a
  obtain ⟨p,high,hp⟩ := Nat.exists_infinite_primes (m+n+1)
  have nm := agreeP p hp
  unfold Nat.ModEq at nm
  rw [Nat.mod_eq_of_lt (by omega : n < p),Nat.mod_eq_of_lt (by omega : m < p)] at nm
  subst m
  refine ⟨rfl,?_⟩
  intro M pos
  have e := atM M pos
  change (if M=0 then 0 else (y.val M+n)%M)=n%M at e
  rw [if_neg pos.ne'] at e
  have h := Nat.ModEq.add_right_cancel' n (show y.val M+n ≡ 0+n [MOD M] by rw [Nat.zero_add];exact e)
  exact (Nat.mod_eq_of_lt (y.lt M pos)).symm.trans h

theorem pure (y : Branch) (fixed : aligned y) :
    physical y 0 ↔ ∀ p, Nat.Prime p → hits y p := by
  constructor
  · intro h p hp
    exact (retains _ fixed _ hp).mpr fun j => (h _ (pow_pos hp.pos _)).trans (Nat.zero_mod _)
  · intro pass
    refine allClocks _ _ ?_
    intro p hp j
    rw [(retains _ fixed p hp).mp (pass _ hp) j,Nat.zero_mod]

theorem darkOrbit (y : Branch) (fixed : aligned y) (p : ℕ) (hp : Nat.Prime p)
    (gone : ¬ hits y p) (n B : ℕ) :
    forwardReading (advance y n) B = 0 := by
  apply (bothOrders _ _).2.1.mpr
  intro fire
  obtain ⟨m,_,atM⟩ := (forward_iff _ B).mp fire
  exact gone ((pure _ fixed).mp (address y fixed n m atM).2 _ hp)

end Core.StoredInput
