import Core.PairedCopies

/-!
# Ordering the two self labels does not restore a common physical launch

The old component controls can be specified arbitrarily far ahead.
Give every fixed positive or negative observation its full completed
meaning. Pay at the actual lower prime n and the genuinely larger,
incompatible upper self q. Both names are fixed at every refinement.
-/
namespace Core.LateNames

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
open Core.DoubleAlias Core.PairedCopies
open Finset
open scoped Classical
noncomputable section

theorem freeAfter (S : Finset Branch) (B W : ℕ) :
    ∃ q>W+2, Nat.Prime q ∧ ∃ n>B, n+2<q ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      spare (insert (ofNat n) (insert (ofNat 0) S)) n ∧
      (∀ p, Nat.Prime p → p∣n+2 → W+2<p) ∧
      ¬q∣n+2 ∧ (∀ z∈S, ¬ z.val q ≡ n [MOD q] ∧ ¬ z.val q ≡ n+2 [MOD q]) := by
  classical
  let permitted : Set ℕ := {n | n>B+W+2 ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      spare (insert (ofNat n) (insert (ofNat 0) S)) n ∧
      ∀ p, Nat.Prime p → p∣n+2 → W+2<p}
  have many : permitted.Infinite := by
    apply Set.infinite_of_forall_exists_gt
    intro t
    obtain ⟨n,big,hp,dead,room,other⟩ := roomFor S (B+W+2+t) W
    exact ⟨n,⟨by omega,hp,dead,room,other⟩,by omega⟩
  obtain ⟨labels,valid,qty⟩ := many.exists_subset_card_eq (S.card+S.card+1)
  obtain ⟨q,fresh,hq⟩ := Nat.exists_infinite_primes (W+3+labels.sup id+2)
  let taken := S.image (fun z => z.val q)
  let forbiddenRows := taken ∪ taken.image (fun j => j-2)
  have size : forbiddenRows.card < labels.card := by
    have first : taken.card≤S.card := card_image_le
    have second : (taken.image (fun j => j-2)).card≤taken.card := card_image_le
    have combine := card_union_le taken (taken.image (fun j => j-2))
    unfold forbiddenRows
    omega
  obtain ⟨n,chosen,free⟩ : ∃ n∈labels, n∉forbiddenRows := by
    by_contra! all
    exact (not_lt.mpr (card_le_card (show labels ⊆ forbiddenRows from fun _ h => all _ h))) size
  have bound : n≤labels.sup id := le_sup (f:=id) chosen
  have next : n+2<q := by omega
  rcases (show n>B+W+2 ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      spare (insert (ofNat n) (insert (ofNat 0) S)) n ∧
      ∀ p, Nat.Prime p → p∣n+2 → W+2<p from valid chosen) with
    ⟨after,hp,dark,room,miss⟩
  refine ⟨q,by omega,hq,n,by omega,next,hp,dark,room,miss,
    fun d => next.not_ge (Nat.le_of_dvd (by omega) d),?_⟩
  intro z h
  have here : z.val q∈taken := mem_image_of_mem _ h
  constructor
  · intro touch
    have eq := touch.eq_of_lt_of_lt (z.lt q hq.pos) (by omega)
    exact free (Finset.mem_union_left _ (eq ▸ here))
  · intro touch
    have eq := touch.eq_of_lt_of_lt (z.lt q hq.pos) next
    have tooth := mem_image_of_mem (fun j => j-2) here
    rw [eq,Nat.add_sub_cancel] at tooth
    exact free (Finset.mem_union_right _ tooth)

theorem cleanBelow (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (over : n+2<q)
    (hn : Nat.Prime n) (above : 2<n) (k : ℕ) :
    (reserve A n q hq).val (n^k) = n%(n^k) := by
  have neq : n≠q := by omega
  have miss : ¬ n∣n+2 := by
    intro paid
    have small := Nat.le_of_dvd (by decide : 0<2)
      ((Nat.dvd_add_right (dvd_refl _)).mp paid)
    omega
  have calm := intact A n n hn miss k
  have untouched := oldElse A n q hq n hn neq k
  have pos := pow_pos hn.pos k
  rw [←show advance (edit A n q hq) n=reserve A n q hq from arrives _ _]
  simp only [advance,if_neg pos.ne',untouched,calm,Nat.zero_add]

theorem silentAboveSelf (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (over : n+2<q)
    (old : Nat.Prime n) (above : 2<n) (B : ℕ) :
    forwardReading (reserve A n q hq) B=0 := by
  apply (bothOrders _ _).2.1.mpr
  intro physicalRow
  obtain ⟨m,_,row⟩ := (forward_iff _ _).mp physicalRow
  have same := lowerAlone _ _ old (cleanBelow _ _ _ hq over old above) _ row
  subst m
  have paid := upperHere A n q hq 1
  rw [pow_one,row _ hq.pos,Nat.mod_eq_of_lt (by omega : n<q)] at paid
  unfold Nat.ModEq at paid
  rw [Nat.mod_self,Nat.mod_eq_of_lt over] at paid
  omega

end
end Core.LateNames
