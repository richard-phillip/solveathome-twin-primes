import Core.SilentSlot

/-!
# Two entire fresh components kill a single free time in both directions
-/
namespace Core.FreshSilence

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
open Core.SilentSlot

open Core.HeldRow Core.OrbitEdit Core.OrbitLedger Core.SingleOrbit Core.CounterTurn

def guardAt (y : Branch) (t p : ℕ) : Prop :=
  clean y p ∨ clearBoth y t p

/-- At a fresh component an edit of either sign may target an unused
label s. All older booked turns t avoid it on both sides if their two
ordinary names differ from that s. -/
theorem siteFree (y : Branch) (s p : ℕ) (hp : Nat.Prime p) (age : 1<s)
    (size : s+1<p) (type : y.val p=s ∨ y.val p+s=p) :
    shield y backwardUnit p ∧
    ∀ t, t+2+s<p → t≠s → t+2≠s → clearBoth y t p := by
  have pos := hp.pos
  have cut : 1<y.val p ∧ y.val p+1<p := by omega
  have free (a : ℕ) (small : 0<a) (less : a<p+p) (notExact : a≠p) : ¬p∣a := by
    intro hit
    have below := Nat.le_of_dvd small hit
    have high := Nat.le_of_dvd (by omega : 0<a-p) (Nat.dvd_sub hit (dvd_refl _))
    omega
  have seat := joinRow y backwardUnit p pos
  rw [show backwardUnit.val p=p-1 from rfl] at seat
  have noAnchor : ¬markedAt (together y backwardUnit) p := by
    intro payer
    exact payer.elim (fun lo => free _ (by omega) (by omega) (by omega)
      ((seat.dvd_iff (dvd_refl _)).mp lo))
      (fun hi => free _ (by omega) (by omega) (by omega)
        (((seat.add_right 2).dvd_iff (dvd_refl _)).mp hi))
  refine ⟨Or.inr noAnchor,?_⟩
  intro t short apart other
  have f := turnRow y t p pos
  have b := moved y (t+2) p pos
  constructor
  · intro payer
    exact payer.elim (fun lo => free _ (by omega) (by omega) (by omega)
      ((f.dvd_iff (dvd_refl _)).mp lo))
      (fun hi => free _ (by omega) (by omega) (by omega)
        (((f.add_right 2).dvd_iff (dvd_refl _)).mp hi))
  intro payer
  change p∣(origin y (t+2)).val p ∨ p∣(origin y (t+2)).val p+2 at payer
  rcases payer with lo|hi
  · have seat : y.val p ≡ t+2 [MOD p] := by
      have turn := (Nat.modEq_zero_iff_dvd.mpr lo).add_right (t+2)
      rw [Nat.zero_add] at turn
      exact b.symm.trans turn
    have exactFee := seat.eq_of_lt_of_lt (y.lt _ pos) (by omega)
    omega
  have seat : y.val p ≡ t [MOD p] := by
    have turn := (Nat.modEq_zero_iff_dvd.mpr hi).add_right t
    rw [Nat.zero_add,show (origin y (t+2)).val p+2+t=(origin y (t+2)).val p+(t+2) by omega] at turn
    exact b.symm.trans turn
  have exactFee := seat.eq_of_lt_of_lt (y.lt _ pos) (by omega)
  omega

theorem elsewhere (r : ℕ) (hr : Nat.Prime r) (x w : Branch) (p : ℕ)
    (hp : Nat.Prime p) (away : p≠r) : sameP (splice r hr x w) x p := by
  intro j
  apply offPrime _ _ _ _ _ (pow_pos hp.pos _)
  intro d
  exact away (((Nat.dvd_prime hp).mp (hr.dvd_of_dvd_pow d)).resolve_left hr.ne_one).symm

def stamp (s p r : ℕ) (hp : Nat.Prime p) (hr : Nat.Prime r) (y : Branch) :=
  splice r hr (splice p hp y (origin (ofNat 0) s)) (ofNat s)

theorem blackout (b : Page) (s : ℕ) (age : 1<s) :
    ∃ e : Page, b.W≤e.W ∧ copyThrough e.y b.y b.W ∧
      (∀ t≤b.W, t≠s → t+2≠s → ∀ p, Nat.Prime p → b.W<p → guardAt e.y t p) ∧
      ∃ p≤e.W, ∃ r≤e.W, erased e.y s p r := by
  obtain ⟨p,above,hp⟩ := Nat.exists_infinite_primes (b.W+s+4)
  obtain ⟨r,high,hr⟩ := Nat.exists_infinite_primes (p+1)
  let y := stamp s p r hp hr b.y
  have out (l : ℕ) (pr : Nat.Prime l) (a : l≠p) (d : l≠r) : sameP y b.y l :=
    fun j => (elsewhere r hr _ _ l pr d j).trans (elsewhere p hp b.y _ l pr a j)
  have left : sameP y (origin (ofNat 0) s) p :=
    fun k => (elsewhere r hr _ _ p hp (by omega) k).trans (atPrime _ hp _ _ k)
  have right : sameP y (ofNat s) r := atPrime _ hr _ _
  have live (k : ℕ) : y.val (p^k)+s ≡ 0 [MOD p^k] := by
    have step := moved (ofNat 0) s _ (pow_pos hp.pos k)
    rw [ofNat_val _ _ (pow_pos hp.pos k),Nat.zero_mod] at step
    rw [left];exact step
  have small := live 1
  rw [pow_one] at small
  have count : y.val p+s=p := by
    have tag := Nat.modEq_zero_iff_dvd.mp small
    have roof := y.lt p hp.pos
    have up := Nat.le_of_dvd (by omega : 0<y.val p+s) tag
    by_contra wrong
    have other := Nat.le_of_dvd (by omega : 0<y.val p+s-p) (Nat.dvd_sub tag (dvd_refl _))
    omega
  have highAt : y.val r=s := by
    rw [firstSame right,ofNat_val _ _ hr.pos,Nat.mod_eq_of_lt (by omega)]
  have one := siteFree y s p hp age (by omega) (Or.inr count)
  have two := siteFree y s r hr age (by omega) (Or.inl highAt)
  have lived (l : ℕ) (pr : Nat.Prime l) (newP : b.W<l) (a : l≠p) (d : l≠r) :
      clean y l := fun k => (out _ pr a d k).trans (b.tailFree _ pr newP k)
  have tailSafe : boundedSupport y r :=
    fun l pr late => lived l pr (by omega) (by omega) (by omega)
  have secure (l : ℕ) (pr : Nat.Prime l) : shield y backwardUnit l := by
    by_cases a : l=p
    · subst l;exact one.1
    by_cases d : l=r
    · subst l;exact two.1
    have same := out _ pr a d
    rcases b.base _ pr with free|avoid
    · exact Or.inl fun k => (same k).trans (free k)
    right
    rw [markedAt,firstSame (addSame same backwardUnit)]
    exact avoid
  refine ⟨⟨y,r,tailSafe,secure⟩,by dsimp;omega,
    fun l pr old => out l pr (by omega) (by omega),?_,p,by dsimp;omega,r,le_rfl,hp,hr,
    live 2,?_⟩
  · intro t tiny first last l pr big
    by_cases a : l=p
    · subst l;exact Or.inr (one.2 _ (by omega) first last)
    by_cases d : l=r
    · subst l;exact Or.inr (two.2 _ (by omega) first last)
    exact Or.inl (lived _ pr big a d)
  change y.val (r^2) ≡ s [MOD r^2]
  rw [right,ofNat_val _ _ (pow_pos hr.pos _)]
  exact Nat.mod_modEq _ _

end
end Core.FreshSilence
