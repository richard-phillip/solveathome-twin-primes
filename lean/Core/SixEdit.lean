import Core.SelfRelay

/-!
# Two payees in order, only one ordinary name proposed

At every depth except two odd components the launch is the actual 7919.
On both of those whole components exactly the same displacement 6
is used. The ordinary upper has failed. Its fake upper is paid by the
genuine prime 7927 through that entire component. The launch turns each
row and its single following port jointly on every conductor.
-/
namespace Core.SixEdit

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
open Core.SelfRelay
open Finset
open scoped Classical
noncomputable section


def atContact (p : ℕ) : ℕ := if p=89 ∨ p=7927 then 6 else 0
def deltaInput : Branch := assemble (fun p => ofNat (atContact p))
def falseRow := advance deltaInput 7919

theorem seat (p k : ℕ) (hp : Nat.Prime p) :
    deltaInput.val (p^k)=atContact p%(p^k) := by
  rw [deltaInput,installed _ _ hp,ofNat_val _ _ (pow_pos hp.pos _)]

theorem ordinaryReadout (p k : ℕ) (hp : Nat.Prime p) :
    falseRow.val (p^k)=(atContact p+7919)%(p^k) ∧
      (advance falseRow 2).val (p^k)=(atContact p+7921)%(p^k) := by
  simp only [falseRow,advance,if_neg (pow_pos hp.pos _).ne',seat p k hp,
    Nat.mod_add_mod,Nat.add_assoc]
  exact ⟨trivial,trivial⟩

theorem lowerStamp : Nat.Prime 7919 := by
  have bill : ∀ j : Fin 89, 2≤j.val → ¬ j.val∣7919 := by decide
  refine Nat.prime_def_le_sqrt.mpr ⟨by decide,?_⟩
  intro p lo tip
  have spot : p < 89 := lt_of_le_of_lt tip (Nat.sqrt_lt.mpr (by decide))
  exact bill ⟨p,spot⟩ lo

theorem upperStamp : Nat.Prime 7927 := by
  have bill : ∀ j : Fin 90, 2≤j.val → ¬ j.val∣7927 := by decide
  refine Nat.prime_def_le_sqrt.mpr ⟨by decide,?_⟩
  intro p lo tip
  have spot : p < 90 := lt_of_le_of_lt tip (Nat.sqrt_lt.mpr (by decide))
  exact bill ⟨p,spot⟩ lo

theorem spent : ¬ Nat.Prime 7921 := by
  intro h
  have d := (Nat.dvd_prime_two_le h (by decide : 2≤89)).mp (by decide)
  omega

theorem preciseSelf :
    (∀ k, falseRow.val (7919^k)=7919%(7919^k)) ∧
    (∀ k, (advance falseRow 2).val (7927^k)=7927%(7927^k)) := by
  exact ⟨fun k => (ordinaryReadout _ _ lowerStamp).1,
    fun k => (ordinaryReadout _ _ upperStamp).2⟩

