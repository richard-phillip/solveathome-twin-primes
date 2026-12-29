import Core.FullSchedule

/-!
# A solitary ordinary lower release at an arbitrary old two-unit angle

Keep the carried residue on M, while avoiding every component already
used in the proposed schedule H. The actual translate is composite.
-/
namespace Core.FreshLaunch

open Core.PostCutControl Core.PulseControl

def admissible (M a : ℕ) : Prop := 0 < M ∧ a.Coprime M ∧ (a+2).Coprime M

theorem extendWheel (M a H : ℕ) (ok : admissible M a) (pos : 0 < H) :
    ∃ u, u ≡ a [MOD M] ∧ u.Coprime (M*H) ∧ (u+2).Coprime (M*H) := by
  induction H using Nat.strong_induction_on with
  | h H ih =>
    by_cases trivial : H = 1
    · subst H;rw [Nat.mul_one];exact ⟨a,Nat.ModEq.refl _,ok.2⟩
    obtain ⟨p,hp,div⟩ := Nat.exists_prime_and_dvd trivial
    obtain ⟨r,eq⟩ := div
    have d : r ∣ H := ⟨p,by rw [eq,mul_comm]⟩
    have live := Nat.pos_of_dvd_of_pos d pos
    obtain ⟨u,matchA,free,both⟩ := ih r
      (by rw [eq];exact lt_mul_of_one_lt_left live hp.one_lt) live
    rw [eq,Nat.mul_left_comm M p r,mul_comm p]
    by_cases seen : p ∣ M*r
    · exact ⟨u,matchA,Nat.coprime_mul_iff_right.mpr ⟨free,free.of_dvd_right seen⟩,
        Nat.coprime_mul_iff_right.mpr ⟨both,both.of_dvd_right seen⟩⟩
    let v := Nat.chineseRemainder (hp.coprime_iff_not_dvd.mpr seen).symm u (p-1)
    have low := v.property.1
    have high := v.property.2
    have touch := high.add_right 2
    have size := hp.two_le
    rw [show p-1+2=p+1 by omega] at touch
    have one : (p-1).Coprime p := (Nat.coprime_self_sub_left (by omega)).mpr (by simp)
    have two : (p+1).Coprime p := by simp
    exact ⟨v.val,(low.of_dvd (dvd_mul_right M r)).trans matchA,
      Nat.coprime_mul_iff_right.mpr ⟨low.gcd_eq.trans free,high.gcd_eq.trans one⟩,
      Nat.coprime_mul_iff_right.mpr ⟨(low.add_right 2).gcd_eq.trans both,
        touch.gcd_eq.trans two⟩⟩

theorem unaryRequest (M a H T : ℕ) (ok : admissible M a) (pos : 0 < H) :
    ∃ n > T, nonPair n ∧ n ≡ a [MOD M] ∧ n.Coprime H ∧ (n+2).Coprime H := by
  obtain ⟨u,same,low,high⟩ := extendWheel M a H ok pos
  obtain ⟨n,late,control,turn,unit⟩ := unaryLaunch T (M*H) u (Nat.mul_pos ok.1 pos) low high
  have align := (turn.of_dvd (dvd_mul_right M H)).trans same
  exact ⟨n,late,control,align,Nat.Coprime.of_dvd_right (dvd_mul_left H M)
    (turn.gcd_eq.trans low),unit.of_dvd_right (dvd_mul_left H M)⟩

/-- At an inadmissible request consume a harmless default. -/
theorem nextLabel (H : ℕ) (pos : 0 < H) (r : ℕ × ℕ × ℕ) :
    ∃ n > r.2.2, nonPair n ∧ n.Coprime H ∧ (n+2).Coprime H ∧
      (admissible r.1 r.2.1 → n ≡ r.2.1 [MOD r.1]) := by
  by_cases ok : admissible r.1 r.2.1
  · obtain ⟨n,late,cal,ang,a,b⟩ := unaryRequest _ _ H r.2.2 ok pos
    exact ⟨n,late,cal,a,b,fun _ => ang⟩
  · have small : admissible 2 1 := by unfold admissible;decide
    obtain ⟨n,late,cal,_,a,b⟩ := unaryRequest _ _ H r.2.2 small pos
    exact ⟨n,late,cal,a,b,fun h => False.elim (ok h)⟩

end Core.FreshLaunch
