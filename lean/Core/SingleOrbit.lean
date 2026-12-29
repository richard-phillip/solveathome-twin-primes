import Core.OrbitLedger

/-!
# Installing one complete branch before any cutoff is requested
-/
namespace Core.SingleOrbit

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
open Core.OrbitLedger

open Core.HeldRow Core.OrbitEdit

structure Page where
  y : Branch
  W : ℕ
  tailFree : boundedSupport y W
  base : ∀ p, Nat.Prime p → shield y backwardUnit p

def initial (W : ℕ) : Page where
  y := ofNat 0
  W := W
  tailFree p hp _ j := by rw [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]
  base p hp := Or.inl fun k => by rw [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]

def bank (S : Finset Branch) (W : ℕ) :=
  insert backwardUnit (S ∪ (range (W+1)).image ofNat)

def afterPage (S : Finset Branch) (r s : Page) : Prop :=
  r.W<s.W ∧ copyThrough s.y r.y r.W ∧
  (∀ z∈bank S r.W, ∀ p, Nat.Prime p → r.W<p → shield s.y z p) ∧
  ∃ n>r.W+2, n+2<s.W ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ Nat.Prime s.W ∧
    sealedAt (advance s.y n) n s.W ∧
    (advance s.y n).val (r.W+2).factorial = backwardUnit.val (r.W+2).factorial

theorem more (S : Finset Branch) (r : Page) : ∃ s, afterPage S r s := by
  obtain ⟨w,n,late,q,high,hp,dead,hq,old,finite,stable,pass,fee,level⟩ :=
    extend r.y r.W (bank S r.W) r.tailFree r.base (mem_insert_self _ _) 0
  exact ⟨⟨w,q,finite,stable⟩,by dsimp;omega,old,pass,n,by omega,high,hp,dead,hq,fee,level⟩

def pages (S : Finset Branch) (W : ℕ) : ℕ → Page
  | 0 => initial W
  | j+1 => (more S (pages S W j)).choose

theorem grows (S : Finset Branch) (W j : ℕ) :
    afterPage S (pages S W j) (pages S W (j+1)) := by
  rw [pages]
  exact (more _ _).choose_spec

theorem levelUp (S : Finset Branch) (W : ℕ) : StrictMono (fun i => (pages S W i).W) :=
  strictMono_nat_of_lt_succ fun i => (grows S W i).1

theorem beyond (S : Finset Branch) (W i : ℕ) : W+i≤(pages S W i).W := by
  induction i with
  | zero => exact le_rfl
  | succ i ih =>
    have a := (grows S W i).1
    omega

theorem paidOnce (S : Finset Branch) (W i j : ℕ) (late : i≤j) :
    copyThrough (pages S W j).y (pages S W i).y (pages S W i).W := by
  induction j,late using Nat.le_induction with
  | base => exact fun _ _ _ _ => rfl
  | succ j h ih =>
    intro p hp early k
    have gets := (grows S W j).2.1 p hp (early.trans ((levelUp S W).monotone h))
    exact (gets k).trans (ih _ hp early k)

/-- Select a *whole* component at its permanent stage. -/
def installedOrbit (S : Finset Branch) (W : ℕ) :=
  assemble (fun p => (pages S W p).y)

theorem permanent (S : Finset Branch) (W i : ℕ) :
    copyThrough (installedOrbit S W) (pages S W i).y (pages S W i).W := by
  intro p hp small k
  rw [installedOrbit,installed _ _ hp k]
  rcases le_total i p with h|h
  · exact paidOnce _ _ _ _ h _ hp small k
  exact (paidOnce _ _ _ _ h _ hp (by have := beyond S W p;omega) k).symm

theorem unedited (S : Finset Branch) (W : ℕ) :
    ∀ p, Nat.Prime p → p≤W → clean (installedOrbit S W) p := by
  intro p hp old j
  rw [permanent S W 0 p hp old j]
  change (ofNat 0).val _=0
  rw [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]

/-- Every recorded input on earlier pages sees a new unit or retains the
entire old component. This also holds for any ordinary time up to its cutoff. -/
theorem cover (S : Finset Branch) (W i : ℕ) (z : Branch)
    (listed : z∈bank S (pages S W i).W) (p : ℕ) (hp : Nat.Prime p)
    (late : (pages S W i).W < p) : shield (installedOrbit S W) z p := by
  obtain ⟨j,mark,front⟩ : ∃ j, (pages S W j).W < p ∧ p≤(pages S W (j+1)).W := by
    let hit := fun k => p≤(pages S W k).W
    have existsPage : ∃ k, hit k := ⟨p,by unfold hit; have := beyond S W p;omega⟩
    let l := Nat.find existsPage
    have reaches : p≤(pages S W l).W := Nat.find_spec existsPage
    cases e : l with
    | zero =>
      rw [e] at reaches
      have early := (levelUp S W).monotone (Nat.zero_le i)
      omega
    | succ l' =>
      refine ⟨l',?_,by rwa [←e]⟩
      exact lt_of_not_ge (Nat.find_min existsPage (show l'<l by omega))
  have order : i≤j := by
    by_contra! h
    exact late.not_ge (front.trans ((levelUp S W).monotone h))
  have inside : z∈bank S (pages S W j).W := by
    simp only [bank,mem_insert,mem_union,mem_image,mem_range] at listed ⊢
    rcases listed with a|b|⟨m,old,row⟩
    · exact Or.inl a
    · exact Or.inr (Or.inl b)
    · have age : (pages S W i).W ≤ (pages S W j).W := (levelUp _ _).monotone order
      exact Or.inr (Or.inr ⟨m,by omega,row⟩)
  have same := permanent S W _ p hp front
  rcases (grows _ _ j).2.2.1 z inside _ hp mark with clear|blank
  · exact Or.inl (fun k => (same k).trans (clear k))
  right
  rw [markedAt,firstSame (addSame same z)]
  exact blank

end
end Core.SingleOrbit
