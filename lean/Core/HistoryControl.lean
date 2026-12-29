import Core.EarlierSelf

/-!
# Exactly which historical marks the splice loses

The inverse registration is computed once on the whole branch. It
uses the involution of the same oriented input. It is applied to
neither arm in isolation.
-/
namespace Core.HistoryControl

open Core.ForwardPhase Core.SingleScar Core.SourceTime Core.EarlierSelf
open Core.ClockSurgery Core.PulseControl Core.PostCutControl Core.Midpoint
open Core.PhaseLock Core.AngularLimits Core.EchoTest Core.PrimeShadow

def origin (x : Branch) (n : ℕ) : Branch :=
  reverse (advance (reverse x) n)

theorem arrives (x : Branch) (n : ℕ) : advance (origin x n) n = x :=
  (undoTurn (reverse x) n).trans (reverseTwice x)

theorem moved (x : Branch) (n M : ℕ) (pos : 0 < M) :
    (origin x n).val M+n ≡ x.val M [MOD M] := by
  have h : (origin x n).val M + n ≡ (advance (origin x n) n).val M [MOD M] := by
    change _ ≡ (if M=0 then 0 else ((origin x n).val M+n)%M) [MOD M]
    rw [if_neg pos.ne']
    exact (Nat.mod_modEq _ _).symm
  rw [arrives] at h
  exact h

theorem timeShift (y : Branch) (n t : ℕ) : hits (advance y n) t ↔ hits y (n+t) := by
  unfold hits
  refine forall_congr' fun p => forall_congr' fun k => imp_congr_right fun hp => ?_
  let Q := p^(k+1)
  have angle : (advance y n).val Q ≡ y.val Q+n [MOD Q] := by
    change (if Q = 0 then 0 else (y.val Q+n)%Q) ≡ _ [MOD Q]
    rw [if_neg (pow_pos hp.pos _).ne']
    exact Nat.mod_modEq _ _
  have row := angle.add_right t
  rw [Nat.add_assoc] at row
  unfold Core.PrimePowerSubdivision.localFlank
  rw [row.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))]
  exact or_congr_right ⟨row.symm.trans,row.trans⟩

theorem lateTape (x : Branch) (n : ℕ) (hp : nonPair n) (mark : markedView x n) :
    transmit (origin x n) (n+2) := by
  intro s late prime
  obtain ⟨t,rfl⟩ := Nat.exists_eq_add_of_le (by omega : n ≤ s)
  rw [←timeShift,arrives,(tapeIdentity x n hp.1 hp.2.1 hp.2.2 mark).2.1]
  exact Or.inl prime

theorem safeChart (x : Branch) (n M : ℕ) (pos : 0 < M)
    (same : x.val M = n % M) : agree (origin x n) (ofNat 0) M := by
  have a := moved x n M pos
  rw [same] at a
  have z : (origin x n).val M ≡ 0 [MOD M] :=
    Nat.ModEq.add_right_cancel' n
      ((a.trans (Nat.mod_modEq n M)).trans (by rw [Nat.zero_add]))
  apply exactTape
  rw [ofNat_val _ _ pos]
  exact (Nat.mod_eq_of_lt ((origin x n).lt _ pos)).symm.trans z

/-- Universal obstruction: every calibrated survivor must pay every
earlier proper prime divisor of the turned composite. This is sharp. -/
theorem exactMissing (x : Branch) (n p : ℕ) (hp : nonPair n) (mark : markedView x n)
    (prime : Nat.Prime p) :
    hits (origin x n) p ↔ ¬ p ∣ n+2 := by
  have pass := lateTape _ _ hp mark
  have tail : tailOn (origin x n) (n+2) := fun s h q _ => pass _ h q
  constructor
  · intro on touch
    have older := Nat.le_of_dvd (by omega : n+2 > 0) touch
    have proper : p < n+2 := lt_of_le_of_ne older fun e => hp.2.2 (e ▸ prime)
    have lit := ((tapeIdentity _ _ hp.1 hp.2.1 hp.2.2 mark).2.1 2).mpr (Or.inr rfl)
    rw [←arrives x n,timeShift] at lit
    exact pastLoss _ _ _ _ tail prime touch proper lit on
  · intro avoid
    apply (ordinaryAt _ _ _ prime tail).mpr
    intro j
    apply (safeChart _ _ _ (pow_pos prime.pos j) (by rw [mark _ prime j,if_neg avoid])).1.trans
    simp [ofNat_val _ _ (pow_pos prime.pos _)]

