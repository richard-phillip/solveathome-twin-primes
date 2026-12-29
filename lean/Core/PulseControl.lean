import Core.ClockSurgery

/-!
# One missing sample and a permanent ordinary lower mark

The same translated tap is run on the marked input and its physical
candidate label. The scheduled readings are identical for all
nonnegative turns except precisely one. The finite projections expose
what the completed readings erased.
-/
namespace Core.PulseControl
open Core.ForwardPhase Core.MixedClock Core.SingleScar Core.ClockSurgery Core.PhaseLock
open Core.Midpoint Core.NativeClock Core.PrimeShadow Core.NativeTurn Core.AngularRake
open Core.PrimePowerSubdivision Core.DualOffset Core.AngularLimits Filter Topology

/-- No spare upper observer. The temporal word of the paired phase is
computed by moving its root once and reading the two marks there. -/
theorem actualPair (n t : ℕ) (late : 3 < n) :
    compatiblePair (advance (ofNat n) t) ↔ Nat.Prime (n+t) ∧ Nat.Prime (n+t+2) := by
  rw [offsetPair,atName _ _ (by omega),atName _ _ (by omega),Nat.add_assoc]

def nonPair (n : ℕ) : Prop := 3 < n ∧ Nat.Prime n ∧ ¬ Nat.Prime (n+2)

theorem firstSelf (x : Branch) (n : ℕ) (hp : nonPair n) (row : markedView x n) :
    ∀ k : ℕ, x.val (n^k) = (ofNat n).val (n^k) := by
  intro k
  have great := hp.1
  have quiet : ¬ n ∣ n+2 := by
    intro hit
    have self := (Nat.dvd_add_right (dvd_refl n)).mp hit
    have late := Nat.le_of_dvd (by decide : 0 < 2) self
    omega
  rw [row n hp.2.1, if_neg quiet,ofNat_val _ _ (pow_pos hp.2.1.pos _)]

theorem markedBoth (x : Branch) (n : ℕ) (hp : nonPair n) (row : markedView x n) :
    hasCharge x ∧
    (∀ p, Nat.Prime p → p ∣ n+2 → ∀ k : ℕ, (advance x 2).val (p^k) = p%(p^k)) := by
  refine ⟨⟨n,hp.2.1,Or.inl ?_⟩,fun p h div => nativeAgreement x n row p h div⟩
  rw [←pow_one n,firstSelf x n hp row 1,ofNat_val _ _ (pow_pos hp.2.1.pos _)]
  simp

theorem fullTape (x : Branch) (n : ℕ) (hp : nonPair n) (row : markedView x n) :
    compatiblePair x ∧
    (∀ t : ℕ, hits x t ↔ hits (ofNat n) t ∨ t=2) ∧
    ¬ hits (ofNat n) 2 ∧
    (∀ t>2, compatiblePair (advance x t) ↔ compatiblePair (advance (ofNat n) t)) ∧
    (∀ B, forwardReading x B = 0) := by
  obtain ⟨age,lower,hole⟩ := hp
  obtain ⟨pass,all,after⟩ := tapeIdentity x n age lower hole row
  refine ⟨pass,?_,?_,?_,?_⟩
  · intro t
    rw [all,atName n t (by omega)]
  · rw [atName n 2 (by omega)]
    exact hole
  · intro t ht
    exact (after t ht).trans (actualPair _ _ age).symm
  · intro B
    exact (bothOrders _ _).2.1.mpr (escape x n age lower hole row B)

