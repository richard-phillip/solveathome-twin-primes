import Core.ScalarSymmetry

/-!
# An outstanding prime becomes an uncharged coordinate at every later surviving label
-/
namespace Core.FreeReading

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
open Core.ScalarSymmetry

open Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure Core.SignedPeriod
open Core.SignedPresets Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.ReceiptKernel Core.PaidFortySeven Core.UnexportedPulse
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference
open Core.ScalarSymmetry Core.SignedReturnCost Core.ControlSeparation Core.SparseCalibration
open Core.EarlierSelf Core.SeatedWord Core.UniqueSign

open Core.SameDisplacement

def outstanding (y : Branch) (n p : ℕ) := owes (advance y n) y p

theorem ownRow {y : Branch} (base : aligned y) (p n : ℕ) (hp : Nat.Prime p) :
    markedAt (advance y n) p ↔ p∣n ∨ p∣n+2 := by
  have row := turnRow y n p hp.pos
  rw [base p hp,Nat.zero_add] at row
  exact or_congr (row.dvd_iff (dvd_refl _)) ((row.add_right 2).dvd_iff (dvd_refl _))

theorem newDebt {y : Branch} (base : aligned y) (n : ℕ) (big : 2≤n)
    (hit : D (advance y n)=1) (wrong : ¬Nat.Prime (n+2)) :
    ∃ p, Nat.Prime p ∧ outstanding y n p := by
  by_contra lost
  have hot := (paidPrice _ y base hit).mpr (fun p hp fee => by
    by_contra debt
    exact lost ⟨p,hp,fee,debt⟩)
  rw [←single,inOrder] at hot
  exact wrong (atTwoTurns base big (by decide : 1+1≠1) ((rightSign _).mp hot).1
    (by rw [launchOne];exact ((rightSign _).mp hit).1)).2

theorem separate {y : Branch} (base : aligned y) (p : ℕ) (pr : Nat.Prime p)
    (n m : ℕ) (apart : n+2<m) (first : D (advance y n)=1)
    (next : D (advance y m)=1) (tag : markedAt (advance y n) p) :
    ¬ markedAt (advance y m) p := by
  intro second
  have left := (offsetPair _ _).mp ((rightSign _).mp first).1
  have right := (offsetPair _ _).mp ((rightSign _).mp next).1
  have conflict (s t : ℕ) (small : s<t) (g : hits y s) (h : hits y t) (a : p∣s) (b : p∣t) :
      False := small.ne (onlyOne _ _ _ _ pr
        (by rw [base _ pr,Nat.zero_add];exact a) (by rw [base _ pr,Nat.zero_add];exact b) g h)
  rcases (ownRow base _ _ pr).mp tag with l|h <;>
    rcases (ownRow base _ _ pr).mp second with a|b
  · exact conflict _ _ (by omega) left.1 right.1 l a
  · exact conflict _ _ (by omega) left.1 right.2 l b
  · exact conflict _ _ apart left.2 right.1 h a
  exact conflict _ _ (by omega) left.2 right.2 h b

def localClock (p : ℕ) (hp : Nat.Prime p) := splice p hp (ofNat 0) (ofNat 1)

theorem clockAway (p : ℕ) (hp : Nat.Prime p) (r : ℕ) (hr : Nat.Prime r)
    (off : r≠p) : clean (localClock p hp) r := by
  intro k
  have avoid : ¬p∣r := fun d => off (((Nat.dvd_prime hr).mp d).resolve_left hp.ne_one).symm
  have pos := pow_pos hr.pos k
  rw [localClock,offPrime _ _ _ _ _ pos (fun d => avoid (hp.dvd_of_dvd_pow d)),
    ofNat_val _ _ pos,Nat.zero_mod]

theorem changes (x y : Branch) (p : ℕ) (hp : Nat.Prime p) (moves : ¬clean y p) :
    readAt x y (localClock p hp)≠x := by
  intro same
  apply moves
  intro k
  let M := p^k
  have pos := pow_pos hp.pos k
  have line := (joinRow x (scaleBy (localClock p hp) y) M pos).trans
    ((productRow (localClock p hp) y M).add_left _)
  rw [show together _ _=x from same,localClock,atPrime,ofNat_val _ _ pos] at line
  have receipt := line.trans ((((Nat.mod_modEq 1 _).mul_right _).add_left (x.val M)))
  rw [Nat.one_mul] at receipt
  exact (Nat.ModEq.add_left_cancel' (x.val M) (show x.val M+y.val M ≡ x.val M+0 [MOD M] by
    rw [Nat.add_zero];exact receipt.symm)).eq_of_lt_of_lt (y.lt _ pos) pos

theorem armAt {y : Branch} (base : aligned y) (p : ℕ) (hp : Nat.Prime p)
    (n : ℕ) (live : D (advance y n)=1) (free : ¬markedAt (advance y n) p) :
    bothArms (advance y n) y (localClock p hp) := by
  rw [←allReadings live base,activeArms live base]
  exact fun r hr fee => clockAway _ hp _ hr (fun eq => free (eq ▸ fee.1))

theorem cleanScalar (n p : ℕ) (pr : Nat.Prime p) (free : clean (ofNat n) p) : n=0 := by
  have bound := Nat.lt_pow_self (n:=n+1) pr.one_lt
  have row := free (n+1)
  rw [ofNat_val _ _ (pow_pos pr.pos _),Nat.mod_eq_of_lt (by omega : n<p^(n+1))] at row
  exact row

end
end Core.FreeReading
