import Core.PaidParity

/-!
# A second forced contact on a late false rotor

The upper self q pays on its entire own component. The fake ordinary
launch n is genuinely prime and n+2 is genuinely composite. The label
q is chosen before n, while all future observation times remain on
the single co-rotating history. All assertions here are arithmetic or
CRT statements on the original input.
-/
namespace Core.ReservedSeat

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
open Core.SignedPresets Core.PaidParity
open Finset
open scoped Classical
noncomputable section

/-- The row retained for a new upper self is a unit launch label.
Both probe marks must remain units when that component is booked. -/
theorem freeLabel (S : Finset Branch) (p : ℕ) (hp : Nat.Prime p)
    (plenty : S.card+S.card<p) (zero : ofNat 0∈S) :
    ∃ r, ¬p∣r ∧ ¬p∣r+2 ∧
      ∀ z∈S, ¬ z.val p ≡ r [MOD p] ∧ ¬ z.val p ≡ r+2 [MOD p] := by
  let d := delta S p
  have ok : safe S p d := safer _ _ hp plenty
  let r := 2*p-2-d%p
  have good : p∣d+r+2 := by
    have built := Nat.mod_add_div d p
    rw [show d+r+2=p*(d/p+2) by
      unfold r
      have := Nat.mod_lt d hp.pos
      have := hp.two_le
      rw [mul_add,mul_two]
      omega]
    exact dvd_mul_right _ _
  have offset (z : Branch) (spot : z∈S) :
      ¬ z.val p ≡ r [MOD p] ∧ ¬ z.val p ≡ r+2 [MOD p] := by
    obtain ⟨lo,hi⟩ := ok z spot
    exact ⟨fun m => hi ((((m.add_left d).add_right 2).dvd_iff (dvd_refl _)).mpr good),
      fun m => lo (((m.add_left d).dvd_iff (dvd_refl _)).mpr
        (by rw [←Nat.add_assoc];exact good))⟩
  obtain ⟨low,high⟩ := offset _ zero
  rw [ofNat_val _ _ hp.pos,Nat.zero_mod] at low high
  exact ⟨r,fun f => low (Nat.modEq_zero_iff_dvd.mpr f).symm,
    fun f => high (Nat.modEq_zero_iff_dvd.mpr f).symm,offset⟩

/-- Simultaneously secure the old digits and the new place q.
The lower label can be taken past q and the ordinary upper is dark. -/
theorem roomWithSeat (S : Finset Branch) (B W : ℕ) :
    ∃ q>W+2, Nat.Prime q ∧ ∃ n>B, q<n ∧ Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
      spare (insert (ofNat n) (insert (ofNat 0) S)) n ∧
      (∀ p, Nat.Prime p → p∣n+2 → W+2<p) ∧
      ¬q∣n+2 ∧ (∀ z∈S, ¬ z.val q ≡ n [MOD q] ∧ ¬ z.val q ≡ n+2 [MOD q]) := by
  classical
  let L := W+2+2*(S.card+2)
  let H := L.factorial
  have ph := Nat.factorial_pos L
  obtain ⟨q,late,hq⟩ := Nat.exists_infinite_primes (L+H+1)
  have ample := card_insert_le (ofNat 0) S
  have wide : (insert (ofNat 0) S).card+(insert (ofNat 0) S).card < q := by unfold L at late;omega
  obtain ⟨r,unit,other,free⟩ :=
    freeLabel _ _ hq wide (mem_insert_self _ S)
  have miss : ¬ q∣H := by
    intro paid
    have old := Nat.le_of_dvd ph paid
    omega
  have cop := (hq.coprime_iff_not_dvd.mpr miss).symm
  let u := Nat.chineseRemainder cop (H-1) r
  have low := u.property.1
  have high := u.property.2
  have pass : Nat.Coprime u.val (H*q) := by
    apply Nat.coprime_of_dvd
    intro p prime meets div
    rcases prime.dvd_mul.mp div with a|b
    · have h := (low.dvd_iff a).mp meets
      apply prime.not_dvd_one
      simpa [show H-(H-1)=1 by omega] using Nat.dvd_sub a h
    have eq := (Nat.dvd_prime_two_le hq prime.two_le).mp b
    subst p
    exact unit ((high.dvd_iff (dvd_refl _)).mp meets)
  obtain ⟨n,above,hp,dead,tape⟩ := deadTranslate (B+q) (H*q) u.val (Nat.mul_pos ph hq.pos) pass
  have crest := (tape.of_dvd (dvd_mul_left _ _)).trans high
  have freeRow := (tape.of_dvd (dvd_mul_right _ _)).trans low
  have tariff (p : ℕ) (prime : Nat.Prime p) (bill : p∣n+2) : L<p := by
    by_contra! inside
    have pay := Nat.dvd_factorial prime.pos inside
    have paid := ((freeRow.add_right 2).dvd_iff pay).mp bill
    apply prime.not_dvd_one
    rw [show 1=H-1+2-H by omega]
    exact Nat.dvd_sub paid pay
  refine ⟨q,by unfold L at late;omega,hq,n,by omega,by omega,hp,dead,?_,
    fun p prime bill => by have := tariff _ prime bill;unfold L at this;omega,
    fun d => other (((crest.add_right 2).dvd_iff (dvd_refl _)).mp d),?_⟩
  · intro p prime bill
    have c1 := card_insert_le (ofNat n) (insert (ofNat 0) S)
    have size := tariff _ prime bill
    unfold L at size
    omega
  · intro z inc
    obtain ⟨b,t⟩ := free z (mem_insert_of_mem inc)
    exact ⟨fun agree => b (agree.trans crest),fun agree => t (agree.trans (crest.add_right 2))⟩

