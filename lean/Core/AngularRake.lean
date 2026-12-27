import Core.ForwardPhase
import Mathlib.Analysis.Fourier.ZMod

/-!
# A one-sided register on a complete phase

Average the same complete character against the geometric sweep after B.
The exact exponent of the surviving monomial either stabilizes or escapes
along divisibility. This does not force a native forward response.
-/
namespace Core.AngularRake

open Core.ForwardPhase

/-- Zero-based offset of the first representative strictly after B.
The upper coordinate is read at offset two on the same turn. -/
def slot (x : Branch) (B M : ℕ) := (x.val M + (B+1)*(M-1)) % M

theorem sameRow (x : Branch) (B M : ℕ) (pos : 0 < M) :
    (B+1 + slot x B M) % M = x.val M := by
  rw [slot,Nat.add_mod_mod,
    show B+1 + (x.val M + (B+1)*(M-1)) = x.val M + (B+1)*M by
      rw [show (B+1)*M = (B+1)*(M-1) + (B+1) by
        rw [← Nat.mul_succ,show (M-1).succ = M by omega]]
      omega, Nat.add_mul_mod_self_right,Nat.mod_eq_of_lt (x.lt _ pos)]

theorem fixedTurn (x : Branch) (B M : ℕ) (pos : 0 < M) :
    (B+1 + slot x B M + 2) % M = (advance x 2).val M := by
  change _ = if M=0 then 0 else (x.val M + 2) % M
  rw [if_neg pos.ne',←sameRow x B M pos,Nat.mod_add_mod]

open Finset AddChar ZMod

noncomputable section

/-- One angular input. The geometric packet starts strictly past B.
It has exactly M terms, including the final (full wrap) slot. -/
def rake (x : Branch) (B M : ℕ) [NeZero M] (z : ℂ) : ℂ :=
  (M:ℂ)⁻¹ * ∑ a : ZMod M, stdAddChar ((x.val M : ZMod M) * a) *
    ∑ j : ZMod M, stdAddChar (-(((B+1 : ℕ) : ZMod M) + j) * a) * z^(j.val+1)

theorem oneTurn (x : Branch) (B M : ℕ) [NeZero M] (z : ℂ) :
    rake x B M z = z^(slot x B M + 1) := by
  have pos := NeZero.pos M
  let s : ZMod M := (x.val M : ZMod M) - ((B+1:ℕ) : ZMod M)
  have tag : s.val = slot x B M := by
    have current : ((B+1:ℕ) : ZMod M) + (slot x B M:ZMod M) = (x.val M:ZMod M) := by
      rw [←Nat.cast_add, ZMod.natCast_eq_natCast_iff',sameRow x B M pos,
        Nat.mod_eq_of_lt (x.lt M pos)]
    have saved : s = (slot x B M:ZMod M) := by
      unfold s
      exact sub_eq_iff_eq_add'.mpr current.symm
    rw [saved,ZMod.val_natCast]
    exact Nat.mod_eq_of_lt (Nat.mod_lt _ pos)
  have cancel (v : ZMod M) : ∑ a, stdAddChar (v*a) = if v=0 then (M:ℂ) else 0 := by
    by_cases h : v=0
    · simp [h,map_zero_eq_one,ZMod.card]
    rw [if_neg h]
    exact sum_eq_zero_of_ne_one (isPrimitive_stdAddChar M h)
  have law (j : ZMod M) :
      (x.val M : ZMod M) + -(((B+1:ℕ) : ZMod M) + j) = 0 ↔ j = s := by
    rw [←sub_eq_add_neg,sub_eq_zero]
    unfold s
    exact ⟨fun h ↦ (eq_sub_iff_add_eq'.mpr h.symm),
      fun h ↦ (eq_sub_iff_add_eq'.mp h).symm⟩
  unfold rake
  conv_lhs =>
    arg 2
    simp only [Finset.mul_sum,←mul_assoc,←map_add_eq_mul,←add_mul]
    rw [Finset.sum_comm]
    simp only [←Finset.sum_mul,cancel,law,ite_mul,zero_mul,sum_ite_eq',mem_univ,ite_true]
  rw [tag,inv_mul_cancel_left₀ (by exact_mod_cast pos.ne')]

end

theorem projects (x : Branch) (B M N : ℕ) (hp : 0 < M) (hq : 0 < N) (refines : M ∣ N) :
    slot x B N % M = slot x B M := by
  have r : B+1 + slot x B N ≡ B+1 + slot x B M [MOD M] := by
    change (B+1 + slot x B N) % M = (B+1 + slot x B M) % M
    rw [←Nat.mod_mod_of_dvd _ refines,sameRow _ _ _ hq,x.reduce _ _ hp hq refines,
      sameRow _ _ _ hp]
  have same := Nat.ModEq.add_left_cancel' (B+1) r
  exact same.trans (Nat.mod_eq_of_lt (Nat.mod_lt _ hp))

theorem twoPrices (x : Branch) (B M : ℕ) (pos : 0 < M) :
    slot x B (2*M) = slot x B M ∨ slot x B (2*M) = slot x B M + M := by
  have below : slot x B (2*M) < 2*M := Nat.mod_lt _ (by omega)
  have law := projects x B M (2*M) pos (by omega) (dvd_mul_left _ _)
  have tag := Nat.mod_add_div (slot x B (2*M)) M
  have cap : slot x B (2*M)/M < 2 := (Nat.div_lt_iff_lt_mul pos).mpr below
  rw [law] at tag
  interval_cases q : slot x B (2*M)/M <;> simp at tag <;> omega

/-- One branch is set before subdivision. A nonvanishing geometric
reading has bounded first occupied exponent across conductors. -/
def retained (x : Branch) (B : ℕ) : Prop :=
  ∃ cap : ℕ, ∀ M, 0 < M → slot x B M ≤ cap

theorem presentation (x : Branch) (B : ℕ) :
    retained x B ↔ forward x B := by
  constructor
  · rintro ⟨cap,live⟩ d hd
    refine ⟨2*(B+1+cap),?_⟩
    intro k past
    let M := d*2^k
    have deep : 2*(B+1+cap) < M :=
      lt_of_le_of_lt past ((Nat.lt_pow_self (by decide)).trans_le
        (Nat.le_mul_of_pos_left _ hd))
    have pos : 0 < M := by omega
    have sale := live M pos
    have row := sameRow x B M pos
    rw [Nat.mod_eq_of_lt (by omega : B+1 + slot x B M < M)] at row
    change B < x.val M ∧ 2*x.val M < M
    omega
  intro good
  obtain ⟨t,late,rep⟩ := (forward_iff x B).mp good
  refine ⟨t-(B+1),?_⟩
  intro M pos
  have long := sameRow x B M pos
  have agree : B+1 + slot x B M ≡ B+1 + (t-(B+1)) [MOD M] := by
    rw [Nat.add_sub_cancel' (by omega : B+1 ≤ t)]
    exact long.trans (rep M pos)
  have refl₀ := Nat.ModEq.add_left_cancel' (B+1) agree
  have mono : slot x B M = (t-(B+1)) % M :=
    (Nat.mod_eq_of_lt (Nat.mod_lt _ pos)).symm.trans refl₀
  rw [mono]
  exact Nat.mod_le _ _

theorem escapeAlias (x : Branch) (B : ℕ) (bad : ¬ forward x B) (D M : ℕ) (pos : 0 < M) :
    ∃ N > 0, M ∣ N ∧ ∀ L > 0, N ∣ L → D < slot x B L := by
  have fail := mt (presentation x B).mp bad
  unfold retained at fail
  push Not at fail
  obtain ⟨q,hq,away⟩ := fail D
  refine ⟨M*q,Nat.mul_pos pos hq,dvd_mul_right _ _,?_⟩
  intro L hl finer
  have r := projects x B q L hq hl ((dvd_mul_left q M).trans finer)
  exact away.trans_le (r.symm.le.trans (Nat.mod_le _ _))

noncomputable section

/-- Actual squared response, with a harmless constant turn at conductor
zero for the total definition. Tests only use positive conductors. -/
def energy (x : Branch) (B M : ℕ) (r : ℝ) : ℝ :=
  if h : 0 < M then
    letI : NeZero M := ⟨h.ne'⟩
    ‖rake x B M (r:ℂ)‖ ^ 2
  else 0

theorem exactEnergy (x : Branch) (B M : ℕ) (pos : 0 < M) (r : ℝ) (hr : 0 < r) :
    energy x B M r = (r^(slot x B M + 1))^2 := by
  haveI : NeZero M := ⟨pos.ne'⟩
  simp only [energy,dif_pos pos,oneTurn,norm_pow,Complex.norm_real,Real.norm_eq_abs,
    abs_of_pos hr]

/-- Nonzero on the infinite register: no lower response imposed
in advance and no waiting horizon specified. -/
def dark (x : Branch) (B : ℕ) (r : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ N > 0, ∀ L > 0, N ∣ L → energy x B L r < ε

theorem infiniteFirst (x : Branch) (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    ¬ dark x B r ↔ forward x B := by
  constructor
  · intro light
    by_contra fail
    apply light
    intro ε ep
    obtain ⟨d,small⟩ := exists_pow_lt_of_lt_one ep (show r^2 < 1 by nlinarith)
    obtain ⟨N,p,_,gone⟩ := escapeAlias x B fail d 1 (by decide)
    refine ⟨N,p,?_⟩
    intro L pl mul
    rw [exactEnergy x B L pl r hr,←pow_mul,mul_comm, pow_mul]
    exact lt_of_le_of_lt (pow_le_pow_of_le_one (sq_nonneg r) (by nlinarith)
      ((gone L pl mul).le.trans (Nat.le_succ _))) small
  intro yes off
  obtain ⟨d,fixed⟩ := (presentation x B).mpr yes
  obtain ⟨N,hN,defeat⟩ := off ((r^(d+1))^2) (by positivity)
  have bad := defeat N hN (dvd_refl _)
  rw [exactEnergy x B N hN r hr,←pow_mul] at bad
  exact (not_le_of_gt bad) (by
    rw [←pow_mul]
    exact pow_le_pow_of_le_one hr.le cut.le
      (Nat.mul_le_mul_right 2 (Nat.succ_le_succ (fixed N hN))))

theorem rakedPair (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    (∀ B : ℕ, ∃ x : Branch, compatiblePair x ∧ ¬ dark x B r) ↔
    ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  simp only [infiniteFirst _ _ r hr cut,late_phase_iff]

end

theorem physicalTail :
    (∀ B : ℕ, ∃ x : Branch, compatiblePair x ∧ retained x B) ↔
    ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  simp only [presentation,late_phase_iff]

theorem falseSurvivor (B : ℕ) :
    compatiblePair backwardUnit ∧ ¬ retained backwardUnit B :=
  ⟨backward_passes,mt (presentation _ _).mp (backward_fails B)⟩

end Core.AngularRake
