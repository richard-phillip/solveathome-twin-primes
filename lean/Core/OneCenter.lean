import Core.TurnBook

/-!
# One complete origin for the two-sided ordinary translation law
-/
namespace Core.OneCenter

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
open Core.TurnBook

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.SingleScar
open Core.CounterTurn Core.JointBooking Core.SilentSlot Core.FreshSilence

def history (T : ℕ) : ℕ → Leaf T
  | 0 => opening T (T+5) (by omega)
  | i+1 => (addLeaf (history T i) (max 2 (T+i+1)) (by omega)).choose

theorem recorded (T i : ℕ) :
    extendsLeaf (max 2 (T+i+1)) (history T i) (history T (i+1)) := by
  rw [history]
  exact (addLeaf _ _ (by omega)).choose_spec

theorem enlarges (T : ℕ) : StrictMono (fun j => (history T j).b.W) :=
  strictMono_nat_of_lt_succ fun i => (recorded T i).1

theorem ordered (T i j : ℕ) (age : i≤j) : (history T i).b.W≤(history T j).b.W :=
  (enlarges T).monotone age

theorem bears (T i j t : ℕ) (age : i≤j) (inBook : t∈(history T i).kept) :
    t∈(history T j).kept := by
  induction j,age using Nat.le_induction with
  | base => exact inBook
  | succ j _ earlier => exact (recorded T j).2.2.1 earlier

theorem fixed (T i j : ℕ) (age : i≤j) :
    copyThrough (history T j).b.y (history T i).b.y (history T i).b.W := by
  induction j,age using Nat.le_induction with
  | base => exact fun _ _ _ _ => rfl
  | succ j h prior =>
    intro p hp small k
    exact ((recorded T j).2.1 _ hp (small.trans (ordered T i j h)) k).trans (prior _ hp small k)

def center (T : ℕ) := assemble (fun p => (history T p).b.y)

theorem held (T i : ℕ) :
    copyThrough (center T) (history T i).b.y (history T i).b.W := by
  intro p hp early k
  rw [center,installed _ _ hp k]
  rcases le_total i p with age|age
  · exact fixed T i p age _ hp early k
  exact (fixed T p i age _ hp ((enlarges T).id_le p) k).symm

theorem shielded (T i t : ℕ) (named : t∈(history T i).kept)
    (p : ℕ) (hp : Nat.Prime p) (high : (history T i).b.W<p) : guardAt (center T) t p := by
  obtain ⟨j,low,top⟩ : ∃ j, (history T j).b.W<p ∧ p≤(history T (j+1)).b.W := by
    let test := fun k => p≤(history T k).b.W
    have reachable : ∃ k, test k := ⟨p,(enlarges T).id_le p⟩
    let l := Nat.find reachable
    have paid : p≤(history T l).b.W := Nat.find_spec reachable
    cases e : l with
    | zero =>
      rw [e] at paid
      exact False.elim (high.not_ge (paid.trans (ordered _ _ _ (Nat.zero_le _))))
    | succ j =>
      exact ⟨j,lt_of_not_ge (Nat.find_min reachable (by omega : j<l)),by rwa [←e]⟩
  have late : i≤j := le_of_not_gt fun bad => high.not_ge (top.trans (ordered T _ _ bad))
  have keepRow := held T _ _ hp top
  rcases (recorded T j).2.2.2.1 _ (bears T i j t late named) _ hp low with unit|safe
  · exact Or.inl fun k => (keepRow k).trans (unit k)
  exact Or.inr ((clearTransport keepRow _).mpr safe)

theorem archived (T t j : ℕ) (late : T<t) (entry : t∈(history T j).kept) :
    ∃ i, ∃ q, q=(history T i).b.W ∧ t∈(history T i).kept ∧
    t+2<q ∧ Nat.Prime t ∧ ¬Nat.Prime (t+2) ∧ Nat.Prime q ∧
    witnessed (history T i).b.y t q := by
  induction j with
  | zero =>
    have law : t∈range (T+1) := entry
    have := mem_range.mp law
    omega
  | succ j ih =>
    obtain ⟨n,_,_,bill,pn,dead,prime,tape,live⟩ := (recorded T j).2.2.2.2.2
    rw [tape] at entry
    rcases mem_insert.mp entry with rfl|old
    · exact ⟨j+1,_,rfl,by rw [tape];exact mem_insert_self _ _,bill,pn,dead,prime,live⟩
    exact ih old

theorem bookedForGood (T n i q : ℕ) (here : n∈(history T i).kept)
    (cap : q=(history T i).b.W) (late : n+2<q)
    (hp : Nat.Prime n) (hq : Nat.Prime q)
    (fee : witnessed (history T i).b.y n q) :
    witnessed (center T) n q := by
  obtain ⟨⟨lower,upper,elsewhere⟩,self,other⟩ := fee
  have old := held T i
  have a := old n hp (by omega)
  have b := old q hq cap.le
  refine ⟨⟨fun k => (turnSame a n k).trans (lower k),
    fun k => (turnSame (turnSame b n) 2 k).trans (upper k),?_⟩,
    fun k => (a k).trans (self k),?_⟩
  · intro p pr lo hi
    have use (same : sameP (center T) (history T i).b.y p) :
        ¬markedAt (advance (center T) n) p := by
      rw [markedAt,firstSame (turnSame same n)]
      exact elsewhere _ pr lo hi
    by_cases early : p≤q
    · exact use (old _ pr (by omega))
    rcases shielded _ _ _ here _ pr (by omega) with blank|stop
    · exact use fun k => (blank k).trans ((history T i).b.tailFree _ pr (by omega) k).symm
    exact stop.1
  intro p pr lo
  have use (same : sameP (center T) (history T i).b.y p) :
      ¬markedAt (back (center T) n) p := by
    rw [markedAt,firstSame (pairedCopies same n).2]
    exact other _ pr lo
  by_cases early : p≤q
  · exact use (old _ pr (by omega))
  rcases shielded _ _ _ here _ pr (by omega) with blank|stop
  · exact use fun k => (blank k).trans ((history T i).b.tailFree _ pr (by omega) k).symm
  exact stop.2

end
end Core.OneCenter
