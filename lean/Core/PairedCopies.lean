import Core.DoubleAlias

/-!
# A paid lower prime and a paid false upper prime

A fixed launch keeps any finite library of signed, fully completed inputs.
In addition, the proposed prime n is retained at its very own contact
through all depths, and the upper p has the same immovable property.
The dark row escapes at every cutoff. This property is compatible with
arbitrary common motion on all powers of all old components.
-/
namespace Core.PairedCopies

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
open Finset
open scoped Classical
noncomputable section

theorem editedPair (S : Finset Branch) (B W : ℕ) :
    ∃ q>W+2, Nat.Prime q ∧ ∃ n>B, q<n ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      ∃ y : Branch,
      D (advance y n)=1 ∧ (∀ b, forwardReading (advance y n) b=0) ∧
      (∀ k, (advance y n).val (n^k) = n%(n^k)) ∧
      (∀ k, (advance (advance y n) 2).val (q^k) = q%(q^k)) ∧
      y.val 2=0 ∧ atTwo y ∧
      (∀ z∈S, J (together y z)=J z ∧ J (reverse (together y z))=J (reverse z) ∧
        D (together y z)=D z) ∧
      (∀ p, Nat.Prime p → p≤W+2 → clean y p) ∧
      (∀ p, Nat.Prime p → p≠2 → p≤W → ∀ k, twoSelf y (p^(k+2))) ∧
      (∀ k, ¬twoSelf y (q^(k+2))) ∧
      (∀ m, advance y n ≠ ofNat m) ∧
      (∀ m, ¬contactLaw (origin (advance y n) m)) := by
  classical
  choose bound holds using ticket
  let T := W + S.sup (fun z => bound z + bound (reverse z))
  obtain ⟨q,big,hq,n,late,above,hp,dead,clear,past,banned,ban⟩ := roomWithSeat S B T
  let A := insert (ofNat n) (insert (ofNat 0) S)
  let y := edit A n q hq
  let x := advance y n
  have anchor : x=reserve A n q hq := arrives _ _
  have ok : compatiblePair x := by
    rw [anchor]
    exact paidReservation _ _ _ _ (by omega) clear hp (mem_insert_self _ _)
  have line (k : ℕ) : x.val (n^k) = n%(n^k) := by
    rw [anchor,naturalLower _ _ _ _ above hp]
  have higher (k : ℕ) : (advance x 2).val (q^k) = q%(q^k) := by
    rw [anchor]
    have pos := pow_pos hq.pos k
    have law := upperHere A n q hq k
    change (if q^k=0 then 0 else (_+2)%q^k) = _
    rw [if_neg pos.ne']
    exact law
  have paid : D x=1 := by
    have self := line 1
    rw [pow_one,Nat.mod_self] at self
    exact (rightSign _).mpr ⟨ok,n,hp,Or.inl (by rw [self]; exact dvd_zero _)⟩
  have deadRow (b : ℕ) : forwardReading x b=0 := by rw [anchor];exact dies _ _ _ hq above hp b
  have old (p : ℕ) (prime : Nat.Prime p) (tiny : p≤T+2) : clean y p :=
    fun k => (oldElse _ _ _ _ p prime (by omega) k).trans
      (intact _ _ _ prime (fun fee => tiny.not_gt (past p prime fee)) k)
  have two := old 2 Nat.prime_two (by omega)
  have row : y.val 2=0 := by simpa only [pow_one] using two 1
  have free : ¬q∣n := fun d => (ne_of_lt above)
    (((Nat.dvd_prime hp).mp d).resolve_left hq.ne_one)
  have small : W≤T := Nat.le_add_right _ _
  have noSpot : y.val q ≠ 0 := by
    intro eq
    have law := rowAt A n q hq 1
    rw [pow_one] at law
    change y.val q+n+2 ≡ q [MOD q] at law
    rw [eq,Nat.zero_add] at law
    exact banned ((law.dvd_iff (dvd_refl _)).mpr (dvd_refl _))
  refine ⟨q,by omega,hq,n,late,above,hp,dead,y,paid,deadRow,line,higher,row,
    historical _ _ _ _ clear (by simp [A]) two free,?_,
    fun p prime size => old _ prime (by omega),?_,?_,?_,?_⟩
  · intro z inc
    have win : bound z + bound (reverse z) ≤ S.sup (fun z => bound z + bound (reverse z)) :=
      Finset.le_sup (f:=fun z => bound z + bound (reverse z)) inc
    have raise (u : Branch) (size : bound u≤T+2) : observe u (T+2) := by
      constructor
      · intro dark
        obtain ⟨p,tiny,prime,miss⟩ := (holds u).1 dark
        exact ⟨p,tiny.trans size,prime,miss⟩
      · intro fee
        obtain ⟨p,tiny,prime,name⟩ := (holds u).2 fee
        exact ⟨p,tiny.trans size,prime,name⟩
    refine fourReports z _ (T+2) (raise _ (by unfold T;omega))
      (raise _ (by unfold T;omega)) ?_ (masked A _ _ _ z clear
        (mem_insert_of_mem (mem_insert_of_mem inc)) (ban _ inc))
    intro p hp cap j
    have pm := pow_pos hp.pos j
    have cleanAt : y.val (p^j)=0 := old _ hp cap j
    simp only [together,if_neg pm.ne',cleanAt,Nat.zero_add,Nat.mod_eq_of_lt (z.lt _ pm)]
  · intro p prime odd size k
    exact (digit _ _ _ prime odd).mpr (old _ prime (by omega) _)
  · intro k joint
    have atDepth := (digit _ _ k hq (by omega)).mp joint
    have carry := y.reduce _ _ hq.pos (pow_pos hq.pos (k+2))
      (dvd_pow_self _ (by omega : k+2≠0))
    rw [atDepth,Nat.zero_mod] at carry
    exact noSpot carry.symm
  · intro m tagName
    have named : physical x m := by
      rw [show x=ofNat m from tagName];exact ofNat_val _
    have same := lowerAlone x n hp line m named
    have visible := (bothOrders _ 0).1.mpr ((forward_iff x 0).mpr ⟨m,by omega,named⟩)
    exact zero_ne_one ((deadRow 0).symm.trans visible)
  · intro m mark
    have label := (nameSignal x m paid).mp mark
    have fee := contactPrice x m n hp (by omega) ok mark
      (Or.inl <| by have one := line 1;rw [pow_one,Nat.mod_self] at one;rw [one];exact dvd_zero _)
    have due := higher 1
    rw [pow_one,Nat.mod_self] at due
    have second : q∣x.val q+2 := by
      change (if q=0 then 0 else (x.val q+2)%q)=0 at due
      rw [if_neg hq.pos.ne'] at due
      exact Nat.dvd_of_mod_eq_zero due
    have charge := contactPrice x m q hq (by omega) ok mark (Or.inr second)
    apply dead
    rcases fee with e|e
    · rw [←e];exact (ordinaryCharge x m label ok (by omega)).2
    rcases charge with h|h
    · have lost : q+2=n := by omega
      have rowQ := upperHere A n q hq 2
      have rowQ2 : x.val (q^2)+2 ≡ q [MOD q^2] := by rw [anchor];exact rowQ
      have identity := ((keep ((Core.SignedEcho.positive x m).mp label)).2 q hq (by omega) 2)
      rw [ofNat_val _ _ (pow_pos hq.pos _),h] at identity
      rw [identity] at rowQ2
      have bad := ((Nat.mod_modEq q (q^2)).add_right 2).symm.trans rowQ2
      have ample : q+2<q^2 := by
        rw [pow_two]; nlinarith
      have := bad.eq_of_lt_of_lt ample (by omega)
      omega
    · omega

end
end Core.PairedCopies
