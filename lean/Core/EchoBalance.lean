import Core.SignedEcho

/-!
# Which motions the feedback difference can pay

The signed pair of readings is a discrete difference already on
each finite clock. At depth one the two witnesses may be the same
reading. Full responses do not have that ambiguity.
-/
namespace Core.EchoBalance

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open Core.SignedEcho
open scoped Classical
noncomputable section

/-- A single common turn, read on ordinary digits, with the exact one
digit shorter test on each odd component. -/
def front (M : ℕ) (x : Branch) (n : ℕ) : Prop :=
  (2 ∣ M → x.val M ≡ n [MOD 2]) ∧
    ∀ p k : ℕ, Nat.Prime p → p≠2 → p^(k+1)∣M → x.val M ≡ n [MOD p^k]

def lightBit (M : ℕ) (x : Branch) (n : ℕ) : ℤ := if front M x n then 1 else 0

theorem frontDescend {M N : ℕ} (x : Branch) (n : ℕ) (pm : 0<M) (pn : 0<N)
    (d : M∣N) (start : front N x n) : front M x n := by
  have law := reduceRow x pm pn d
  exact ⟨fun paid => (law.symm.of_dvd paid).trans (start.1 (paid.trans d)),
    fun p k hp odd sub =>
      (law.symm.of_dvd ((pow_dvd_pow p (Nat.le_succ k)).trans sub)).trans
        (start.2 p k hp odd (sub.trans d))⟩

