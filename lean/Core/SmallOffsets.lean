import Core.CommonTickets

/-!
# Fresh component edits keeping both unit arms through an entire booked bank
-/
namespace Core.SmallOffsets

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
open Core.CommonTickets

open Core.SignedPeriod

def coverCost (S : Finset Branch) (H W : ℕ) :=
  W+H+H*(S.card+S.card+3)+8

theorem insideOffset (S : Finset Branch) (p : ℕ) (hp : Nat.Prime p)
    (budget : S.card+S.card+3<p) :
    ∃ d, 2<d ∧ d≤S.card+S.card+3 ∧ safe S p d := by
  classical
  let U := S.image (fun z => (p-z.val p)%p)
  let V := S.image (fun z => (p-((z.val p+2)%p))%p)
  let offer := Icc 3 (S.card+S.card+3)
  have cost : (U∪V).card<offer.card := by
    have right : V.card≤S.card := card_image_le
    have left : U.card≤S.card := card_image_le
    have bound := card_union_le U V
    rw [show offer=Icc 3 _ from rfl,Nat.card_Icc]
    omega
  obtain ⟨d,ok,free⟩ : ∃ d∈offer,d∉U∪V := by
    by_contra! bad
    exact cost.not_ge (card_le_card (show offer ⊆ U∪V from fun _ h => bad _ h))
  obtain ⟨great,small⟩ := mem_Icc.mp ok
  have low : d<p := by omega
  have erase (a : ℕ) (due : p∣d+a) : (p-a%p)%p=d := by
    have enough := Nat.mod_lt a hp.pos
    have bill : p∣d+a%p := (((Nat.mod_modEq a p).add_left d).dvd_iff (dvd_refl _)).mpr due
    have fee := Nat.le_of_dvd (by omega : 0<d+a%p) bill
    have sum : d+a%p=p := by
      by_contra bad
      have extra := Nat.le_of_dvd (by omega : 0<d+a%p-p) (Nat.dvd_sub bill (dvd_refl _))
      omega
    rw [show p-a%p=d by omega,Nat.mod_eq_of_lt low]
  refine ⟨d,by omega,small,fun z inS => ⟨?_,?_⟩⟩
  · intro tag
    have rule := erase _ tag
    rw [Nat.mod_eq_of_lt (z.lt _ hp.pos)] at rule
    exact free (mem_union_left V (mem_image.mpr ⟨z,inS,rule⟩))
  intro tag
  rw [Nat.add_assoc] at tag
  exact free (mem_union_right U (mem_image.mpr ⟨z,inS,erase _ tag⟩))

def smallChange (S : Finset Branch) (p : ℕ) :=
  if e : ∃ d, 2<d ∧ d≤S.card+S.card+3 ∧ safe S p d then e.choose else 0

theorem testedChange (S : Finset Branch) (p : ℕ) (hp : Nat.Prime p)
    (cost : S.card+S.card+3<p) :
    2<smallChange S p ∧ smallChange S p≤S.card+S.card+3 ∧ safe S p (smallChange S p) := by
  have supply := insideOffset S p hp cost
  rw [smallChange,dif_pos supply]
  exact supply.choose_spec

theorem freshUpper (n L : ℕ) (names : unsignedLabel L n)
    (p : ℕ) (hp : Nat.Prime p) (charge : p∣n+2) : L<p := by
  by_contra! prev
  have bill := Nat.dvd_factorial hp.pos prev
  exact hp.not_dvd_one ((names.2.2.dvd_iff bill).mp charge)

theorem noUpperHere (S : Finset Branch) (H W n p k : ℕ)
    (hp : Nat.Prime p) (small : coverCost S H W < p) (owe : p∣n+2)
    (bound : 1≤k) (rangeK : k≤H) :
    ¬p∣n+k*smallChange S p ∧ ¬p∣n+k*smallChange S p+2 := by
  unfold coverCost at small
  have floor := Nat.le_mul_of_pos_left (S.card+S.card+3) (show 0<H by omega)
  obtain ⟨late,top,_⟩ := testedChange S p hp (by omega)
  have hi := Nat.mul_le_mul rangeK top
  have low := Nat.le_mul_of_pos_left (smallChange S p) bound
  let u := k*smallChange S p
  have upper : 2<u ∧ u<p := by unfold u;omega
  constructor
  · intro mark
    have charge := Nat.dvd_sub mark owe
    rw [show n+k*smallChange S p-(n+2)=u-2 by change n+u-(n+2)=_;omega] at charge
    exact (Nat.le_of_dvd (by omega) charge).not_gt (by omega)
  intro mark
  rw [Nat.add_right_comm] at mark
  exact upper.2.not_ge (Nat.le_of_dvd (by omega : 0<u) ((Nat.dvd_add_right owe).mp mark))

end
end Core.SmallOffsets
