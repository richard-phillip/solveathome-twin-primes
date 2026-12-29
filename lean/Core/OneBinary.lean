import Core.EvenSelf

/-!
# The dark binary control also passes the completed late unary history

At completed ordinary turns s>2 the readings agree exactly. All cold
square measurements at label zero agree. On every clock of sufficient
binary depth, the simultaneous source at turn two still distinguishes.
-/
namespace Core.OneBinary

open Core.ForwardPhase Core.SingleScar Core.HistoryControl Core.UnaryRotor
open Core.PrimePowerSubdivision Core.WordPeriod Core.WholeSource Core.OutputTrace
open Core.SourceTime Core.AngularLimits Core.DualOffset Core.HeadPeriod Core.EvenSelf
open Core.InitialContact Core.JointAlias Core.MixedClock Core.PulseLoss
open Filter Topology
open scoped Classical
noncomputable section

/-- This fixed branch is used at every time and refinement. -/
def control := darken (ofNat 11)
def y := origin control 11

theorem joint : compatiblePair control ∧ agrees control (ofNat 11) ∧
    ∀ B, forwardReading control B = 0 := by
  obtain ⟨ok,matchOrigin,dead⟩ := shadow _ lowPair
  have law := keep matchOrigin
  exact ⟨ok,(exactHistory _ _).mpr
    ⟨law.1.symm,fun p hp odd k => (law.2 p hp odd k).symm⟩,dead⟩

theorem binaryRest : y.val 4=0 ∧ y.val 8=4 := by
  have out (k : ℕ) : y.val (2^k)+11 ≡ 2^k-1 [MOD 2^k] := by
    have back := moved control 11 _ (pow_pos Nat.prime_two.pos k)
    rw [control,darken,atPrime] at back
    exact back
  have a := out 2
  have b := out 3
  have i := y.lt 4 (by decide)
  have j := y.lt 8 (by decide)
  norm_num [Nat.ModEq] at a b
  omega

theorem zeroAt (p : ℕ) (hp : Nat.Prime p) : y.val (p^2)=0 := by
  by_cases even : p=2
  · subst p
    exact binaryRest.1
  exact ordinaryDigit _ _ joint.2.1 p hp even 2

theorem quiet (d : ℕ) (size : 2≤d) : ¬ awake y d := by
  intro live
  obtain ⟨p,hp,tag⟩ := Nat.exists_prime_and_dvd (by omega : d≠1)
  have sub := pow_dvd_pow_of_dvd tag 2
  have pos := pow_pos hp.pos 2
  have seen := reduceRow y pos (pow_pos (by omega : 0<d) _) sub
  rw [zeroAt p hp] at seen
  have test := (flankChange (k:=1) seen).mp (live p 1 hp sub)
  have high : p<p^2 := by rw [pow_two];exact lt_mul_of_one_lt_right hp.pos hp.one_lt
  have e := test.resolve_left (not_not.mpr (dvd_zero _))
  exact high.not_ge (Nat.le_of_dvd hp.pos (Nat.modEq_zero_iff_dvd.mp e.symm))

theorem settled (s : ℕ) (large : 2<s) : hits y s ↔ Nat.Prime s := by
  have rule (p : ℕ) (hp : Nat.Prime p) (odd : p≠2) (k : ℕ) :
      localFlank p k (y.val (p^(k+1))+s) ↔ localFlank p k s := by
    rw [show y.val (p^(k+1))=0 from ordinaryDigit _ _ joint.2.1 p hp odd _,Nat.zero_add]
  constructor
  · intro live
    have noFour : ¬ 4 ∣ s := by
      intro bad
      have mark := live 2 1 Nat.prime_two
      change localFlank 2 1 (y.val 4+s) at mark
      rw [binaryRest.1,Nat.zero_add] at mark
      have fail := mark.resolve_left (not_not.mpr ((by decide : 2∣4).trans bad))
      change s%4=2%4 at fail
      omega
    have find : ∃ p, Nat.Prime p ∧ p≠2 ∧ p ∣ s := by
      by_cases even : 2∣s
      · obtain ⟨m,rfl⟩ := even
        obtain ⟨p,hp,d⟩ := Nat.exists_prime_and_dvd (by omega : m≠1)
        refine ⟨p,hp,?_,d.trans (dvd_mul_left _ _)⟩
        rintro rfl
        exact noFour (Nat.mul_dvd_mul_left 2 d)
      obtain ⟨p,hp,d⟩ := Nat.exists_prime_and_dvd (by omega : s≠1)
      exact ⟨p,hp,fun e => even (e ▸ d),d⟩
    obtain ⟨p,hp,odd,d⟩ := find
    have all := (localFlank_all_depths_iff hp.two_le).mp
      (fun k => (rule _ hp odd k).mp (live _ _ hp))
    exact (all.resolve_left (not_not.mpr d)).symm ▸ hp
  · intro hot p k hp
    by_cases even : p=2
    · subst p
      have zero := y.reduce 2 _ (by decide) (pow_pos Nat.prime_two.pos (k+1))
        (dvd_pow_self 2 (by omega : k+1≠0))
      rw [show y.val 2=0 from binaryZero _ _ joint.2.1] at zero
      left
      intro charged
      exact (by omega : s≠2) ((Nat.dvd_prime_two_le hot (by decide : 2≤2)).mp
        ((Nat.dvd_add_right (Nat.dvd_of_mod_eq_zero zero)).mp charged)).symm
    exact (rule _ hp even k).mpr (localFlank_of_prime hp hot)

theorem singleMiss : ¬ hits y 2 := by
  intro light
  have pay := paysTwo (binaryZero _ _ joint.2.1) light
  have forced : y.val 8=0 := pay 3
  rw [binaryRest.2] at forced
  contradiction

/-- Completion before discarding history loses the address. Keeping
arbitrarily late unary samples on cofinal finite clocks separates it. -/
theorem separates :
    compatiblePair (advance y 11) ∧ (∀ B, forwardReading (advance y 11) B=0) ∧
    (∀ d≥2, ¬ awake y d) ∧ (∀ s>2, hits y s ↔ Nat.Prime s) ∧
    ¬ atTwo y ∧ ¬ lateHead y (ofNat 0) := by
  rw [y,arrives]
  refine ⟨joint.1,joint.2.2,quiet,settled,mt (through _).mp singleMiss,?_⟩
  intro obs
  have eq := (Core.HeadPeriod.compare _ _).mp obs
  have rest := binaryRest.2
  rw [y,eq,ofNat_val _ _ (by decide : 0<8)] at rest
  contradiction

end
end Core.OneBinary
