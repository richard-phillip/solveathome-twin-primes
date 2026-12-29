import Core.HeldRow

/-!
# Extending a paid orbit without changing any older power
-/
namespace Core.OrbitEdit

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
open Core.HeldRow

theorem bookAfter (y : Branch) (stable : ∀ p, Nat.Prime p → shield y backwardUnit p)
    (S : Finset Branch) (B W : ℕ) :
    ∃ q>W+2, Nat.Prime q ∧ ∃ n>B+W+2, n+2<q ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      spare (insert (ofNat n) (insert (ofNat 0) S)) n ∧
      (∀ p, Nat.Prime p → p∣n+2 → W+2<p) ∧
      (∀ p, Nat.Prime p → p≤W+2 → ¬markedAt (advance y n) p) ∧
      (advance y n).val (W+2).factorial = backwardUnit.val (W+2).factorial ∧ (∀ z∈S, ¬ z.val q ≡ n [MOD q] ∧ ¬ z.val q ≡ n+2 [MOD q]) := by
  classical
  let permitted : Set ℕ := {n | n>B+W+2 ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      spare (insert (ofNat n) (insert (ofNat 0) S)) n ∧
      (∀ p, Nat.Prime p → p∣n+2 → W+2<p) ∧
      (∀ p, Nat.Prime p → p≤W+2 → ¬markedAt (advance y n) p) ∧
      (advance y n).val (W+2).factorial = backwardUnit.val (W+2).factorial}
  have many : permitted.Infinite := by
    apply Set.infinite_of_forall_exists_gt
    intro t
    obtain ⟨n,big,hp,dead,room,other⟩ := roomAgain y stable S (B+t) W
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
      (∀ p, Nat.Prime p → p∣n+2 → W+2<p) ∧
      (∀ p, Nat.Prime p → p≤W+2 → ¬markedAt (advance y n) p) ∧
      (advance y n).val (W+2).factorial = backwardUnit.val (W+2).factorial from valid chosen) with
    ⟨after,hp,dark,room,miss,still,old⟩
  refine ⟨q,by omega,hq,n,by omega,next,hp,dark,room,miss,
    still,old,?_⟩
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


def sameP (x z : Branch) (p : ℕ) : Prop := ∀ k, x.val (p^k)=z.val (p^k)

def copyThrough (x z : Branch) (W : ℕ) : Prop :=
  ∀ p, Nat.Prime p → p≤W → sameP x z p

def attach (y v : Branch) (W : ℕ) : Branch :=
  assemble (fun p => if p≤W then y else v)

theorem earlier (y v : Branch) (W : ℕ) : copyThrough (attach y v W) y W := by
  intro p hp small k
  rw [attach,installed _ _ hp,if_pos small]

theorem later (y v : Branch) (W p : ℕ) (hp : Nat.Prime p) (big : W<p) :
    sameP (attach y v W) v p := by
  intro j
  rw [attach,installed _ _ hp,if_neg big.not_ge]

theorem addSame {x z : Branch} {p : ℕ} (h : sameP x z p) (t : Branch) :
    sameP (together x t) (together z t) p := by
  intro k
  simp only [together,h k]

theorem turnSame {x z : Branch} {p : ℕ} (h : sameP x z p) (n : ℕ) :
    sameP (advance x n) (advance z n) p := by
  rw [←atNameRow,←atNameRow]
  exact addSame h _

theorem firstSame {x z : Branch} {p : ℕ} (h : sameP x z p) : x.val p=z.val p := by
  simpa only [pow_one] using h 1

theorem fresh (S : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (z : Branch)
    (room : spare S n) (inc : z∈S)
    (ban : ¬z.val q ≡ n [MOD q] ∧ ¬z.val q ≡ n+2 [MOD q]) (p : ℕ) (hp : Nat.Prime p) :
    shield (edit S n q hq) z p := by
  by_cases sit : p=q
  · subst p
    exact Or.inr (freeArms _ _ _ _ _ ban.1 ban.2)
  by_cases fee : p∣n+2
  · have arms := effect _ _ room _ inc _ hp.pos _ hp (dvd_refl _) fee
    have tape := joinRow (edit S n q hq) z _ hp.pos
    have keep := oldElse S n q hq p hp sit 1
    rw [pow_one] at keep
    rw [keep] at tape
    exact Or.inr fun h => h.elim (fun lo => arms.1 ((tape.dvd_iff (dvd_refl _)).mp lo))
      (fun hi => arms.2 (((tape.add_right 2).dvd_iff (dvd_refl _)).mp hi))
  exact Or.inl fun j => (oldElse _ _ _ _ _ hp sit j).trans (intact _ _ _ hp fee j)

theorem supported (S : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (late : n+2<q) :
    boundedSupport (edit S n q hq) q := by
  intro p hp big j
  have free : ¬p∣n+2 := fun d => (Nat.le_of_dvd (by omega) d).not_gt (by omega)
  exact (oldElse _ _ _ _ _ hp (by omega) j).trans (intact _ _ _ hp free j)

end
end Core.OrbitEdit
