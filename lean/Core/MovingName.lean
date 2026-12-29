import Core.ContactControl

/-!
# A mobile ordinary registration passes the fixed coherent probe

The survivor and test phase here never change. Even a real prime name
can pass every old digit at the current clock provided its horizontal
registration is reselected after refinement. The permitted internal
rotation on the ordinary label itself is physically dark.
-/
namespace Core.MovingName

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open Core.InitialContact Core.JointPeriod Core.FixedContact Core.HistoryControl Core.AngularLimits
open Core.ContactEcho Core.SilentOrder Core.EvenSelf Core.JointAlias
open scoped Classical
noncomputable section

theorem copy (M B : ℕ) (pos : 0<M) :
    ∃ n>B, Nat.Prime n ∧ ¬ Nat.Prime (n+2) ∧
      ∀ D>0, D∣M → (origin backwardUnit n).val D=0 ∧
        quietOdd (origin backwardUnit n) D ∧ oneLight (origin backwardUnit n) D := by
  obtain ⟨n,late,hp,miss,old⟩ := deadTranslate B M (M-1) pos (by
    apply Nat.coprime_of_dvd
    intro p prime left right
    apply prime.not_dvd_one
    simpa [show M-(M-1)=1 by omega] using Nat.dvd_sub right left)
  have law := moved backwardUnit n M pos
  have same : (origin backwardUnit n).val M+n ≡ 0+n [MOD M] := by
    rw [Nat.zero_add]
    exact law.trans old.symm
  have vanish := Nat.ModEq.add_right_cancel' n same
  have base : (origin backwardUnit n).val M = 0 :=
    (Nat.mod_eq_of_lt ((origin backwardUnit n).lt M pos)).symm.trans
      (Eq.trans vanish (Nat.zero_mod _))
  refine ⟨n,late,hp,miss,?_⟩
  intro D pd d
  have cell := ((origin backwardUnit n).reduce _ _ pd pos d).symm
  rw [base,Nat.zero_mod] at cell
  refine ⟨cell,(identify _ _ pd).mpr ?_⟩
  rw [cell]
  exact ⟨fun _ => Nat.ModEq.refl _,fun _ _ _ _ _ => Nat.ModEq.refl _⟩

theorem wrongOrder (B : ℕ) :
    compatiblePair backwardUnit ∧ forwardReading backwardUnit B=0 ∧
    (∀ M>0, ∃ n>B, Nat.Prime n ∧ ¬ Nat.Prime (n+2) ∧
       quietOdd (origin backwardUnit n) M ∧ oneLight (origin backwardUnit n) M) ∧
    (∀ n, ¬ sampled (origin backwardUnit n)) := by
  refine ⟨backward_passes,(backwardControl B).2.1,?_,fun n h => backwardFails n ((sameTest _ _).mp h)⟩
  intro M pos
  obtain ⟨n,late,hp,dark,rows⟩ := copy M B pos
  exact ⟨n,late,hp,dark,(rows M pos (dvd_refl _)).2⟩

/-- This is the exact forward obstruction on the original phase if
the unary reading at the compulsory two contact is retained. -/
theorem original (x : Branch) (B : ℕ) :
    forwardReading x B=1 ↔ ∃ n>B, sampled (origin x n) ∧ atTwo (origin x n) := by
  simp only [decisive,physical]

end
end Core.MovingName
