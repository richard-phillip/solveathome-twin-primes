import Core.WholeReprise

/-!
# A second signed reading with no booked upper label in its definition
-/
namespace Core.OneExtraLight

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open Core.SignedEcho Core.EchoBalance Core.EchoControls Core.ContactSigns
open Core.SourceTime Core.FiniteLights Core.InitialContact Core.LaunchCollection
open Core.PositiveLaunch Core.RotorChecks Core.HiddenContact Core.UnaryRotor
open Core.SignedPresets Core.PaidParity Core.ReservedSeat
open Core.DoubleAlias
open Core.LateNames
open Core.OrderedCopies Core.ContactSigns
open Finset
open scoped Classical
noncomputable section
open Core.WholeReprise

open Core.SignedPeriod Core.ContactRepeat Core.WholeReturn Core.CounterTurn

def upperPayer (x : Branch) : Prop :=
  ∃ p, Nat.Prime p ∧ p∣x.val p+2

theorem unpaidInReverse (x : Branch) (live : compatiblePair x) :
    P (reverse x)=0 ↔ upperPayer x := by
  have flip (p : ℕ) (hp : Nat.Prime p) : p∣(reverse x).val p ↔ p∣x.val p+2 := by
    have ep := reflection x p hp.pos
    rw [show x.val p+((reverse x).val p+2)=(reverse x).val p+(x.val p+2) by omega] at ep
    exact ⟨fun cost => (Nat.dvd_add_right cost).mp ep,
      fun cost => (Nat.dvd_add_left cost).mp ep⟩
  have fresh (p : ℕ) (hp : Nat.Prime p)
      (touch : p∣x.val p+2) : ¬hits (reverse x) 0 := by
    intro other
    have tick := pow_pos hp.pos 2
    have first := nameAt x p hp live touch 1
    have pay := reduceRow (reverse x) hp.pos tick (dvd_pow_self p (by decide : 2≠0))
    have due := other p 1 hp
    rw [Nat.add_zero] at due
    have bill := due.resolve_left (not_not.mpr ((pay.dvd_iff (dvd_refl _)).mpr ((flip _ hp).mpr touch)))
    have law := reflection x (p^2) tick
    rw [show x.val (p^2)+((reverse x).val (p^2)+2)=x.val (p^2)+2+(reverse x).val (p^2)
      by omega] at law
    have too := Nat.modEq_zero_iff_dvd.mp ((first.add bill).symm.trans (Nat.modEq_zero_iff_dvd.mpr law))
    rw [pow_two,←Nat.mul_two] at too
    have paid := (Nat.mul_dvd_mul_iff_left hp.pos).mp too
    have odd : p≠2 := by
      intro e
      subst p
      rw [binaryInput _ live] at touch
      norm_num at touch
    exact odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp paid)
  constructor
  · intro blank
    by_contra dark
    have healthy : hits (reverse x) 0 := by
      intro p k hp
      have stem := reduceRow (reverse x) hp.pos (pow_pos hp.pos (k+1))
        (dvd_pow_self _ (by omega : k+1≠0))
      rw [Nat.add_zero]
      exact Or.inl fun bill => dark ⟨p,hp,(flip p hp).mp ((stem.dvd_iff (dvd_refl _)).mp bill)⟩
    rw [P,if_pos healthy] at blank
    exact one_ne_zero blank
  rintro ⟨p,hp,lower⟩
  rw [P,if_neg (fresh _ hp lower)]

theorem normalReturn (n : ℕ) : settle (ofNat n) n=ofNat n := by
  have same : ofNat n=advance (ofNat 0) n := by
    apply byRows
    intro M pos
    simp only [advance,if_neg pos.ne',ofNat_val _ _ pos,Nat.zero_mod,Nat.zero_add]
  have pristine : origin (ofNat n) n=ofNat 0 := by
    rw [same,resetRow]
  apply byRows
  intro M pos
  have test := throughOne (ofNat n) n M pos
  rw [pristine,ofNat_val 0 _ pos,Nat.zero_mod,Nat.mul_zero,Nat.add_zero] at test
  exact test.eq_of_lt_of_lt ((settle _ _).lt _ pos) ((ofNat _).lt _ pos)

/-- The scalar already inside the upper drives *one* read on the whole
dual. A missing upper is excluded by the native reverse lower port. -/
theorem onePayment (x : Branch) (n : ℕ) (pr : Nat.Prime n) (hit : D x=1)
    (actual : P (reverse x)=0) (repeatHit : D (settle x n)=1) :
    Nat.Prime n ∧ Nat.Prime (n+2) := by
  have openX := ((rightSign _).mp hit).1
  obtain ⟨q,hq,tag⟩ := (unpaidInReverse x openX).mp actual
  have own := upperTurn _ _ q hq openX tag ((rightSign _).mp repeatHit).1
  exact ⟨pr,by rw [←own];exact hq⟩

theorem request (B : ℕ) :
    (∃ n>B, Nat.Prime n ∧ ∃ x, D x=1 ∧ P (reverse x)=0 ∧ D (settle x n)=1) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨n,late,hp,x,light,tag,again⟩
    exact ⟨n,late,onePayment x n hp light tag again⟩
  rintro ⟨n,late,hp,hq⟩
  have shine := (naturalName n hp.two_le).mpr ⟨hp,hq⟩
  refine ⟨n,late,hp,ofNat n,shine,?_,by rwa [normalReturn]⟩
  apply (unpaidInReverse _ ((rightSign _).mp shine).1).mpr
  refine ⟨n+2,hq,?_⟩
  rw [ofNat_val _ _ hq.pos,Nat.mod_eq_of_lt (by omega)]

end
end Core.OneExtraLight
