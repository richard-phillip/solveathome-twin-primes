import Core.ClockKernel

/-!
# One positive return preserves both native products on every completed reading
-/
namespace Core.ScalarSymmetry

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
open Core.ClockKernel

open Core.OrbitLedger Core.HeldRow Core.OrbitEdit Core.OrbitFailure Core.SignedPeriod
open Core.SignedPresets Core.ContactRepeat Core.SourceWord Core.AffineRow Core.MovingRequest
open Core.ReceiptKernel Core.PaidFortySeven Core.UnexportedPulse
open Core.OnePaidPilot Core.CounterTurn Core.SeatedWord Core.UnsignedProbe Core.NativeTransfer
open Core.TapeRepeat Core.SelfSquareEcho Core.FaithfulPhase Core.WholeReprise Core.SilentReference

def readAt (x y u : Branch) : Branch := together x (scaleBy u y)

def bothArms (x y u : Branch) : Prop :=
  ∀ v, J (readAt x y (together v u))=J (readAt x y v) ∧
    J (reverse (readAt x y (together v u)))=J (reverse (readAt x y v))

theorem originRead (x y : Branch) : readAt x y (ofNat 0)=x := by
  apply byRows
  intro M pos
  have receipt := (joinRow x (scaleBy (ofNat 0) y) M pos).trans
    ((productRow (ofNat 0) y M).add_left _)
  rw [ofNat_val _ _ pos,Nat.zero_mod,Nat.zero_mul,Nat.add_zero] at receipt
  exact receipt.eq_of_lt_of_lt ((readAt _ _ _).lt M pos) (x.lt _ pos)

theorem balance (x y v u : Branch) :
    readAt x y (together v u)=together (readAt x y v) (scaleBy u y) := by
  apply byRows
  intro M pos
  have line (t : Branch) : (readAt x y t).val M ≡ x.val M+t.val M*y.val M [MOD M] :=
    (joinRow _ _ _ pos).trans ((productRow _ _ _).add_left _)
  have total := (line (together v u)).trans (((joinRow v u _ pos).mul_right _).add_left _)
  rw [Nat.add_mul,←Nat.add_assoc] at total
  exact (total.trans ((joinRow (readAt x y v) (scaleBy u y) _ pos).trans
    ((line v).add (productRow u y M))).symm).eq_of_lt_of_lt
    ((readAt _ _ _).lt _ pos) ((together _ _).lt _ pos)

theorem portChange {z w : Branch}
    (same : ∀ p, Nat.Prime p → ¬markedAt z p →
      ¬markedAt w p)
    (equal : ∀ p, Nat.Prime p → markedAt z p →
      ∀ k, w.val (p^k)=z.val (p^k)) :
    compatiblePair z → compatiblePair w := by
  intro good p j hp
  by_cases pay : markedAt z p
  · rw [equal _ hp pay]
    exact good p j hp
  have free := same _ hp pay
  have row := reduceRow w hp.pos (pow_pos hp.pos (j+1)) (dvd_pow_self p (by omega : j+1≠0))
  exact ⟨Or.inl (fun charge => free (Or.inl ((row.dvd_iff (dvd_refl _)).mp charge))),
    Or.inl (fun charge => free (Or.inr (((row.add_right 2).dvd_iff (dvd_refl _)).mp charge)))⟩

theorem transfer {z w : Branch}
    (cost : ∀ p, Nat.Prime p → (markedAt z p ↔ markedAt w p))
    (equal : ∀ p, Nat.Prime p → markedAt z p → ∀ k, w.val (p^k)=z.val (p^k)) :
    J w=J z := by
  have seats : compatiblePair w ↔ compatiblePair z :=
    ⟨portChange (fun p hp h => mt (cost _ hp).mp h)
        (fun p hp tag k => (equal _ hp ((cost p hp).mpr tag) k).symm),
     portChange (fun p hp h => mt (cost _ hp).mpr h) equal⟩
  rw [localRead,localRead,seats]

theorem firstRow (x y : Branch) (row : aligned y) (v : Branch) (p : ℕ) (hp : Nat.Prime p) :
    (readAt x y v).val p=x.val p := by
  have bill := joinRow x (scaleBy v y) p hp.pos
  rw [settled v _ row _ hp,Nat.add_zero] at bill
  exact bill.eq_of_lt_of_lt ((readAt _ _ _).lt _ hp.pos) (x.lt _ hp.pos)

theorem allReadings {x y : Branch} (hit : D x=1) (held : aligned y) (u : Branch) :
    u∈lightSet x y ↔ bothArms x y u := by
  constructor
  · intro yes v
    let z := readAt x y v
    let w := readAt x y (together v u)
    have stamp (t : Branch) (p : ℕ) (hp : Nat.Prime p) :
        markedAt (readAt x y t) p ↔ markedAt x p := by
      unfold markedAt
      rw [firstRow _ _ held _ _ hp]
    have same (p : ℕ) (hp : Nat.Prime p) : markedAt z p ↔ markedAt w p :=
      (stamp v _ hp).trans (stamp _ _ hp).symm
    have bill := (paidPrice x _ (settled u _ held) hit).mp yes
    have fix (p : ℕ) (hp : Nat.Prime p) (cost : markedAt z p) (k : ℕ) :
        w.val (p^k)=z.val (p^k) := by
      have pos := pow_pos hp.pos k
      have test := joinRow z (scaleBy u y) _ pos
      rw [bill _ hp ((stamp _ _ hp).mp cost) k,Nat.add_zero] at test
      unfold w
      rw [balance]
      exact test.eq_of_lt_of_lt ((together _ _).lt _ pos) (z.lt _ pos)
    have back (t : Branch) (p : ℕ) (hp : Nat.Prime p) :
        markedAt (reverse t) p ↔ markedAt t p := by
      constructor
      · exact fun a => by_contra fun bad => mirrorFee t p hp bad a
      intro fee
      by_contra lost
      have twice := mirrorFee _ p hp lost
      rw [reverseTwice] at twice
      exact twice fee
    refine ⟨transfer same fix,transfer (z:=reverse z) (w:=reverse w)
      (fun p hp => (back _ _ hp).trans ((same _ hp).trans (back _ _ hp).symm)) ?_⟩
    intro p hp tap k
    simp only [reverse,fix p hp ((back _ _ hp).mp tap) k]
  intro period
  obtain ⟨forward,back⟩ := period (ofNat 0)
  have orig : together (ofNat 0) u=u := by
    apply byRows
    intro M pos
    have row := joinRow (ofNat 0) u M pos
    rw [ofNat_val _ _ pos,Nat.zero_mod,Nat.zero_add] at row
    exact row.eq_of_lt_of_lt ((together _ _).lt _ pos) (u.lt _ pos)
  rw [orig,originRead] at forward back
  change D (readAt x y u)=1
  rw [D,forward,back]
  exact hit

end
end Core.ScalarSymmetry
