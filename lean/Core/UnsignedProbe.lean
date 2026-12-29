import Core.UniqueScalar

/-!
# Even a reading of unknown sign forces the same bodily first digits
-/
namespace Core.UnsignedProbe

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
open Core.UniqueScalar

open Core.SourceWord Core.MovingRequest Core.SameDisplacement Core.BothTimestamps
open Core.SignedPeriod Core.SilentReference Core.AffineRow

def noPause (y : Branch) : Prop :=
  ∀ H, ∃ z : Branch, ∀ k<H, D (carryTo z y k)≠0

theorem classPrice (y : Branch) (p : ℕ) (hp : Nat.Prime p) (x : Branch)
    (silent : ∀ k<p+p+p, D (carryTo x y k)≠0) : y.val p=0 := by
  by_contra falseDigit
  obtain ⟨i,short,tag⟩ := lands _ _ _ hp falseDigit
  let a := carryTo x y i
  let b := carryTo x y (i+p)
  let z := carryTo x y (i+p+p)
  have due : p∣a.val p := by rw [show a.val p=0 from tag];exact dvd_zero _
  have move (v : Branch) : (carryTo v y p).val p=v.val p := by
    have bill := carryLaw v y p p hp.pos
    have straight := (dvd_mul_right p (y.val p)).modEq_zero_nat.add_left (v.val p)
    rw [Nat.add_zero] at straight
    exact (bill.trans straight).eq_of_lt_of_lt ((carryTo _ _ _).lt _ hp.pos) (v.lt _ hp.pos)
  have movedB : b.val p=a.val p := by unfold b;rw [counted];exact move _
  have movedZ : z.val p=b.val p := by unfold z;rw [counted];exact move _
  have air := eitherDebt a p hp 0 (Or.inl rfl) (by simpa using due)
    (silent i (by omega)) 1
  have gas := eitherDebt b p hp 0 (Or.inl rfl) (by simpa only [Nat.add_zero,movedB] using due)
    (silent (i+p) (by omega)) 1
  have glow := eitherDebt z p hp 0 (Or.inl rfl)
    (by simpa only [Nat.add_zero,movedZ,movedB] using due)
    (silent (i+p+p) (by omega)) 1
  let M := p^2
  have quit (t : ℕ) (small : 0<t) (narrow : t<p)
      (risk : (carryTo x y i).val M ≡ (carryTo x y (i+t*p)).val M [MOD M]) : False := by
    rw [counted] at risk
    have row := carryLaw a y (t*p) M (pow_pos hp.pos _)
    have blank := Nat.ModEq.add_left_cancel' (a.val M)
      (show a.val M+(t*p)*y.val M ≡ a.val M+0 [MOD M]
        by rw [Nat.add_zero];exact row.symm.trans risk.symm)
    have cost : p*p ∣ p*(t*y.val M) := by
      have recpt := Nat.modEq_zero_iff_dvd.mp blank
      rw [Nat.mul_comm t p,Nat.mul_assoc] at recpt
      rw [←pow_two];exact recpt
    have line := hp.dvd_mul.mp ((Nat.mul_dvd_mul_iff_left hp.pos).mp cost)
    have forced := line.resolve_left (fun wrong => narrow.not_ge (Nat.le_of_dvd small wrong))
    have digit := reduceRow y hp.pos (pow_pos hp.pos 2) (dvd_pow_self _ (by decide : 2≠0))
    exact falseDigit (Nat.eq_zero_of_dvd_of_lt ((digit.dvd_iff (dvd_refl _)).mp forced)
      (y.lt _ hp.pos))
  have extra := hp.two_le
  have sameAB (u v : ℕ) (l : u+0 ≡ p [MOD M] ∨ u+0+p ≡ 0 [MOD M])
      (r : v+0 ≡ p [MOD M] ∨ v+0+p ≡ 0 [MOD M])
      (pref : u+0 ≡ p [MOD M] ↔ v+0 ≡ p [MOD M]) : u ≡ v [MOD M] := by
    by_cases here : u+0 ≡ p [MOD M]
    · exact here.trans
        ((pref.mp here).symm)
    exact Nat.ModEq.add_right_cancel' p ((l.resolve_left here).trans
      (r.resolve_left (mt pref.mpr here)).symm)
  have reject : ¬a.val M ≡ b.val M [MOD M] := by
    intro hit
    apply quit 1 (by decide) hp.one_lt
    rw [Nat.one_mul]
    exact hit
  have exceptTwo (f : Branch) (active : D f≠0)
      (tagged : p∣f.val p) : p≠2 := by
    intro two
    subst p
    rcases threeValues f with side|no|hot
    · have line := reflection f 2 (by decide)
      rw [binaryInput _ ((leftSign _).mp side).1] at line
      omega
    · exact active no
    rw [binaryInput _ ((rightSign _).mp hot).1] at tagged
    norm_num at tagged
  have three : 2<p := lt_of_le_of_ne extra (exceptTwo a (silent _ (by omega)) due).symm
  have larger : ¬a.val M ≡ z.val M [MOD M] := by
    intro hit
    apply quit 2 (by decide) three
    rw [Nat.two_mul,←Nat.add_assoc]
    exact hit
  have pair : ¬b.val M ≡ z.val M [MOD M] := by
    intro hit
    have high : (carryTo a y p).val M ≡ (carryTo b y p).val M [MOD M] := by
      unfold a b
      rw [←counted,←counted]
      exact hit
    exact reject (Nat.ModEq.add_right_cancel' (p*y.val M)
      ((carryLaw a y p M (pow_pos hp.pos _)).symm.trans (high.trans (carryLaw b y p M (pow_pos hp.pos _)))))
  have order (u v : ℕ) (price : u ≡ p [MOD M] ∨ u+p ≡ 0 [MOD M])
      (more : v ≡ p [MOD M] ∨ v+p ≡ 0 [MOD M]) (avoid : ¬u ≡ v [MOD M]) :
      ¬(u ≡ p [MOD M] ↔ v ≡ p [MOD M]) := fun h => avoid (sameAB u v price more h)
  simp only [Nat.add_zero] at air gas glow
  have aa := order _ _ air gas reject
  have bb := order _ _ gas glow pair
  have cc := order _ _ air glow larger
  tauto

end
end Core.UnsignedProbe
