import Core.UpperReturn

/-!
# Book an actual fresh upper name for each tested positive multiplicity
-/
namespace Core.CommonTickets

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
open Core.UpperReturn

open Core.SignedPeriod Core.ContactRepeat Core.AffineRow Core.WholeReturn

theorem higherAndOne (h b : ℕ) :
    ∃ q>b, Nat.Prime q ∧ q ≡ 1 [MOD h.factorial] := by
  obtain ⟨q,late,hq,r⟩ := Nat.forall_exists_prime_gt_and_modEq (b+1)
    (Nat.factorial_pos h).ne' (Nat.coprime_one_left _)
  exact ⟨q,by omega,hq,r⟩

theorem receivers (L b : ℕ) :
    ∃ f : ℕ → ℕ, StrictMono f ∧ ∀ i, f i>b ∧ Nat.Prime (f i) ∧ f i ≡ 1 [MOD L.factorial] := by
  choose greater after using (higherAndOne L)
  let f := Nat.rec (motive:=fun _ => ℕ) (greater b) (fun _ prev => greater prev)
  have jumps : StrictMono f := strictMono_nat_of_lt_succ fun i => (after (f i)).1
  refine ⟨f,jumps,fun i => ⟨((after b).1).trans_le (jumps.monotone (Nat.zero_le i)),?_⟩⟩
  cases i with
  | zero => exact (after b).2
  | succ i => exact (after _).2

def unsignedLabel (L n : ℕ) : Prop :=
  Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ n+2 ≡ 1 [MOD L.factorial]

theorem manyLabels (L B : ℕ) :
    {n | B<n ∧ unsignedLabel L n}.Infinite := by
  apply Set.infinite_of_forall_exists_gt
  intro t
  let M := L.factorial
  have pos := Nat.factorial_pos L
  have safe : (M-1).Coprime M := by
    apply Nat.coprime_of_dvd
    intro p pr l r
    apply pr.not_dvd_one
    simpa [show M-(M-1)=1 by omega] using Nat.dvd_sub r l
  obtain ⟨n,high,hp,dark,cue⟩ := deadTranslate (B+t) M _ pos safe
  refine ⟨n,⟨by omega,hp,dark,(cue.add_right 2).trans ?_⟩,by omega⟩
  rw [show M-1+2=M+1 by omega]
  simp [Nat.ModEq]

def stopped (q i : ℕ) (z : Branch) : ℕ := (i*z.val q)%q-2

/-- Old samples are completed addresses, and may be nonintegral.
First choose enough distinct launch candidates. Only then draw all
fresh upper prime seats. Their forbidden rows can be counted together. -/
theorem places (S : Finset Branch) (H L B : ℕ) :
    ∃ n>B+L+2, unsignedLabel L n ∧ ∃ Q : ℕ → ℕ, StrictMono Q ∧
      (∀ i, H*(n+2)+n+2<Q i ∧ Nat.Prime (Q i) ∧ Q i ≡ 1 [MOD L.factorial]) ∧
      ∀ i∈Icc 1 H, ∀ z∈S, ¬ i*z.val (Q i) ≡ n+2 [MOD Q i] ∧
        ¬ i*(z.val (Q i)+2) ≡ n+2 [MOD Q i] := by
  classical
  let bank := Icc 1 H ×ˢ S
  obtain ⟨names,legit,size⟩ := (manyLabels L (B+L+2)).exists_subset_card_eq
    (bank.card+bank.card+1)
  let top := names.sup id
  obtain ⟨Q,speed,tags⟩ := receivers L (H*(top+2)+top+2)
  let all := bank.image (fun t => stopped (Q t.1) t.1 t.2) ∪
    bank.image (fun t => (t.1*(t.2.val (Q t.1)+2))%(Q t.1)-2)
  have cost : all.card<names.card := by
    unfold all
    have bound := card_union_le (bank.image (fun t => stopped (Q t.1) t.1 t.2))
      (bank.image (fun t => (t.1*(t.2.val (Q t.1)+2))%(Q t.1)-2))
    exact lt_of_le_of_lt (bound.trans (Nat.add_le_add card_image_le card_image_le)) (by omega)
  obtain ⟨n,booked,free⟩ : ∃ n∈names,n∉all := by
    by_contra! bad
    exact cost.not_ge (card_le_card (show names⊆all from fun _ h => bad _ h))
  have good : B+L+2<n ∧ unsignedLabel L n := legit booked
  have small : n≤top := le_sup (f:=id) booked
  have late (i : ℕ) : H*(n+2)+n+2<Q i :=
    lt_of_le_of_lt (Nat.add_le_add (Nat.add_le_add
      (Nat.mul_le_mul_left _ (Nat.add_le_add_right small 2)) small) le_rfl) (tags _).1
  refine ⟨n,good.1,good.2,Q,speed,fun i => ⟨late _,(tags _).2⟩,?_⟩
  intro i used z inS
  have row : (i,z)∈bank := mem_product.mpr ⟨used,inS⟩
  have witness (w : ℕ) (touch : w ≡ n+2 [MOD Q i]) : w%(Q i)-2=n := by
    have inRange : n+2<Q i := by have := late i;omega
    have rep : w%(Q i)=(n+2)%(Q i) := touch
    rw [rep,Nat.mod_eq_of_lt inRange,Nat.add_sub_cancel]
  constructor
  · intro touch
    apply free
    have entry := mem_image_of_mem (fun t : ℕ × Branch => stopped (Q t.1) t.1 t.2) row
    change stopped (Q i) i z∈_ at entry
    rw [stopped,witness _ touch] at entry
    exact mem_union_left _ entry
  intro touch
  apply free
  exact mem_union_right _ (mem_image.mpr ⟨(i,z),row,witness _ touch⟩)

end
end Core.CommonTickets
