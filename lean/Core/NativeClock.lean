import Core.MixedClock

/-!
# Exact clocks of the fully marked input

The finite gate is one word read at n and at n+2. At a conductor divisible
by 2 only once, merely reading its visible powers would give a false
positive at the even row. The projected input includes this boundary case.
-/
namespace Core.NativeClock

open Core.ForwardPhase Core.MixedClock Core.AngularRake Core.AngularLimits
open Core.PrimePowerSubdivision Core.DualOffset
open Filter Topology

/-- One port of the finite observation of the complete survivor set.
On even conductors the one-bit extension to four is already charged. -/
def port (M n : ℕ) : Prop :=
  (2 ∣ M → ¬ 2 ∣ n) ∧
  ∀ p k : ℕ, Nat.Prime p → p^(k+1) ∣ M → localFlank p k n

/-- Rotate the same one-row port by two, before any subdivision. -/
def gate (M n : ℕ) : Prop := pairWith And 2 (port M) n

private theorem readAt {p k m n : ℕ} (h : m ≡ n [MOD p^(k+1)]) :
    localFlank p k m ↔ localFlank p k n := by
  unfold localFlank
  rw [h.dvd_iff (dvd_pow_self p (by omega : k + 1 ≠ 0))]
  exact or_congr_right ⟨h.symm.trans, h.trans⟩

theorem gateDescend (M N m n : ℕ) (d : M ∣ N) (eq : m ≡ n [MOD M])
    (h : gate N m) : gate M n := by
  obtain ⟨⟨evenL, low⟩, evenU, high⟩ := h
  have upper := eq.add_right 2
  exact ⟨⟨fun tag seen => evenL (tag.trans d) ((eq.dvd_iff tag).mpr seen),
    fun p k hp tag => (readAt (Nat.ModEq.of_dvd tag eq)).mp (low p k hp (tag.trans d))⟩,
    ⟨fun tag seen => evenU (tag.trans d) ((upper.dvd_iff tag).mpr seen),
    fun p k hp tag => (readAt (Nat.ModEq.of_dvd tag upper)).mp (high p k hp (tag.trans d))⟩⟩

theorem binaryInput (x : Branch) (h : compatiblePair x) : x.val 2 = 1 := by
  have a := h 2 1 (by decide)
  change (¬ 2 ∣ x.val 4 ∨ x.val 4 % 4 = 2 % 4) ∧
    (¬ 2 ∣ x.val 4 + 2 ∨ (x.val 4+2) % 4 = 2 % 4) at a
  have r := x.reduce 2 4 (by decide) (by decide) (by decide)
  omega

theorem nativeProjects (x : Branch) (hx : compatiblePair x) (M : ℕ) (pos : 0 < M) :
    gate M (x.val M) := by
  have odd (d : 2 ∣ M) : x.val M % 2 = 1 :=
    (x.reduce 2 M (by decide) pos d).trans (binaryInput x hx)
  refine ⟨⟨fun d => ?_,?_⟩,⟨fun d => ?_,?_⟩⟩
  · have := odd d
    omega
  · intro p k hp div
    have h : x.val M ≡ x.val (p^(k+1)) [MOD p^(k+1)] :=
      (x.reduce _ _ (pow_pos hp.pos _) pos div).trans
        (Nat.mod_eq_of_lt (x.lt _ (pow_pos hp.pos _))).symm
    exact (readAt h).mpr (hx p k hp).1
  · have := odd d
    omega
  · intro p k hp div
    have h : x.val M ≡ x.val (p^(k+1)) [MOD p^(k+1)] :=
      (x.reduce _ _ (pow_pos hp.pos _) pos div).trans
        (Nat.mod_eq_of_lt (x.lt _ (pow_pos hp.pos _))).symm
    exact (readAt (h.add_right 2)).mpr (hx p k hp).2

