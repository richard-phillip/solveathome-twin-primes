import Core.AffineRow

/-!
# The exact stabilizer of the signed reading and its payment test
-/
namespace Core.WholeReturn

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
open Core.AffineRow

open Core.SignedPeriod Core.ContactRepeat

theorem beaconSign : D beacon=1 := (rightSign _).mpr ⟨allowed,contactHere.1⟩

/-- A single whole input tests all common signed periods. At multiplicity
p the upper at p remains marked, hence must pay every digit. -/
theorem beaconAgain (y : Branch) :
    (∀ p, Nat.Prime p → D (carryTo beacon y p)=1) ↔ neutral y := by
  constructor
  · intro kept
    have row := carryLaw beacon y 3 2 (by decide)
    rw [binaryInput _ allowed,binaryInput _ ((rightSign _).mp (kept 3 (by decide))).1] at row
    refine ⟨by have := y.lt 2 (by decide); unfold Nat.ModEq at row;omega,?_⟩
    intro p hp odd
    have fee := upperSelf p hp odd 1
    rw [pow_one] at fee
    exact fullCost _ _ p hp allowed (Or.inr ((fee.dvd_iff (dvd_refl _)).mpr (dvd_refl _)))
      ((rightSign _).mp (kept _ hp)).1
  intro ok p _
  exact (signSame (quietAddition ok _ _)).trans beaconSign

theorem periods (y : Branch) :
    (∀ x, D (together x y)=D x) ↔ neutral y := by
  constructor
  · intro law
    apply (beaconAgain _).mp
    intro p _
    have step (k : ℕ) : D (carryTo beacon y k)=1 := by
      induction k with
      | zero => rw [zeroTimes];exact beaconSign
      | succ i ih => rw [successor,law,ih]
    exact step p
  intro empty x
  rw [←single]
  exact signSame (quietAddition empty _ _)

theorem hideBinary (y : Branch) :
    (∀ x, D (together x y)=D x) ↔ retained y (ofNat 0) := by
  rw [periods]
  unfold neutral Core.OutputTrace.retained clean
  simp only [ofNat_val 0 2 (by decide),Nat.zero_mod]
  constructor
  · exact fun a => ⟨a.1,fun p hp odd k => by rw [ofNat_val _ _ (pow_pos hp.pos _),
      Nat.zero_mod,a.2 p hp odd k]⟩
  · exact fun a => ⟨a.1,fun p hp odd k => by rw [a.2 p hp odd k,
      ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod]⟩

/-- Only the digits on *ordinary input divisors* have to be extracted
for an actual pair. The signed recurrence does not require all higher
digits on unmarked places for an individual launch. -/
theorem finitePayment (x : Branch) (n : ℕ) (old : 2≤n)
    (run : ∀ k<2*(n+2), D (carryTo x (origin x n) k)=1) : Nat.Prime n ∧ Nat.Prime (n+2) := by
  have lit := run 0 (by omega)
  rw [zeroTimes] at lit
  have alive := ((rightSign x).mp lit).1
  have collect (a : ℕ) (due : a=0 ∨ a=2) (size : 2≤n+a) : Nat.Prime (n+a) := by
    obtain ⟨p,hp,tag⟩ := Nat.exists_prime_and_dvd (show n+a≠1 by omega)
    have small := Nat.le_of_dvd (by omega : 0<n+a) tag
    have first := firstEscape x (origin x n) p hp
      (fun j range => ((rightSign _).mp (run j (by omega))).1)
    have oldRow := moved x n _ hp.pos
    rw [first,Nat.zero_add] at oldRow
    have bill := ((oldRow.add_right a).dvd_iff (dvd_refl _)).mp tag
    have fee : markedAt x p := by
      rcases due with rfl|rfl
      · exact Or.inl (by simpa using bill)
      exact Or.inr bill
    have charged := fullCost x (origin x n) p hp alive fee
      ((rightSign _).mp (run p (by omega))).1
    have self (k : ℕ) : localFlank p k (n+a) := by
      have eq := moved x n _ (pow_pos hp.pos (k+1))
      rw [charged _,Nat.zero_add] at eq
      have paid : localFlank p k (x.val (p^(k+1))+a) := by
        rcases due with rfl|rfl
        · rw [Nat.add_zero];exact (alive _ _ hp).1
        exact (alive _ _ hp).2
      have high := eq.add_right a
      exact paid.imp (mt (high.dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp)
        high.trans
    have label := (localFlank_all_depths_iff hp.two_le).mp self
    rwa [label.resolve_left (not_not.mpr tag)]
  exact ⟨collect _ (Or.inl rfl) (by omega),collect _ (Or.inr rfl) (by omega)⟩

theorem takesName (x : Branch) (n : ℕ) (old : 2≤n)
    (run : keepsAll x (origin x n)) : Nat.Prime n ∧ Nat.Prime (n+2) :=
  finitePayment x n old (fun k _ => run k)

theorem repeatSupply (B : ℕ) (pos : 0<B) :
    (∃ x, ∃ n>B, keepsAll x (origin x n)) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨x,n,late,run⟩
    exact ⟨n,late,takesName x n (by omega) run⟩
  rintro ⟨n,late,paid⟩
  have live := (naturalName _ (by omega : 2≤n)).mpr paid
  have zero : origin (ofNat n) n=ofNat 0 := by
    apply byRows
    intro M h
    have row := moved (ofNat n) n M h
    rw [ofNat_val _ _ h] at row
    have due := row.trans (Nat.mod_modEq _ _)
    rw [ofNat_val _ _ h,Nat.zero_mod]
    have bill := Nat.ModEq.add_right_cancel' n (show (origin (ofNat n) n).val M+n ≡ 0+n [MOD M]
      by rw [Nat.zero_add];exact due)
    exact bill.eq_of_lt_of_lt ((origin _ _).lt _ h) h
  refine ⟨ofNat n,n,late,?_⟩
  rw [zero]
  have old : neutral (ofNat 0) := by
    rw [←periods,hideBinary]
    exact ⟨rfl,fun _ _ _ _ => rfl⟩
  exact fun k => (signSame (quietAddition old _ _)).trans live

end
end Core.WholeReturn