/-- This realizes precisely the compulsory earlier deletions. -/
theorem word (x : Branch) (n s : ℕ) (hp : nonPair n) (tag : markedView x n) (two : 2 ≤ s) :
    hits (origin x n) s ↔ (Nat.Prime s ∧ ¬ s ∣ n+2) ∨ s=n+2 := by
  have tail : tailOn (origin x n) (n+2) :=
    fun p large h _ => lateTape _ _ hp tag p large h
  have upper := ((tapeIdentity _ _ hp.1 hp.2.1 hp.2.2 tag).2.1 2).mpr (Or.inr rfl)
  rw [←arrives x n,timeShift] at upper
  constructor
  · intro source
    obtain ⟨p,hpr,dvd⟩ := Nat.exists_prime_and_dvd (by omega : s ≠ 1)
    by_cases eq : p=s
    · subst p
      exact Or.inl ⟨hpr,(exactMissing _ _ _ hp tag hpr).mp source⟩
    have range := Nat.le_of_dvd (by omega : 0<s) dvd
    have loss := pastLoss _ _ _ _ tail hpr dvd (by omega) source
    have pay : p ∣ n+2 := of_not_not fun h => loss ((exactMissing _ _ _ hp tag hpr).mpr h)
    have init := catchesUnit _ _ _ hpr tail
    exact Or.inr (onlyOne _ _ _ _ hpr (by rw [init,Nat.zero_add];exact dvd)
      (by rw [init,Nat.zero_add];exact pay) source upper)
  · rintro (⟨h,ok⟩|rfl)
    · exact (exactMissing _ _ _ hp tag h).mpr ok
    · exact upper

theorem hiddenWindow (B W : ℕ) :
    ∃ n > B, nonPair n ∧ ∃ y, compatiblePair (advance y n) ∧
      (∀ s ≥ 2, s ≤ W ∨ n ≤ s+W → (hits y s ↔ Nat.Prime s ∨ s=n+2)) ∧
      (∀ p, Nat.Prime p → (hits y p ↔ ¬ p ∣ n+2)) ∧
      (∀ k M, 0<M → M ∣ (W+2).factorial^k → agree y (ofNat 0) M) ∧
      (∀ b, forwardReading (advance y n) b = 0) := by
  let H := (W+2).factorial
  have big : 0 < H := Nat.factorial_pos _
  have low : (H-1).Coprime H := by
    apply Nat.coprime_of_dvd
    intro p hp d e
    apply hp.not_dvd_one
    simpa [Nat.sub_sub_self big] using Nat.dvd_sub e d
  have high : (H-1+2).Coprime H := by
    apply Nat.coprime_of_dvd
    intro p hp d e
    apply hp.not_dvd_one
    have tag := Nat.dvd_sub d e
    rwa [show H-1+2-H=1 by omega] at tag
  obtain ⟨n,late,hp,_,free⟩ := unaryLaunch (B+W+W+5) H (H-1) big low high
  obtain ⟨x,tag,chart⟩ := birth n
  obtain ⟨live,_,_,_,dark⟩ := fullTape x n hp tag
  have ok (p) (pr : Nat.Prime p) (edge : p≤W ∨ n≤p+W) : ¬ p ∣ n+2 := by
    intro pay
    by_cases early : p ≤ W
    · have also : p ∣ H := Nat.dvd_factorial pr.pos (by omega)
      exact pr.not_dvd_one (Nat.dvd_gcd pay also |>.trans (by rw [free]))
    · have small : p < n+2 := lt_of_le_of_ne (Nat.le_of_dvd (by omega : 0<n+2) pay)
        (fun eq => hp.2.2 (eq ▸ pr))
      obtain ⟨d,paid⟩ := pay
      have two : 2 ≤ d := by
        by_contra no
        interval_cases d <;> simp_all
      have wide := Nat.mul_le_mul_left p two
      rw [Nat.mul_two,←paid] at wide
      omega
  refine ⟨n,by omega,hp,origin x n,by rw [arrives];exact live,?_,fun p h => exactMissing _ _ p hp tag h,?_,?_⟩
  · intro s two win
    rw [word _ _ _ hp tag two]
    exact or_congr_left ⟨And.left,fun h => ⟨h,ok _ h win⟩⟩
  · intro k M pos div
    exact safeChart _ _ _ pos (chart _ pos ((free.pow_right k).of_dvd_right div).symm)
  · intro b
    rw [arrives]
    exact dark b

end Core.HistoryControl
