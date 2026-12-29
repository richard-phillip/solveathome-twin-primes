import Core.SignedReturnCost

/-!
# A calibrated whole false input bright on the first ordinary copy alone and on unbounded completed echoes
-/
namespace Core.PaidFortySeven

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
open Core.SignedReturnCost

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure Core.CounterTurn
open Core.SourceWord Core.SignedPeriod Core.SilentReference Core.UniqueScalar Core.OnePaidPilot
open Core.AffineRow Core.MovingRequest Core.BothTimestamps Core.SeatedWord Core.UniqueSign
open Core.WholeReprise Core.NativeAbsence Core.UnsignedProbe Core.SignedReturnCost
open Core.OneExtraLight Core.RowSurvival Core.ContactRepeat

def copy47 := splice 7 (by decide) (ofNat 47) (ofNat 5)
def base47 := origin copy47 47

theorem sameSource (r : ℕ) (pr : Nat.Prime r) (fresh : r≠7) : clean base47 r := by
  have left : ¬7∣r := fun seat => fresh
    (((Nat.dvd_prime pr).mp seat).resolve_left (by decide)).symm
  intro k
  have pos := pow_pos pr.pos k
  have older := moved copy47 47 _ pos
  rw [copy47,offPrime _ _ _ _ _ pos (fun d => left ((by decide : Nat.Prime 7).dvd_of_dvd_pow d)),
    ofNat_val _ _ pos] at older
  have receipt := Nat.ModEq.add_right_cancel' 47 (show base47.val (r^k)+47 ≡ 0+47 [MOD r^k] by
    rw [Nat.zero_add];exact older.trans (Nat.mod_modEq _ _))
  exact receipt.eq_of_lt_of_lt (base47.lt _ pos) pos

theorem firstPaidDigit : aligned base47 := by
  intro p pr
  by_cases atCoil : p=7
  · subst p
    have digit := atPrime 7 (by decide) (ofNat 47) (ofNat 5) 1
    rw [pow_one,ofNat_val _ _ (by decide)] at digit
    have charge := moved copy47 47 7 (by decide)
    rw [show copy47.val 7=5 from digit] at charge
    have := base47.lt 7 (by decide)
    change base47.val 7+47 ≡ 5 [MOD 7] at charge
    unfold Nat.ModEq at charge;omega
  simpa only [pow_one] using sameSource _ pr atCoil 1

theorem recordedPorts :
    compatiblePair copy47 ∧ D copy47=1 ∧ P (reverse copy47)=0 ∧
    noPause base47 ∧ atTwo base47 := by
  have paid (p : ℕ) (pr : Nat.Prime p) (other : p≠7) (k : ℕ) :
      copy47.val (p^k) = 47%(p^k) := by
    have pos := pow_pos pr.pos k
    have row := moved copy47 47 _ pos
    rw [show (origin copy47 47).val _=0 from sameSource p pr other k,Nat.zero_add] at row
    exact (row.symm.trans (Nat.mod_modEq _ _).symm).eq_of_lt_of_lt (copy47.lt _ pos) (Nat.mod_lt _ pos)
  have pass : compatiblePair copy47 := by
    intro p k pr
    by_cases mark : p=7
    · subst p
      let M := 7^(k+1)
      have price : copy47.val M ≡ 5 [MOD M] := by
        rw [copy47,atPrime,ofNat_val _ _ (pow_pos (by decide : 0<7) _)]
        exact Nat.mod_modEq _ _
      have fee := dvd_pow_self 7 (by omega : k+1≠0)
      exact ⟨Or.inl fun d => (by decide : ¬7∣5) ((price.dvd_iff fee).mp d),
        Or.inr (price.add_right 2)⟩
    rw [paid _ pr mark]
    have off : ¬p∣47+2 := fun bill => mark
      ((Nat.dvd_prime_two_le (by decide : Nat.Prime 7) pr.two_le).mp
        (pr.dvd_of_dvd_pow (show p∣7^2 from bill)))
    have good := (Nat.mod_modEq 47 (p^(k+1))).add_right 2
    have low := localFlank_of_prime (k:=k) pr (by decide : Nat.Prime 47)
    refine ⟨?_,
      Or.inl fun bad => off ((good.dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp bad)⟩
    exact low.imp
      (fun debt owed => debt (((Nat.mod_modEq 47 (p^(k+1))).dvd_iff
        (dvd_pow_self _ (by omega : k+1≠0))).mp owed))
      (fun price => (Nat.mod_modEq _ _).trans price)
  have low := paid 47 (by decide) (by decide) 1
  rw [pow_one,Nat.mod_self] at low
  have high := atPrime 7 (by decide) (ofNat 47) (ofNat 5) 1
  rw [pow_one,ofNat_val _ _ (by decide)] at high
  refine ⟨pass,(rightSign _).mpr ⟨pass,47,by decide,Or.inl (by rw [low];exact dvd_zero _)⟩,
    (unpaidInReverse _ pass).mpr ⟨7,by decide,by rw [show copy47.val _=_ from high]⟩,
    (endPrice _).mpr ⟨firstPaidDigit,47,by decide,by decide,sameSource _ (by decide) (by decide)⟩,?_⟩
  apply (through _).mpr
  intro p k hp
  by_cases party : p=2
  · subst p;rw [sameSource _ hp (by decide),Nat.zero_add]
    exact localFlank_of_prime hp Nat.prime_two
  have unit := reduceRow base47 hp.pos (pow_pos hp.pos (k+1)) (dvd_pow_self _ (by omega : k+1≠0))
  have bill := ((unit.add_right 2).dvd_iff (dvd_refl _))
  rw [firstPaidDigit _ hp,Nat.zero_add] at bill
  exact Or.inl fun d => party ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp (bill.mp d))

