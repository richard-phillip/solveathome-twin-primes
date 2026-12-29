import Core.EchoControls

/-!
# Two successive oriented payments on a native contact

The launch row and the following row inhabit one tape. Both
contacts have to face forward on the component that is examined.
No extra phase, name, average or order of search is chosen.
-/
namespace Core.ContactSigns

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open Core.SignedEcho Core.EchoBalance Core.EchoControls
open scoped Classical
noncomputable section

def oriented (M n : ℕ) : Prop := gate M n ∧ ¬gate M (opposite M n)

theorem fromHead (M n : ℕ) [NeZero M] : signal M n=1 ↔ oriented M n := by
  rw [signal,twoFromOne,twoFromOne]
  by_cases h : gate M n <;> by_cases r : gate M (opposite M n) <;> norm_num [oriented,h,r]

theorem support (M n : ℕ) (pos : 0<M) :
    oriented M n ↔ gate M n ∧ charged M n := by
  unfold oriented
  exact and_congr_right fun ok => antiAlias _ _ _ (reflectRow _ _ pos) ok

/-- Subtract full orientations, then ask for one available positive
lift and no negative competitor over the same row. -/
theorem orientedFiber (M n : ℕ) (pos : 0<M) :
    oriented M n ↔ canSee M n 1 ∧ ¬canSee M n (-1) := by
  rw [positiveImage _ _ pos,negativeImage _ _ pos]
  rfl

theorem binaryQuiet (k n : ℕ) [NeZero (2^k)] : signal (2^k) n=0 := by
  let M := 2^k
  let r := opposite M n
  have pos := NeZero.pos M
  have no (s : ℕ) (live : gate M s) : ¬charged M s := by
    rintro ⟨p,hp,d,tag⟩
    have seen := (dvd_pow_self p (by decide : 2≠0)).trans d
    have eq := (Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp (hp.dvd_of_dvd_pow seen)
    subst p
    exact tag.elim (live.1.1 seen) (live.2.1 seen)
  have law := reflectRow M n pos
  have mirrors : gate M n ↔ gate M r := by
    constructor
    · intro h
      by_contra bad
      exact no n h ((antiAlias _ _ _ law h).mp bad)
    · intro h
      by_contra bad
      have flip : M∣r+(n+2) := by rw [show r+(n+2)=n+(r+2) by omega];exact law
      exact no r h ((antiAlias _ _ _ flip h).mp bad)
  rw [signal,twoFromOne,twoFromOne,mirrors,sub_self]

private theorem noOther {p q j : ℕ} (hp : Nat.Prime p) (hq : Nat.Prime q)
    (pay : q ∣ p^j) : q=p :=
  (Nat.dvd_prime_two_le hp hq.two_le).mp (hq.dvd_of_dvd_pow pay)

theorem releasePower {p j : ℕ} (hp : Nat.Prime p) (odd : p≠2) :
    ¬2∣p^j := fun h => odd ((noOther hp Nat.prime_two h).symm)

/-- On a single odd component the sign +1 records the exact self,
including its label digit which uncharged units do not pay. -/
theorem oneCharge (p k n : ℕ) (hp : Nat.Prime p) (odd : p≠2) :
    oriented (p^(k+2)) n ↔
      n ≡ p [MOD p^(k+2)] ∨ n+2 ≡ p [MOD p^(k+2)] := by
  have pos := pow_pos hp.pos (k+2)
  have d := dvd_pow_self p (by omega : k+2 ≠ 0)
  have contact (v : ℕ) (live : port (p^(k+2)) v) (touch : p∣v) :
      v ≡ p [MOD p^(k+2)] :=
    (live.2 p (k+1) hp (dvd_refl _)).resolve_left (not_not.mpr touch)
  have arm (v : ℕ) (yes : p∣v → v ≡ p [MOD p^(k+2)]) :
      port (p^(k+2)) v := by
    refine ⟨fun h => (releasePower hp odd h).elim,?_⟩
    intro q j hq sub
    have eq := noOther hp hq ((dvd_pow_self _ (by omega : j+1≠0)).trans sub)
    subst q
    by_cases bill : p∣v
    · exact Or.inr ((yes bill).of_dvd sub)
    exact Or.inl bill
  have noTwo : ¬p∣2 := fun h => odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp h)
  rw [support _ _ pos]
  constructor
  · rintro ⟨ok,q,hq,due,incoming⟩
    have eq := noOther hp hq ((dvd_pow_self _ (by decide : 2≠0)).trans due)
    subst q
    exact incoming.imp (contact _ ok.1) (contact _ ok.2)
  · intro mark
    have exactOne : ¬(p∣n ∧ p∣n+2) := fun a => noTwo ((Nat.dvd_add_right a.1).mp a.2)
    have due : p∣n ∨ p∣n+2 :=
      mark.imp (fun h => (h.dvd_iff d).mpr (dvd_refl _))
        (fun h => (h.dvd_iff d).mpr (dvd_refl _))
    have pass : gate (p^(k+2)) n := by
      refine ⟨arm _ (fun touch => mark.resolve_right ?_),arm _ (fun touch => mark.resolve_left ?_)⟩
      · exact fun h => exactOne ⟨touch,(h.dvd_iff d).mpr (dvd_refl _)⟩
      · exact fun h => exactOne ⟨(h.dvd_iff d).mpr (dvd_refl _),touch⟩
    exact ⟨pass,p,hp,pow_dvd_pow _ (by omega),due⟩

