import Core.ForcedReturn

/-!
# Forward transfer with the two measured joint responses

Arbitrarily late common realizations take the first measurement
through the upper-self contact. The second time follows by rotation
of the entire launch by that first time plus one. Both have the same
initial head. A historical binary contact is only needed to single
out the tested branch itself.
-/
namespace Core.RegisterPair

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open Core.InitialContact Core.JointPeriod Core.FixedContact Core.HistoryControl Core.AngularLimits
open Core.ContactEcho Core.SilentOrder Core.EvenSelf Core.ForcedReturn Core.ContactControl
open scoped Classical
noncomputable section

/-- One extra time drawn from the original registration. -/
def following (y : Branch) (M t : ℕ) := t+(t+1)*y.val M

def readTwice (M : ℕ) [NeZero M] (y : Branch) (t : ℕ) : Prop :=
  let P := turn (head M) (y.val M)
  portRead P t = 1 ∧ portRead P (following y M t) = 1

theorem physicalTime (M t : ℕ) [NeZero M] (even : 4 ∣ M) (y : Branch)
    (name : t ≡ beacon.val M [MOD M]) :
    readTwice M y t ↔ visible M 0 (y.val M) := by
  have pos := NeZero.pos M
  have extra : following y M t ≡ second y M [MOD M] :=
    name.add ((name.add_right 1).mul_right _)
  have read (s r : ℕ) (law : s ≡ r [MOD M]) :
      portRead (turn (head M) (y.val M)) s = 1 ↔ gate M (y.val M+r) := by
    rw [sameContact _ _ even]
    exact ⟨gateDescend _ _ _ _ (dvd_refl _) (law.add_left _),
      gateDescend _ _ _ _ (dvd_refl _) (law.symm.add_left _)⟩
  exact (and_congr (read _ _ name) (read _ _ extra)).trans (twoJoint _ _ pos)

/-- All launch phases are tested with this same anchor, chosen
independently of them. There is no independent upper-arm time. -/
theorem laboratory (M T : ℕ) [NeZero M] (even : 4∣M) :
    ∃ t>T, Nat.Prime t ∧ ¬Nat.Prime (t+2) ∧ t ≡ beacon.val M [MOD M] ∧
    ∀ y : Branch, t ≤ following y M t ∧
       (readTwice M y t ↔ visible M 0 (y.val M)) := by
  obtain ⟨t,late,lo,hi,angle,_,_⟩ := realize M T even
  exact ⟨t,late,lo,hi,angle,fun y =>
    ⟨Nat.le_add_right _ _,physicalTime _ _ even y angle⟩⟩

/-- Each M in a cofinal family can be requested at any late turn.
For the actual criterion one representative suffices on each M. -/
def measured (y : Branch) : Prop :=
  ∀ D>0, ∃ M>0, D∣M ∧ 4∣M ∧ ∀ _ : NeZero M, readTwice M y (beacon.val M)

theorem localLaw (y : Branch) (M : ℕ) (pm : 0<M) :
    (oneLight y M ∧ shiftedLight y M) ↔ (quietOdd y M ∧ oneLight y M) :=
  (twoJoint _ _ pm).trans (identify _ _ pm).symm

theorem replaceRest (y : Branch) : measured y ↔ sampled y := by
  constructor
  · intro h D pm
    obtain ⟨M,pos,d,even,hot⟩ := h D pm
    letI : NeZero M := ⟨pos.ne'⟩
    have law := (physicalTime _ _ even _ (Nat.ModEq.refl _)).mp (hot inferInstance)
    exact ⟨M,pos,d,even,(identify _ _ pos).mpr law⟩
  · intro h D pm
    obtain ⟨M,pos,d,even,rest,lit⟩ := h D pm
    have law := (identify _ _ pos).mp ⟨rest,lit⟩
    exact ⟨M,pos,d,even,fun _ => (physicalTime _ _ even _ (Nat.ModEq.refl _)).mpr law⟩

theorem coordinate (x : Branch) (n : ℕ) :
    measured (origin x n) ↔ agrees x (ofNat n) :=
  (replaceRest _).trans (decisive _ _)

theorem transferAt (B : ℕ) :
    (∃ x, compatiblePair x ∧ ∃ n>B, measured (origin x n)) ↔
      ∃ z, compatiblePair z ∧ forwardReading z B = 1 := by
  simp only [replaceRest,oneProbe]

theorem actual (x : Branch) (B : ℕ) :
    forwardReading x B=1 ↔ ∃ n>B, measured (origin x n) ∧ atTwo (origin x n) := by
  simp only [coordinate,physical]

/-- One false launch passes *all* presets but fails this new rotation. -/
theorem fiveStopped (M : ℕ) (pos : 0<M) (tag : 25 ∣ M) :
    oneLight fiveLaunch M ∧ ¬ shiftedLight fiveLaunch M := by
  refine ⟨deceptive _ pos,?_⟩
  intro echo
  have due := firstPaid pos (by decide : Nat.Prime 5) (by decide)
    (show 5^2 ∣ M from tag) echo
  have row := (fiveLaunch.reduce 5 M (by decide) pos ((by decide : 5∣25).trans tag))
  rw [labelFive.1,Nat.mod_eq_zero_of_dvd due] at row
  contradiction

theorem backwardStopped (n : ℕ) : ¬measured (origin backwardUnit n) := by
  rw [replaceRest,sameTest]
  exact backwardFails n

theorem binaryStill :
    measured Core.OneBinary.y ∧ ¬atTwo Core.OneBinary.y ∧
      ∀ B, forwardReading Core.OneBinary.control B=0 :=
  ⟨(replaceRest _).mpr registeredShadow.2.1,
    registeredShadow.2.2.2,registeredShadow.2.2.1⟩

end
end Core.RegisterPair