theorem shifted (x : Branch) (t n : ℕ) :
    origin (advance x t) (n+t) = origin x n := by
  apply byRows
  intro M pos
  have same : (advance x t).val M ≡ x.val M+t [MOD M] := by
    simp only [advance,if_neg pos.ne']
    exact Nat.mod_modEq _ _
  have back := (moved (advance x t) (n+t) M pos).trans same
  rw [←Nat.add_assoc] at back
  have tag := Nat.ModEq.add_right_cancel' n
    ((Nat.ModEq.add_right_cancel' t back).trans (moved x n M pos).symm)
  unfold Nat.ModEq at tag
  rwa [Nat.mod_eq_of_lt ((origin (advance x t) (n+t)).lt M pos),
    Nat.mod_eq_of_lt ((origin x n).lt M pos)] at tag

theorem covariant (x : Branch) (t n : ℕ) :
    trace (advance x t) (n+t)=trace x n := by rw [trace,shifted,trace]

theorem orientation (x : Branch) (n : ℕ) :
    trace x n = (if agrees x (ofNat n) then 1 else 0) -
      (if compatiblePair (reverse (shot (origin x n))) then 1 else 0) := by
  have law := positive x n
  rw [trace,rightSign,and_iff_left (threeOwns _).1] at law
  rw [trace,difference,law]

/-- At any clock including the parity guard, the feedback sign is
the finite difference of adjacent name bits with the exact cost above. -/
theorem localResponse (x : Branch) (M n : ℕ) [NeZero M] :
    signal M ((shot (origin x (n+2))).val M) =
      ((lightBit M x (n+2)-lightBit M x n : ℤ) : ℂ) := by
  have pos := NeZero.pos M
  let y := origin x (n+2)
  have row : gate M ((shot y).val M) ↔ front M x (n+2) := by
    simpa only [front] using ((forwardGate y M pos).trans
      (by simpa only [Nat.add_zero] using (originLaw x (n+2) 0 M pos)))
  have mirror : gate M (opposite M ((shot y).val M)) ↔ front M x n := by
    have law := (backwardGate y M pos).trans (originLaw x n 2 M pos)
    simpa only [reverse,if_neg pos.ne',front] using law
  change signal M ((shot y).val M) = _
  rw [signal,twoFromOne,twoFromOne,row,mirror,lightBit,lightBit]
  split_ifs <;> norm_num

def registeredBit (x : Branch) (n : ℕ) : ℤ := if agrees x (ofNat n) then 1 else 0

theorem pulse (x : Branch) (n : ℕ) :
    trace x (n+2)=registeredBit x (n+2)-registeredBit x n := by
  unfold registeredBit
  rw [orientation]
  have read := SignedEcho.negative x n
  rw [trace,leftSign,and_iff_left (threeOwns _).2] at read
  rw [read]

theorem uniqueName {x : Branch} {n m : ℕ} (left : trace x n=1)
    (right : trace x m=1) : n=m := by
  have hn := keep ((positive x n).mp left)
  have hm := keep ((positive x m).mp right)
  let k := n+m+1
  have high : n+m < 3^k := (Nat.lt_succ_self _).trans (Nat.lt_pow_self (by decide))
  have agree := (hn.2 3 (by decide) (by decide) k).symm.trans (hm.2 3 (by decide) (by decide) k)
  rw [ofNat_val _ _ (by positivity),ofNat_val _ _ (by positivity),
    Nat.mod_eq_of_lt (by omega : n<3^k),Nat.mod_eq_of_lt (by omega : m<3^k)] at agree
  exact agree

/-- Positive charge at any fixed ordinary launch has just two
possible signed registration events in the forward name word. -/
theorem reply (x : Branch) (n : ℕ) (h : trace x n=1) (m : ℕ) (later : 2≤m) :
    trace x m = if m=n then 1 else if m=n+2 then -1 else 0 := by
  by_cases eq : m=n
  · rw [if_pos eq,eq,h]
  by_cases upper : m=n+2
  · rw [if_neg eq,if_pos upper,upper]
    exact (dualReturn _ _).mp h
  rw [if_neg eq,if_neg upper]
  rcases threeValues (shot (origin x m)) with a|b|c
  · have lowerLit : trace x (m-2)=1 := (dualReturn _ _).mpr (by
      rw [Nat.sub_add_cancel later];exact a)
    have := uniqueName h lowerLit
    omega
  · exact b
  · exact (eq (uniqueName c h)).elim

/-- An exact finite current identity. The endpoints of any block are
independent of how long its middle remains quiet. -/
theorem finiteFlow (M : ℕ) [NeZero M] (x : Branch) (n r : ℕ) :
    (∑ i ∈ Finset.range r, signal M ((shot (origin x (n+2*i+2))).val M)) =
      ((lightBit M x (n+2*r)-lightBit M x n : ℤ) : ℂ) := by
  induction r with
  | zero => simp
  | succ j ih =>
    rw [Finset.sum_range_succ,ih,localResponse,Nat.mul_succ,←Nat.add_assoc]
    push_cast
    ring

theorem fullFlow (x : Branch) (n r : ℕ) :
    (∑ i ∈ Finset.range r, trace x (n+2*i+2)) =
      registeredBit x (n+2*r)-registeredBit x n := by
  induction r with
  | zero => simp
  | succ j ih =>
    rw [Finset.sum_range_succ,ih,pulse,Nat.mul_succ,←Nat.add_assoc]
    ring

theorem bothHit (x : Branch) (n : ℕ) :
    (trace x n=1 ∧ trace x (n+2)= -1) ↔ measured (origin x n) := by
  rw [←dualReturn,and_self,noGhost]

theorem noTwoShift (x : Branch) (n : ℕ) (surge : trace x n=1) :
    trace x (n+2) ≠ 1 := by
  rw [(dualReturn _ _).mp surge];decide

theorem ordinaryCharge (x : Branch) (n : ℕ) (seen : trace x n=1) (hx : compatiblePair x)
    (lo : 2≤n) : Nat.Prime n ∧ Nat.Prime (n+2) := by
  have reliable := (positive _ _).mp seen
  have cost := image reliable hx
  have tag := onePositiveSelf _ n (ofNat_val n)
  exact (naturalName _ lo).mp ((rightSign _).mpr ⟨cost,tag⟩)

theorem nonzeroCut (B : ℕ) (pos : 0<B) :
    (∃ x, compatiblePair x ∧ ∃ m>B+2, trace x m≠0) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨x,k,m,late,seen⟩
    obtain ⟨n,rfl⟩ : ∃ n, m=n+2 := ⟨m-2,by omega⟩
    rcases threeValues (shot (origin x (n+2))) with back | dead | paid
    · exact ⟨n,by omega,ordinaryCharge x n ((dualReturn _ _).mpr back) k (by omega)⟩
    · exact (seen dead).elim
    · exact ⟨n+2,by omega,ordinaryCharge x _ paid k (by omega)⟩
  · rintro ⟨n,late,lamp⟩
    have sign := (naturalName n (by omega)).mpr lamp
    have found : trace (ofNat n) n=1 := (positive _ _).mpr
      ((exactHistory _ _).mpr ⟨rfl,fun _ _ _ _ => rfl⟩)
    exact ⟨ofNat n,((rightSign _).mp sign).1,n+2,by omega,
      by rw [(dualReturn _ _).mp found];decide⟩

end
end Core.EchoBalance
