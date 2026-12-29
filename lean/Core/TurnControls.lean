import Core.SignedCylinder

/-!
# Controls for the completed sign

Testing the address itself and testing a suspended name have
different semantics. All aliases below move in their entirety.
-/
namespace Core.TurnControls

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket
open Core.ForcedReturn Core.ContactControl Core.ContactEcho
open scoped Classical
noncomputable section

theorem unitDirection :
    advance backwardUnit 2 = ofNat 1 ∧ J backwardUnit=1 ∧
      J (reverse backwardUnit)=1 ∧ D backwardUnit=0 := by
  have no := rejectedUnit
  have back := (reversedInput _ backward_passes).mpr no
  refine ⟨?_,by rw [localRead,if_pos backward_passes],
    by rw [localRead,if_pos back],by rw [onPair _ backward_passes,if_neg no]⟩
  apply byRows
  intro M pm
  change (if M=0 then 0 else (M-1+2)%M)=_
  rw [if_neg pm.ne',show M-1+2=M+1 by omega,ofNat_val _ _ pm,Nat.add_mod_left]

theorem ordinaryEleven :
    D (ofNat 11)=1 ∧ forwardReading (ofNat 11) 10=1 := by
  exact ⟨(rightSign _).mpr ⟨lowPair,onePositiveSelf _ 11 (ofNat_val 11)⟩,
    (bothOrders _ _).1.mpr ((forward_iff _ _).mpr ⟨11,by decide,ofNat_val _⟩)⟩

theorem fiveDifference :
    D mixed=1 ∧ (∀ B, forwardReading mixed B=0) ∧
    oneLight fiveLaunch 25 ∧ ¬ shiftedLight fiveLaunch 25 := by
  exact ⟨(rightSign _).mpr ⟨mixedPasses,(positiveMixed 0).2.1⟩,
    fun B => (mixedControl.2.2.2 B).1,fiveStopped _ (by decide) (dvd_refl _)⟩

/-- The involution projects through exactly the same retained digits. -/
theorem flipped {x z : Branch} (law : retained x z) : retained (reverse x) (reverse z) := by
  have seen (M : ℕ) (h : x.val M=z.val M) : (reverse x).val M=(reverse z).val M := by
    simp only [reverse,h]
  exact ⟨seen _ law.1,fun p hp odd k => seen _ (law.2 p hp odd k)⟩

theorem sameTurn {x z : Branch} (law : retained x z) (t : ℕ) :
    retained (advance x t) (advance z t) := by
  have seen (M : ℕ) (h : x.val M=z.val M) :
      (advance x t).val M=(advance z t).val M := by simp only [advance,h]
  exact ⟨seen _ law.1,fun p hp odd k => seen _ (law.2 p hp odd k)⟩

theorem samePair {x z : Branch} (law : retained x z) : J x=J z := by
  have back : retained z x := ⟨law.1.symm,fun p hp odd k => (law.2 p hp odd k).symm⟩
  have eq : compatiblePair x ↔ compatiblePair z :=
    ⟨image ((exactHistory _ _).mpr law),image ((exactHistory _ _).mpr back)⟩
  rw [localRead,localRead,eq]

/-- Even keeping the two unsigned values after every common motion
does not replace the raw historical contact at two. -/
theorem aliasTurns {x z : Branch} (law : retained x z) (t : ℕ) :
    J (advance x t) = J (advance z t) ∧
    J (reverse (advance x t)) = J (reverse (advance z t)) ∧
    D (advance x t) = D (advance z t) := by
  have h := sameTurn law t
  exact ⟨samePair h,samePair (flipped h),by rw [D,D,samePair h,samePair (flipped h)]⟩

theorem binaryDifference :
    D Core.OneBinary.control=1 ∧
    (∀ t, D (advance Core.OneBinary.control t)=D (advance (ofNat 11) t)) ∧
    measured Core.OneBinary.y ∧ ¬ atTwo Core.OneBinary.y ∧
    ∀ B, forwardReading Core.OneBinary.control B=0 := by
  have h := keep Core.OneBinary.joint.2.1
  refine ⟨?_,fun t => (aliasTurns h t).2.2,binaryStill⟩
  rw [D,samePair h,samePair (flipped h)]
  exact ordinaryEleven.1

/-- The same physical lower row at every depth, with no new launch.
The cost can be paid by upper labels that never name one ordinary row. -/
theorem liftedFailure (T : ℕ) :
    ∃ n>T, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧
    ∃ x, D x=1 ∧ (∀ B,forwardReading x B=0) ∧
      ∀ t, hits x t ↔ hits (ofNat n) t ∨ t=2 := by
  obtain ⟨n,late,hp,_,x,hx,_,contact,_,tape,_,esc,_,_⟩ :=
    Core.PostCutControl.falseLaunch (T+2) 2 1 (by decide) (by decide) (by decide)
  have mark := contact 1
  rw [pow_one,Nat.mod_self] at mark
  refine ⟨n,by omega,hp.2.1,hp.2.2,x,(rightSign _).mpr
    ⟨hx,n,hp.2.1,Or.inl ?_⟩,esc,tape⟩
  rw [mark]
  exact dvd_zero _

/-- The physical decision is unchanged if the difference is taken first.
The ordinary label inside the existential is literally the same one. -/
theorem lawAt (x : Branch) (n : ℕ) :
    (measured (origin x n) ∧ atTwo (origin x n)) ↔
       x=ofNat n := by
  rw [coordinate]
  exact ⟨fun h => (reconstruct h.1).mp h.2, fun eq => by
    have same := (exactHistory x (ofNat n)).mpr (by rw [eq];exact ⟨rfl, fun _ _ _ _ => rfl⟩)
    exact ⟨same,(reconstruct same).mpr eq⟩⟩

/-- A true ordinary time forces the same positive sign and the physical row.
The detector is meaningful at a nominated time, before quantifying it. -/
theorem positiveName (x : Branch) (n : ℕ) (late : 2≤n) (pass : D x=1)
    (probes : measured (origin x n)) (hist : atTwo (origin x n)) :
    Nat.Prime n ∧ Nat.Prime (n+2) := by
  have eq := (lawAt x n).mp ⟨probes,hist⟩
  exact (naturalName _ late).mp (eq ▸ pass)

end
end Core.TurnControls
