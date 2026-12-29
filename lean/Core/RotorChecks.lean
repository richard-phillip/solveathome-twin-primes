import Core.ContactSigns

/-!
# Isolated self contacts versus detector calibration

The probes below use one coherent time e and its shared +2 motion.
The sign has to be read at the prime power where the self is due.
-/
namespace Core.RotorChecks

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open Core.SignedEcho Core.EchoBalance Core.EchoControls Core.ContactSigns
open Core.UnaryRotor Core.SingleSweep Core.SourceTime Core.JointAlias
open scoped Classical
noncomputable section

def twoSelf (y : Branch) (M : ℕ) : Prop :=
  oriented M (y.val M+beacon.val M) ∧ oriented M (y.val M+beacon.val M+2)

/-- One literal common reading, same row as every paid contact. -/
theorem commonTape (y : Branch) (M t : ℕ) (_pm : 0<M) [NeZero M]
    (select : t ≡ beacon.val M [MOD M]) :
    (signal M (y.val M+t)=1 ∧ signal M (y.val M+t+2)=1) ↔ twoSelf y M := by
  have stable {a b : ℕ} (law : a ≡ b [MOD M]) : oriented M a ↔ oriented M b := by
    have row : gate M a ↔ gate M b :=
      ⟨gateDescend M M _ _ (dvd_refl _) law,gateDescend M M _ _ (dvd_refl _) law.symm⟩
    have mirror : opposite M a=opposite M b := by unfold opposite;rw [show (a+2)%M=(b+2)%M from law.add_right 2]
    rw [oriented,oriented,row,mirror]
  rw [fromHead,fromHead,stable (select.add_left _),stable ((select.add_left _).add_right 2)]
  rfl

theorem digit (y : Branch) (p k : ℕ) (hp : Nat.Prime p) (odd : p≠2) :
    twoSelf y (p^(k+2)) ↔ y.val (p^(k+2))=0 := by
  letI : NeZero (p^(k+2)) := ⟨(pow_pos hp.pos _).ne'⟩
  simpa only [fromHead,twoSelf] using selfMarks y p k hp odd

/-- Arbitrarily many subdivisions may be skipped. A pair carrying the
orientation must be observed with its paid conductor still isolated. -/
def contactLaw (y : Branch) : Prop :=
  ∀ p, Nat.Prime p → p≠2 → ∀ h : ℕ, ∃ k≥h, twoSelf y (p^(k+2))

theorem recover (y : Branch) :
    contactLaw y ↔ ∀ p, Nat.Prime p → p≠2 → clean y p := by
  constructor
  · intro marks p hp odd j
    obtain ⟨k,tall,h⟩ := marks p hp odd j
    have shift := y.reduce _ _ (pow_pos hp.pos j) (pow_pos hp.pos (k+2)) (pow_dvd_pow p (by omega))
    rw [(digit _ _ _ hp odd).mp h,Nat.zero_mod] at shift
    exact shift.symm
  · intro exactInput p hp odd j
    exact ⟨j,le_rfl,(digit _ _ _ hp odd).mpr (exactInput _ hp odd _)⟩

theorem congruence (x : Branch) (n : ℕ) :
    agrees x (ofNat n) ↔ (origin x n).val 2=0 ∧ contactLaw (origin x n) := by
  rw [recover]
  constructor
  · intro agree
    exact ⟨binaryZero _ _ agree,fun p hp odd => ordinaryDigit x n agree p hp odd⟩
  · rintro ⟨even,keepOdd⟩
    rw [exactHistory]
    constructor
    · have link := moved x n 2 (by decide)
      rw [even,Nat.zero_add] at link
      exact (Nat.mod_eq_of_lt (x.lt _ (by decide : 0<2))).symm.trans link.symm
    · intro p hp odd k
      have pos := pow_pos hp.pos k
      have link := moved x n (p^k) pos
      rw [keepOdd _ hp odd k,Nat.zero_add] at link
      rw [ofNat_val _ _ pos]
      exact (Nat.mod_eq_of_lt (x.lt _ pos)).symm.trans link.symm

