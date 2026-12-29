import Core.OrderedCopies

/-!
# An identified self on its own launch, and transporting its one next row

Only one recorded prime p is rewound. The upper probe q is a charged
component of that very same branch. Comparing the response at the isolated
return to common zero registration touches one additional odd digit.
Neither a forward physical occurrence nor a distribution of inputs
is assumed by the detector.
-/
namespace Core.SelfRelay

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

theorem transported (x : Branch) (p q : ℕ) (hq : Nat.Prime q) (tap : q∣x.val q+2) :
    (origin x p).val q=0 ↔ q ∣ p+2 := by
  have row := (moved x p q hq.pos).add_right 2
  have cost : q∣(origin x p).val q+(p+2) := by
    rw [←Nat.add_assoc]
    exact (row.dvd_iff (dvd_refl _)).mpr tap
  constructor
  · intro reset
    rwa [reset,Nat.zero_add] at cost
  · intro d
    exact Nat.eq_zero_of_dvd_of_lt ((Nat.dvd_add_left d).mp cost)
      ((origin x p).lt _ hq.pos)

/-- This is the low digit queried by the upper feedback. It is
already decisive on this *selected* component under the port labels. -/
theorem blink (x : Branch) (p q : ℕ) (hq : Nat.Prime q) (odd : q≠2)
    (tap : q ∣ x.val q+2) :
    shiftedLight (origin x p) (q^2) → q ∣ p+2 := by
  intro pass
  have paid := firstPaid (pow_pos hq.pos 2) hq odd (dvd_refl _) pass
  apply (transported x p q hq tap).mp
  exact (((origin x p).reduce q (q^2) hq.pos (pow_pos hq.pos 2) (dvd_pow_self _ (by decide : 2≠0))).symm.trans
    (Nat.mod_eq_zero_of_dvd paid))

/-- Duty ticket from one upper-light reading at a charged component and
a fixed lower name. Only the upper receiver's own square is needed. -/
theorem jointBill (x : Branch) (p q : ℕ) (hp : Nat.Prime p) (odd : p≠2)
    (hq : Nat.Prime q) (order : p<q) (tap : q∣x.val q+2) :
    shiftedLight (origin x p) (q^2) ↔ p+2=q := by
  have above : q≠2 := by have := hp.two_le;omega
  have lo := hp.two_le
  have junior : p+1≠q := by
    intro eq
    have lower := hp.eq_two_or_odd
    have upper := hq.eq_two_or_odd
    omega
  constructor
  · intro e
    have due := Nat.le_of_dvd (by omega : 0<p+2) (blink x p q hq above tap e)
    omega
  · intro correct
    have row : (origin x p).val q=0 := (transported x p q hq tap).mpr (by rw [correct])
    let y := origin x p
    have agree : ¬2∣q^2 := releasePower hq above
    have pos := pow_pos hq.pos 2
    have back : q ∣ y.val (q^2) := by
      apply Nat.dvd_of_mod_eq_zero
      exact (y.reduce _ _ hq.pos pos (dvd_pow_self _ (by decide : 2≠0))).trans row
    have debtHere : debt (q^2) (y.val (q^2)) := by
      refine ⟨fun tag => False.elim (agree tag),?_⟩
      intro r k hr _ sub
      have bill := (dvd_pow_self _ (by omega : k+1≠0)).trans sub
      have eq := (Nat.dvd_prime_two_le hq hr.two_le).mp (hr.dvd_of_dvd_pow bill)
      subst r
      have small : k≤1 := by
        by_contra! fail
        have hot : q^3∣q^2 := (pow_dvd_pow q (by omega : 3≤k+1)).trans sub
        have lift := Nat.le_of_dvd pos hot
        have cost : q^2<q^3 := pow_lt_pow_right₀ hq.one_lt (by decide : 2<3)
        omega
      exact (show q^k∣q from by simpa using pow_dvd_pow q small).trans back
    exact gateDescend _ _ _ _ (dvd_refl _) (paidRow _ _ pos) ((forwardGate _ _ pos).mpr debtHere)

/-- The one-arm substitution only has meaning with the contact present.
The registration still needs one actual late firing, selected for the
cutoff, on just one late charged conductor with this same lower label. -/
def paidSupply (B : ℕ) : Prop :=
  ∃ x : Branch, D x=1 ∧ ∃ p>B, Nat.Prime p ∧ p∣x.val p ∧
    ∃ q>p, Nat.Prime q ∧ q∣x.val q+2 ∧ shiftedLight (origin x p) (q^2)

theorem crossedSelf (B : ℕ) (cut : 2≤B) :
    paidSupply B ↔ ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨x,_,p,late,hp,_,q,over,hq,touched,filter⟩
    have same := (jointBill _ _ _ hp (by omega) hq over touched).mp filter
    exact ⟨p,late,hp,by rw [same];exact hq⟩
  · rintro ⟨p,late,old,new⟩
    have yes := (naturalName p (by omega)).mpr ⟨old,new⟩
    have zero : (ofNat p).val p=0 := by rw [ofNat_val _ _ old.pos,Nat.mod_self]
    have paid : p+2∣(ofNat p).val (p+2)+2 := by
      rw [ofNat_val _ _ new.pos,Nat.mod_eq_of_lt (by omega : p<p+2)]
    exact ⟨ofNat p,yes,p,late,old,by rw [zero];exact dvd_zero _,
      p+2,by omega,new,paid,(jointBill _ _ _ old (by omega) new (by omega) paid).mpr rfl⟩

/-- The two genuine labels in the fixed counterfeit cannot transfer the
ordinary row at the registered time on the actual full marked upper. -/
theorem missedPayment (S : Finset Branch) (B W : ℕ) :
    ∃ q>W+2, Nat.Prime q ∧ ∃ n>B, n+2<q ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      ∃ y : Branch,
      D (advance y n)=1 ∧ (∀ p, Nat.Prime p →
        (p∣(advance y n).val p ↔ p=n) ∧ (p∣(advance y n).val p+2 ↔ p=q)) ∧
      (∀ b, forwardReading (advance y n) b=0) ∧
      (∀ k, (advance y n).val (n^k) = n%(n^k)) ∧
      (∀ k, (advance (advance y n) 2).val (q^k) = q%(q^k)) ∧
      y.val 2=0 ∧ atTwo y ∧
      (∀ z∈S, J (together y z)=J z ∧ J (reverse (together y z))=J (reverse z) ∧
        D (together y z)=D z) ∧
      (∀ p, Nat.Prime p → p≤W+2 → clean y p) ∧
      (∀ p, Nat.Prime p → p≠2 → p≤W → ∀ k, twoSelf y (p^(k+2))) ∧
      (∀ k, ¬twoSelf y (q^(k+2))) ∧
      (∀ m, advance y n ≠ ofNat m) ∧
      (∀ m, ¬contactLaw (origin (advance y n) m)) ∧
      ¬ shiftedLight (origin (advance y n) n) (q^2) := by
  obtain ⟨q,big,hq,n,late,high,hp,cold,y,paid,fees,zero,left,right,par,old,
    exactTest,hide,lit,mute,failed,allDark⟩ := twoNames S (B+2) W
  have touched := (fees q hq).2.mpr rfl
  exact ⟨q,big,hq,n,by omega,high,hp,cold,y,paid,fees,zero,left,right,par,old,
    exactTest,hide,lit,mute,failed,allDark,
    fun keep => high.ne ((jointBill _ _ _ hp (by omega) hq (by omega) touched).mp keep)⟩

end
end Core.SelfRelay