theorem prematureLaunch (x : Branch) (n : ℕ) (hp : nonPair n) (row : markedView x n)
    (B T : ℕ) :
    (∀ t>2, hits x t ↔ Nat.Prime (n+t)) ∧
    (∃ t > T, hits x t ∧ Nat.Prime (n+t)) ∧
    (∀ k : ℕ, x.val (n^k) = n%(n^k)) ∧
    compatiblePair x ∧ ¬ forward x B := by
  obtain ⟨gt,pr,dead⟩ := hp
  have matchLive : nonPair n := ⟨gt,pr,dead⟩
  obtain ⟨ill,tape,_⟩ := tapeIdentity _ _ gt pr dead row
  refine ⟨fun t big => (tape t).trans (or_iff_left (by omega)),?_,?_,
    ill,escape x n gt pr dead row B⟩
  · obtain ⟨q,bigger,hq⟩ := Nat.exists_infinite_primes (T+n+1)
    refine ⟨q-n,by omega,?_⟩
    rw [tape,Nat.add_sub_cancel' (by omega : n ≤ q)]
    exact ⟨Or.inl hq,hq⟩
  · intro k
    exact (firstSelf _ _ matchLive row k).trans (ofNat_val _ _ (pow_pos pr.pos _))

/-- A nonordinary compatible phase can preserve even the exact native
scar labels on all lower times except the disputed upper response.
It is the one *unshifted* lower tape, not a separate mask for p+2. -/
theorem finiteReadChanged (x : Branch) (n : ℕ) (hp : nonPair n) (row : markedView x n)
    (p : ℕ) (prime : Nat.Prime p) (contact : p ∣ n+2) (T : ℕ) :
    ∃ k t : ℕ, T < t ∧ ¬ hits x t ∧ ¬ hits (ofNat n) t ∧
      localFlank p k (n+t) ∧ ¬ localFlank p k (x.val (p^(k+1))+t) := by
  obtain ⟨hi,alive,cold⟩ := hp
  have le := Nat.le_of_dvd (by omega : 0 < n+2) contact
  have smaller : p < n+2 := by
    by_contra fail
    have eq : p = n+2 := by omega
    exact cold (eq ▸ prime)
  let k := n+p+T+3
  let L := p^(k+1)
  have huge : n+p+T+3 < L := lt_trans (by omega : n+p+T+3 < k+1)
    (Nat.lt_pow_self prime.one_lt)
  let t := L+p-n
  have late : T+2 < t := by omega
  have emit : n+t ≡ p [MOD L] := by
    have place : n+t = L+p := by omega
    rw [place]
    unfold Nat.ModEq
    rw [Nat.add_mod_left]
  have deep : x.val L = p-2 := by
    rw [row p prime,if_pos contact,Nat.mod_eq_of_lt (by omega : p-2 < L)]
  have silent : ¬ Nat.Prime (n+t) := by
    apply Nat.not_prime_of_dvd_of_lt
      ((emit.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))).mpr (dvd_refl p)) prime.one_lt
    omega
  refine ⟨k,t,by omega,?_,?_,Or.inr emit,?_⟩
  · rw [(tapeIdentity _ _ hi alive cold row).2.1,or_iff_left (by omega : t ≠ 2)]
    exact silent
  · rwa [atName _ _ (by omega)]
  · have direct : p ∣ x.val L + t := by
      have law : x.val L ≡ n [MOD p] := by
        apply Nat.ModEq.add_right_cancel' 2
        rw [deep,Nat.sub_add_cancel prime.two_le]
        exact (Nat.modEq_zero_iff_dvd.mpr (dvd_refl _)).trans
          (Nat.modEq_zero_iff_dvd.mpr contact).symm
      exact ((law.add_right t).dvd_iff (dvd_refl _)).mpr
        ((emit.dvd_iff (dvd_pow_self p (by omega : k+1 ≠ 0))).mpr (dvd_refl _))
    intro fires
    have paid : x.val L+t ≡ p [MOD L] := fires.resolve_left (not_not.mpr direct)
    have contradiction : x.val L ≡ n [MOD L] := Nat.ModEq.add_right_cancel' t (paid.trans emit.symm)
    unfold Nat.ModEq at contradiction
    rw [deep,Nat.mod_eq_of_lt (by omega : p-2<L), Nat.mod_eq_of_lt (by omega : n<L)] at contradiction
    omega

/-- Release from every old finite word; no amount of precision at
the actual self component alone changes this test. -/
theorem zeroNearSource :
    compatiblePair mixed ∧
      (∀ k, mixed.val (11^k) = 11 % (11^k)) ∧
      (∀ k, (advance mixed 2).val (13^k) = 13 % (13^k)) ∧
      hits (ofNat 11) 26 ∧ ¬ hits mixed 26 := by
  have hp : Nat.Prime 5 := by decide
  have seen := positiveMixed 10
  refine ⟨seen.1,fun k => (seen.2.2.2.1 k).1,fun k => (seen.2.2.2.1 k).2,
    (atName 11 26 (by decide)).mpr (by decide),?_⟩
  intro on
  have test := on 5 1 hp
  have tag : mixed.val (5^2) = 24 := atPrime 5 hp (ofNat 11) backwardUnit 2
  rw [tag] at test
  exact (by unfold localFlank;decide : ¬localFlank 5 1 (24+26)) test

end Core.PulseControl
