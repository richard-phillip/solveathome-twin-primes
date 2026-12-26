import Core.AngularGerm
import Core.SplitOrigin

/-!
# Which matching-phase products are left undetermined?

One word drives all truth functions of the lower and transported upper
bit. In every admissible chart three coordinates of this finite algebra
are forced to survive removal of every finite packet. The fourth is the
same unknown joint value. We use only individual prime progression
witnesses to validate the three controls.
-/

namespace Core.PhaseCorners

open Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.ForwardPhase

noncomputable section

variable {r M : ℕ}

def face (r M : ℕ) (F : Bit → Bit → Bit) : RingAtInfinity :=
  value (fun j ↦ F (cut r M speaker j) (cut r M (ahead 2 speaker) j))

def coincidence (r M : ℕ) := value (cut r M (couple speaker))

/-- Validity of both labels at all the clocks in M is the only
assumption. The second row is still computed from the first input. -/
def permitted (r M : ℕ) : Prop :=
  0 < M ∧ r.Coprime M ∧ (r+2).Coprime M

private theorem climb {u v Q : ℕ} (m : 0 < M) (q : 0 < Q)
    (co : M.Coprime Q) (lo : u.Coprime M) (hi : v.Coprime Q) (B : ℕ) :
    ∃ j : ℕ, B < j ∧ Nat.Prime (u+M*j) ∧ u+M*j ≡ v [MOD Q] := by
  let z := Nat.chineseRemainder co u v
  have a : z.val.Coprime M := z.property.1.gcd_eq.trans lo
  have b : z.val.Coprime Q := z.property.2.gcd_eq.trans hi
  have unit : z.val.Coprime (M*Q) := Nat.coprime_mul_iff_right.mpr ⟨a,b⟩
  obtain ⟨p,big,prime,mark⟩ := Nat.forall_exists_prime_gt_and_modEq
    (u+M*B) (Nat.mul_pos m q).ne' unit
  have same := (mark.of_dvd (dvd_mul_right M Q)).trans z.property.1
  have gap : M ∣ p-u := (Nat.modEq_iff_dvd' (by omega : u ≤ p)).mp same.symm
  obtain ⟨j,sub⟩ := gap
  have site : p = u+M*j := by omega
  have other := (mark.of_dvd (dvd_mul_left Q M)).trans z.property.2
  rw [site] at other prime big
  exact ⟨j,Nat.lt_of_mul_lt_mul_left (by omega : M*B < M*j),prime,other⟩

private theorem extra_clock (_m : 0 < M) : M.Coprime (2*M+1) := by
  apply Nat.coprime_of_dvd
  intro p hp l h
  have g := Nat.dvd_sub h (dvd_mul_of_dvd_right l 2)
  exact hp.not_dvd_one (by simpa using g)

/-- One phase may show only the lower arm at any requested precision. -/
theorem lower_only (ok : permitted r M) (B : ℕ) :
    ∃ j : ℕ, B < j ∧ cut r M speaker j = 1 ∧ cut r M (ahead 2 speaker) j = 0 := by
  let q := 2*M+1
  have room : 0 < M := ok.1
  have cop : (2*M-1).Coprime q := by
    apply Nat.coprime_of_dvd
    intro p hp left right
    have div : p ∣ 2 := by
      rw [show 2 = q - (2*M-1) by unfold q; omega]
      exact Nat.dvd_sub right left
    have two := (Nat.dvd_prime Nat.prime_two).mp div |>.resolve_left hp.ne_one
    rw [two] at left
    omega
  obtain ⟨j,late,prime,mark⟩ := climb room (by positivity)
    (extra_clock room) ok.2.1 cop (B+3)
  have shifted := mark.add_right 2
  rw [show 2*M-1+2=q by unfold q; omega] at shifted
  have div := (shifted.dvd_iff dvd_rfl).mpr (dvd_refl _)
  have tall : 4*M ≤ M*j := by rw [Nat.mul_comm 4]; exact Nat.mul_le_mul_left M (by omega)
  have off := Nat.not_prime_of_dvd_of_lt div (by omega) (by omega)
  exact ⟨j,by omega,by simp [cut,speaker,prime],by simp [cut,speaker,ahead,off]⟩

/-- A separate launch of the same instrument can show only the upper arm. -/
theorem upper_only (ok : permitted r M) (B : ℕ) :
    ∃ j : ℕ, B < j ∧ cut r M speaker j = 0 ∧ cut r M (ahead 2 speaker) j = 1 := by
  let q := 2*M+1
  have room : 0 < M := ok.1
  have cop : Nat.Coprime 2 q := Nat.coprime_two_left.mpr ⟨M,rfl⟩
  obtain ⟨j,late,prime,mark⟩ := climb room (by positivity)
    (extra_clock room) ok.2.2 cop (B+3)
  rw [show r+2+M*j = r+M*j+2 by omega] at mark prime
  have div : q ∣ r + M*j := Nat.modEq_zero_iff_dvd.mp
    (Nat.ModEq.add_right_cancel' 2 (by simpa using mark))
  have tall : 4*M ≤ M*j := by rw [Nat.mul_comm 4]; exact Nat.mul_le_mul_left M (by omega)
  have tallQ : 1 < q := by unfold q; omega
  have smallQ : q < r+M*j := by unfold q; omega
  have off := Nat.not_prime_of_dvd_of_lt div tallQ smallQ
  exact ⟨j,by omega,by simp [cut,speaker,off],by simp [cut,speaker,ahead,prime]⟩

theorem quiet (r : ℕ) (m : 0 < M) (B : ℕ) :
    ∃ j : ℕ, B < j ∧ cut r M speaker j = 0 ∧ cut r M (ahead 2 speaker) j = 0 := by
  let t := r+M*(B+2)
  let Z := t * (t+2)
  let j := B+2+Z
  have old := Nat.le_mul_of_pos_left (B+2) m
  have base : 1 < t := by unfold t; omega
  have NZ : 0 < M*Z := by unfold Z; positivity
  have site : r+M*j = t+M*Z := by unfold t j; ring
  have low : t ∣ M*Z := dvd_mul_of_dvd_right (dvd_mul_right _ _) _
  have high : t+2 ∣ M*Z := dvd_mul_of_dvd_right (dvd_mul_left _ _) _
  have left := Nat.not_prime_of_dvd_of_lt (dvd_add (dvd_refl t) low) base (by omega)
  have right := Nat.not_prime_of_dvd_of_lt (dvd_add (dvd_refl (t+2)) high) (by omega) (by omega)
  refine ⟨j,by unfold j; omega,?_,?_⟩
  · simp only [cut,site,speaker,if_neg left]
  · simp only [cut,ahead,site,speaker,show t+M*Z+2 = t+2+M*Z by omega,if_neg right]

/-- This determines the full kernel on arbitrary two-variable
Boolean responses in one chart. The status of the last term is open. -/
theorem test (ok : permitted r M) (F : Bit → Bit → Bit) :
    face r M F = 0 ↔ F 0 0 = 0 ∧ F 1 0 = 0 ∧ F 0 1 = 0 ∧
      (F 1 1 = 0 ∨ coincidence r M = 0) := by
  have factored (low : F 0 0 = 0) (left : F 1 0 = 0) (right : F 0 1 = 0) :
      face r M F = value (fun _ ↦ F 1 1) * coincidence r M := by
    have formula (a b : Bit) : F a b = F 1 1 * (a*b) := by
      have bits : ∀ q : Bit, q = 0 ∨ q = 1 := by decide
      rcases bits a with rfl|rfl <;> rcases bits b with rfl|rfl <;> simp [low,left,right]
    unfold face coincidence
    change value _ = value (fun j ↦ F 1 1 * couple speaker (r+M*j))
    exact congrArg value (funext fun j ↦ formula _ _)
  constructor
  · intro gone
    change value _ = value 0 at gone
    obtain ⟨B,silent⟩ := (equal _ _).mp gone
    obtain ⟨i,late,low,off⟩ := quiet r ok.1 B
    obtain ⟨j,after,lower,down⟩ := lower_only ok B
    obtain ⟨l,past,dark,upper⟩ := upper_only ok B
    have a := silent i late.le
    have b := silent j after.le
    have c := silent l past.le
    rw [low,off] at a
    rw [lower,down] at b
    rw [dark,upper] at c
    refine ⟨a,b,c,?_⟩
    by_cases final : F 1 1 = 0
    · exact Or.inl final
    have bright : F 1 1 = 1 := (by decide : ∀ t : Bit, t ≠ 0 → t = 1) _ final
    have vanish := factored a b c
    rw [bright] at vanish
    change face r M F = 1 * coincidence r M at vanish
    rw [one_mul] at vanish
    exact Or.inr (vanish.symm.trans gone)
  · rintro ⟨a,b,c,d⟩
    rw [factored a b c]
    rcases d with left|right
    · rw [left]
      exact zero_mul _
    · rw [right,mul_zero]

/-- A controller with a finite periodic clock and no mixed term.
Any finite bank of fixed clocks has a common period. -/
def affineClock : Prop :=
  ∃ M : ℕ, 0 < M ∧ ∃ a b c : Stream,
    value (couple speaker) = value (fun n ↦
      a (n%M) + b (n%M)*speaker n + c (n%M)*ahead 2 speaker n)

/-- Three control sectors suffice to fix every affine response at
one chart. A positive product would falsify *any* such reconstruction.
Existence of that residual product is open. -/
theorem collapse : affineClock ↔ paired (value speaker) = 0 := by
  constructor
  · rintro ⟨M,pos,a,b,c,agreement⟩
    obtain ⟨B,rule⟩ := (equal _ _).mp agreement
    by_contra signal
    obtain ⟨p,large,lo,hi⟩ := joint.mp signal (B+M)
    have admissible : permitted p M :=
      ⟨pos,lo.coprime_iff_not_dvd.mpr (fun dv ↦ (by omega : M < p).not_ge (Nat.le_of_dvd pos dv)),
        hi.coprime_iff_not_dvd.mpr (fun dv ↦ (by omega : M < p+2).not_ge (Nat.le_of_dvd pos dv))⟩
    let F : Bit → Bit → Bit := fun x y ↦ x*y - (a (p%M)+b (p%M)*x+c (p%M)*y)
    have gone : face p M F = 0 := by
      change value _ = value 0
      refine (equal _ _).mpr ⟨0,fun j _ ↦ ?_⟩
      have held := rule (p+M*j) (by omega)
      rw [Nat.add_mul_mod_self_left] at held
      exact sub_eq_zero.mpr held
    obtain ⟨quiet,left,right,_⟩ := (test admissible F).mp gone
    have a0 : a (p%M) = 0 := by simpa [F] using quiet
    have b0 : b (p%M) = 0 := by simpa [F,a0] using left
    have c0 : c (p%M) = 0 := by simpa [F,a0] using right
    have fired := rule p (by omega)
    exact ((on_source p).mpr ⟨lo,hi⟩) (by simpa only [a0,b0,c0,zero_mul,zero_add] using fired)
  · intro flat
    refine ⟨1,by decide,0,0,0,?_⟩
    have zero : value (couple speaker) = 0 := by
      apply faithful 2
      rw [output,map_zero]
      exact flat
    simp [zero,show value (fun _ ↦ 0) = 0 from rfl]

/-- Return the ring value to its own projected direction. Its truth
test and its transported matching-phase product are literally equal. -/
theorem carried_face (x : Branch) (k : ℕ) :
    coincidence (place x k) (2^k) =
      value (sectionAt x k speaker) *
        forward (carry x k) (value (sectionAt (advance x 2) k speaker)) := by
  change value (sectionAt x k (couple speaker)) = _
  rw [transport,rows_forward]
  rfl

theorem single_chart :
    paired (value speaker) ≠ 0 ↔
    ∃ x : Branch, ∀ k, coincidence (place x k) (2^k) ≠ 0 := by
  rw [joint]
  constructor
  · intro supply
    obtain ⟨x,meet,clean⟩ := Core.PhaseContact.one_contact.mpr supply
    refine ⟨x,fun k ↦ (survives _).mpr (fun B ↦ ?_)⟩
    obtain ⟨n,past,hit,angle⟩ := Core.AngularBranch.later_at_angle meet clean
      (2^k) (2^k * (B+1)) (by positivity)
    refine ⟨n / (2^k),(Nat.le_div_iff_mul_le (by positivity)).mpr ?_,?_⟩
    · rw [mul_comm]
      exact past.le
    · change couple speaker (place x k + 2 ^ k * (n / 2 ^ k)) ≠ 0
      rw [place,← angle,Nat.mod_add_div]
      exact (on_source n).mpr (Core.PhaseContact.certified hit)
  · rintro ⟨x,always⟩ B
    obtain ⟨j,late,both⟩ := (survives _).mp (always 0) B
    have base : place x 0 = 0 := by
      have lt := x.lt (2^0) (by positivity)
      unfold place
      omega
    simp only [cut,base,pow_zero,one_mul,zero_add] at both
    exact ⟨j,late,(on_source j).mp both⟩

end
end Core.PhaseCorners
