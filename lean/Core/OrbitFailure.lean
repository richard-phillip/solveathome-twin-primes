import Core.SingleOrbit

/-!
# Both signs on one common orbit, each fixed name dark forever
-/
namespace Core.OrbitFailure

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
open Core.SingleOrbit

open Core.SelfRelay Core.HeldRow Core.OrbitEdit Core.OrbitLedger

theorem quietSite (x : Branch) (p : ℕ) (hp : Nat.Prime p) (unit : ¬markedAt x p) :
    passAt x p := by
  intro k
  have step := reduceRow x hp.pos (pow_pos hp.pos (k+1))
    (dvd_pow_self _ (by omega : k+1≠0))
  exact ⟨Or.inl fun tag => unit (Or.inl ((step.dvd_iff (dvd_refl _)).mp tag)),
    Or.inl fun tag => unit (Or.inr (((step.add_right 2).dvd_iff (dvd_refl _)).mp tag))⟩

theorem aliveAt {x : Branch} {n q : ℕ} (_hp : Nat.Prime n) (odd : 2<n)
    (hq : Nat.Prime q) (high : n+2<q) (paid : sealedAt x n q) :
    compatiblePair x := by
  intro p k pr
  by_cases low : p=n
  · subst p
    have free : ¬n∣n+2 := fun d => (Nat.le_of_dvd (by decide : 0<2)
      ((Nat.dvd_add_right (dvd_refl _)).mp d)).not_gt odd
    rw [paid.1]
    have halt := (Nat.mod_modEq n (n^(k+1))).add_right 2
    exact ⟨Or.inr (Nat.mod_modEq _ _),
      Or.inl (fun d => free ((halt.dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp d))⟩
  by_cases upper : p=q
  · subst p
    have row := paid.2.1 (k+1)
    change (if q^(k+1)=0 then 0 else (x.val (q^(k+1))+2)%q^(k+1)) = _ at row
    rw [if_neg (pow_pos hq.pos _).ne'] at row
    have modRow : x.val (q^(k+1))+2 ≡ q [MOD q^(k+1)] := row
    have bill := (modRow.dvd_iff (dvd_pow_self q (by omega : k+1≠0))).mpr (dvd_refl q)
    exact ⟨Or.inl fun d => (by omega : q≠2)
      ((Nat.dvd_prime_two_le Nat.prime_two hq.two_le).mp ((Nat.dvd_add_right d).mp bill)),
      Or.inr modRow⟩
  exact quietSite _ _ pr (paid.2.2 _ pr low upper) k

theorem launchMarks {x : Branch} {n q : ℕ} (_hp : Nat.Prime n) (hq : Nat.Prime q)
    (paid : sealedAt x n q) : n∣x.val n ∧ q∣x.val q+2 := by
  have lo := paid.1 1
  have hi := paid.2.1 1
  rw [pow_one,Nat.mod_self] at lo hi
  change (if q=0 then 0 else (x.val q+2)%q)=0 at hi
  rw [if_neg hq.pos.ne'] at hi
  exact ⟨by rw [lo];exact dvd_zero _,Nat.dvd_of_mod_eq_zero hi⟩

theorem twoPrices {x : Branch} {n q : ℕ} (hp : Nat.Prime n) (odd : 2<n)
    (hq : Nat.Prime q) (high : n+2<q) (paid : sealedAt x n q) :
    D x=1 ∧ D (reverse x)= -1 ∧ (∀ m, ¬contactLaw (origin x m)) ∧
    (∀ b, forwardReading x b=0) ∧ ¬shiftedLight (origin x n) (q^2) := by
  have ok := aliveAt hp odd hq high paid
  obtain ⟨lo,hi⟩ := launchMarks hp hq paid
  have lit := (rightSign _).mpr ⟨ok,n,hp,Or.inl lo⟩
  refine ⟨lit,by rw [turnOver,lit],?_,?_,
    fun tag => high.ne ((jointBill _ _ _ hp (by omega) hq (by omega) hi).mp tag)⟩
  · intro m attempt
    have a := contactPrice x m n hp (by omega) ok attempt (Or.inl lo)
    have b := contactPrice x m q hq (by omega) ok attempt (Or.inr hi)
    omega
  intro b
  apply (bothOrders _ _).2.1.mpr
  intro launched
  obtain ⟨m,_,row⟩ := (forward_iff _ _).mp launched
  have same := lowerAlone x n hp paid.1 _ row
  subst m
  rw [row _ hq.pos,Nat.mod_eq_of_lt (by omega : n<q)] at hi
  exact (Nat.le_of_dvd (by omega) hi).not_gt high

/-- Calibration at an earlier n is already enough to exclude *all* other
physical names anywhere on this whole orbit. -/
theorem emptyLine {y : Branch} {n q : ℕ} (hp : Nat.Prime n)
    (hq : Nat.Prime q) (high : n+2<q) (paid : sealedAt (advance y n) n q) :
    (∀ t b, forwardReading (advance y t) b=0) ∧ (∀ t, advance y t≠ofNat t) := by
  have receipt : q∣y.val q+n+2 := by
    have bill := (launchMarks hp hq paid).2
    have stem : (advance y n).val q ≡ y.val q+n [MOD q] := by
      simp only [advance,if_neg hq.pos.ne'];exact Nat.mod_modEq _ _
    exact ((stem.add_right 2).dvd_iff (dvd_refl _)).mp bill
  have no : y.val q≠0 := by
    intro e
    rw [e,Nat.zero_add] at receipt
    exact (Nat.le_of_dvd (by omega) receipt).not_gt high
  have empty (t m : ℕ) (row : physical (advance y t) m) : False := by
    let k := n+t+m+1
    have huge : n+t+m<n^k := (Nat.lt_succ_self _).trans (Nat.lt_pow_self hp.one_lt)
    have pos := pow_pos hp.pos k
    have self : y.val (n^k)=0 := by
      have a := paid.1 k
      change (if n^k=0 then 0 else (y.val (n^k)+n)%n^k) = _ at a
      rw [if_neg pos.ne'] at a
      have h := Nat.ModEq.add_right_cancel' n
        (show y.val (n^k)+n ≡ 0+n [MOD n^k] from by rw [Nat.zero_add];exact a)
      exact h.eq_of_lt_of_lt (y.lt _ pos) pos
    have fixed := row _ pos
    simp only [advance,if_neg pos.ne',self,Nat.zero_add,
      Nat.mod_eq_of_lt (show m<n^k by omega),Nat.mod_eq_of_lt (show t<n^k by omega)] at fixed
    subst m
    have bad := row _ hq.pos
    change (if q=0 then 0 else (y.val q+t)%q)=t%q at bad
    rw [if_neg hq.pos.ne'] at bad
    apply no
    exact (Nat.ModEq.add_right_cancel' t
      (show y.val q+t ≡ 0+t [MOD q] from by rw [Nat.zero_add];exact bad)).eq_of_lt_of_lt (y.lt _ hq.pos) hq.pos
  constructor
  · intro t b
    apply (bothOrders _ _).2.1.mpr
    intro launched
    obtain ⟨m,_,row⟩ := (forward_iff _ _).mp launched
    exact empty t m row
  · intro t eq
    exact empty t t (by rw [eq];exact ofNat_val _)

end
end Core.OrbitFailure
