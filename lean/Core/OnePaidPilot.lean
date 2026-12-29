import Core.TapeRepeat

/-!
# A complete diagnostic for signed calibration even when all sign labels are discarded
-/
namespace Core.OnePaidPilot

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
open Core.TapeRepeat

open Core.ContactRepeat Core.OrbitFailure Core.FreshSilence
open Core.SourceWord Core.SignedPeriod Core.SilentReference Core.SignedPresets
open Core.ContactRepeat Core.AffineRow Core.SameDisplacement Core.CounterTurn
open Core.HeldRow Core.OrbitEdit Core.OrbitFailure Core.UniqueScalar Core.WholeReturn
open Core.MovingRequest Core.UnsignedProbe Core.CounterTurn Core.TapeRepeat

def detector (p : ℕ) (hp : Nat.Prime p) :=
  splice p hp backwardUnit (ofNat p)

theorem singled (p : ℕ) (hp : Nat.Prime p) (odd : p≠2) :
    D (detector p hp)=1 ∧ ∀ r, Nat.Prime r → markedAt (detector p hp) r → r=p := by
  let x := detector p hp
  have raw (j : ℕ) : x.val (p^j) = p%(p^j) := by
    rw [show x=splice p hp backwardUnit (ofNat p) from rfl,atPrime,_root_.Core.ForwardPhase.ofNat_val _ _
      (pow_pos hp.pos _)]
  have bill : p∣x.val p := by
    have tag := raw 1
    rw [pow_one,Nat.mod_self] at tag
    rw [tag];exact dvd_zero _
  have other (r : ℕ) (pr : Nat.Prime r) (tag : markedAt x r) : r=p := by
    by_contra miss
    have previous := firstSame (Core.FreshSilence.elsewhere p hp backwardUnit (ofNat p) r pr miss)
    rw [markedAt,show x.val r=_ from previous] at tag
    have spare := blankOrigin (ofNat 0) 0 (fun r h => by rw [ofNat_val _ _ h.pos,
      Nat.zero_mod]) r pr
    rw [zeroTimes] at spare
    exact spare tag
  refine ⟨(rightSign _).mpr ⟨?_,p,hp,Or.inl bill⟩,other⟩
  intro r k pr
  by_cases here : r=p
  · subst r
    rw [raw]
    have fee : ¬p∣p+2 := fun d => odd
      ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp ((Nat.dvd_add_right (dvd_refl p)).mp d))
    have price := (Nat.mod_modEq p (p^(k+1))).add_right 2
    exact ⟨Or.inr (Nat.mod_modEq _ _),Or.inl fun give =>
      fee ((price.dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp give)⟩
  exact quietSite _ _ pr (fun charge => here (other _ pr charge)) k

theorem oddCharge (x : Branch) (showing : D x=1) :
    ∃ p, Nat.Prime p ∧ p≠2 ∧ markedAt x p := by
  obtain ⟨ok,p,pr,tag⟩ := (rightSign _).mp showing
  refine ⟨p,pr,?_,tag⟩
  intro even
  subst p
  rw [binaryInput _ ok] at tag
  norm_num at tag

theorem repeatedWitness (x y : Branch) (digit : aligned y)
    (i j : ℕ) (gap : i<j)
    (lit : D (carryTo x y i)≠0)
    (equal : D (carryTo x y i)=D (carryTo x y j)) :
    ∃ p, Nat.Prime p ∧ p≠2 ∧ clean y p := by
  rcases threeValues (carryTo x y i) with back|miss|front
  · have due := equal.symm.trans back
    obtain ⟨p,hp,odd,stamp⟩ := oddCharge _ (by rw [turnOver,back];decide :
      D (reverse (carryTo x y i))=1)
    have row (k : ℕ) :
        (reverse (carryTo x y k)).val p=(reverse x).val p := by
      simp only [reverse,namesStill digit k p hp]
    have receipt := sameSeat _ _ _ hp ((leftSign _).mp back).1 ((leftSign _).mp due).1 stamp
      ((row j).trans (row i).symm)
    have same : sameP (carryTo x y i) (carryTo x y j) p := by
      intro k
      let u := reverse (carryTo x y i)
      let v := reverse (carryTo x y j)
      have hold : sameP v u p := receipt
      have mirrored (s : Branch) (t : Branch) (price : sameP s t p) :
          sameP (reverse s) (reverse t) p := by intro j;simp only [reverse,price j]
      have bill := mirrored _ _ hold k
      unfold u v at bill
      rw [reverseTwice,reverseTwice] at bill
      exact bill.symm
    exact ⟨p,hp,odd,joinsOld _ _ _ hp _ _ gap same⟩
  · exact (lit miss).elim
  obtain ⟨p,hp,odd,fee⟩ := oddCharge _ front
  exact ⟨p,hp,odd,identicalCharges digit _ _ gap ((rightSign _).mp front).1
    ((rightSign _).mp (equal.symm.trans front)).1 p hp fee⟩

theorem endPrice (y : Branch) :
    noPause y ↔ aligned y ∧ ∃ p, Nat.Prime p ∧ p≠2 ∧ clean y p := by
  constructor
  · intro sustain
    have depth := (anchorPrice _).mp (unsignedGauge _ sustain)
    obtain ⟨x,word⟩ := sustain 3
    have tab (t : ℕ) (little : t<3) : D (carryTo x y t)= -1 ∨ D (carryTo x y t)=1 :=
      (threeValues _).imp_right (fun e => e.resolve_left (word _ little))
    have high := tab 0 (by decide)
    have mid := tab 1 (by decide)
    have low := tab 2 (by decide)
    have seat : ∃ i<3, ∃ j<3, i<j ∧ D (carryTo x y i)=D (carryTo x y j) := by
      by_cases turn : D (carryTo x y 0)=D (carryTo x y 1)
      · exact ⟨0,by decide,1,by decide,by decide,turn⟩
      by_cases next : D (carryTo x y 0)=D (carryTo x y 2)
      · exact ⟨0,by decide,2,by decide,by decide,next⟩
      exact ⟨1,by decide,2,by decide,by decide,by omega⟩
    obtain ⟨i,lo,j,hi,gap,record⟩ := seat
    exact ⟨depth,repeatedWitness x y depth i j gap (word _ lo) record⟩
  rintro ⟨honest,p,hp,odd,calm⟩ B
  have price := singled _ hp odd
  have run := (wholeRepeat _ y).mpr ⟨price.1,honest,fun r pr own => by
    rw [price.2 r pr own];exact calm⟩
  exact ⟨_,fun j _ => by rw [run j];decide⟩

end
end Core.OnePaidPilot
