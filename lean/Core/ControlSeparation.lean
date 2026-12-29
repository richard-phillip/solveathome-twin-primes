import Core.SparseCalibration

/-!
# Separating dark histories while keeping late real angular requests and all old true repeats
-/
namespace Core.ControlSeparation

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
open Core.SparseCalibration

open Core.SameDisplacement Core.BothTimestamps
open Core.SignedPeriod Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure
open Core.CounterTurn Core.WholeReprise Core.SourceWord Core.SeatedWord Core.TapePrefix
open Core.HeldRow Core.PersistentSign Core.RecurringAlias Core.StoredInput Core.PulseControl
open Core.FreshLaunch Core.MovingRequest Core.WholeMirror

/-- Old names need only their own components. Preserve them through all
powers, with the first digit of every other component protected. -/
theorem stableStart (y : Branch) (t : ℕ) (good : 2≤t) (equal : aligned y)
    (old : ∀ p, Nat.Prime p → p≤t+2 → clean y p) :
    ∀ k, D (play y t k)=D (ofNat t) := by
  intro k
  let x := ofNat t
  have tested (p : ℕ) (pr : Nat.Prime p) (late : t+2<p) : ¬markedAt x p := by
    rw [markedAt,ofNat_val _ _ pr.pos,Nat.mod_eq_of_lt (by omega)]
    exact fun invoice => invoice.elim
      (fun a => (Nat.le_of_dvd (by omega) a).not_gt (by omega))
      (fun a => (Nat.le_of_dvd (by omega) a).not_gt late)
  have ctrl := oldObservations _ _ tested
  have other := oldObservations (reverse x) (t+2)
    (fun p pr far => mirrorFee _ p pr (tested _ pr far))
  have same (p : ℕ) (pr : Nat.Prime p) (low : p≤t+2) : sameP (play y t k) x p := by
    intro j
    have law := launch y t k _ (pow_pos pr.pos j)
    rw [old _ pr low _,Nat.mul_zero,Nat.add_zero] at law
    rw [ofNat_val _ _ (pow_pos pr.pos _)]
    exact (law.trans (Nat.mod_modEq _ _).symm).eq_of_lt_of_lt
      ((play _ _ _).lt _ (pow_pos pr.pos _)) (Nat.mod_lt _ (pow_pos pr.pos _))
  apply (fourReports x _ _ ctrl other same ?_).2.2
  intro p pr
  by_cases past : p≤t+2
  · exact Or.inl (same _ pr past)
  have row := launch y t k _ pr.pos
  rw [equal _ pr,Nat.mul_zero,Nat.add_zero] at row
  have pin : (play y t k).val p=x.val p := by
    rw [ofNat_val _ _ pr.pos]
    exact (row.trans (Nat.mod_modEq _ _).symm).eq_of_lt_of_lt
      ((play _ _ _).lt _ pr.pos) (Nat.mod_lt _ pr.pos)
  rw [markedAt,pin]
  exact Or.inr (tested _ pr (by omega))

theorem probesFromAnOldLight (y : Branch) (pulse : D (ofNat 11)=1)
    (honest : aligned y) (history : ∀ p, Nat.Prime p → p≤13 → clean y p) :
    adjustable y := by
  refine fun _ => ⟨advance y 11,fun k _ => ?_⟩
  rw [inOrder]
  exact ((rightSign _).mp ((stableStart y 11 (by decide) honest history (k+1)).trans pulse)).1

/-- One source, genuinely signed unary lifts in every past admissible
chart, unlimited scalar calibration and infinitely many false billings.
At each displayed name this one source loses every *other* scalar copy. -/
theorem oldCalibration (H : ℕ) :
    ∃ y : Branch, aligned y ∧ remembers y ((H+13).factorial) ∧
      adjustable y ∧ byTime y ∧ byAngle y ∧
      (∀ n b, forwardReading (advance y n) b=0) ∧
      (∀ n, 2≤n → n≤H+11 → ∀ k, D (play y n k)=D (ofNat n)) ∧
      (∀ B, ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ D (advance y n)=1 ∧
        (∀ j, j≠1 → ¬compatiblePair (play y n j)) ∧ D (back y n)=0) := by
  obtain ⟨y,honest,stored,act,pres,none⟩ := oneOrbit _ (Nat.factorial_pos (H+13))
  have still (p : ℕ) (pr : Nat.Prime p) (cap : p≤H+13) : clean y p := by
    intro j
    have paid := stored j (p^j) (pow_pos pr.pos _) (pow_dvd_pow_of_dvd
      (Nat.dvd_factorial pr.pos cap) _)
    exact paid.1.trans (by rw [ofNat_val _ _ (pow_pos pr.pos _),Nat.zero_mod])
  have early := probesFromAnOldLight y ordinaryEleven.1 honest (fun p hp cost =>
    still p hp (by omega))
  refine ⟨y,honest,stored,early,act,pres,none,fun t lt recent =>
    stableStart _ _ lt honest (fun p hp level => still _ hp (by omega)),?_⟩
  intro B
  obtain ⟨n,large,⟨⟨older,hp,dead⟩,lit,_⟩,_⟩ :=
    act 1 1 B (by unfold FreshLaunch.admissible;decide)
  have fee := turnRow y n _ hp.pos
  rw [honest _ hp,Nat.zero_add] at fee
  have bright := (rightSign _).mpr ⟨lit,n,hp,Or.inl
    ((fee.dvd_iff (dvd_refl _)).mpr (dvd_refl _))⟩
  refine ⟨n,large,hp,dead,bright,?_,?_⟩
  · intro k again active
    rw [←launchOne] at lit
    exact dead (atTwoTurns honest hp.two_le again active lit).2
  by_contra charge
  exact dead (oppositeSupply _ _ hp.two_le honest (by rw [bright];decide) charge).2

theorem falseReflection (H : ℕ) :
    ∃ y : Branch, (∀ t, D (back y t) = -D (advance y t)) ∧
      (∀ t≤H, D (advance y t)=D (ofNat t)) ∧
      (∀ B, ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ D (advance y n)=1) ∧
      (∃ p, Nat.Prime p ∧ ∀ z, ∃ k<p+p, D (carryTo z y k)≠1) := by
  let T := H+5
  obtain ⟨t,_,pt,off,q,hi,hq,receipt,head,tail,_⟩ := Core.RepeatTape.rises T (T+2)
  let y := Core.OneCenter.center T
  have skew : y.val q≠0 := by
    intro eq
    have upper := (launchMarks pt hq receipt.1).2
    have bill := turnRow y t _ hq.pos
    rw [eq,Nat.zero_add] at bill
    exact hi.not_ge (Nat.le_of_dvd (by omega) (((bill.add_right 2).dvd_iff (dvd_refl _)).mp upper))
  refine ⟨y,Core.ReflectionTape.pairTape T (by unfold T;omega),?_,?_,q,hq,darkCut hq skew⟩
  · intro s pos
    by_cases entry : s=0
    · subst s
      exact (beginning T).1.trans (zeroRow _ (by decide)).symm
    exact (prefixTape T _ (by unfold T;omega : s≤T) (by omega)).1
  intro B
  obtain ⟨n,near,hp,dead,q,_,_,_,on,_⟩ := Core.RepeatTape.rises T B
  exact ⟨n,near,hp,dead,on⟩

end
end Core.ControlSeparation
