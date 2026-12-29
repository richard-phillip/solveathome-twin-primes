import Core.CommonLoss

/-!
# Common loss over every finite family in the first generation

The entire late completed tape and a shared first split at each prime
still miss a lift. A prescribed precision transfer would be stronger.
-/
namespace Core.ShallowLoss

open Core.ForwardPhase Core.SingleScar Core.AngularLimits Core.PulseLoss
open Core.PhaseLock Core.EchoTest Core.CommonLoss Core.ClockSurgery
open Core.PulseControl Core.PostCutControl

theorem twoFits (x : Branch) (n p : ℕ) (hp : Nat.Prime p)
    (same : x.val p = n % p)
    (bin : p=2 → x.val (p^2) = n % (p^2)) :
    ∃ t, loss (ofNat n) p 0 t ∧ loss x p 0 t := by
  let r := p^2*n-n
  have pos := hp.pos
  have hpos : 0 < p^2 := pow_pos pos _
  have row : n+r = p^2*n := by have := Nat.le_mul_of_pos_left n hpos;omega
  have z : n+r ≡ 0 [MOD p^2] := by rw [row]; exact (dvd_mul_right _ _).modEq_zero_nat
  have unit : n+r ≡ p [MOD p] :=
    (z.of_dvd (dvd_pow_self p (by decide : 2 ≠ 0))).trans (dvd_refl p).zero_modEq_nat
  have atX : x.val p+r ≡ p [MOD p] := by
    rw [same]
    exact ((Nat.mod_modEq n p).add_right r).trans unit
  have apart (i : ℕ) :
      ¬ i*p ≡ p [MOD p^2] → ¬ n+(r+i*p) ≡ p [MOD p^2] := by
    intro bad h
    rw [←Nat.add_assoc] at h
    exact bad (((z.add_right (i*p)).trans (by rw [Nat.zero_add])).symm.trans h)
  have zero : ¬ 0 ≡ p [MOD p^2] := by
    intro hs
    have size := Nat.le_of_dvd pos (Nat.modEq_zero_iff_dvd.mp hs.symm)
    rw [pow_two] at size
    exact (lt_mul_of_one_lt_right pos hp.one_lt).not_ge size
  have fromNow : loss (ofNat n) p 0 r := by
    rw [ordinaryLoss _ _ _ _ hp,pow_one]
    exact ⟨unit,fun h => zero (z.symm.trans h)⟩
  by_cases gone : x.val (p^2)+r ≡ p [MOD p^2]
  · have odd : p ≠ 2 := by
      intro eq
      rw [bin eq] at gone
      exact ((ordinaryLoss _ _ _ _ hp).mp fromNow).2
        (((Nat.mod_modEq _ _).add_right r).symm.trans gone)
    have more : 2 < p := by have := hp.two_le;omega
    have avoid : ¬ 2*p ≡ p [MOD p^2] := by
      intro hit
      have div := (Nat.modEq_iff_dvd' (by omega : p ≤ 2*p)).mp hit.symm
      rw [show 2*p-p=p by omega] at div
      exact zero div.zero_modEq_nat
    have law : 2*p ≡ 0 [MOD p] := (dvd_mul_left p 2).modEq_zero_nat
    refine ⟨r+2*p,(ordinaryLoss _ _ _ _ hp).mpr ?_,(exactLoss _ _ _ _ hp).mpr ?_⟩
    · rw [pow_one]
      exact ⟨by rw [←Nat.add_assoc];exact ((law.add_left _).trans (by rw [Nat.add_zero])).trans unit,
        apart 2 avoid⟩
    · rw [pow_one,←Nat.add_assoc,←Nat.add_assoc]
      refine ⟨((law.add_left _).trans (by rw [Nat.add_zero])).trans atX,?_⟩
      intro bad
      have no := Nat.ModEq.add_left_cancel gone (bad.trans (show p ≡ p+0 [MOD p^2] by rw [Nat.add_zero]))
      have paid := Nat.modEq_zero_iff_dvd.mp no
      rw [pow_two] at paid
      exact (Nat.not_le_of_gt more) (Nat.le_of_dvd (by decide)
        ((Nat.mul_dvd_mul_iff_right pos).mp paid))
  · exact ⟨r,fromNow,(exactLoss _ _ _ _ hp).mpr (by rw [pow_one];exact ⟨atX,gone⟩)⟩

theorem shallow (n : ℕ) (old : nonPair n) (x : Branch) (row : markedView x n)
    (S : Finset ℕ) (some : S.Nonempty) (pr : ∀ p ∈ S, Nat.Prime p) (T : ℕ) :
    batch x n S (fun _ => 0) T := by
  apply mergeTurns _ _ _ _ _ some pr
  intro p hp
  have h := pr p hp
  apply twoFits x n p h
  · have read := row p h 1
    rw [pow_one] at read
    rw [read]
    split
    · next d =>
        apply Nat.ModEq.add_right_cancel' 2
        rw [Nat.sub_add_cancel h.two_le]
        exact (dvd_refl p).modEq_zero_nat.trans d.zero_modEq_nat
    · rfl
  · intro eq
    have away : ¬ p ∣ n+2 := by
      intro d
      have div := (Nat.dvd_add_left (show p ∣ 2 by rw [eq])).mp d
      have same := (Nat.dvd_prime_two_le old.2.1 h.two_le).mp div
      have := old.1
      omega
    rw [row p h,if_neg away]

theorem silentCounterexample (B : ℕ) :
    ∃ n > B, nonPair n ∧ ∃ x, compatiblePair x ∧
      (∀ t > 2, hits x t ↔ hits (ofNat n) t) ∧
      (∀ S : Finset ℕ, S.Nonempty → (∀ p ∈ S, Nat.Prime p) →
        ∀ T, batch x n S (fun _ => 0) T) ∧
      ¬ echoes x n ∧ forwardReading x B = 0 := by
  obtain ⟨n,late,hp,_,_⟩ := unaryLaunch B 2 1 (by decide) (by decide) (by decide)
  obtain ⟨x,real,_⟩ := birth n
  obtain ⟨live,word,_,_,zero⟩ := fullTape x n hp real
  refine ⟨n,late,hp,x,live,fun t h => (word t).trans (or_iff_left (by omega)),
    shallow n hp x real,?_,zero B⟩
  intro h
  have eq := (fires _ _ _ live late h).1
  rw [zero] at eq
  exact zero_ne_one eq

end Core.ShallowLoss
