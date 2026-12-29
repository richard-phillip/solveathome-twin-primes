import Core.InitialContact

/-!
# A single finite response with native time-zero calibration

At clock M project the same initial source onto each old D squared,
inside the common refinement M squared. No freely chosen probe labels
are used. Every cold observation is at t=0 on that same row.
-/
namespace Core.SelfRegistration

open Core.ForwardPhase Core.SourceWord Core.FirstDebit Core.FiniteLock
open Core.InitialContact Core.UnaryRotor Core.SingleSweep Core.PrimeShadow Core.PulseLoss
open Core.EarlyMaximum Core.FullTurnMaximum Core.AngularLimits Core.MovedRegister Core.OriginMaximum
open Finset Filter Topology
open scoped Classical
noncomputable section

def initial (y : Branch) (d : ℕ) : ℝ := if awake y d then radius^d else 0

def coldCost (y : Branch) (M : ℕ) : ℝ :=
  ∑ d ∈ (range (M+1)).filter (fun d => 2 ≤ d ∧ d ∣ M), initial y d

def cooled (y : Branch) (B M : ℕ) : ℝ := trace y B M - coldCost y M

theorem physicalQuiet (M : ℕ) : coldCost (ofNat 0) M = 0 :=
  sum_eq_zero fun j h => if_neg (baseRest j (mem_filter.mp h).2.1)

theorem cellAtZero (y : Branch) (M d : ℕ) (sub : d ∣ M) (hi : 2 ≤ d)
    (pm : 0<M) :
    ∀ _ : NeZero (d^2),
      initial y d =
        (portValue (turn (head (d^2)) (y.val (M^2)))).re * radius^d := by
  intro instanceD
  have small : 0 < d^2 := pow_pos (by omega) _
  have red : y.val (M^2)%(d^2) = y.val (d^2) :=
    y.reduce _ _ small (pow_pos pm _) (pow_dvd_pow_of_dvd sub _)
  have law := reduceSelf (d^2) (y.val (M^2))
  rw [red] at law
  rw [rotateOne]
  by_cases hit : readUnary (d^2) (y.val (d^2)) <;> simp [initial,awake,←law,hit]

theorem priceActive (y : Branch) (M p : ℕ) (pm : 0<M) (hp : Nat.Prime p)
    (sub : p ∣ M) (spark : awake y p) :
    radius^p ≤ coldCost y M := by
  have member : p ∈ (range (M+1)).filter (fun j => 2 ≤ j ∧ j ∣ M) :=
    mem_filter.mpr ⟨mem_range.mpr (by have := Nat.le_of_dvd pm sub;omega),hp.two_le,sub⟩
  have paid := single_le_sum (s := (range (M+1)).filter (fun j => 2 ≤ j ∧ j ∣ M))
    (f := initial y)
    (fun j _ => by unfold initial;split;exact pow_nonneg FiniteLock.inside.1.le _;rfl) member
  exact (show radius^p = initial y p from (if_pos spark).symm).trans_le paid

theorem evenCold (y : Branch) (M : ℕ) : 0 ≤ coldCost y M :=
  sum_nonneg fun _ _ => by unfold initial;split;exact pow_nonneg FiniteLock.inside.1.le _;exact le_rfl

theorem prefixed (y : Branch) (B M p : ℕ) (pm : 0<M)
    (old : ∀ s ≥ 2, s ≤ p+1 → readUnary M (y.val M+s) → readUnary M s) :
    ∑ s ∈ range p, dot y B M s ≤ ∑ s ∈ range p, dot (ofNat 0) B M s := by
  have zero : (ofNat 0).val M = 0 := by simp [ofNat]
  have prior (s : ℕ) (hi : s<p) : dot y B M s ≤ dot (ofNat 0) B M s := by
    rw [direct _ _ _ _ pm,direct _ _ _ _ pm,zero,Nat.zero_add]
    apply add_le_add
    · split
      · next h => rw [if_pos ⟨h.1,h.2.1,old _ h.1 (by omega) h.2.2⟩]
      · split <;> have := FiniteLock.inside.1 <;> positivity
    · split
      · next h =>
        rw [if_pos ⟨h.1,h.2.1,h.2.2.1,old _ h.1 (by omega) h.2.2.2.1,
          old _ (by omega) (by omega) h.2.2.2.2⟩]
      · split
        · have e := FiniteLock.inside
          exact mul_nonneg (by linarith) (pow_nonneg e.1.le _)
        · exact le_rfl
  exact sum_le_sum fun s h => prior s (mem_range.mp h)