theorem fixedCharge (x : Branch) (n : ℕ) :
    trace x n=1 ↔ (origin x n).val 2=0 ∧ contactLaw (origin x n) :=
  (positive _ _).trans (congruence _ _)

theorem receipt (x : Branch) (n : ℕ) :
    measured (origin x n) ↔ (origin x n).val 2=0 ∧ contactLaw (origin x n) :=
  (coordinate x n).trans (congruence x n)

theorem freeze (x : Branch) (n : ℕ) :
    (((origin x n).val 2=0 ∧ contactLaw (origin x n)) ∧ atTwo (origin x n)) ↔ x=ofNat n := by
  rw [←fixedCharge,loneProof]

theorem supplied (B : ℕ) :
    (∃ x, compatiblePair x ∧ ∃ n>B, (origin x n).val 2=0 ∧ contactLaw (origin x n)) ↔
      ∃ z, compatiblePair z ∧ forwardReading z B=1 := by
  simp only [←receipt,transferAt]

theorem addressAtCut (x : Branch) (B : ℕ) :
    forwardReading x B=1 ↔ ∃ n>B, ((origin x n).val 2=0 ∧ contactLaw (origin x n)) ∧ atTwo (origin x n) := by
  simp only [freeze]
  rw [(bothOrders _ _).1,forward_iff]
  refine exists_congr fun n => and_congr_right fun _ => ?_
  exact ⟨fun rep => byRows _ _ fun M pm => (rep _ pm).trans (ofNat_val _ _ pm).symm,
    fun eq M pm => by rw [eq,ofNat_val _ _ pm]⟩

theorem realized (p k B : ℕ) (hp : Nat.Prime p) (odd : p≠2) :
    ∃ t>B, Nat.Prime t ∧ ¬Nat.Prime (t+2) ∧
      t ≡ beacon.val (4*p^(k+2)) [MOD 4*p^(k+2)] ∧
      ∀ y : Branch, ∀ _ : NeZero (p^(k+2)),
        (signal (p^(k+2)) (y.val (p^(k+2))+t)=1 ∧
         signal (p^(k+2)) (y.val (p^(k+2))+t+2)=1) ↔ y.val (p^(k+2))=0 := by
  let Q := p^(k+2)
  have pos := pow_pos hp.pos (k+2)
  letI : NeZero (4*Q) := ⟨(Nat.mul_pos (by decide) pos).ne'⟩
  obtain ⟨t,late,prime,dark,tag,_⟩ := realize (4*Q) B (dvd_mul_right _ _)
  have lift := (tag.of_dvd (dvd_mul_left Q 4)).trans
    (reduceRow beacon pos (NeZero.pos (4*Q)) (dvd_mul_left Q 4))
  exact ⟨t,late,prime,dark,tag,fun y _ => (commonTape _ _ _ pos lift).trans (digit _ _ _ hp odd)⟩

theorem fiveLoses : ¬twoSelf fiveLaunch 25 := by
  intro light
  have exactFive := (digit _ _ 0 (by decide : Nat.Prime 5) (by decide)).mp light
  have row := fiveLaunch.reduce 5 25 (by decide) (by decide) (by decide)
  rw [labelFive.1] at row
  norm_num at exactFive
  omega

theorem fortySevenLoses : ¬twoSelf (origin fake 47) 49 := by
  intro light
  have hit := (digit _ _ 0 (by decide : Nat.Prime 7) (by decide)).mp light
  have row := (origin fake 47).reduce 7 49 (by decide) (by decide) (by decide)
  have four : (origin fake 47).val 7=4 := by
    rw [fakeRegistered];exact atPrime 7 (by decide) (ofNat 0) (ofNat 4) 1
  rw [four] at row
  norm_num at hit
  omega

theorem binaryCopies : contactLaw Core.OneBinary.y ∧ ¬atTwo Core.OneBinary.y :=
  ⟨((receipt Core.OneBinary.control 11).mp binaryStill.1).2,binaryStill.2.1⟩
end
end Core.RotorChecks
