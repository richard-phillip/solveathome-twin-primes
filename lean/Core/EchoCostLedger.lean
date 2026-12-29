import Core.NativeTransfer

/-!
# Quantifier checks against late signed calibrated returns on one dark source
-/
namespace Core.EchoCostLedger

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
open Core.NativeTransfer

open Core.SparseCalibration
open Core.SourceWord Core.SignedPeriod Core.AffineRow Core.ContactRepeat
open Core.CounterTurn Core.SilentReference Core.OnePaidPilot Core.TapeRepeat
open Core.MovingRequest Core.BothTimestamps Core.SeatedWord Core.SameDisplacement
open Core.UnsignedProbe Core.UniqueScalar Core.WholeReturn Core.ControlSeparation
open Core.WholeMirror Core.RowSurvival Core.OneCenter Core.OrbitFailure Core.OrbitLedger

theorem historyCuts (W : ℕ) :
    ∃ y : Branch, noPause y ∧ seatHeld y ∧
      (∀ n, 2≤n → n≤W+11 → ∀ k, D (play y n k)=D (ofNat n)) ∧
      (∀ t b, forwardReading (advance y t) b=0) ∧
      ∀ B, ∃ n>B, D (advance y n)=1 ∧ D (back y n)=0 ∧
       ∀ k, k≠1 → ¬compatiblePair (play y n k) := by
  obtain ⟨z,rank,old,dark,tags⟩ := bankOnly W
  refine ⟨z,rank,unsignedGauge _ rank,old,dark,?_⟩
  intro B
  obtain ⟨n,live,_,_,unique,fade⟩ := tags (B+2)
  have steady := (anchorPrice _).mp (unsignedGauge _ rank)
  have paid : D (play z n 1)=1 := by
    have fee := Set.mem_singleton (1:ℕ)
    rw [←unique] at fee
    exact fee
  refine ⟨n,by omega,by rwa [←launchOne],fade,?_⟩
  intro j different lit
  have account : D (play z n j)=1 := by
    have price := position (repeatTurn z j) n (by omega)
      (by intro p pr;change (j*z.val p)%p=0;rw [steady _ pr,Nat.mul_zero,Nat.zero_mod]) lit
    exact price
  have active : j∈signedMultipliers z n := account
  rw [unique,Set.mem_singleton_iff] at active
  exact different active

/-- The two successful coefficients may be chosen after the probes. A common
origin binds all ordinary turns, all pilots and all component readings. -/
theorem pairedOnce (B : ℕ) (start : 0<B) :
    (∃ y : Branch, noPause y ∧
      ∃ n>B, ∃ i j : ℕ, i≠j ∧ D (play y n i)=1 ∧ D (play y n j)=1) ↔
    ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,tests,n,late,dual⟩
    exact ⟨n,late,direct y _ (by omega)
      ((calibrated _).mpr (unsignedGauge _ tests)) dual⟩
  intro data
  obtain ⟨n,after,p,q⟩ := data
  have stable : noPause (ofNat 0) := (endPrice _).mpr
    ⟨fun _ pr => by rw [ofNat_val _ _ pr.pos,Nat.zero_mod],3,by decide,by decide,
      fun _ => by rw [ofNat_val _ _ (pow_pos (by decide : 0<3) _),Nat.zero_mod]⟩
  refine ⟨ofNat 0,stable,n,after,0,1,by decide,by rw [launchZero,(naturalName _ p.two_le).mpr ⟨p,q⟩],?_⟩
  have check := ordinaryLift _ _ zeroZero p q 0
  rw [Core.SeatedWord.inOrder] at check
  exact check

theorem sameFalseMany (H W : ℕ) (age : H≥1) :
    ∃ y : Branch, (∀ p, Nat.Prime p → p≤W+2 → clean y p) ∧
      (∃ n>W, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
        ∀ j∈Icc 1 H, D (play y n j)=1) ∧
      (∃ p, Nat.Prime p ∧ ∀ x, ∃ k<p+p+p,D (carryTo x y k)=0) := by
  obtain ⟨n,large,hp,dark,y,Q,_,tag,blank,_,paid,_,_⟩ := Core.NameChorus.copiesAt ∅ H W (W+2) age
  have visible (j) (h : j∈Icc 1 H) := (paid j h).2.1
  refine ⟨y,fun _ h small => blank _ h (Or.inl small),
    ⟨n,by omega,hp,dark,visible⟩,?_⟩
  have upper := (paid 1 (mem_Icc.mpr ⟨le_refl _,age⟩)).1
  have arms := (launchMarks hp (tag 1).1 upper).2
  have names := inOrder y n 0
  rw [zeroTimes,Nat.zero_add] at names
  have lost : y.val (Q 1)≠0 := by
    intro light
    rw [←names] at arms
    have reg := turnRow y n _ (tag 1).1.pos
    rw [light,Nat.zero_add] at reg
    exact (tag 1).2.not_ge (Nat.le_of_dvd (by omega)
      (((reg.add_right 2).dvd_iff (dvd_refl _)).mp arms))
  refine ⟨Q 1,(tag 1).1,?_⟩
  intro x
  by_contra! line
  exact lost (classPrice _ _ (tag 1).1 x line)

end
end Core.EchoCostLedger
