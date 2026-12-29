import Core.LateNames

/-!
# Ordered actual false self labels with signed probes

For any finite register and all previously kept components a single input
keeps the two complete ordinary self histories in order. It has no other charge,
no physical launch and no jointly registered ordinary label.
-/
namespace Core.OrderedCopies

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
open Finset
open scoped Classical
noncomputable section

theorem twoNames (S : Finset Branch) (B W : ℕ) :
    ∃ q>W+2, Nat.Prime q ∧ ∃ n>B, n+2<q ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      ∃ y : Branch,
      D (advance y n)=1 ∧ (∀ p, Nat.Prime p →
        (p∣(advance y n).val p ↔ p=n) ∧ (p∣(advance y n).val p+2 ↔ p=q)) ∧ (∀ b, forwardReading (advance y n) b=0) ∧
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
  obtain ⟨q,big,hq,n,late,above,hp,dead,clear,past,banned,ban⟩ := freeAfter S B T
  have height : n>2 := by
    by_contra! bad
    have two : n=2 := by have := hp.two_le;omega
    subst n
    have fee := past 2 Nat.prime_two (by decide)
    omega
  let A := insert (ofNat n) (insert (ofNat 0) S)
  let y := edit A n q hq
  let x := advance y n
  have anchor : x=reserve A n q hq := arrives _ _
  have ok : compatiblePair x := by
    rw [anchor]
    exact paidReservation _ _ _ _ (by omega) clear hp (mem_insert_self _ _)
  have line (k : ℕ) : x.val (n^k) = n%(n^k) := by
    rw [anchor,cleanBelow _ _ _ hq above hp height]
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
  have deadRow (b : ℕ) : forwardReading x b=0 := by rw [anchor];exact silentAboveSelf _ _ _ hq above hp height b
  have old (p : ℕ) (prime : Nat.Prime p) (tiny : p≤T+2) : clean y p :=
    fun k => (oldElse _ _ _ _ p prime (by omega) k).trans
      (intact _ _ _ prime (fun fee => tiny.not_gt (past p prime fee)) k)
  have two := old 2 Nat.prime_two (by omega)
  have row : y.val 2=0 := by simpa only [pow_one] using two 1
  have free : ¬q∣n := fun d => (Nat.le_of_dvd hp.pos d).not_gt (by omega)
  have small : W≤T := Nat.le_add_right _ _
  have noSpot : y.val q ≠ 0 := by
    intro eq
    have law := rowAt A n q hq 1
    rw [pow_one] at law
    change y.val q+n+2 ≡ q [MOD q] at law
    rw [eq,Nat.zero_add] at law
    exact banned ((law.dvd_iff (dvd_refl _)).mpr (dvd_refl _))
  have bothMarks (p : ℕ) (pr : Nat.Prime p) :
      (p∣x.val p ↔ p=n) ∧ (p∣x.val p+2 ↔ p=q) := by
    by_cases self : p=q
    · subst p
      have bill := higher 1
      rw [pow_one,Nat.mod_self] at bill
      change (if q=0 then 0 else (x.val q+2)%q)=0 at bill
      rw [if_neg hq.pos.ne'] at bill
      have tap := Nat.dvd_of_mod_eq_zero bill
      have unit : ¬q∣x.val q := fun k => (by omega : q≠2)
        ((Nat.dvd_prime_two_le Nat.prime_two hq.two_le).mp ((Nat.dvd_add_right k).mp tap))
      exact ⟨iff_of_false unit (by omega),iff_of_true tap rfl⟩
    have same : y.val p = (source A n).val p := by
      simpa only [pow_one] using oldElse A n q hq p pr self 1
    have bill : x.val p ≡ y.val p+n [MOD p] := by
      simp only [x,advance,if_neg pr.pos.ne']
      exact Nat.mod_modEq _ _
    rw [bill.dvd_iff (dvd_refl _),(bill.add_right 2).dvd_iff (dvd_refl _),same]
    by_cases editUpper : p∣n+2
    · have lit := effect A _ clear _ (mem_insert_self (ofNat n) _) _ pr.pos p pr (dvd_refl _) editUpper
      rw [ofNat_val _ _ pr.pos] at lit
      have neq : p≠n := by
        intro e
        subst p
        have h := Nat.le_of_dvd (by decide : 0<2)
          ((Nat.dvd_add_right (dvd_refl _)).mp editUpper)
        omega
      exact ⟨iff_of_false (fun d => lit.1 ((((Nat.mod_modEq n p).add_left _).dvd_iff
        (dvd_refl _)).mpr d)) neq,
        iff_of_false (fun d => lit.2 (((((Nat.mod_modEq n p).add_left _).add_right 2).dvd_iff
          (dvd_refl _)).mpr d)) self⟩
    have safe := intact A _ _ pr editUpper 1
    rw [pow_one] at safe
    rw [safe,Nat.zero_add]
    exact ⟨Nat.dvd_prime_two_le hp pr.two_le,iff_of_false editUpper self⟩
  refine ⟨q,by omega,hq,n,late,above,hp,dead,y,paid,bothMarks,deadRow,line,higher,row,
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
    have lower : n ∣ x.val n := ((bothMarks n hp).1).mpr rfl
    have upper : q ∣ x.val q+2 := ((bothMarks q hq).2).mpr rfl
    have lo := contactPrice x m n hp (by omega) ok mark (Or.inl lower)
    have hi := contactPrice x m q hq (by omega) ok mark (Or.inr upper)
    omega

end
end Core.OrderedCopies
