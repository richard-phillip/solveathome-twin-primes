import Core.FreshSilence

/-!
# One fixed center with an exact bilateral ordinary tape
-/
namespace Core.TurnBook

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
open Core.FreshSilence

open Core.SilentSlot Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.CounterTurn Core.JointBooking

/-- Protected starts through the selected historical prefix and the
summoned launches. Each new start is fixed *before* the next edit. -/
structure Leaf (T : ℕ) where
  b : Page
  kept : Finset ℕ
  bound : ∀ n∈kept, n≤b.W
  apart : ∀ m∈kept, T<m → ∀ l∈kept, l<m → l+5<m

def opening (T W : ℕ) (sized : T≤W) : Leaf T where
  b := initial W
  kept := range (T+1)
  bound _ entry := (Nat.le_of_lt_succ (mem_range.mp entry)).trans sized
  apart _ entry late := False.elim (late.not_ge (Nat.le_of_lt_succ (mem_range.mp entry)))

def killedBy (b : Page) (t : ℕ) : Prop :=
  ∃ s, (s=t ∨ s=t+2) ∧ ∃ p≤b.W, ∃ r≤b.W, erased b.y s p r

def protectedBy (b e : Page) (A : Finset ℕ) : Prop :=
  ∀ l∈A, ∀ p, Nat.Prime p → b.W<p → guardAt e.y l p

theorem closeOne {T : ℕ} (b : Leaf T) (t : ℕ) (age : 1<t) :
    ∃ e : Page, b.b.W≤e.W ∧ copyThrough e.y b.b.y b.b.W ∧
      protectedBy b.b e b.kept ∧ (T<t → t∉b.kept → killedBy e t) := by
  by_cases spareTap : T<t ∧ t∉b.kept
  · obtain ⟨s,choice,free⟩ : ∃ s, (s=t ∨ s=t+2) ∧ ∀ u∈b.kept, u≠s ∧ u+2≠s := by
      by_cases useRight : ∃ u∈b.kept, u+2=t
      · obtain ⟨u,inc,lbl⟩ := useRight
        refine ⟨t+2,Or.inr rfl,?_⟩
        intro j take
        constructor
        · intro hj
          have big := b.apart _ take (by omega) _ inc (by omega)
          omega
        · exact fun here => spareTap.2 ((show j=t by omega) ▸ take)
      refine ⟨t,Or.inl rfl,?_⟩
      exact fun u tag => ⟨fun eq => spareTap.2 (eq ▸ tag),fun g => useRight ⟨u,tag,g⟩⟩
    obtain ⟨e,higher,same,shielded,p,low,r,high,out⟩ := blackout b.b s (by omega)
    exact ⟨e,higher,same,fun l prior => shielded _ (b.bound _ prior) (free _ prior).1
      (free _ prior).2,fun _ _ => ⟨s,choice,p,low,r,high,out⟩⟩
  exact ⟨b.b,le_rfl,fun _ _ _ _ => rfl,fun _ _ _ pr high => Or.inl (b.b.tailFree _ pr high),
    fun late other => False.elim (spareTap ⟨late,other⟩)⟩

theorem carryDeath {b e : Page} (size : b.W≤e.W) (h : copyThrough e.y b.y b.W)
    (t : ℕ) (dead : killedBy b t) : killedBy e t := by
  rcases dead with ⟨s,j,p,early,r,low,hp,hr,u,v⟩
  exact ⟨s,j,p,early.trans size,r,low.trans size,hp,hr,by rw [h _ hp early];exact u,
    by rw [h _ hr low];exact v⟩

def extendsLeaf {T : ℕ} (t : ℕ) (b c : Leaf T) : Prop :=
  b.b.W<c.b.W ∧ copyThrough c.b.y b.b.y b.b.W ∧
    b.kept ⊆ c.kept ∧ protectedBy b.b c.b b.kept ∧
    (T<t → t∉b.kept → killedBy c.b t) ∧
    ∃ n>b.b.W+4, n∈c.kept ∧ n+2<c.b.W ∧ Nat.Prime n ∧
      ¬Nat.Prime (n+2) ∧ Nat.Prime c.b.W ∧ c.kept = insert n b.kept ∧ witnessed c.b.y n c.b.W

theorem addLeaf {T : ℕ} (b : Leaf T) (t : ℕ) (age : 1<t) :
    ∃ c : Leaf T, extendsLeaf t b c := by
  classical
  obtain ⟨e,tall,old,tickets,dark⟩ := closeOne b t age
  let S := b.kept.image ofNat ∪ b.kept.image (fun j => reverse (ofNat j))
  obtain ⟨f,after,stored,rules,n,high,hq,hp,dead,prime,paid⟩ := pairEdit e S 6
  let A := insert n b.kept
  have limit (m : ℕ) (ok : m∈A) : m≤f.W := by
    rcases mem_insert.mp ok with rfl|past
    · omega
    exact (b.bound m past).trans (by omega)
  have breaks (m : ℕ) (ok : m∈A) (late : T<m) (l : ℕ) (inA : l∈A) (under : l<m) : l+5<m := by
    rcases mem_insert.mp inA with rfl|past
    · have cap := limit _ ok
      rcases mem_insert.mp ok with same|older
      · omega
      have small := b.bound _ older
      omega
    rcases mem_insert.mp ok with rfl|earlier
    · have small := b.bound _ past
      omega
    exact b.apart _ earlier late _ past under
  refine ⟨⟨f,A,limit,breaks⟩,by dsimp;omega,
    fun p pr early j => (stored _ pr (early.trans tall) j).trans (old _ pr early j),
    subset_insert _ _,?_,fun big other => carryDeath after.le stored t (dark big other),
    n,by omega,mem_insert_self _ _,hq,hp,dead,prime,rfl,paid⟩
  intro z inc p pr far
  by_cases fwd : p≤e.W
  · have same := stored p pr fwd
    rcases tickets _ inc _ pr far with pure|quiet
    · exact Or.inl fun j => (same j).trans (pure j)
    exact Or.inr ((clearTransport same _).mpr quiet)
  have left := rules (ofNat z) (mem_union_left _ (mem_image_of_mem _ inc)) _ pr (by omega)
  have right := rules (reverse (ofNat z)) (mem_union_right _
    (mem_image_of_mem (fun j => reverse (ofNat j)) inc)) _ pr (by omega)
  rcases left with a|safe
  · exact Or.inl a
  rcases right with a|other
  · exact Or.inl a
  rw [atNameRow] at safe
  exact Or.inr ⟨safe,by rw [fixedBack];exact other⟩

end
end Core.TurnBook