theorem singletonCharge (k : ℕ) :
    D (play base47 47 k) = if k=1 then 1 else 0 := by
  have paid : D (play base47 47 1)=1 := by
    rw [launchOne,base47,arrives]
    exact recordedPorts.2.1
  have low : ¬Nat.Prime (47+2) := by decide
  have word := (completeRecord _ _ (by decide : 2≤47) firstPaidDigit).resolve_right
    (fun yes => low yes.2.2.1)
  by_cases old : k=1
  · rw [if_pos old,old];exact paid
  rw [if_neg old]
  by_cases start : k=0
  · rw [start,launchZero]
    have inactive : ¬compatiblePair (ofNat 47) := fun ok =>
      low (((naturalName 47 (by decide)).mp ((rightSign _).mpr
        ⟨ok,47,by decide,Or.inl (by rw [ofNat_val _ _ (by decide),Nat.mod_self];exact dvd_zero _)⟩)).2)
    rw [difference,if_neg inactive,if_neg ?_];rfl
    intro held
    have none := reflection (ofNat 47) 47 (by decide)
    rw [ofNat_val _ _ (by decide),Nat.mod_self,Nat.zero_add] at none
    have pay := Core.WholeReprise.nameAt _ 47 (by decide) held none 1
    have big := reflection (ofNat 47) (47^2) (by decide)
    rw [ofNat_val _ _ (by decide),Nat.mod_eq_of_lt (by decide : 47<47^2)] at big
    exact (by decide : ¬47^2∣47+47) (((pay.add_left 47).dvd_iff (dvd_refl _)).mp big)
  by_contra fire
  exact old (word (show k∈appearsAt base47 47 from ⟨by omega,fire⟩)
    (show 1∈appearsAt base47 47 from ⟨by decide,by rw [paid];decide⟩))

theorem zeroEcho47 : D (together copy47 (scaleBy base47 base47))=0 := by
  by_contra bill
  have name : Nat.Prime (47+2) := (nameFromSquare base47
    ((anchorPrice _).mpr firstPaidDigit) 47 (by decide)
    (by rw [base47,arrives];exact recordedPorts.2.1)
    (by rw [base47,arrives];exact bill)).2
  exact (by decide : ¬Nat.Prime (47+2)) name

/-- A single coefficient for every booking, at all these clocks and
all following common natural turns, with the same raw carry word. -/
theorem lateGhost (T L : ℕ) :
    ∃ k>L, D (play base47 47 k)=0 ∧
      ∀ M, 0<M → M≤T → (play base47 47 k).val M=copy47.val M := by
  let k := (L+1)*T.factorial+1
  have big := Nat.le_mul_of_pos_right (L+1) (Nat.factorial_pos T)
  refine ⟨k,by unfold k;omega,by rw [singletonCharge,if_neg (by unfold k;omega)],?_⟩
  intro M pos small
  have clock := Nat.dvd_factorial pos small
  have row : k ≡ 1 [MOD M] := by
    have paid := ((dvd_mul_of_dvd_right clock (L+1)).modEq_zero_nat).add_right 1
    rw [Nat.zero_add] at paid
    exact paid
  have seat := (launch base47 47 k _ pos).trans
    (((row.mul_right _).add_left _).trans (launch base47 47 1 _ pos).symm)
  have get := seat.eq_of_lt_of_lt ((play _ _ _).lt _ pos) ((play _ _ _).lt _ pos)
  rw [launchOne,base47,arrives] at get
  exact get

end
end Core.PaidFortySeven
