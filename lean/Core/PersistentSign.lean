import Core.OrbitFailure

/-!
# Strictly cofinal signed appearances at the backward unit on just one orbit
-/
namespace Core.PersistentSign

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
open Core.OrbitFailure

open Core.SelfRelay Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit

theorem stillBooked (S : Finset Branch) (W i : ℕ) :
    ∃ n>(pages S W i).W+2, ∃ q>n+2, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ Nat.Prime q ∧
      sealedAt (advance (installedOrbit S W) n) n q ∧
      ∀ m>0, m≤(pages S W i).W+2 →
        (advance (installedOrbit S W) n).val m=backwardUnit.val m := by
  obtain ⟨n,late,over,hp,dead,hq,charged,level⟩ := (grows S W i).2.2.2
  let q := (pages S W (i+1)).W
  have keep := permanent S W (i+1)
  have low := turnSame (keep n hp (by omega)) n
  have high := turnSame (keep q hq le_rfl) n
  refine ⟨n,late,q,over,hp,dead,hq,
    ⟨fun k => (low k).trans (charged.1 k),
      fun k => (turnSame high 2 k).trans (charged.2.1 k),?_⟩,?_⟩
  · intro p pr diff other
    by_cases old : p≤q
    · rw [markedAt,firstSame (turnSame (keep p pr old) n)]
      exact charged.2.2 p pr diff other
    have prior : ofNat n∈bank S q := by
      apply mem_insert_of_mem
      exact mem_union_right _ (mem_image_of_mem _ (mem_range.mpr (by omega : n<q+1)))
    have held := cover S W (i+1) _ prior p pr (lt_of_not_ge old)
    rcases held with clear|spare
    · have exactZero := (pages S W (i+1)).tailFree _ pr (lt_of_not_ge old)
      have same : sameP (installedOrbit S W) (pages S W (i+1)).y p :=
        fun k => (clear k).trans (exactZero k).symm
      rw [markedAt,firstSame (turnSame same n)]
      exact charged.2.2 p pr diff other
    rwa [atNameRow] at spare
  intro m pos small
  have sub := Nat.dvd_factorial pos small
  have atPaid := project (show copyThrough (advance (installedOrbit S W) n)
      (advance (pages S W (i+1)).y n) q from fun p pr size => turnSame (keep p pr size) n)
      pos (show m≤q by unfold q at *;omega)
  rw [atPaid,←(advance (pages S W (i+1)).y n).reduce _ _ pos (Nat.factorial_pos _) sub,
    level,backwardUnit.reduce _ _ pos (Nat.factorial_pos _) sub]

theorem presets (S : Finset Branch) (B : ℕ) :
    ∃ W>B, ∀ z∈S, J (together (installedOrbit S W) z)=J z ∧
      J (reverse (together (installedOrbit S W) z))=J (reverse z) ∧
      D (together (installedOrbit S W) z)=D z := by
  classical
  choose bound holds using ticket
  let W := B+1+S.sup (fun z => bound z + bound (reverse z))
  let y := installedOrbit S W
  refine ⟨W,by unfold W;omega,?_⟩
  intro z inc
  have win : bound z + bound (reverse z) ≤ S.sup (fun z => bound z + bound (reverse z)) :=
    Finset.le_sup (f:=fun z => bound z + bound (reverse z)) inc
  have raise (u : Branch) (size : bound u≤W) : observe u W := by
    constructor
    · intro dark
      obtain ⟨p,tiny,prime,miss⟩ := (holds u).1 dark
      exact ⟨p,tiny.trans size,prime,miss⟩
    · intro fee
      obtain ⟨p,tiny,prime,name⟩ := (holds u).2 fee
      exact ⟨p,tiny.trans size,prime,name⟩
  have unchanged (p : ℕ) (hp : Nat.Prime p) (clear : clean y p) :
      sameP (together y z) z p := by
    intro k
    have pm := pow_pos hp.pos k
    simp only [together,if_neg pm.ne',clear k,Nat.zero_add,Nat.mod_eq_of_lt (z.lt _ pm)]
  refine fourReports z _ W (raise _ (by unfold W;omega))
    (raise _ (by unfold W;omega)) (fun p pr early => unchanged _ pr (unedited _ _ _ pr early)) ?_
  intro p pr
  by_cases old : p≤W
  · exact Or.inl (unchanged _ pr (unedited _ _ _ pr old))
  have inc' : z∈bank S (pages S W 0).W := mem_insert_of_mem (mem_union_left _ inc)
  exact (cover S W 0 _ inc' _ pr (lt_of_not_ge old)).imp (unchanged _ pr) id

theorem persists (S : Finset Branch) (W : ℕ) :
    ∃ y : Branch,
      (∀ z∈S, J (together y z)=J z ∧ J (reverse (together y z))=J (reverse z) ∧
        D (together y z)=D z) ∧
      (∀ p, Nat.Prime p → p≤W+2 → clean y p) ∧
      (∀ t b, forwardReading (advance y t) b=0) ∧
      (∀ B, ∃ n>B, ∃ q>n+2, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ Nat.Prime q ∧
        sealedAt (advance y n) n q ∧
        D (advance y n)=1 ∧ D (reverse (advance y n))= -1 ∧
        (∀ m, ¬contactLaw (origin (advance y n) m)) ∧
        ¬shiftedLight (origin (advance y n) n) (q^2) ∧
        ∀ m>0, m≤B → (advance y n).val m=backwardUnit.val m) := by
  obtain ⟨T,late,banked⟩ := presets S (W+2)
  refine ⟨installedOrbit S T,banked,fun p pr small => unedited S T _ pr (by omega),?_,?_⟩
  · obtain ⟨n,_,q,lateQ,hp,_,hq,both,_⟩ := stillBooked S T 0
    exact (emptyLine hp hq lateQ both).1
  intro B
  obtain ⟨n,after,q,lateQ,hp,dead,hq,both,old⟩ := stillBooked S T B
  obtain ⟨lit,flip,no,_,miss⟩ := twoPrices hp (by omega) hq lateQ both
  have track := beyond S T B
  exact ⟨n,by omega,q,lateQ,hp,dead,hq,both,lit,flip,no,miss,
    fun m pos small => old _ pos (by omega)⟩

end
end Core.PersistentSign
