import Core.PhaseLock
import Core.PrimeShadow

/-!
# Inescapable shared turns on the full dual

A false compatible address, after deleting ordinary replay and the
backward unit, reaches the closed middle third on a common refinement
of any prior request. The actual pair then lies in the middle half
through a prefix of the common motion at that very conductor.
-/
namespace Core.CommonCrossing

open Core.ForwardPhase Core.MixedClock Core.AngularRake Core.AngularLimits
open Core.PhaseLock Core.PrimeShadow Filter Topology

/-- Remove named ordinary rows at this cutoff and the backward unit.
This imposes no choice of a coordinate at a later clock. -/
def fresh (x : Branch) (B : ℕ) : Prop :=
  compatiblePair x ∧ x ≠ backwardUnit ∧ ∀ m ≤ B, ¬ physical x m

def middle (x : Branch) (M : ℕ) : Prop :=
  M ≤ 3*x.val M ∧ 3*x.val M ≤ 2*M

def band (x : Branch) (M : ℕ) : Prop :=
  M ≤ 4*x.val M ∧ 4*x.val M ≤ 3*M

theorem unavoidable (x : Branch) (B : ℕ) (hx : fresh x B) :
    ¬ forward x B ↔ ∀ N > 0, ∃ M > 0, N ∣ M ∧ middle x M := by
  rw [compatibleLock _ hx.1 B]
  have gapLaw : gap x ↔ ∃ N > 0, ∀ M > 0, N ∣ M → clear x M := onClocks
  rw [gapLaw]
  constructor
  · intro escape N pos
    by_contra empty
    apply escape
    refine ⟨⟨N,pos,?_⟩,hx.2⟩
    intro M hm div
    have absent : ¬ middle x M := fun h => empty ⟨M,hm,div,h⟩
    unfold middle at absent
    unfold clear
    omega
  · rintro cofinal ⟨⟨N,pos,law⟩,_⟩
    obtain ⟨M,hm,finer,crossing⟩ := cofinal N pos
    have outside := law M hm finer
    unfold clear at outside
    unfold middle at crossing
    omega