/-- The booked upper is an actual p-component, never a motion
of the other port to a separately selected CRT row. -/
def reserve (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) : Branch :=
  splice q hq (advance (source A n) n) (ofNat (q-2))

def edit (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) : Branch :=
  origin (reserve A n q hq) n

theorem upperHere (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (k : ℕ) :
    (reserve A n q hq).val (q^k)+2 ≡ q [MOD q^k] := by
  rw [reserve,atPrime,ofNat_val _ _ (pow_pos hq.pos _)]
  have h := (Nat.mod_modEq (q-2) (q^k)).add_right 2
  rwa [Nat.sub_add_cancel hq.two_le] at h

theorem rowAt (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (k : ℕ) :
    (edit A n q hq).val (q^k)+n+2 ≡ q [MOD q^k] :=
  ((moved _ _ _ (pow_pos hq.pos _)).add_right _).trans (upperHere A n q hq k)

theorem oldElse (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q)
    (p : ℕ) (hp : Nat.Prime p) (away : p≠q) (k : ℕ) :
    (edit A n q hq).val (p^k)=(source A n).val (p^k) := by
  have free : ¬q∣p^k := fun e =>
    away (((Nat.dvd_prime hp).mp (hq.dvd_of_dvd_pow e)).resolve_left hq.ne_one).symm
  have pos := pow_pos hp.pos k
  have law := moved (reserve A n q hq) n _ pos
  rw [reserve,offPrime _ _ _ _ _ pos free] at law
  have physical : (advance (source A n) n).val (p^k) ≡ (source A n).val (p^k)+n [MOD p^k] := by
    simp only [advance,if_neg pos.ne'];exact Nat.mod_modEq _ _
  have eq := Nat.ModEq.add_right_cancel' n (law.trans physical)
  unfold Nat.ModEq at eq
  rw [Nat.mod_eq_of_lt ((origin _ _).lt _ pos),Nat.mod_eq_of_lt ((source _ _).lt _ pos)] at eq
  exact eq

theorem freeArms (A : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (z : Branch)
    (left : ¬z.val q ≡ n [MOD q]) (right : ¬z.val q ≡ n+2 [MOD q]) :
    ¬markedAt (together (edit A n q hq) z) q := by
  let y := edit A n q hq
  have budget := rowAt A n q hq 1
  rw [pow_one] at budget
  have due : q ∣ y.val q+(n+2) := by
    rw [←Nat.add_assoc]
    exact (budget.dvd_iff (dvd_refl _)).mpr (dvd_refl _)
  have common := joinRow y z _ hq.pos
  intro tag
  have base := Nat.modEq_zero_iff_dvd.mpr due
  apply tag.elim
  · intro h
    exact right (Nat.ModEq.add_left_cancel' (y.val q)
      ((Nat.modEq_zero_iff_dvd.mpr ((common.dvd_iff (dvd_refl _)).mp h)).trans base.symm))
  · intro h
    have catchRow := (((common.add_right 2).dvd_iff (dvd_refl _)).mp h)
    have contact : y.val q+z.val q+2 ≡ y.val q+n+2 [MOD q] :=
      (Nat.modEq_zero_iff_dvd.mpr catchRow).trans ((by rw [Nat.add_assoc];exact base.symm))
    exact left (Nat.ModEq.add_left_cancel' _ (Nat.ModEq.add_right_cancel' _ contact))

end
end Core.ReservedSeat