theorem coldSplit (y : Branch) (B M D : ℕ) (pm : 0<M) (pd : 0<D) (sub : D ∣ M)
    (wrong : y.val D ≠ 0) :
    cooled y B M + toll D ≤ trace (ofNat 0) B M := by
  obtain ⟨p,hp,d,room,old,pay,record⟩ := unforced y M D pm pd sub wrong
  have least := hp.two_le
  have dim := pow_le_pow_of_le_one FiniteLock.inside.1.le FiniteLock.inside.2.le (by omega : p+1 ≤ D+1)
  have splitTurn (z : Branch) (j : ℕ) (fit : j ≤ M) : trace z B M =
      (∑ s ∈ range j, dot z B M s) + ∑ i ∈ range (M-j), dot z B M (j+i) := by
    change (∑ s ∈ range M, dot z B M s) = _
    rw [← sum_range_add,Nat.add_sub_of_le fit]
  have safe (t : ℕ) : 0 ≤ ∑ j ∈ range (M-t), dot (ofNat 0) B M (t+j) :=
    sum_nonneg fun j _ => (under _ _ _ _ pm).1
  rcases pay with charge|⟨big,out⟩
  · have payNow := priceActive _ _ _ pm hp d charge
    have history := prefixed y B M p pm record
    have remaining := afterPart y B M (p-1) (M-p) pm
    rw [Nat.sub_add_cancel (by omega : 1≤p)] at remaining
    have free := safe p
    have sky := pow_le_pow_of_le_one FiniteLock.inside.1.le FiniteLock.inside.2.le (by omega : p ≤ D+1)
    have energy := pow_pos FiniteLock.inside.1 p
    rw [cooled,splitTurn _ p room,splitTurn _ p room,toll]
    linarith
  · have mark : readUnary M p := by
      simpa only [onRow,ofNat,ite_self,Nat.zero_mod,Nat.zero_add] using mainMark p M hp
    have headSlot := firstPart y B M p pm least big out mark record
    have remaining := afterPart y B M p (M-(p+1)) pm
    have ordinary := safe (p+1)
    have credit := evenCold y M
    rw [cooled,splitTurn _ (p+1) big,splitTurn _ (p+1) big,toll]
    linarith

theorem peakAll (y : Branch) (B M : ℕ) (pm : 0<M) :
    cooled y B M ≤ cooled (ofNat 0) B M ∧
    (cooled y B M = cooled (ofNat 0) B M → y.val M=0) := by
  rw [show cooled (ofNat 0) B M=trace (ofNat 0) B M by rw [cooled,physicalQuiet,sub_zero]]
  by_cases same : y.val M = 0
  · have master := extOn y (ofNat 0) B M pm (by rw [same,ofNat_val _ _ pm,Nat.zero_mod])
    exact ⟨le_trans (sub_le_self _ (evenCold _ _)) master.le,fun _ => same⟩
  · have edge := coldSplit y B M M pm pm (dvd_refl _) same
    have more := cost M
    exact ⟨by linarith, fun h => False.elim (by linarith)⟩

def bestAll (B M : ℕ) := sSup {v : ℝ | ∃ y, cooled y B M = v}

theorem freeChoice (B M : ℕ) (pm : 0<M) : bestAll B M = trace (ofNat 0) B M := by
  have high : IsGreatest {v : ℝ | ∃ y, cooled y B M = v} (cooled (ofNat 0) B M) := by
    refine ⟨⟨ofNat 0,rfl⟩,?_⟩
    rintro _ ⟨y,rfl⟩
    exact (peakAll y B M pm).1
  rw [bestAll,high.csSup_eq,cooled,physicalQuiet,sub_zero]

theorem nativePeak (B : ℕ) :
    Tendsto (bestAll B) clocks (𝓝 (response (ofNat 0) B radius)) := by
  exact (sameSource _ _ _ FiniteLock.inside.1 FiniteLock.inside.2).congr' <|
    positiveClock.mono fun M h => (freeChoice B M h).symm

theorem oldTape (Y : ℕ → Branch) (B : ℕ)
    (zeroCost : Tendsto (fun M => bestAll B M - cooled (Y M) B M) clocks (𝓝 0))
    (D : ℕ) (pos : 0<D) :
    ∀ᶠ M in clocks, agree (Y M) (ofNat 0) D := by
  have sub : ∀ᶠ M in clocks, D∣M := onClocks.mpr ⟨D,pos,fun _ _ h => h⟩
  filter_upwards [sub,positiveClock,zeroCost.eventually (gt_mem_nhds (cost D))]
    with M h big cheap
  change bestAll B M - cooled (Y M) B M < toll D at cheap
  rw [freeChoice B M big] at cheap
  apply exactTape
  rw [ofNat_val 0 _ pos,Nat.zero_mod]
  by_contra shifted
  have old := coldSplit _ B _ _ big pos h shifted
  linarith

end
end Core.SelfRegistration
