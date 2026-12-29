import Core.OrbitEdit

/-!
# A permanent pair of genuine labels for each dark launch
-/
namespace Core.OrbitLedger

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
open Core.OrbitEdit Core.HeldRow

/-- Exact payments and zero others. -/
def sealedAt (x : Branch) (n q : ℕ) : Prop :=
  (∀ k, x.val (n^k)=n%(n^k)) ∧
  (∀ k, (advance x 2).val (q^k)=q%(q^k)) ∧
  ∀ p, Nat.Prime p → p≠n → p≠q → ¬markedAt x p

theorem book (S : Finset Branch) (n q : ℕ) (hq : Nat.Prime q) (above : n+2<q)
    (hp : Nat.Prime n) (height : 2<n) (clear : spare S n) (inc : ofNat n∈S) :
    sealedAt (advance (edit S n q hq) n) n q := by
  let y := edit S n q hq
  have anchor : advance y n=reserve S n q hq := arrives _ _
  refine ⟨fun k => by rw [anchor,cleanBelow _ _ _ hq above hp height],?_,?_⟩
  · intro k
    rw [anchor]
    exact (by
      change (if q^k=0 then 0 else (_+2)%q^k) = _
      rw [if_neg (pow_pos hq.pos _).ne']
      exact upperHere S n q hq k)
  intro p pr left right
  rw [←atNameRow]
  by_cases fee : p∣n+2
  · have arms := effect S n clear _ inc _ pr.pos _ pr (dvd_refl _) fee
    have step := joinRow y (ofNat n) _ pr.pos
    have same : y.val p=(source S n).val p := firstSame (oldElse _ _ _ _ p pr right)
    rw [same] at step
    exact fun tag => tag.elim (fun lo => arms.1 ((step.dvd_iff (dvd_refl _)).mp lo))
      (fun hi => arms.2 (((step.add_right 2).dvd_iff (dvd_refl _)).mp hi))
  have calm : clean y p := fun j =>
    (oldElse _ _ _ _ _ pr right j).trans (intact _ _ _ pr fee j)
  rw [atNameRow]
  have first : y.val p=0 := by simpa only [pow_one] using calm 1
  have step : (advance y n).val p ≡ n [MOD p] := by
    simp only [advance,if_neg pr.pos.ne',first,Nat.zero_add]
    exact Nat.mod_modEq _ _
  exact fun tag => tag.elim (fun lo => left ((Nat.dvd_prime_two_le hp pr.two_le).mp
    ((step.dvd_iff (dvd_refl _)).mp lo)))
    (fun hi => fee (((step.add_right 2).dvd_iff (dvd_refl _)).mp hi))

theorem project {y v : Branch} {W m : ℕ} (close : copyThrough y v W)
    (pos : 0<m) (level : m≤W) : y.val m=v.val m :=
  fromPowers y v m pos fun p hp d => close p hp ((Nat.le_of_dvd pos d).trans level)

theorem levelBound (p : ℕ) (hp : Nat.Prime p) (j : ℕ) (d : p∣j.factorial) : p≤j := by
  induction j with
  | zero => exact False.elim (hp.not_dvd_one d)
  | succ j ih =>
    rw [Nat.factorial_succ] at d
    rcases hp.dvd_mul.mp d with a|b
    · exact Nat.le_of_dvd (by omega) a
    · exact (ih b).trans (Nat.le_succ _)

theorem extend (y : Branch) (W : ℕ) (S : Finset Branch)
    (endAt : boundedSupport y W) (stable : ∀ p, Nat.Prime p → shield y backwardUnit p)
    (seat : backwardUnit∈S)
    (B : ℕ) :
    ∃ w : Branch, ∃ n>B+W+2, ∃ q>n+2, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ Nat.Prime q ∧
      copyThrough w y W ∧ boundedSupport w q ∧
      (∀ p, Nat.Prime p → shield w backwardUnit p) ∧
      (∀ z∈S, ∀ p, Nat.Prime p → W<p → shield w z p) ∧
      sealedAt (advance w n) n q ∧
      (advance w n).val (W+2).factorial = backwardUnit.val (W+2).factorial := by
  classical
  obtain ⟨q,late,hq,n,big,above,hp,dead,room,_,unit,align,ban⟩ :=
    bookAfter y stable S B W
  let A := insert (ofNat n) (insert (ofNat 0) S)
  let v := edit A n q hq
  let w := attach y v (W+2)
  have low := earlier y v (W+2)
  have high (p : ℕ) (pr : Nat.Prime p) (far : W+2<p) := later y v (W+2) p pr far
  have lifted (p : ℕ) (pr : Nat.Prime p) (far : W+2<p) :=
    turnSame (high _ pr far) n
  obtain ⟨line,next,rest⟩ := book A n q hq above hp (by omega) room (mem_insert_self _ _)
  have changed (z : Branch) (entry : z∈S) (p : ℕ) (pr : Nat.Prime p)
      (far : W+2<p) : shield w z p := by
    have laterOn := high _ pr far
    rcases fresh A _ _ _ _ room (mem_insert_of_mem (mem_insert_of_mem entry))
        (ban _ entry) _ pr with free|avoid
    · exact Or.inl (fun k => (laterOn k).trans (free k))
    · right
      rw [markedAt,firstSame (addSame laterOn z)]
      exact avoid
  refine ⟨w,n,big,q,above,hp,dead,hq,fun p pr small => low _ pr (by omega),?_,?_,?_,
    ⟨?_,?_,?_⟩,?_⟩
  · intro p pr far k
    exact (high _ pr (by omega) k).trans (supported _ _ _ hq above _ pr far k)
  · intro p pr
    by_cases old : p≤W+2
    · have same := low _ pr old
      rcases stable _ pr with free|avoid
      · exact Or.inl (fun k => (same k).trans (free k))
      · right
        rw [markedAt,firstSame (addSame same backwardUnit)]
        exact avoid
    exact changed _ seat _ pr (by omega)
  · intro z inc p pr far
    by_cases old : p≤W+2
    · exact Or.inl fun k => (low _ pr old k).trans (endAt _ pr far k)
    exact changed _ inc _ pr (by omega)
  · exact fun k => (lifted n hp (by omega) k).trans (line k)
  · exact fun k => (turnSame (lifted q hq late) 2 k).trans (next k)
  · intro p pr otherLo otherHi
    by_cases old : p≤W+2
    · rw [markedAt,firstSame (turnSame (low _ pr old) n)]
      exact unit _ pr old
    rw [markedAt,firstSame (lifted _ pr (by omega))]
    exact rest _ pr otherLo otherHi
  · refine Eq.trans (fromPowers _ _ _ (Nat.factorial_pos _) ?_) align
    intro p pr d
    exact turnSame (low p pr (by
      by_contra! large
      exact (levelBound p pr _ d).not_gt large)) _

end
end Core.OrbitLedger