/-- If a visible prime touches a port, use its own address on the entire
prime component. Otherwise keep the original integer on that component.
Both cases use the same physical +2, including at the exceptional prime. -/
private theorem ownAddress (p e n : ℕ) (hp : Nat.Prime p) (pass : gate (p^(e+1)) n) :
    ∃ m : ℕ, m ≡ n [MOD p^(e+1)] ∧
      ∀ k, pairWith And 2 (localFlank p k) m := by
  have pdiv : p ∣ p^(e+1) := dvd_pow_self p (by omega)
  obtain ⟨⟨oddL, low⟩,oddU,high⟩ := pass
  change 2 ∣ p^(e+1) → ¬ 2 ∣ n+2 at oddU
  have un : ¬ p ∣ n → ¬ p ∣ n+2 → ∃ m : ℕ, m ≡ n [MOD p^(e+1)] ∧
      ∀ k, pairWith And 2 (localFlank p k) m :=
    fun a b => ⟨n,Nat.ModEq.refl _,fun _ => ⟨Or.inl a,Or.inl b⟩⟩
  by_cases ha : p ∣ n
  · have diff : p ≠ 2 := by
      intro eq
      subst p
      exact oddL pdiv ha
    have skip : ¬ p ∣ p+2 := by
      intro two
      have h := (Nat.dvd_add_right (dvd_refl p)).mp two
      exact diff ((Nat.dvd_prime_two_le (by decide : Nat.Prime 2) hp.two_le).mp h)
    have launch := (low p e hp (dvd_refl _)).resolve_left (not_not.mpr ha)
    exact ⟨p, launch.symm, fun _ => ⟨Or.inr (Nat.ModEq.refl _),Or.inl skip⟩⟩
  by_cases hb : p ∣ n+2
  · have h2 : 2 ≤ p := hp.two_le
    have launch : n+2 ≡ p [MOD p^(e+1)] :=
      (high p e hp (dvd_refl _)).resolve_left (not_not.mpr hb)
    have carry : p-2 ≡ n [MOD p^(e+1)] := by
      apply Nat.ModEq.add_right_cancel' 2
      rw [Nat.sub_add_cancel h2]
      exact launch.symm
    have units : ¬ p ∣ p-2 := mt (carry.dvd_iff pdiv).mp ha
    refine ⟨p-2,carry,fun k => ⟨Or.inl units,Or.inr ?_⟩⟩
    rw [Nat.sub_add_cancel h2]
  exact un ha hb

private theorem oneComponent (p e n : ℕ) (hp : Nat.Prime p) (h : gate (p^(e+1)) n) :
    ∃ z : Branch, z.val (p^(e+1)) = n % (p^(e+1)) ∧
      ∀ k, pairWith And 2 (localFlank p k) (z.val (p^(k+1))) := by
  obtain ⟨m,rep,both⟩ := ownAddress p e n hp h
  refine ⟨ofNat m,?_,?_⟩
  · rw [ofNat_val _ _ (pow_pos hp.pos _)]
    exact rep
  · intro k
    rw [ofNat_val _ _ (pow_pos hp.pos _)]
    have q : m % (p^(k+1)) ≡ m [MOD p^(k+1)] := Nat.mod_mod _ _
    exact ⟨(readAt q).mpr (both k).1,(readAt (q.add_right 2)).mpr (both k).2⟩

private theorem installComponent (p e H n : ℕ) (hp : Nat.Prime p) (pos : 0 < H)
    (free : ¬p ∣ H) (h : gate (p^(e+1)) n) (x : Branch) (hx : compatiblePair x)
    (row : x.val H = n % H) :
    ∃ y : Branch, compatiblePair y ∧ y.val (p^(e+1)*H) = n % (p^(e+1)*H) := by
  obtain ⟨z,he,ok⟩ := oneComponent p e n hp h
  let y := splice p hp x z
  refine ⟨y,?_,?_⟩
  · intro q k hq
    by_cases same : p = q
    · subst q
      unfold y
      rw [atPrime]
      exact ok k
    · have away := hp.coprime_iff_not_dvd.mp ((Nat.coprime_primes hp hq).mpr same)
      unfold y
      rw [offPrime p hp x z _ (pow_pos hq.pos _) (fun e => away (hp.dvd_of_dvd_pow e))]
      exact hx q k hq
  · have pp : 0 < p^(e+1) := pow_pos hp.pos _
    have full := Nat.mul_pos pp pos
    have ld := y.reduce _ _ pp full (dvd_mul_right _ _)
    have rd := y.reduce _ _ pos full (dvd_mul_left _ _)
    have l : y.val (p^(e+1)*H) ≡ n [MOD p^(e+1)] :=
      ld.trans ((atPrime p hp x z (e+1)).trans he)
    have r : y.val (p^(e+1)*H) ≡ n [MOD H] :=
      rd.trans ((offPrime p hp x z H pos free).trans row)
    have both := (Nat.modEq_and_modEq_iff_modEq_mul
      ((hp.coprime_iff_not_dvd.mpr free).pow_left (e+1))).mp ⟨l,r⟩
    exact (Nat.mod_eq_of_lt (y.lt _ full)).symm.trans both

