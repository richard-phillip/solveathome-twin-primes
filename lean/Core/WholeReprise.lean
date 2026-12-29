import Core.NameChorus

/-!
# Internal clock multiplication and the one signed return that inspects every occupied upper
-/
namespace Core.WholeReprise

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
open Core.NameChorus

open Core.SignedPeriod Core.ContactRepeat Core.WholeReturn Core.CounterTurn

/-- The common time is x+(x+1)y on the branch, so the registered read
is x+(x+2)y. It uses the actual upper row as its scalar, without a
separate guessed self or different clock for a different arm. -/
def scaleBy (a y : Branch) : Branch where
  val M := (a.val M*y.val M)%M
  zero := by simp [y.zero]
  lt M pos := Nat.mod_lt _ pos
  reduce D M pd pm d := by
    rw [Nat.mod_mod_of_dvd _ d]
    exact (reduceRow a pd pm d).mul (reduceRow y pd pm d)

def settle (x : Branch) (n : ℕ) :=
  together x (scaleBy (advance x 2) (origin x n))

theorem throughOne (x : Branch) (n M : ℕ) (pos : 0<M) :
    (settle x n).val M ≡ x.val M+(x.val M+2)*(origin x n).val M [MOD M] := by
  have due : (scaleBy (advance x 2) (origin x n)).val M ≡
      (x.val M+2)*(origin x n).val M [MOD M] :=
    (Nat.mod_modEq _ _).trans ((turnRow _ _ _ pos).mul_right _)
  exact (joinRow _ _ _ pos).trans (due.add_left _)

theorem nameAt (x : Branch) (p : ℕ) (hp : Nat.Prime p) (live : compatiblePair x)
    (tag : p∣x.val p+2) (k : ℕ) : x.val (p^(k+1))+2 ≡ p [MOD p^(k+1)] := by
  have sub := dvd_pow_self p (by omega : k+1≠0)
  have step := (reduceRow x hp.pos (pow_pos hp.pos _) sub).add_right 2
  exact (live p k hp).2.resolve_left
    (not_not.mpr ((step.dvd_iff (dvd_refl _)).mpr tag))

theorem scarce (x : Branch) (n q : ℕ) (hq : Nat.Prime q) (live : compatiblePair x)
    (price : q∣x.val q+2) (k : ℕ) :
    (settle x n).val (q^(k+1))=(carryTo x (origin x n) q).val (q^(k+1)) := by
  have on := pow_pos hq.pos (k+1)
  have face := (throughOne x n _ on).trans (((nameAt x _ hq live price k).mul_right _).add_left _)
  exact (face.trans (carryLaw _ _ _ _ on).symm).eq_of_lt_of_lt ((settle _ _).lt _ on)
    ((carryTo _ _ _).lt _ on)

theorem upperTurn (x : Branch) (n q : ℕ) (hq : Nat.Prime q)
    (live : compatiblePair x) (price : q∣x.val q+2)
    (second : compatiblePair (settle x n)) : q=n+2 := by
  let z := carryTo x (origin x n) q
  have owner : markedAt x q := Or.inr price
  have rebound := carryLaw x (origin x n) q q hq.pos
  have zeroBill := (dvd_mul_right q ((origin x n).val q)).modEq_zero_nat.add_left (x.val q)
  rw [Nat.add_zero] at zeroBill
  have covered : (settle x n).val q=x.val q := by
    have row := scarce x n q hq live price 0
    rw [zero_add,pow_one] at row
    exact row.trans ((rebound.trans zeroBill).eq_of_lt_of_lt (z.lt _ hq.pos) (x.lt _ hq.pos))
  have stable := sameSeat x (settle x n) q hq live second owner covered
  let j := n+2
  have big : n+2<q^(j+1) := (Nat.lt_succ_self j).trans (Nat.lt_pow_self hq.one_lt)
  have first := nameAt x q hq live price j
  have due : clean (origin x n) q := by
    intro k
    let M := q^(k+1)
    have yes := pow_pos hq.pos (k+1)
    have req := throughOne x n M yes
    rw [stable (k+1)] at req
    have bill := req.trans (((nameAt x q hq live price k).mul_right _).add_left _)
    have fall : q*((origin x n).val M) ≡ 0 [MOD M] :=
      Nat.ModEq.add_left_cancel' (x.val M) (by rw [Nat.add_zero];exact bill.symm)
    have priceRow : q^k∣(origin x n).val M := by
      have r := Nat.modEq_zero_iff_dvd.mp fall
      exact (Nat.mul_dvd_mul_iff_left hq.pos).mp
        (show q*q^k∣q*(origin x n).val M by rw [←pow_succ'];exact r)
    rw [←(origin _ _).reduce _ M (pow_pos hq.pos _) yes
      (pow_dvd_pow q (by omega : k≤k+1))]
    exact Nat.mod_eq_zero_of_dvd priceRow
  have priceRow := moved x n _ (pow_pos hq.pos (j+1))
  rw [due,Nat.zero_add] at priceRow
  exact ((priceRow.add_right 2).trans first).symm.eq_of_lt_of_lt
    (by simpa only [pow_one] using pow_lt_pow_right₀ hq.one_lt (show 1<j+1 by unfold j;omega)) big

end
end Core.WholeReprise
