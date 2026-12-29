import Core.RepeatTape

/-!
# Exact measured prehistory and reflection at both ordinary turns
-/
namespace Core.TapePrefix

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
open Core.RepeatTape

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.OrbitFailure
open Core.CounterTurn Core.JointBooking Core.SilentSlot Core.FreshSilence Core.TurnBook
open Core.OneCenter

theorem oldObservations (x : Branch) (b : ℕ) (tail : ∀ p, Nat.Prime p → b<p → ¬markedAt x p) :
    observe x b := by
  obtain ⟨_,h,k⟩ := ticket x
  constructor
  · intro loss
    obtain ⟨p,_,pr,fee⟩ := h loss
    exact ⟨p,le_of_not_gt fun late => fee (quietSite _ _ pr (tail _ pr late)),pr,fee⟩
  intro paid
  obtain ⟨p,_,pr,fee⟩ := k paid
  exact ⟨p,le_of_not_gt fun late => tail _ pr late fee,pr,fee⟩

theorem prefixTape (T t : ℕ) (past : t≤T) (good : 0<t) :
    D (advance (center T) t)=D (ofNat t) ∧
    D (back (center T) t)=D (reverse (ofNat t)) := by
  let y := center T
  let C := T+5
  have upper (p : ℕ) (pr : Nat.Prime p) (tall : C<p) : ¬markedAt (ofNat t) p := by
    rw [markedAt,ofNat_val _ _ pr.pos,Nat.mod_eq_of_lt (by unfold C at *;omega)]
    exact fun bill => bill.elim
      (fun h => (Nat.le_of_dvd good h).not_gt (by unfold C at *;omega))
      (fun h => (Nat.le_of_dvd (by omega) h).not_gt (by unfold C at *;omega))
  have front := oldObservations _ _ upper
  have rear := oldObservations (reverse (ofNat t)) C
    (fun p hp high => mirrorFee _ _ hp (upper _ hp high))
  have unchanged (z : Branch) (p : ℕ) (pr : Nat.Prime p) (free : clean y p) :
      sameP (together y z) z p := by
    intro k
    have pm := pow_pos pr.pos k
    simp only [together,if_neg pm.ne',free k,Nat.zero_add,Nat.mod_eq_of_lt (z.lt _ pm)]
  have cleanAt (p : ℕ) (pr : Nat.Prime p) (tiny : p≤C) : clean y p := by
    intro k
    rw [held T 0 p pr tiny]
    change (ofNat 0).val _=0
    rw [ofNat_val _ _ (pow_pos pr.pos _),Nat.zero_mod]
  have reports (z : Branch) (lit : observe z C) (dark : observe (reverse z) C)
      (skip : ∀ p, Nat.Prime p → C<p → clean y p ∨ ¬markedAt (together y z) p) :
      D (together y z)=D z :=
    (fourReports _ _ _ lit dark (fun p pr early => unchanged _ _ pr (cleanAt _ pr early))
      (fun p pr => by
        by_cases small : p≤C
        · exact Or.inl (unchanged _ _ pr (cleanAt _ pr small))
        exact (skip _ pr (by omega)).imp (unchanged _ _ pr) id)).2.2
  have present : t∈(history T 0).kept := mem_range.mpr (Nat.lt_succ_of_le past)
  have both (p : ℕ) (pr : Nat.Prime p) (large : C<p) : guardAt y t p :=
    shielded T 0 _ present _ pr large
  rw [←atNameRow,fixedBack]
  constructor
  · refine reports _ front rear fun p pr large => ?_
    rw [atNameRow];exact (both _ pr large).imp_right And.left
  · refine reports _ rear (by rw [reverseTwice];exact front) fun p pr large => ?_
    rw [←fixedBack];exact (both _ pr large).imp_right And.right

theorem zeroRow (x : Branch) (fee : x.val 2=0) : D x=0 := by
  have dark : ¬compatiblePair x := fun a => by have := binaryInput _ a;omega
  have bright := reflection x 2 (by decide)
  rw [fee] at bright
  have dim : ¬compatiblePair (reverse x) := fun a => by
    rw [binaryInput _ a] at bright
    norm_num at bright
  rw [difference,if_neg dark,if_neg dim];rfl

theorem beginning (T : ℕ) :
    D (advance (center T) 0)=0 ∧ D (back (center T) 0)=0 := by
  have binary := held T 0 2 Nat.prime_two (by change 2≤T+5;omega) 1
  change (center T).val (2^1)= (ofNat 0).val (2^1) at binary
  rw [pow_one,ofNat_val _ _ (by decide),Nat.zero_mod] at binary
  have rear := moved (center T) 2 2 (by decide)
  have front := turnRow (center T) 0 2 (by decide)
  rw [binary] at front rear
  refine ⟨zeroRow _ ?_,zeroRow _ ?_⟩
  · have := (advance (center T) 0).lt 2 (by decide)
    unfold Nat.ModEq at front;omega
  change (origin (center T) 2).val 2=0
  have := (origin (center T) 2).lt 2 (by decide)
  unfold Nat.ModEq at rear;omega

end
end Core.TapePrefix