/-- Exact projection. The exceptional pair at 2 modulo 2 already
needs look-ahead. The value at 0 modulo 2 would lose at clock 4. -/
theorem exactImage (M n : ℕ) (pos : 0 < M) :
    gate M n ↔ ∃ x : Branch, compatiblePair x ∧ x.val M = n % M := by
  constructor
  · induction M using Nat.strong_induction_on with
    | h M ih =>
      intro live
      by_cases unit : M = 1
      · subst M
        exact ⟨backwardUnit,backward_passes,by simp [backwardUnit,Nat.mod_one]⟩
      obtain ⟨p,hp,div⟩ := Nat.exists_prime_and_dvd unit
      obtain ⟨e,H,free,eq⟩ := Nat.exists_eq_pow_mul_and_not_dvd pos.ne' p hp.ne_one
      cases e with
      | zero =>
        simp only [pow_zero,one_mul] at eq
        exact (free (eq ▸ div)).elim
      | succ e =>
        have dh : H ∣ M := eq.symm ▸ dvd_mul_left _ _
        have dp : p^(e+1) ∣ M := eq.symm ▸ dvd_mul_right _ _
        have ph := Nat.pos_of_dvd_of_pos dh pos
        have less : H < M := by
          rw [eq]
          exact lt_mul_of_one_lt_left ph (one_lt_pow₀ hp.one_lt (by omega))
        obtain ⟨x,ok,row⟩ := ih H less ph (gateDescend H M n n dh (Nat.ModEq.refl _) live)
        rw [eq]
        exact installComponent p e H n hp ph free (gateDescend _ _ _ _ dp (Nat.ModEq.refl _) live)
          x ok row
  · rintro ⟨x,pass,read⟩
    have h : x.val M ≡ n [MOD M] := (Nat.mod_eq_of_lt (x.lt _ pos)).trans read
    exact gateDescend M M _ _ (dvd_refl _) h (nativeProjects x pass M pos)

theorem evenAlias :
    (∀ p k, Nat.Prime p → p^(k+1) ∣ 2 →
      pairWith And 2 (localFlank p k) 0) ∧ ¬ gate 2 0 := by
  constructor
  · intro p k hp h
    have q := Nat.le_of_dvd (by decide : 0 < 2) h
    have lo : k+1 < p^(k+1) := Nat.lt_pow_self hp.one_lt
    have hi : p ≤ p^(k+1) := Nat.le_of_dvd (pow_pos hp.pos _) (dvd_pow_self _ (by omega))
    have h₂ := hp.two_le
    have he : k = 0 := by omega
    have hₚ : p = 2 := by omega
    subst k
    subst p
    exact ⟨Or.inr (by decide),Or.inr (by decide)⟩
  · exact fun h => h.1.1 (dvd_refl _) (dvd_zero _)

/-- Addresses, not separately projected arms. The chosen witness can
be fixed on all clocks from its construction, not only at doubles. -/
theorem nativeRow (B M j : ℕ) (pos : 0 < M) (cut : j < M) :
    gate M (B+1+j) ↔ ∃ x, compatiblePair x ∧ slot x B M = j := by
  rw [exactImage M _ pos]
  apply exists_congr
  intro x
  refine and_congr_right fun _ => ?_
  rw [←sameRow x B M pos]
  have lo : slot x B M < M := Nat.mod_lt _ pos
  constructor
  · intro e
    have g : B+1+slot x B M ≡ B+1+j [MOD M] := e
    have q := Nat.ModEq.add_left_cancel' (B+1) g
    unfold Nat.ModEq at q
    exact (Nat.mod_eq_of_lt lo).symm.trans (q.trans (Nat.mod_eq_of_lt cut))
  · rintro rfl
    rfl

end Core.NativeClock
