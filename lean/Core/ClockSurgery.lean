import Core.SingleScar
import Mathlib.Data.Nat.Factorization.Basic

/-!
# A late false name preserving the actual chronological tape except at +2

One label n, one lower address, one CRT schedule across all powers.
Complete the self ports touched at n+2, before any query is specified.
-/
namespace Core.ClockSurgery

open Core.ForwardPhase Core.MixedClock Core.PhaseLock Core.NativeClock
open Core.PrimeShadow Core.SingleScar
open Core.DualOffset Core.PrimePowerSubdivision
open Filter Topology Finset

private theorem install (n D : ℕ) : D ≠ 0 →
    ∃ x : Branch, (∀ H > 0, H.Coprime D → x.val H = n % H) ∧
    ∀ p : ℕ, Nat.Prime p → ∀ k : ℕ,
      x.val (p^k) = if p ∣ D then (p-2) % (p^k) else n % (p^k) := by
  intro posD
  induction D using Nat.strong_induction_on with
  | h D ih =>
    by_cases singleton : D = 1
    · subst D
      refine ⟨ofNat n,fun H pos _ => ofNat_val _ _ pos,?_⟩
      intro p hp k
      rw [if_neg hp.not_dvd_one,ofNat_val _ _ (pow_pos hp.pos _)]
    obtain ⟨p,hp,div⟩ := Nat.exists_prime_and_dvd singleton
    have preserved := div
    obtain ⟨m,hm⟩ := preserved
    have pos : 0 < m := Nat.pos_of_dvd_of_pos ⟨p, by rw [hm,mul_comm]⟩ (by omega : 0 < D)
    have smaller : m < D := by
      rw [hm]
      exact lt_mul_of_one_lt_left pos hp.one_lt
    obtain ⟨y,same,rest⟩ := ih m smaller pos.ne'
    let u := ofNat (p-2)
    refine ⟨splice p hp y u,?_,?_⟩
    · intro H hH free
      have avoid : ¬ p ∣ H := hp.coprime_iff_not_dvd.mp
        ((free.of_dvd_right div).symm)
      rw [offPrime _ _ _ _ _ hH avoid]
      exact same H hH (free.of_dvd_right ⟨p,by rw [hm,mul_comm]⟩)
    · intro q hq k
      by_cases same : p=q
      · subst q
        rw [atPrime,if_pos div]
        exact ofNat_val _ _ (pow_pos hp.pos _)
      · have avoid := hp.coprime_iff_not_dvd.mp ((Nat.coprime_primes hp hq).mpr same)
        have skip := hq.coprime_iff_not_dvd.mp ((Nat.coprime_primes hq hp).mpr (Ne.symm same))
        have touch : q ∣ D ↔ q ∣ m := by rw [hm,hq.dvd_mul,or_iff_right skip]
        rw [offPrime _ _ _ _ _ (pow_pos hq.pos _) (fun h => avoid (hp.dvd_of_dvd_pow h)),
          rest q hq k,if_congr touch rfl rfl]

def markedView (x : Branch) (n : ℕ) : Prop :=
  ∀ q, Nat.Prime q → ∀ k : ℕ,
    x.val (q^k) = if q ∣ n+2 then (q-2) % (q^k) else n % (q^k)

theorem birth (n : ℕ) :
    ∃ x : Branch, markedView x n ∧
      ∀ H > 0, H.Coprime (n+2) → x.val H = n % H := by
  obtain ⟨x,same,stamp⟩ := install n (n+2) (by omega)
  exact ⟨x,stamp,same⟩

