import Core.ReflectionTape

/-!
# The exact phase where reflection on the completed dual would calibrate a physical name
-/
namespace Core.WholeMirror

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
open Core.ReflectionTape

open Core.SignedPeriod Core.ContactRepeat Core.AffineRow Core.WholeReturn
open Core.CounterTurn Core.OneCenter Core.RepeatTape Core.SingleOrbit Core.OrbitFailure

/-- Apply exactly the same displacements to every component before contracting
the ports. Neither reading requires a launch list. -/
def globalReflection (y : Branch) : Prop :=
  ∀ z, D (together y (reverse z))= -D (together y z)

theorem swaps (x y : Branch) : together x y=together y x := by
  apply byRows
  intro M h
  simp only [together,Nat.add_comm (x.val M) (y.val M)]

theorem centerSum (x y : Branch) :
    together y (reverse (together x y))=reverse x := by
  apply byRows
  intro M h
  let r := (reverse (together x y)).val M
  have base := Nat.modEq_zero_iff_dvd.mpr (reflection x M h)
  have rotated := Nat.modEq_zero_iff_dvd.mpr (reflection (together x y) M h)
  have cost := (joinRow x y M h).symm.add_right (r+2)
  have value := (joinRow y (reverse (together x y)) M h).add_right 2
  let u := together y (reverse (together x y))
  have bill : x.val M+(u.val M+2) ≡ 0 [MOD M] := by
    have seen := (value.add_left (x.val M))
    exact seen.trans (by
      rw [show x.val M+(y.val M+(reverse (together x y)).val M+2)=
        x.val M+y.val M+(r+2) by unfold r;omega]
      exact cost.trans rotated)
  have pair := Nat.ModEq.add_right_cancel' 2
    (Nat.ModEq.add_left_cancel' (x.val M) (bill.trans base.symm))
  exact pair.eq_of_lt_of_lt (u.lt _ h) ((reverse _).lt _ h)

theorem doubleStep (x y : Branch) :
    together x (repeatTurn y 2)=together y (together x y) := by
  have start := successor x y 1
  rw [single] at start
  exact start.trans (swaps _ _)

/-- Reflection on the completed group is a period question for twice
the displacement. It therefore cannot identify even the first binary digit. -/
theorem allReflection (y : Branch) :
    globalReflection y ↔ ∀ p, Nat.Prime p → p≠2 → clean y p := by
  have double : neutral (repeatTurn y 2) ↔ ∀ p, Nat.Prime p → p≠2 → clean y p := by
    constructor
    · intro law p hp odd j
      have bad : ¬p∣2 := fun d => odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp d)
      have ok := (hp.coprime_iff_not_dvd.mpr bad).pow_left j
      have ticket := (law.2 _ hp odd j)
      change 2*y.val (p^j)%(p^j)=0 at ticket
      exact Nat.eq_zero_of_dvd_of_lt (ok.dvd_of_dvd_mul_left (Nat.dvd_of_mod_eq_zero ticket))
        (y.lt _ (pow_pos hp.pos _))
    intro oddClean
    exact ⟨Nat.mod_eq_zero_of_dvd (dvd_mul_right 2 (y.val 2)),fun p hp odd k => by
      simp only [repeatTurn,oddClean _ hp odd k,Nat.mul_zero,Nat.zero_mod]⟩
  rw [←double,←periods]
  constructor
  · intro law x
    have row := law (together x y)
    rw [centerSum,turnOver,neg_inj] at row
    rw [doubleStep]
    exact row.symm
  intro period z
  have row := period (reverse (together y z))
  rw [doubleStep,swaps (reverse (together y z)) y,swaps y z,centerSum,turnOver] at row
  rw [swaps y z];exact row

theorem wholeRegistration (y : Branch) (n : ℕ) (lit : D (advance y n)=1) :
    (globalReflection y ∧ atTwo y) ↔ y=ofNat 0 := by
  constructor
  · rintro ⟨mirror,raw⟩
    have names := (Core.RotorChecks.recover _).mpr ((allReflection _).mp mirror)
    have reg := historicalOnSigned (advance y n) n lit
    rw [resetRow] at reg
    have cleanAt := reg.mp ⟨names,raw⟩
    apply byRows
    intro M h
    have pay := moved (advance y n) n M h
    rw [resetRow,cleanAt,ofNat_val _ _ h] at pay
    rw [ofNat_val _ _ h,Nat.zero_mod]
    have same := Nat.ModEq.add_right_cancel' n (show y.val M+n ≡ 0+n [MOD M] by
      rw [Nat.zero_add];exact pay.trans (Nat.mod_modEq _ _))
    exact same.eq_of_lt_of_lt (y.lt _ h) h
  rintro rfl
  refine ⟨(allReflection _).mpr (fun p hp _ k => ?_),?_⟩
  · rw [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]
  exact (through _).mpr (by
    intro p k hp
    rw [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod,Nat.zero_add]
    exact localFlank_of_prime hp Nat.prime_two)

theorem integerSupply (B : ℕ) (old : 0<B) :
    (∃ y, globalReflection y ∧ ∃ n>B, D (advance y n)=1) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  rw [←selfSuffices _ old]
  constructor
  · rintro ⟨y,all,n,late,lit⟩
    exact ⟨advance y n,lit,n,late,by rw [resetRow];exact (Core.RotorChecks.recover _).mpr ((allReflection _).mp all)⟩
  rintro ⟨x,paid,n,late,debit⟩
  exact ⟨origin x n,(allReflection _).mpr ((Core.RotorChecks.recover _).mp debit),
    n,late,by rw [arrives];exact paid⟩

/-- Equality restricted to both ordinary half-lines does not extend by
density. Indeed each of the examples has a full-address violation. -/
theorem breaksSomewhere (T : ℕ) :
    ∃ z, D (together (center T) (reverse z)) ≠ -D (together (center T) z) := by
  by_contra! passes
  obtain ⟨n,_,hp,dead,q,high,hq,due,lit,_⟩ := rises T 0
  have stable := (allReflection _).mp passes
  have price := turnRow (center T) n _ hq.pos
  have upper := (launchMarks hp hq due.1).2
  have reset := stable q hq (by omega) 1
  rw [pow_one] at reset
  rw [reset,Nat.zero_add] at price
  exact high.not_ge (Nat.le_of_dvd (by omega)
    (((price.add_right 2).dvd_iff (dvd_refl _ )).mp upper))

end
end Core.WholeMirror
