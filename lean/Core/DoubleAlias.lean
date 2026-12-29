import Core.ReservedSeat

/-!
# A single charged tape naming two different selves

Both contacts, success, reverse subtraction and common motion are tested
on one address. Each arm is paid by the existing unary machine. There is
one proposed ordinary identity. That identity already fails at a fresh
component. One specific second contact fixes a different ordinary name.
-/
namespace Core.DoubleAlias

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
open Finset
open scoped Classical
noncomputable section

theorem paidReservation (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (odd : q≠2)
    (room : spare A n) (hp : Nat.Prime n) (inside : ofNat n∈A) :
    compatiblePair (reserve A n q hq) := by
  intro p k prime
  by_cases own : p=q
  · subst p
    rw [reserve,atPrime,ofNat_val _ _ (pow_pos hq.pos _)]
    have law := Nat.mod_modEq (q-2) (q^(k+1))
    have unit : ¬q ∣ q-2 := by
      intro mark
      apply odd
      apply (Nat.dvd_prime_two_le Nat.prime_two hq.two_le).mp
      exact (Nat.dvd_add_right mark).mp (by rw [Nat.sub_add_cancel hq.two_le])
    refine ⟨Or.inl fun contact => unit ((law.dvd_iff
        (dvd_pow_self q (by omega : k+1≠0))).mp contact),Or.inr ?_⟩
    have light := law.add_right 2
    rwa [Nat.sub_add_cancel hq.two_le] at light
  have miss : ¬q∣p^(k+1) := fun d => own
    (((Nat.dvd_prime prime).mp (hq.dvd_of_dvd_pow d)).resolve_left hq.ne_one).symm
  rw [reserve,offPrime _ _ _ _ _ (pow_pos prime.pos _) miss]
  exact candidate room hp inside p k prime

theorem naturalLower (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (late : q<n)
    (hp : Nat.Prime n) (k : ℕ) :
    (reserve A n q hq).val (n^k) = n%(n^k) := by
  have free : ¬q∣n^k := fun d => (ne_of_lt late)
    (((Nat.dvd_prime hp).mp (hq.dvd_of_dvd_pow d)).resolve_left hq.ne_one)
  have miss : ¬n∣n+2 := fun d => (not_lt_of_ge
    (Nat.le_of_dvd (by decide : 0<2) ((Nat.dvd_add_right (dvd_refl n)).mp d)))
    (lt_of_le_of_lt hq.two_le late)
  have keep := intact A _ _ hp miss k
  have pos := pow_pos hp.pos k
  rw [reserve,offPrime _ _ _ _ _ pos free]
  simp only [advance,if_neg pos.ne',keep,Nat.zero_add]

theorem lowerAlone (x : Branch) (n : ℕ) (hp : Nat.Prime n)
    (self : ∀ k, x.val (n^k)=n%(n^k)) (m : ℕ) (hit : physical x m) : m=n := by
  let k := n+m+1
  have big : n+m<n^k := (Nat.lt_succ_self _).trans (Nat.lt_pow_self hp.one_lt)
  have eq := (hit _ (pow_pos hp.pos k)).symm.trans (self k)
  rw [Nat.mod_eq_of_lt (by omega : m<n^k),Nat.mod_eq_of_lt (by omega : n<n^k)] at eq
  exact eq

theorem lowerPays (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (late : q<n)
    (hp : Nat.Prime n) (k : ℕ) :
    (reserve A n q hq).val (n^k) ≡ n [MOD n^k] := by
  rw [naturalLower A n q hq late hp _]
  exact Nat.mod_modEq _ _

theorem dies (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (late : q<n)
    (hp : Nat.Prime n) (B : ℕ) :
    forwardReading (reserve A n q hq) B=0 := by
  apply (bothOrders _ _).2.1.mpr
  intro physicalRow
  obtain ⟨m,_,eq⟩ := (forward_iff _ _).mp physicalRow
  have agree := lowerAlone _ n hp (naturalLower A n q hq late hp) m eq
  subst m
  have due := upperHere A n q hq (n+3)
  rw [eq _ (pow_pos hq.pos _)] at due
  have row := (Nat.mod_modEq n (q^(n+3))).add_right 2
  have falseRow := row.symm.trans due
  have huge : n+3 < q^(n+3) := Nat.lt_pow_self hq.one_lt
  have lost := falseRow.eq_of_lt_of_lt (by omega) (by omega)
  omega

/-- The unary screen, including two in the history, is retained at any
supply label. All new positions are units there. -/
theorem historical (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q)
    (room : spare A n) (zero : ofNat 0 ∈ A)
    (oldTwo : clean (edit A n q hq) 2) (miss : ¬q∣n) : atTwo (edit A n q hq) := by
  let y := edit A n q hq
  apply (through _).mpr
  intro p k hp
  by_cases even : p=2
  · subst p
    rw [oldTwo,Nat.zero_add]
    exact localFlank_of_prime hp Nat.prime_two
  have pos := pow_pos hp.pos (k+1)
  have avoid : ¬p∣2 := fun d => even ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp d)
  have d := dvd_pow_self p (by omega : k+1≠0)
  by_cases spot : p=q
  · subst p
    have anchor := rowAt A n q hq (k+1)
    have paidUp : q∣y.val (q^(k+1))+n+2 := (anchor.dvd_iff d).mpr (dvd_refl _)
    rw [show y.val (q^(k+1))+n+2=y.val (q^(k+1))+2+n by omega] at paidUp
    exact Or.inl fun bright => miss ((Nat.dvd_add_right bright).mp paidUp)
  rw [oldElse _ _ _ _ _ hp spot]
  by_cases fee : p∣n+2
  · have guard := (effect _ _ room _ zero _ pos p hp d fee).2
    rw [ofNat_val _ _ pos,Nat.zero_mod,Nat.add_zero] at guard
    exact Or.inl guard
  rw [show (source A n).val _=0 from intact _ _ _ hp fee _,Nat.zero_add]
  exact Or.inl avoid

/-- Every row touched by the edit is a unit pair for the full bank.
The reservation respects turn +2 before any branch is projected. -/
theorem masked (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (z : Branch)
    (clear : spare A n) (listed : z∈A)
    (ban : ¬ z.val q ≡ n [MOD q] ∧ ¬z.val q ≡ n+2 [MOD q]) (p : ℕ) (hp : Nat.Prime p) :
    (∀ k : ℕ, (together (edit A n q hq) z).val (p^k) = z.val (p^k)) ∨
      ¬markedAt (together (edit A n q hq) z) p := by
  by_cases spot : p=q
  · subst p
    exact Or.inr (freeArms _ _ _ _ _ ban.1 ban.2)
  by_cases fee : p∣n+2
  · have parts := effect _ _ clear _ listed _ hp.pos p hp (dvd_refl _) fee
    have row := joinRow (edit A n q hq) z _ hp.pos
    have coord := oldElse A n q hq p hp spot 1
    rw [pow_one] at coord
    rw [coord] at row
    exact Or.inr (fun h => h.elim
        (fun lo => parts.1 ((row.dvd_iff (dvd_refl _)).mp lo))
        (fun hi => parts.2 (((row.add_right 2).dvd_iff (dvd_refl _)).mp hi)))
  left
  intro j
  have small : (edit A n q hq).val (p^j)=0 :=
    (oldElse A n q hq p hp spot j).trans (intact _ _ _ hp fee j)
  have pos := pow_pos hp.pos j
  simp only [together,if_neg pos.ne',small,Nat.zero_add,Nat.mod_eq_of_lt (z.lt _ pos)]

end
end Core.DoubleAlias