theorem nativeAgreement (x : Branch) (n : ℕ) (live : markedView x n)
    (p : ℕ) (hp : Nat.Prime p) (turn : p ∣ n+2) :
    ∀ k : ℕ, (advance x 2).val (p^k) = p % (p^k) := by
  intro k
  have size := hp.two_le
  change (if p^k=0 then 0 else (x.val (p^k)+2)%p^k)=_
  rw [if_neg (pow_pos hp.pos _).ne',live p hp k,if_pos turn,Nat.mod_add_mod,Nat.sub_add_cancel size]

private theorem portUnderSplice (x : Branch) (n : ℕ) (large : 3 < n) (lower : Nat.Prime n)
    (_miss : ¬ Nat.Prime (n+2)) (launch : markedView x n) : compatiblePair x := by
  intro p k hp
  rw [launch p hp]
  by_cases tag : p ∣ n+2
  · rw [if_pos tag]
    have greater : p≠2 := by
      rintro rfl
      have odd : 2 ∣ n := (Nat.dvd_add_left (dvd_refl 2)).mp tag
      exact (by omega : n≠2) ((Nat.dvd_prime_two_le lower (by decide : 2 ≤ 2)).mp odd).symm
    have clean : ¬ p ∣ p-2 := by
      intro dup
      have same := Nat.dvd_sub (dvd_refl p) dup
      rw [show p-(p-2)=2 by have := hp.two_le;omega] at same
      exact greater ((Nat.dvd_prime_two_le (by decide : Nat.Prime 2) hp.two_le).mp same)
    have rep : (p-2) % (p^(k+1)) ≡ p-2 [MOD p^(k+1)] := Nat.mod_mod _ _
    refine ⟨Or.inl (mt (rep.dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp clean),Or.inr ?_⟩
    have lift := rep.add_right 2
    rw [Nat.sub_add_cancel hp.two_le] at lift
    exact lift
  · rw [if_neg tag]
    have rep : n % (p^(k+1)) ≡ n [MOD p^(k+1)] := Nat.mod_mod _ _
    have translated := rep.add_right 2
    have lit := localFlank_of_prime (k:=k) hp lower
    have d := dvd_pow_self p (by omega : k+1 ≠ 0)
    refine ⟨?_,Or.inl (mt (translated.dvd_iff d).mp tag)⟩
    unfold localFlank at lit ⊢
    rw [rep.dvd_iff d]
    exact lit.imp_right rep.trans

theorem tapeIdentity (x : Branch) (n : ℕ) (large : 3 < n) (lower : Nat.Prime n)
    (miss : ¬ Nat.Prime (n+2)) (launch : markedView x n) :
    compatiblePair x ∧
      (∀ t : ℕ, hits x t ↔ Nat.Prime (n+t) ∨ t=2) ∧
      (∀ t : ℕ, t>2 → (compatiblePair (advance x t) ↔
        Nat.Prime (n+t) ∧ Nat.Prime (n+t+2))) := by
  have initial := portUnderSplice x n large lower miss launch
  have align : calibration x n := by
    intro p hp
    by_cases seen : p ∣ n+2
    · have hi := Nat.le_of_dvd (by omega : 0 < n+2) seen
      have part : p < n+2 := by
        by_contra h
        have size : p=n+2 := by omega
        exact miss (size ▸ hp)
      refine ⟨p-2,fun k => ?_,Or.inr ⟨seen,Nat.sub_add_cancel hp.two_le,part⟩⟩
      rw [launch p hp,if_pos seen]
    · exact ⟨n,fun k => by rw [launch p hp,if_neg seen],Or.inl rfl⟩
  have table (t) : hits x t ↔ Nat.Prime (n+t) ∨ t=2 := by
    by_cases exc : t = 2
    · subst t
      refine iff_of_true ?_ (Or.inr rfl)
      intro q k hq
      exact (initial q k hq).2
    · rw [or_iff_left exc]
      exact supported x n t align large exc
  refine ⟨initial,table,?_⟩
  intro t after
  rw [offsetPair,table,table,or_iff_left (by omega : t ≠ 2),
    or_iff_left (by omega : t+2 ≠ 2),Nat.add_assoc]

theorem escape (x : Branch) (n : ℕ) (large : 3 < n) (lower : Nat.Prime n)
    (miss : ¬ Nat.Prime (n+2)) (launch : markedView x n) (B : ℕ) : ¬ forward x B := by
  intro physical
  obtain ⟨u,_,global⟩ := (forward_iff x B).mp physical
  have incoming : u = n := by
    let j := u+n+2
    have deep : u+n < n^j := lt_trans (by omega : u+n < j) (Nat.lt_pow_self lower.one_lt)
    have law := global (n^j) (pow_pos lower.pos _)
    rw [launch n lower,if_neg (show ¬ n ∣ n+2 from fun pay => by
      have small := (Nat.dvd_add_right (dvd_refl n)).mp pay
      have tag := Nat.le_of_dvd (by decide : 0 < 2) small
      omega),Nat.mod_eq_of_lt (by omega : n < n^j),Nat.mod_eq_of_lt (by omega : u < n^j)] at law
    exact law.symm
  have twin := (tapeIdentity _ _ large lower miss launch).1
  have seen : Nat.Prime (u+2) := by
    apply (ordinaryPort (by omega)).mp
    intro p hp k
    have tag := (twin p k hp).2
    rw [global _ (pow_pos hp.pos _)] at tag
    have agree : u % (p^(k+1)) ≡ u [MOD p^(k+1)] := Nat.mod_mod _ _
    have step := agree.add_right 2
    unfold shift localFlank at tag
    unfold localFlank
    rw [step.dvd_iff (dvd_pow_self p (by omega : k+1≠0))] at tag
    exact tag.imp_right step.symm.trans
  exact miss (incoming ▸ seen)

end Core.ClockSurgery
