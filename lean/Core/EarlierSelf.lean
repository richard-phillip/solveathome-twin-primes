import Core.SourceTime

/-!
# A prime self label can be spent at most once

Read all ordinary labels with one origin y. A late unary calibration
fixes the nonunit classes. Under that calibration, using a proper
multiple necessarily erases the corresponding earlier prime sample.
-/
namespace Core.EarlierSelf

open Core.ForwardPhase Core.SingleScar Core.SourceTime Core.PhaseLock Core.PulseLoss
open Core.PrimePowerSubdivision Core.AngularLimits Core.EchoTest

/-- Once p is a contact, a lower release carries its full self label p. -/
theorem readSelf (y : Branch) {p s : ℕ} (hp : Nat.Prime p) (touch : p ∣ y.val p+s)
    (lit : hits y s) (k : ℕ) :
    y.val (p^(k+1))+s ≡ p [MOD p^(k+1)] := by
  have d := dvd_pow_self p (by omega : k+1 ≠ 0)
  have eq := reduceRow y hp.pos (pow_pos hp.pos (k+1)) d
  exact (lit p k hp).resolve_left (not_not.mpr (((eq.add_right s).dvd_iff (dvd_refl p)).mpr touch))

theorem onlyOne (y : Branch) (p r s : ℕ) (hp : Nat.Prime p)
    (left : p ∣ y.val p+r) (right : p ∣ y.val p+s)
    (u : hits y r) (v : hits y s) : r=s := by
  let k := r+s
  have high := Nat.lt_pow_self (n:=k+1) hp.one_lt
  have a := readSelf y hp left u k
  have b := readSelf y hp right v k
  have name := Nat.ModEq.add_left_cancel' _ (a.trans b.symm)
  unfold Nat.ModEq at name
  rwa [Nat.mod_eq_of_lt (by omega : r < p^(k+1)),Nat.mod_eq_of_lt (by omega : s < p^(k+1))]
    at name

theorem pastLoss (y : Branch) (N m p : ℕ) (run : tailOn y N) (hp : Nat.Prime p)
    (div : p ∣ m) (old : p < m) (now : hits y m) : ¬ hits y p := by
  intro prior
  have u := catchesUnit _ _ _ hp run
  have a : p ∣ y.val p+p := by rw [u,Nat.zero_add]
  have b : p ∣ y.val p+m := by rw [u,Nat.zero_add];exact div
  exact old.ne (onlyOne y _ _ _ hp a b prior now)

def pastOn (y : Branch) (n : ℕ) : Prop := ∀ p ≤ n, Nat.Prime p → hits y p

/-- Every tested source label, with no joint assumption on prior rows. -/
theorem noImproper (y : Branch) (n N m : ℕ) (run : tailOn y N) (past : pastOn y n)
    (range : 3 < n) (lo : 2 ≤ m) (hi : m ≤ n+2) (now : hits y m) :
    Nat.Prime m := by
  obtain ⟨p,hp,div⟩ := Nat.exists_prime_and_dvd (by omega : m ≠ 1)
  have mark := Nat.le_of_dvd (by omega : 0 < m) div
  by_cases eq : p=m
  · exact eq ▸ hp
  have old : p < m := by omega
  have double : p+p ≤ m := by
    obtain ⟨q,name⟩ := div
    have k : 2 ≤ q := by
      by_contra h
      interval_cases q <;> simp_all
    rw [name]
    exact (by simpa [Nat.mul_two] using Nat.mul_le_mul_left p k)
  exact False.elim (pastLoss _ _ _ _ run hp div old now (past p (by omega) hp))

theorem witness (y : Branch) (n N : ℕ) (run : tailOn y N) (past : pastOn y n)
    (old : 3 < n) (keep : compatiblePair (advance y n)) :
    Nat.Prime n ∧ Nat.Prime (n+2) := by
  obtain ⟨low,high⟩ := (offsetPair y n).mp keep
  exact ⟨noImproper y n N n run past old (by omega) (by omega) low,
    noImproper y n N (n+2) run past old (by omega) le_rfl high⟩

/-- Preserving all ordinary lower prime labels other than the disputed
one determines y. A joint survivor at the disputed turn suffices there. -/
theorem rigid (y : Branch) (n : ℕ) (keep : compatiblePair (advance y n))
    (preserve : ∀ p, Nat.Prime p → p ≠ n+2 → hits y p) : physical y 0 := by
  have run : tailOn y (n+2) := fun p huge hp _ => preserve p hp (by omega)
  refine allClocks _ _ ?_
  intro p hp j
  rw [Nat.zero_mod]
  apply (ordinaryAt y _ p hp run).mp _ j
  by_cases eq : p=n+2
  · subst p
    exact ((offsetPair y n).mp keep).2
  · exact preserve _ hp eq

theorem ordinaryHits (s : ℕ) (enough : 2 ≤ s) : hits (ofNat 0) s ↔ Nat.Prime s := by
  simpa using atName 0 s (by omega)

theorem ordinaryLaunch (n : ℕ) (_old : 3 < n) (lower : Nat.Prime n) (upper : Nat.Prime (n+2)) :
    compatiblePair (advance (ofNat 0) n) ∧ pastOn (ofNat 0) n ∧ tailOn (ofNat 0) (n+2) := by
  rw [offsetPair]
  exact ⟨⟨(ordinaryHits _ lower.two_le).mpr lower,(ordinaryHits _ upper.two_le).mpr upper⟩,
    fun p _ hp => (ordinaryHits p hp.two_le).mpr hp,
    fun p _ hp _ => (ordinaryHits p hp.two_le).mpr hp⟩

theorem forwardTest (n : ℕ) (old : 3 < n) :
    (∃ y, compatiblePair (advance y n) ∧ pastOn y n ∧ tailOn y (n+2)) ↔
      Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,hx,past,tail⟩
    exact witness _ _ _ tail past old hx
  · rintro ⟨l,r⟩
    exact ⟨ofNat 0,ordinaryLaunch _ old l r⟩

end Core.EarlierSelf
