import Core.SelfSquareEcho

/-!
# One luminous whole address detects multiplication on every odd arm
-/
namespace Core.FaithfulPhase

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
open Core.SelfSquareEcho

open Core.NativeAbsence Core.SignedPeriod Core.AffineRow Core.SourceWord Core.HeldRow Core.OnePaidPilot
open Core.ContactRepeat Core.TapeRepeat Core.WholeReturn Core.WholeReprise Core.BothTimestamps
open Core.OrbitFailure Core.CounterTurn

theorem collected (x : Branch) (ok : compatiblePair x) (p : ℕ) (pr : Nat.Prime p)
    (fee : p∣x.val p) (k : ℕ) : x.val (p^(k+1)) ≡ p [MOD p^(k+1)] := by
  simpa only [Nat.add_zero] using
    (arrears x p pr 0 (Or.inl rfl) (by simpa only [Nat.add_zero] using fee) ok k)

/-- A scalar that is itself jointly live pays at most one extra
digit on an occupied tower. No address samples are selected. -/
theorem noBlindPlace (u y : Branch) (lit : compatiblePair u) (p : ℕ) (pr : Nat.Prime p) :
    (∀ k, p^k∣u.val (p^k)*y.val (p^k)) ↔ clean y p := by
  constructor
  · intro fee
    by_cases own : p∣u.val p
    · intro j
      have pos := pow_pos pr.pos (j+1)
      have line := (collected u lit _ pr own j).mul_right (y.val (p^(j+1)))
      have due := (line.dvd_iff (dvd_refl _)).mp (fee (j+1))
      rw [pow_succ',Nat.mul_dvd_mul_iff_left pr.pos,←pow_succ'] at due
      rw [←y.reduce _ _ (pow_pos pr.pos _) pos (pow_dvd_pow p (by omega : j≤j+1))]
      exact Nat.mod_eq_zero_of_dvd due
    intro j
    have pos := pow_pos pr.pos j
    by_cases turn : j=0
    · subst j;rw [pow_zero];exact Nat.lt_one_iff.mp (y.lt _ (by decide))
    have reduce := reduceRow u pr.pos pos (dvd_pow_self _ turn)
    have empty := mt (reduce.dvd_iff (dvd_refl _)).mp own
    have free := (pr.coprime_iff_not_dvd.mpr empty).pow_left j
    exact Nat.eq_zero_of_dvd_of_lt (free.dvd_of_dvd_mul_left (fee j)) (y.lt _ pos)
  intro empty k
  rw [empty _,Nat.mul_zero]
  exact dvd_zero _

theorem sameCost (x y : Branch) (lit : D x=1) (pilot : aligned y) (u : Branch)
    (survived : compatiblePair u) :
    D (together x (scaleBy u y))=1 ↔ D (together x y)=1 := by
  rw [scalarDue _ _ pilot lit,paidPrice _ _ pilot lit]
  constructor
  · exact fun price p hp paid => (noBlindPlace u y survived _ hp).mp (price p hp paid)
  exact fun all p hp stamp => (noBlindPlace u y survived _ hp).mpr (all _ hp stamp)

theorem negativeCost (x v : Branch) (quiet : ∀ p, Nat.Prime p → v.val (p^2)=0)
    (lit : D x=1) : ¬compatiblePair (reverse (together x v)) := by
  obtain ⟨p,hp,odd,tap⟩ := oddCharge _ lit
  have clear := quiet p hp
  have tag : (together x v).val (p^2)=x.val (p^2) := by
    have row := joinRow x v _ (pow_pos hp.pos 2)
    rw [clear,Nat.add_zero] at row
    exact row.eq_of_lt_of_lt ((together _ _).lt _ (pow_pos hp.pos _)) (x.lt _ (pow_pos hp.pos _))
  intro bill
  have back := ((reduceRow (together x v) hp.pos (pow_pos hp.pos 2)
    (dvd_pow_self p (by decide : 2≠0))).symm)
  rw [tag] at back
  have row := back.trans (reduceRow x hp.pos (pow_pos hp.pos 2) (dvd_pow_self p (by decide : 2≠0)))
  obtain ⟨s,arm,trigger⟩ : ∃ s, (s=0 ∨ s=2) ∧ p∣x.val p+s := by
    rcases tap with lo|hi
    · exact ⟨0,Or.inl rfl,by simpa using lo⟩
    exact ⟨2,Or.inr rfl,hi⟩
  have charge := arrears x p hp _ arm trigger ((rightSign _).mp lit).1 1
  have input := reflection (together x v) p hp.pos
  have due := ((row.add_right s).dvd_iff (dvd_refl _)).mpr trigger
  have wire : p∣(reverse (together x v)).val p+(2-s) := by
    apply (Nat.dvd_add_right due).mp
    rwa [show (together x v).val p+s+((reverse (together x v)).val p+(2-s))=
      (together x v).val p+((reverse (together x v)).val p+2) by omega]
  have ticket := arrears _ p hp (2-s) (by omega) wire bill 1
  have debt := reflection (together x v) _ (pow_pos hp.pos 2)
  rw [tag,show x.val (p^2)+((reverse (together x v)).val (p^2)+2)=
      x.val (p^2)+s+((reverse (together x v)).val (p^2)+(2-s)) by omega] at debt
  have threat := Nat.modEq_zero_iff_dvd.mp ((charge.add ticket).symm.trans
    (Nat.modEq_zero_iff_dvd.mpr debt))
  rw [pow_two,←Nat.mul_two] at threat
  exact odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp
    ((Nat.mul_dvd_mul_iff_left hp.pos).mp threat))

theorem unsignedSquare (x y : Branch) (lit : D x=1) (pilot : aligned y) :
    D (together x (scaleBy y y))≠0 ↔ keepsAll x y := by
  rw [←doubledSource _ _ pilot lit]
  have idle (p : ℕ) (hp : Nat.Prime p) : (scaleBy y y).val (p^2)=0 := by
    have price := reduceRow y hp.pos (pow_pos hp.pos 2) (dvd_pow_self _ (by decide : 2≠0))
    rw [pilot _ hp] at price
    have row := Nat.modEq_zero_iff_dvd.mp price
    apply Nat.mod_eq_zero_of_dvd
    simpa only [←pow_two] using (Nat.mul_dvd_mul row row)
  constructor
  · intro hot
    rcases threeValues (together x (scaleBy y y)) with wrong|vacant|regular
    · exact (negativeCost x _ idle lit ((leftSign _).mp wrong).1).elim
    · exact (hot vacant).elim
    exact regular
  intro sign
  rw [sign];decide

end
end Core.FaithfulPhase