/-- A single full observation carries the two arms and the turn
quotients; large shared translations can be chosen before refinement. -/
theorem commonBlock (x : Branch) (B : ℕ) (hx : fresh x B)
    (gone : ¬ forward x B) (N T : ℕ) (pos : 0 < N) :
    ∃ M > 0, N ∣ M ∧ 12*(T+2) ≤ M ∧ middle x M ∧
      ∀ t ≤ T, band (advance x t) M ∧ band (advance (advance x t) 2) M ∧
        tape x M t = (x.val M+t,x.val M+t+2,0,0) := by
  obtain ⟨M,hM,refines,cut⟩ := (unavoidable x B hx).mp gone
    (N*(12*(T+2))) (by positivity)
  have height := Nat.le_of_dvd hM ((dvd_mul_left (12*(T+2)) N).trans refines)
  refine ⟨M,hM,(dvd_mul_right _ _).trans refines,height,cut,?_⟩
  intro t within
  obtain ⟨lo,hi⟩ := cut
  have early : x.val M+t < M := by omega
  have late : x.val M+t+2 < M := by omega
  have first : (advance x t).val M = x.val M+t := by
    change (if M=0 then 0 else (x.val M+t)%M) = _
    rw [if_neg hM.ne',Nat.mod_eq_of_lt early]
  have second : (advance (advance x t) 2).val M = x.val M+t+2 := by
    change (if M=0 then 0 else ((advance x t).val M+2)%M) = _
    rw [if_neg hM.ne',first,Nat.mod_eq_of_lt late]
  refine ⟨?_,?_,?_⟩
  · rw [band,first]
    omega
  · rw [band,second]
    omega
  · rw [tape,second,first,Nat.div_eq_of_lt late,Nat.div_eq_of_lt early]

/-- The choice is nonvacuous at every cutoff, even if there is no future.
At 5^k the lower phase really is −1 and hence is never natural. -/
theorem mixedFresh (B : ℕ) : fresh mixed B ∧ ¬ forward mixed B := by
  refine ⟨⟨mixedPasses,?_,?_⟩,spliceEscapes 5 (by decide) (ofNat 11) B⟩
  · intro eq
    have binary := (binaryLive 5).1
    rw [eq] at binary
    exact (by decide : backwardUnit.val (2^5) ≠ 11 % (2^5)) binary
  · intro n _ repr
    have e := repr (5^(n+2)) (by positivity)
    rw [show mixed.val (5^(n+2)) = 5^(n+2)-1 from
      atPrime 5 (by decide) (ofNat 11) backwardUnit (n+2)] at e
    have big : n+2 < 5^(n+2) := Nat.lt_pow_self (by decide)
    rw [Nat.mod_eq_of_lt (by omega : n < 5^(n+2))] at e
    omega

/-- A fixed binary launch hides the crossings on the 5-component.
Every binary clock beyond the fourth phase sees an ordinary pair. -/
theorem binaryException (k : ℕ) (h : 6 ≤ k) : clear mixed (2^k) := by
  have growth : 2^6 ≤ (2:ℕ)^k := Nat.pow_le_pow_right (by decide) h
  exact Or.inl (by rw [(binaryLive k).1,Nat.mod_eq_of_lt (by omega : 11 < (2:ℕ)^k)];omega)

/-- A native example strictly after cutoff ten. -/
theorem actualControl : fresh (ofNat 11) 10 ∧ gap (ofNat 11) := by
  have ok : forward (ofNat 11) 10 :=
    (forward_iff _ _).mpr ⟨11,by decide,ofNat_val _⟩
  obtain ⟨h,notBack,notEarly⟩ := (compatibleLock _ lowPair 10).mp ok
  exact ⟨⟨lowPair,notBack,notEarly⟩,h⟩

/-- Coherent copies can have native slot height at *all* depths over H,
yet be forced through the common middle band on finer mixed requests. -/
theorem noCylinderLock (x : Branch) (hx : compatiblePair x) (H : ℕ) (pos : 0 < H) :
    ∃ y, compatiblePair y ∧ (∀ k M : ℕ, 0 < M → M ∣ H^k → agree x y M) ∧
      y ≠ backwardUnit ∧ ¬ gap y := by
  obtain ⟨p,big,hp⟩ := Nat.exists_infinite_primes (H+3)
  obtain ⟨q,late,hq⟩ := Nat.exists_infinite_primes (p+1)
  let z := splice p hp x (ofNat p)
  have yp : compatiblePair z := by
    intro l k hl
    by_cases eq : p = l
    · subst l
      unfold z
      rw [atPrime,ofNat_val _ _ (pow_pos hp.pos _)]
      have miss : ¬ p ∣ p+2 := by
        intro above
        have step := (Nat.dvd_add_right (dvd_refl p)).mp above
        have q2 := (Nat.dvd_prime_two_le (by decide : Nat.Prime 2) hp.two_le).mp step
        have h₂ : p > 2 := by omega
        omega
      have t : p % (p^(k+1)) ≡ p [MOD p^(k+1)] := Nat.mod_mod _ _
      exact ⟨Or.inr t,Or.inl (mt ((t.add_right 2).dvd_iff (dvd_pow_self _ (by omega : k+1 ≠ 0))).mp miss)⟩
    · have free := hp.coprime_iff_not_dvd.mp ((Nat.coprime_primes hp hl).mpr eq)
      unfold z
      rw [offPrime p hp _ _ _ (pow_pos hl.pos _) (fun d => free (hp.dvd_of_dvd_pow d))]
      exact hx l k hl
  let y := splice q hq z backwardUnit
  have all := splicePair q hq z _ yp backward_passes
  have out : ∀ B, ¬ forward y B := spliceEscapes q hq z
  have hidden : y ≠ backwardUnit := by
    intro eq
    have diff : q ≠ p := by omega
    have un := hq.coprime_iff_not_dvd.mp ((Nat.coprime_primes hq hp).mpr diff)
    have h : y.val (p^1) = p % p^1 :=
      (offPrime q hq z backwardUnit _ (pow_pos hp.pos _)
        (fun div => un (hq.dvd_of_dvd_pow div))).trans
        ((atPrime p hp x (ofNat p) 1).trans (ofNat_val _ _ (pow_pos hp.pos _)))
    rw [eq,pow_one,Nat.mod_self] at h
    have gt := hp.one_lt
    change p-1=0 at h
    omega
  refine ⟨y,all,?_,hidden,?_⟩
  · intro k M hM e
    have away {d : ℕ} (hd : Nat.Prime d) (high : H < d) : ¬ d ∣ M :=
      fun dM => (not_lt_of_ge (Nat.le_of_dvd pos (hd.dvd_of_dvd_pow (dM.trans e)))) high
    exact exactTape _ _ _ ((offPrime q hq z backwardUnit M hM (away hq (by omega))).trans
      (offPrime p hp x (ofNat p) M hM (away hp (by omega)))).symm
  · intro pass
    rcases (signedLock _).mp pass with ⟨n,rep⟩ | ⟨u,hu,neg⟩
    · have r := rep (q^(n+2)) (pow_pos hq.pos _)
      have big : n+2 < q^(n+2) := Nat.lt_pow_self hq.one_lt
      rw [show y.val (q^(n+2)) = q^(n+2)-1 from atPrime q hq z backwardUnit _,
          Nat.mod_eq_of_lt (by omega : n < q^(n+2))] at r
      omega
    · exact hidden (backwardIdentity y all u hu neg)

end Core.CommonCrossing
