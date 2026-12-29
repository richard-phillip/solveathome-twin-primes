import Core.OnePaidPilot

/-!
# One fixed native displacement with unrelated pilots, old controls and two mirrored occupied turns
-/
namespace Core.NativeTransfer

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
open Core.OnePaidPilot

open Core.TapeRepeat Core.SeatedWord Core.SparseCalibration
open Core.SourceWord Core.SignedPeriod Core.SameDisplacement Core.MovingRequest
open Core.BothTimestamps Core.SilentReference Core.RecurringAlias Core.OrbitFailure
open Core.ControlSeparation Core.CounterTurn Core.UpperReturn Core.UnsignedProbe
open Core.WholeMirror Core.UniqueScalar Core.SingleOrbit Core.PulseControl

def ordinaryReturn (y : Branch) (B : ℕ) : Prop :=
  ∃ n>B, D (advance y n)≠0 ∧ D (back y n)≠0

theorem openingPrice (B : ℕ) (positiveTime : 0<B) :
    (∃ y, noPause y ∧ ordinaryReturn y B) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,run,fire⟩
    exact oldPrice y B ⟨run,by
      obtain ⟨n,late,steps⟩ := fire
      exact ⟨n,late,by omega,steps⟩⟩
  intro truePair
  obtain ⟨n,high,low,top⟩ := truePair
  have fixed : noPause (ofNat 0) := (endPrice _).mpr
    ⟨(anchorPrice _).mp (by apply lightSeat;intro p hp;rw [ofNat_val _ _ hp.pos,Nat.zero_mod]),
      3,by decide,by decide,fun k => by rw [ofNat_val _ _ (pow_pos (by decide : 0<3) _),Nat.zero_mod]⟩
  refine ⟨ofNat 0,fixed,n,high,?_,?_⟩
  have natural := ordinaryLift _ _ zeroZero low top 0
  rw [Core.AffineRow.zeroTimes] at natural
  · rw [natural];decide
  rw [fixedBack,WholeMirror.swaps,(WholeReturn.periods _).mpr zeroZero _,turnOver,
     (naturalName _ low.two_le).mpr ⟨low,top⟩];decide

theorem nativeSource :
    (∃ y, noPause y ∧ ∀ B, ordinaryReturn y B) ↔
      ∀ B, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨y,rank,abroad⟩ B
    obtain ⟨n,late,pair⟩ := (openingPrice (B+1) (by omega)).mp ⟨y,rank,abroad _⟩
    exact ⟨n,by omega,pair⟩
  intro rich
  have held : noPause (ofNat 0) := (endPrice _).mpr
    ⟨fun p hp => by rw [ofNat_val _ _ hp.pos,Nat.zero_mod],
      3,by decide,by decide,fun j => by rw [ofNat_val _ _ (pow_pos (by decide : 0<3) _),Nat.zero_mod]⟩
  refine ⟨ofNat 0,held,?_⟩
  intro B
  obtain ⟨n,high,hp,hq⟩ := rich B
  have out := ordinaryLift _ _ zeroZero hp hq 0
  rw [Core.AffineRow.zeroTimes] at out
  refine ⟨n,high,by rw [out];decide,?_⟩
  rw [fixedBack,WholeMirror.swaps,(WholeReturn.periods _).mpr zeroZero _,turnOver,
    (naturalName _ hp.two_le).mpr ⟨hp,hq⟩];decide

theorem bankOnly (W : ℕ) :
    ∃ y, noPause y ∧
      (∀ m, 2≤m → m≤W+11 → ∀ k, D (play y m k)=D (ofNat m)) ∧
      (∀ n b, forwardReading (advance y n) b=0) ∧
      (∀ B, ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
       signedMultipliers y n={1} ∧ D (back y n)=0) := by
  obtain ⟨y,honest,prior,_,_,_,dark,tape,lit⟩ := oldCalibration W
  have long (j : ℕ) : D (carryTo (advance y 11) y j)=1 := by
    rw [Core.SeatedWord.inOrder,tape _ (by decide) (by omega),ordinaryEleven.1]
  have openPort : noPause y := fun _ => ⟨advance y 11,fun k _ => by rw [long];decide⟩
  refine ⟨y,openPort,tape,dark,?_⟩
  intro b
  obtain ⟨n,late,hp,bad,shine,onlyOne,other⟩ := lit b
  refine ⟨n,late,hp,bad,?_,other⟩
  ext j
  constructor
  · have body (h : j∈signedMultipliers y n) : compatiblePair (play y n j) :=
      ((rightSign _).mp h).1
    exact fun yes => Set.mem_singleton_iff.mpr (Classical.byContradiction fun missed => onlyOne _ missed (body yes))
  intro home
  rw [Set.mem_singleton_iff] at home
  change D (play y n j)=1
  rw [home,launchOne];exact shine

theorem oppositeOnly (W : ℕ) :
    ∃ y, (∀ t, D (back y t)= -D (advance y t)) ∧
      (∀ B, ordinaryReturn y B) ∧ (¬noPause y) ∧
      (∀ t≤W, D (advance y t)=D (ofNat t)) := by
  obtain ⟨y,sym,old,cofinal,p,pr,short⟩ := falseReflection W
  refine ⟨y,sym,?_,?_,old⟩
  · intro B
    obtain ⟨n,high,_,_,sign⟩ := cofinal B
    exact ⟨n,high,by rw [sign];decide,by rw [sym,sign];decide⟩
  intro pilot
  obtain ⟨n,big,hp,dead,lit⟩ := cofinal 2
  exact dead (oppositeSupply _ _ (by omega) ((anchorPrice _).mp (unsignedGauge _ pilot))
    (by rw [lit];decide) (by rw [sym,lit];decide)).2

end
end Core.NativeTransfer
