import Core.EchoCostLedger

/-!
# Signed completed scalar words beyond the positive bank
-/
namespace Core.SignedDebt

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
open Core.EchoCostLedger

open Core.SourceWord Core.SignedPeriod Core.ContactRepeat Core.SeatedWord
open Core.SameDisplacement Core.BothTimestamps Core.MovingRequest Core.UniqueScalar

def dueName (x : Branch) (p : ℕ) := if D x=1 then p else 0
def offsetName (x : Branch) (p : ℕ) := if D x=1 then 0 else p

theorem onePrice (x : Branch) (p : ℕ) (hp : Nat.Prime p) (s : ℕ) (arm : s=0 ∨ s=2)
    (tag : p∣x.val p+s) (active : D x≠0) (k : ℕ) :
    x.val (p^(k+1))+s+offsetName x p ≡ dueName x p [MOD p^(k+1)] := by
  rcases threeValues x with debt|miss|lit
  · rw [dueName,offsetName,if_neg (by rw [debt];decide),if_neg (by rw [debt];decide)]
    have small := reflection x p hp.pos
    have receipt : p ∣ (reverse x).val p+(2-s) := by
      apply (Nat.dvd_add_right tag).mp
      rwa [show x.val p+s+((reverse x).val p+(2-s))=x.val p+((reverse x).val p+2) by omega]
    have other := arrears _ _ hp (2-s) (by omega) receipt ((leftSign x).mp debt).1 k
    have seen := reflection x _ (pow_pos hp.pos (k+1))
    rw [show x.val (p^(k+1))+((reverse x).val (p^(k+1))+2)=
      x.val (p^(k+1))+s+((reverse x).val (p^(k+1))+(2-s)) by omega] at seen
    exact (other.symm.add_left _).trans (Nat.modEq_zero_iff_dvd.mpr seen)
  · exact (active miss).elim
  rw [dueName,offsetName,if_pos lit,if_pos lit,Nat.add_zero]
  exact arrears x p hp s arm tag ((rightSign _).mp lit).1 k

theorem cancelComponents (y : Branch) (p : ℕ) (hp : Nat.Prime p) (m i j a b c d : ℕ)
    (left : ∀ k, m+a+i*y.val (p^(k+1)) ≡ b [MOD p^(k+1)])
    (right : ∀ k, m+c+j*y.val (p^(k+1)) ≡ d [MOD p^(k+1)]) :
    j*(m+a)+i*d=i*(m+c)+j*b := by
  let k := j*(m+a)+i*d+i*(m+c)+j*b
  let M := p^(k+1)
  have large : j*(m+a)+i*d+i*(m+c)+j*b<M :=
    (Nat.lt_succ_self _).trans (Nat.lt_pow_self hp.one_lt)
  have row : j*(m+a)+i*d+(j*i)*y.val M ≡ i*(m+c)+j*b+(j*i)*y.val M [MOD M] := by
    have law := ((left k).mul_left j).add ((right k).mul_left i).symm
    rw [Nat.mul_add j _ (i*_ ),Nat.mul_add i _ (j*_ ),←Nat.mul_assoc j,←Nat.mul_assoc i,
      Nat.mul_comm i j, Nat.add_right_comm _ (_*y.val _),Nat.add_comm (j*b) _,
      Nat.add_right_comm _ (_*y.val _)] at law
    exact law
  exact (Nat.ModEq.add_right_cancel' _ row).eq_of_lt_of_lt (by omega) (by omega)

theorem actualDebt {y : Branch} {n p i j : ℕ} (pr : Nat.Prime p)
    (native : aligned y) (s : ℕ) (arm : s=0 ∨ s=2) (bill : p∣n+s)
    (lit : D (play y n i)≠0) (echo : D (play y n j)≠0) :
    j*(n+s+offsetName (play y n i) p)+i*dueName (play y n j) p =
    i*(n+s+offsetName (play y n j) p)+j*dueName (play y n i) p := by
  have ticket (v : ℕ) (glow : D (play y n v)≠0) (k : ℕ) :
      n+s+offsetName (play y n v) p+v*y.val (p^(k+1)) ≡
      dueName (play y n v) p [MOD p^(k+1)] := by
    have row := launch y n v _ pr.pos
    rw [native _ pr,Nat.mul_zero,Nat.add_zero] at row
    have self := onePrice _ p pr s arm (((row.add_right s).dvd_iff (dvd_refl _)).mpr bill) glow k
    have tape := ((launch y n v _ (pow_pos pr.pos (k+1))).add_right s).add_right
      (offsetName (play y n v) p)
    rw [Nat.add_right_comm n,Nat.add_right_comm _ (v*y.val _)] at tape
    exact tape.symm.trans self
  exact cancelComponents _ _ pr _ _ _ _ _ _ _ (ticket i lit) (ticket j echo)

end
end Core.SignedDebt