/-- Two common times are adjacent without scanning any other rows.
The odd prime cannot collect both outside contacts of the triple. -/
theorem straddle (p k t : ℕ) (hp : Nat.Prime p) (odd : p≠2) :
    (oriented (p^(k+2)) t ∧ oriented (p^(k+2)) (t+2)) ↔
    t+2 ≡ p [MOD p^(k+2)] := by
  rw [oneCharge _ _ _ hp odd,oneCharge _ _ _ hp odd]
  refine ⟨fun h => h.1.resolve_left ?_, fun lit => ⟨Or.inr lit,Or.inl lit⟩⟩
  intro low
  by_cases paid : t+2 ≡ p [MOD p^(k+2)]
  · have d := dvd_pow_self p (by omega : k+2≠0)
    have same := Nat.ModEq.add_left_cancel' t
      ((paid.trans low.symm).trans (by rw [Nat.add_zero];exact Nat.ModEq.refl _ :
        t ≡ t+0 [MOD p^(k+2)]))
    exact odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp
      (d.trans (Nat.modEq_zero_iff_dvd.mp same)))
  have high := h.2.resolve_left paid
  have lock : t+4 ≡ t+0 [MOD p^(k+2)] := by
    rw [Nat.add_zero,show t+4=t+2+2 by omega]
    exact high.trans low.symm
  have four := (dvd_pow_self p (by omega : k+2≠0)).trans
    (Nat.modEq_zero_iff_dvd.mp (Nat.ModEq.add_left_cancel' t lock))
  exact odd ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp
    (hp.dvd_of_dvd_pow (show p∣2^2 from four)))

theorem selfMarks (y : Branch) (p k : ℕ) [NeZero (p^(k+2))]
    (hp : Nat.Prime p) (odd : p≠2) :
    (signal (p^(k+2)) (y.val (p^(k+2)) + beacon.val (p^(k+2)))=1 ∧
     signal (p^(k+2)) (y.val (p^(k+2)) + beacon.val (p^(k+2))+2)=1) ↔
        y.val (p^(k+2))=0 := by
  let Q := p^(k+2)
  rw [fromHead,fromHead,straddle _ _ _ hp odd,Nat.add_assoc]
  have label := upperSelf p hp odd (k+2)
  change y.val Q+(beacon.val Q+2) ≡ p [MOD Q] ↔ y.val Q=0
  constructor
  · intro bright
    have tie : y.val Q + (beacon.val Q+2) ≡ 0 + (beacon.val Q+2) [MOD Q] := by
      rw [Nat.zero_add];exact bright.trans label.symm
    exact Nat.eq_zero_of_dvd_of_lt (Nat.modEq_zero_iff_dvd.mp
      (Nat.ModEq.add_right_cancel' _ tie)) (y.lt Q (pow_pos hp.pos _))
  · intro low
    rw [low,Nat.zero_add]
    exact label

end
end Core.ContactSigns