theorem brightness : compatiblePair falseRow := by
  rw [falseRow,offsetPair]
  constructor
  · intro p k hp
    rw [seat _ _ hp]
    by_cases fix : p=89 ∨ p=7927
    · rw [atContact,if_pos fix]
      exact Or.inl (fun charge => by
        have reached := ((Nat.mod_modEq 6 (p^(k+1))).add_right 7919).dvd_iff
          (dvd_pow_self _ (by omega : k+1≠0))
        have alarm := reached.mp charge
        rcases fix with rfl|rfl <;> exact (by decide : ¬_∣6+7919) alarm)
    rw [atContact,if_neg fix,Nat.zero_mod,Nat.zero_add]
    exact localFlank_of_prime hp lowerStamp
  · intro p k hp
    rw [seat _ _ hp]
    by_cases fix : p=89 ∨ p=7927
    · rw [atContact,if_pos fix]
      have e := (Nat.mod_modEq 6 (p^(k+1))).add_right 7921
      rcases fix with rfl|rfl
      · exact Or.inl fun charge => (by decide : ¬89∣6+7921)
          ((e.dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp charge)
      exact Or.inr e
    rw [atContact,if_neg fix,Nat.zero_mod,Nat.zero_add]
    left
    intro bill
    have mark := hp.dvd_of_dvd_pow (show p ∣ 89^2 from bill)
    exact fix (Or.inl ((Nat.dvd_prime_two_le (by decide : Nat.Prime 89) hp.two_le).mp mark))

theorem signals : D falseRow=1 ∧ (∀ B, forwardReading falseRow B=0) := by
  have lower := preciseSelf.1 1
  rw [pow_one,Nat.mod_self] at lower
  have light := (rightSign _).mpr ⟨brightness,7919,lowerStamp,Or.inl (by
    rw [lower];exact dvd_zero _)⟩
  refine ⟨light,?_⟩
  intro B
  apply (bothOrders _ _).2.1.mpr
  intro visit
  obtain ⟨m,late,label⟩ := (forward_iff _ _).mp visit
  have ordinary := lowerAlone _ _ lowerStamp preciseSelf.1 m label
  subst m
  have actualName : D (ofNat 7919)=1 := by
    have names := byRows falseRow (ofNat 7919) fun Q pos =>
      (label Q pos).trans (ofNat_val _ _ pos).symm
    rwa [←names]
  exact spent (((naturalName _ (by decide : 2≤7919)).mp actualName).2)

theorem behind (p : ℕ) (hp : Nat.Prime p) (avoid : p≠89 ∧ p≠7927) :
    clean deltaInput p := by
  intro k
  rw [seat _ _ hp,atContact,if_neg (by tauto),Nat.zero_mod]

theorem rawName : deltaInput.val 2=0 ∧ atTwo deltaInput := by
  have two := behind 2 Nat.prime_two (by decide)
  refine ⟨by simpa only [pow_one] using two 1,(through _).mpr ?_⟩
  intro p k hp
  by_cases eq : p=89 ∨ p=7927
  · have high := (Nat.mod_modEq 6 (p^(k+1))).add_right 2
    rw [seat _ _ hp,atContact,if_pos eq]
    have miss : ¬ p∣6+2 := by rcases eq with rfl|rfl <;> decide
    exact Or.inl fun cost => miss ((high.dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp cost)
  rw [behind p hp (by tauto) _,Nat.zero_add]
  exact localFlank_of_prime hp Nat.prime_two

theorem forcedBill :
    ¬ shiftedLight (origin falseRow 7919) (7927^2) ∧
    ¬ twoSelf deltaInput (89^2) ∧ ¬twoSelf deltaInput (7927^2) := by
  have upper : 7927 ∣ falseRow.val 7927+2 := by
    have live := (ordinaryReadout _ 1 upperStamp).1
    rw [pow_one] at live
    rw [live]
    decide
  rw [jointBill _ _ _ lowerStamp (by decide) upperStamp
    (by decide) upper,digit _ 89 0 (by decide) (by decide),
    digit _ 7927 0 upperStamp (by decide),seat _ _ (by decide : Nat.Prime 89),
    seat _ _ upperStamp]
  decide

theorem lossNotReversible (p : ℕ) (hp : Nat.Prime p) (odd : p≠2) (named : p=89 ∨ p=7927) :
    ¬oriented (p^2) (deltaInput.val (p^2)+beacon.val (p^2)) ∧
    ¬oriented (p^2) (deltaInput.val (p^2)+beacon.val (p^2)+2) := by
  have self := address p hp odd 2
  unfold Nat.ModEq at self
  rw [Nat.mod_eq_of_lt (beacon.lt _ (pow_pos hp.pos _)),
    Nat.mod_eq_of_lt (by
      have h : p≤p^2 := Nat.le_of_dvd (pow_pos hp.pos _) (dvd_pow_self _ (by decide : 2≠0))
      omega : p-2 < p^2)] at self
  rw [seat _ _ hp,atContact,if_pos named,self,oneCharge _ 0 _ hp odd,oneCharge _ 0 _ hp odd]
  rcases named with rfl|rfl <;> norm_num [Nat.ModEq, Nat.mod_one]

end
end Core.SixEdit
