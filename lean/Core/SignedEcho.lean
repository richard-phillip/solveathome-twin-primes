import Core.EchoDigits

/-!
# One co-rotating signed readout

A digit missing at a finite self contact is repaid by one more level on
that same component. On the whole register the two signs identify the
two possible physical contacts with the proposed name, up to binary
joint invisibility. Neither sign constructs a name.
-/
namespace Core.SignedEcho

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open scoped Classical
noncomputable section

theorem allGates (x : Branch) : compatiblePair x ↔ ∀ M>0,gate M (x.val M) := by
  refine ⟨fun h => nativeProjects _ h,?_⟩
  intro h p k hp
  have heads := h (p^(k+1)) (pow_pos hp.pos _)
  exact ⟨heads.1.2 p k hp (dvd_refl _),heads.2.2 p k hp (dvd_refl _)⟩

theorem threeOwns (y : Branch) :
    hasCharge (shot y) ∧ hasCharge (reverse (shot y)) := by
  have h := top (k:=0) y (by decide : 0<3) (by decide : Nat.Prime 3)
    (by decide) (by decide)
  rw [pow_one] at h
  have div : 3∣(shot y).val 3+2 :=
    (h.dvd_iff (dvd_refl _)).mpr (dvd_add (dvd_mul_right _ _) (dvd_refl _))
  have law := reflection (shot y) 3 (by decide)
  refine ⟨⟨3,by decide,Or.inr div⟩,3,by decide,Or.inl ?_⟩
  rw [show (shot y).val 3+((reverse (shot y)).val 3+2)=
      (shot y).val 3+2+(reverse (shot y)).val 3 by omega] at law
  exact (Nat.dvd_add_right div).mp law

/-- Right is the launch at the proposed lower. Left is the same name
registered two turns later. Both are read at this same feedback time. -/
def trace (x : Branch) (n : ℕ) := D (shot (origin x n))

theorem originLaw (x : Branch) (n t M : ℕ) (pm : 0<M) :
    debt M ((origin x (n+t)).val M+t) ↔
    ((2 ∣ M → x.val M ≡ n [MOD 2]) ∧
      ∀ p k : ℕ, Nat.Prime p → p≠2 → p^(k+1)∣M → x.val M ≡ n [MOD p^k]) := by
  let y := origin x (n+t)
  have source (q : ℕ) (d : q ∣ M) : q∣y.val M+t ↔ x.val M ≡ n [MOD q] := by
    have base := moved x (n+t) M pm
    have row : y.val M+t+n ≡ x.val M [MOD q] := by
      rw [show y.val M+t+n=y.val M+(n+t) by omega]
      exact base.of_dvd d
    have eq : y.val M+t ≡ 0 [MOD q] ↔ x.val M ≡ n [MOD q] := by
      constructor
      · intro h
        exact row.symm.trans (by simpa only [Nat.zero_add] using h.add_right n)
      · intro h
        apply Nat.ModEq.add_right_cancel' n
        rw [Nat.zero_add]
        exact row.trans h
    exact Nat.modEq_zero_iff_dvd.symm.trans eq
  exact and_congr (imp_congr_right (source 2)) (forall_congr' fun p =>
    forall_congr' fun k => imp_congr_right fun _ => imp_congr_right fun _ =>
      imp_congr_right fun h => source _ ((pow_dvd_pow p (Nat.le_succ k)).trans h))

