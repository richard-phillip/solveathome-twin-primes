import Core.ContactRepeat

/-!
# One finite block of repeated whole turns on a prime component
-/
namespace Core.AffineRow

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
open Core.ContactRepeat

open Core.SignedPeriod

theorem counted (x y : Branch) (j k : ℕ) :
    carryTo x y (j+k)=carryTo (carryTo x y j) y k := by
  apply byRows
  intro M pos
  have row := carryLaw x y (j+k) M pos
  rw [Nat.add_mul,←Nat.add_assoc] at row
  have next := (carryLaw (carryTo x y j) y k _ pos).trans
    ((carryLaw x y j _ pos).add_right _)
  exact (row.trans next.symm).eq_of_lt_of_lt ((carryTo x y _).lt _ pos)
    ((carryTo _ _ _).lt _ pos)

theorem lands (x y : Branch) (p : ℕ) (hp : Nat.Prime p) (unit : y.val p≠0) :
    ∃ j<p, (carryTo x y j).val p=0 := by
  let f := fun j : ℕ => (carryTo x y j).val p
  have invert : p.Coprime (y.val p) := hp.coprime_iff_not_dvd.mpr fun bill =>
    unit (Nat.eq_zero_of_dvd_of_lt bill (y.lt _ hp.pos))
  have rigid : Set.InjOn f (range p : Set ℕ) := by
    intro i left j right same
    have one := carryLaw x y i p hp.pos
    have two := carryLaw x y j p hp.pos
    rw [show (carryTo x y i).val p=(carryTo x y j).val p from same] at one
    have small := Nat.ModEq.add_left_cancel' _ (one.symm.trans two)
    rw [Nat.mul_comm i,Nat.mul_comm j] at small
    exact (Nat.ModEq.cancel_left_of_coprime invert small).eq_of_lt_of_lt
      (mem_range.mp left) (mem_range.mp right)
  have all : (range p).image f = range p := by
    apply eq_of_subset_of_card_le
    · intro b inB
      obtain ⟨j,_,rfl⟩ := mem_image.mp inB
      exact mem_range.mpr ((carryTo _ _ _).lt _ hp.pos)
    rw [card_image_of_injOn rigid]
  have display : 0 ∈ (range p).image f := by rw [all];exact mem_range.mpr hp.pos
  obtain ⟨j,hj,paid⟩ := mem_image.mp display
  exact ⟨j,mem_range.mp hj,paid⟩

theorem firstEscape (x y : Branch) (p : ℕ) (hp : Nat.Prime p)
    (run : ∀ k<p+p, compatiblePair (carryTo x y k)) :
    y.val p=0 := by
  by_contra bad
  obtain ⟨j,early,row⟩ := lands _ _ _ hp bad
  have lit := run (j+p) (by omega)
  rw [counted] at lit
  have due := fullCost _ _ _ hp (run j (by omega)) (Or.inl (by rw [row];exact dvd_zero _)) lit 1
  rw [pow_one] at due
  exact bad due

theorem zeroTimes (x y : Branch) : carryTo x y 0=x := by
  apply byRows
  intro M pos
  have row := carryLaw x y 0 M pos
  rw [Nat.zero_mul,Nat.add_zero] at row
  exact row.eq_of_lt_of_lt ((carryTo x y 0).lt _ pos) (x.lt _ pos)

def keepsAll (x y : Branch) : Prop :=
  ∀ k : ℕ, D (carryTo x y k)=1

/-- The only freedom on an uncharged odd ray is below its first digit.
At a charged component there is no free digit at all. -/
theorem wholeRepeat (x y : Branch) :
    keepsAll x y ↔ D x=1 ∧ (∀ p, Nat.Prime p → y.val p=0) ∧
      ∀ p, Nat.Prime p → markedAt x p → clean y p := by
  constructor
  · intro packet
    have first := packet 0
    rw [zeroTimes] at first
    have accepted (k : ℕ) := ((rightSign _).mp (packet k)).1
    exact ⟨first,fun p hp => firstEscape x y p hp (fun j _ => accepted j),
      fun p hp charge => fullCost _ _ _ hp ((rightSign _).mp first).1 charge (accepted p)⟩
  rintro ⟨lit,initial,marked⟩ k
  obtain ⟨good,p,hp,seat⟩ := (rightSign x).mp lit
  have same (r : ℕ) (pr : Nat.Prime r) : (carryTo x y k).val r=x.val r := by
    have law := carryLaw x y k r pr.pos
    rw [initial _ pr,Nat.mul_zero,Nat.add_zero] at law
    exact law.eq_of_lt_of_lt ((carryTo x y k).lt _ pr.pos) (x.lt _ pr.pos)
  apply (rightSign _).mpr
  refine ⟨?_,p,hp,by rwa [same _ hp]⟩
  intro r j pr
  by_cases tag : markedAt x r
  · have pos := pow_pos pr.pos (j+1)
    have bill := carryLaw x y k _ pos
    rw [marked _ pr tag _,Nat.mul_zero,Nat.add_zero] at bill
    rw [bill.eq_of_lt_of_lt ((carryTo x y k).lt _ pos) (x.lt _ pos)]
    exact good _ _ pr
  apply Core.OrbitFailure.quietSite _ _ pr _ j
  rw [markedAt,same _ pr]
  exact tag

end
end Core.AffineRow
