import Core.PersistentSign

/-!
# All exact common periods of the already subtracted whole reading
-/
namespace Core.SignedPeriod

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
open Core.PersistentSign

/-- A natural number of common displacements in the dual. The period
address y is fixed before choosing the count. -/
def repeatTurn (y : Branch) (k : ℕ) : Branch where
  val M := (k*y.val M)%M
  zero := by simp [y.zero]
  lt M pos := Nat.mod_lt _ pos
  reduce D M pd pm d := by
    rw [Nat.mod_mod_of_dvd _ d]
    exact (reduceRow y pd pm d).mul_left _

def carryTo (x y : Branch) (k : ℕ) := together x (repeatTurn y k)

theorem carryLaw (x y : Branch) (k M : ℕ) (pos : 0<M) :
    (carryTo x y k).val M ≡ x.val M+k*y.val M [MOD M] :=
  (joinRow _ _ _ pos).trans ((Nat.mod_modEq _ _).add_left _)

theorem oldRows (x y : Branch) (k : ℕ) {N M : ℕ} (pn : 0<N) (pm : 0<M) (d : N∣M) :
    (carryTo x y k).val M ≡ x.val N+k*y.val N [MOD N] :=
  ((carryLaw x y k _ pm).of_dvd d).trans
    ((reduceRow x pn pm d).add ((reduceRow y pn pm d).mul_left _))

theorem single (x y : Branch) : carryTo x y 1=together x y := by
  apply byRows
  intro M pos
  have row := carryLaw x y 1 M pos
  rw [one_mul] at row
  exact (row.trans (joinRow _ _ _ pos).symm).eq_of_lt_of_lt
    ((carryTo x y 1).lt _ pos) ((together x y).lt _ pos)

theorem successor (x y : Branch) (k : ℕ) :
    carryTo x y (k+1)=together (carryTo x y k) y := by
  apply byRows
  intro M pos
  have row := carryLaw x y (k+1) M pos
  rw [Nat.succ_mul,←Nat.add_assoc] at row
  have next := (joinRow (carryTo x y k) y _ pos).trans ((carryLaw x y k _ pos).add_right _)
  exact (row.trans next.symm).eq_of_lt_of_lt ((carryTo x y _).lt _ pos)
    ((together _ _).lt _ pos)

theorem backCarry (x y : Branch) (k : ℕ) :
    ∀ M>0, M∣(reverse (carryTo x y k)).val M+k*y.val M+x.val M+2 := by
  intro M pos
  have reflected := reflection (carryTo x y k) M pos
  have bill := ((carryLaw x y k M pos).add_right ((reverse (carryTo x y k)).val M+2)).dvd_iff
    (dvd_refl _)
  rw [show (reverse (carryTo x y k)).val M+k*y.val M+x.val M+2 =
    x.val M+k*y.val M+((reverse (carryTo x y k)).val M+2) by omega]
  exact bill.mp reflected

theorem nativeSame {x w : Branch} (seen : retained x w) :
    compatiblePair x ↔ compatiblePair w := by
  rw [allGates,allGates]
  exact ⟨fun lit M h => both (showAt seen M h) (lit _ h),
    fun lit M h => both (flip (showAt seen M h)) (lit _ h)⟩

theorem reflectedSame {x w : Branch} (seen : retained x w) :
    retained (reverse x) (reverse w) := by
  have point (m : ℕ) (pos : 0<m) (same : x.val m=w.val m) :
      (reverse x).val m=(reverse w).val m := by simp only [reverse,same]
  exact ⟨point 2 (by decide) seen.1,fun p hp odd k => point _ (pow_pos hp.pos _) (seen.2 _ hp odd k)⟩

theorem signSame {x w : Branch} (seen : retained x w) : D x=D w := by
  rw [difference,difference,nativeSame seen,nativeSame (reflectedSame seen)]

def neutral (y : Branch) : Prop :=
  y.val 2=0 ∧ ∀ p, Nat.Prime p → p≠2 → clean y p

theorem quietAddition {y : Branch} (ok : neutral y) (x : Branch) (k : ℕ) :
    retained (carryTo x y k) x := by
  have point (m : ℕ) (pos : 0<m) (free : y.val m=0) :
      (carryTo x y k).val m=x.val m := by
    have bill := carryLaw x y k m pos
    rw [free,Nat.mul_zero,Nat.add_zero] at bill
    exact bill.eq_of_lt_of_lt ((carryTo _ _ _).lt _ pos) (x.lt _ pos)
  exact ⟨point 2 (by decide) ok.1,
    fun p hp odd j => point _ (pow_pos hp.pos _) (ok.2 _ hp odd j)⟩

end
end Core.SignedPeriod