/-- Doubling the exponents is convenient, not necessary. On each odd
prime the actual requested increment is only a single new digit. -/
theorem allPaid (x : Branch) (n t : ℕ) :
    (∀ M>0, debt M ((origin x (n+t)).val M+t)) ↔ agrees x (ofNat n) := by
  constructor
  · intro law D pos
    let M := D*D
    have pm : 0<M := Nat.mul_pos pos pos
    have info := (originLaw x n t M pm).mp (law _ pm)
    have observed : visible D (x.val D) n := by
      have same := reduceRow x pos pm (dvd_mul_right D D)
      refine ⟨fun h => (same.symm.of_dvd h).trans (info.1 (h.trans (dvd_mul_right _ _))),?_⟩
      intro p k hp odd tag
      have deep : p^(k+2+1) ∣ M := by
        rw [pow_succ]
        exact Nat.mul_dvd_mul tag ((dvd_pow_self p (by omega : k+2≠0)).trans tag)
      exact (same.symm.of_dvd tag).trans (info.2 p (k+2) hp odd deep)
    refine ⟨D,pos,dvd_refl _,0,(sharp _ _ _ _ pos).mpr ?_⟩
    rw [ofNat_val _ _ pos]
    have flipRows : visible D (n%D) n :=
      ⟨fun d => (Nat.mod_modEq n D).of_dvd d,
        fun _ _ _ _ d => (Nat.mod_modEq n D).of_dvd d⟩
    exact ⟨fun h => (observed.1 h).trans (flipRows.1 h).symm,
      fun p k hp odd d => (observed.2 p k hp odd d).trans (flipRows.2 p k hp odd d).symm⟩
  · intro ok M pm
    have same := showAt (keep ok) M pm
    have low : (ofNat n).val M ≡ n [MOD M] := by
      rw [ofNat_val _ _ pm]; exact Nat.mod_modEq _ _
    apply (originLaw _ _ _ _ pm).mpr
    refine ⟨fun d => (same.1 d).trans (low.of_dvd d),?_⟩
    intro p k hp odd d
    cases k with
    | zero => simp [Nat.ModEq,Nat.mod_one]
    | succ j =>
      exact ((same.2 p j hp odd d).trans (low.of_dvd d)).of_dvd
        (pow_dvd_pow p (by omega : j+1≤j+2))

theorem positive (x : Branch) (n : ℕ) :
    trace x n = 1 ↔ agrees x (ofNat n) := by
  rw [trace,rightSign,and_iff_left (threeOwns _).1,allGates,←allPaid x n 0]
  simp only [add_zero]
  exact forall_congr' fun M => forall_congr' fun pm => forwardGate _ M pm

theorem negative (x : Branch) (n : ℕ) :
    trace x (n+2) = -1 ↔ agrees x (ofNat n) := by
  rw [trace,leftSign,and_iff_left (threeOwns _).2,allGates,←allPaid x n 2]
  exact forall_congr' fun M => forall_congr' fun pm => backwardGate _ M pm

theorem dualReturn (x : Branch) (n : ℕ) :
    trace x n=1 ↔ trace x (n+2)= -1 := by rw [positive,negative]

theorem noGhost (x : Branch) (n : ℕ) :
    trace x n = 1 ↔ measured (origin x n) := by rw [positive,coordinate]

theorem loneProof (x : Branch) (n : ℕ) :
    (trace x n=1 ∧ atTwo (origin x n)) ↔ x=ofNat n := by
  rw [noGhost,lawAt]

theorem physicalAt (x : Branch) (B : ℕ) :
    forwardReading x B=1 ↔ ∃ n>B, trace x n=1 ∧ atTwo (origin x n) := by
  simp only [actual,noGhost]

theorem nameCut (B : ℕ) :
    (∃ x, D x=1 ∧ ∃ n>B, trace x n=1) ↔
      ∃ z, compatiblePair z ∧ forwardReading z B=1 := by
  constructor
  · rintro ⟨x,lit,n,late,test⟩
    exact (transferAt _).mp ⟨x,((rightSign _).mp lit).1,n,late,(noGhost _ _).mp test⟩
  · intro live
    obtain ⟨z,hz,read⟩ := live
    obtain ⟨n,late,row⟩ := (forward_iff z B).mp ((bothOrders _ _).1.mp read)
    refine ⟨z,(rightSign _).mpr ⟨hz,onePositiveSelf _ _ row⟩,n,late,(positive _ _).mpr ?_⟩
    have eq : z=ofNat n := byRows _ _ fun M pos => (row _ pos).trans (ofNat_val _ _ pos).symm
    rw [eq,exactHistory]
    exact ⟨rfl,fun _ _ _ _ => rfl⟩

end
end Core.SignedEcho
