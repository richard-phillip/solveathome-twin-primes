import Core.RowCylinder
import Core.ProtectedSum

/-!
# A moving phase label can identify an active arm

At depth d in the backward unit spiral, fix one large prime p_d
by a progression with just one active row. The receiver uses only
the selected finite clock on each physical row, yet the integer
conductor of every lock at p_d has p_d as a factor. This example
separates unbounded precision on fixed bases from unbounded ramification.
-/

namespace Core.MarkedWinding

open Core.OffsetJet Core.AngularGerm Core.RayIsolation Core.RayProjection Core.RowCylinder
open Finset Core.PhaseCorners

noncomputable section

def arm : Ray := ⟨0,1,by decide⟩

def band (d n : ℕ) := 2^(d+1) ∣ n+1 ∧ ¬ 2^(d+2) ∣ n+1

theorem single_band {e d n : ℕ} (left : band d n) (right : band e n) : d=e := by
  by_contra diff
  rcases lt_or_gt_of_ne diff with lo|hi
  · exact left.2 ((pow_dvd_pow (2:ℕ) (by omega : d+2 ≤ e+1)).trans right.1)
  · exact right.2 ((pow_dvd_pow (2:ℕ) (by omega : e+2 ≤ d+1)).trans left.1)

theorem own_band (d r : ℕ) (wind : r ≡ 2^(d+1)-1 [MOD 2^(d+2)]) :
    band d r := by
  have pos : 0 < 2^(d+1) := by positivity
  have low := wind.add_right 1
  rw [Nat.sub_add_cancel pos] at low
  have double : 2^(d+2) = 2^(d+1)*2 := pow_succ _ _
  have copies := low.of_dvd (show 2^(d+1) ∣ 2^(d+2) by rw [double]; exact dvd_mul_right _ _)
  refine ⟨(copies.dvd_iff (dvd_refl _)).mpr (dvd_refl _),?_⟩
  intro bad
  have odd := (low.dvd_iff (dvd_refl _)).mp bad
  have too_big := Nat.le_of_dvd pos odd
  omega

/-- Include every fixed odd clock eventually without changing the
selected binary valuation. The physical limit is −1 on the full ring. -/
def oddBank (d : ℕ) := ∏ i ∈ range (d+1), (2*i+1)
def radius (d : ℕ) := 2^(d+1)*oddBank d

theorem odd_bank (d : ℕ) : Odd (oddBank d) :=
  by
    unfold oddBank
    induction d with
    | zero => simp
    | succ d prior =>
      rw [Finset.prod_range_succ]
      exact prior.mul ⟨d+1,rfl⟩

theorem late_clock {M : ℕ} (pos : 0 < M) :
    ∃ D : ℕ, ∀ d ≥ D, M ∣ radius d := by
  obtain ⟨k,b,⟨j,hj⟩,place⟩ := Nat.exists_eq_two_pow_mul_odd pos.ne'
  refine ⟨j+k,?_⟩
  intro d tall
  rw [place,radius,hj]
  exact Nat.mul_dvd_mul (pow_dvd_pow _ (by omega))
    (Finset.dvd_prod_of_mem (fun i ↦ 2*i+1) (mem_range.mpr (by omega : j < d+1)))

theorem one_on_ring (d : ℕ) :
    ∃ p > d+3, p.Prime ∧ band d p ∧ sample p arm = 1 ∧
      sample p ⟨2,1,by decide⟩ = 0 ∧ radius d ∣ p+1 := by
  let R := radius d
  have even : R = 2^d*oddBank d*2 := by unfold R radius;rw [pow_succ];ring
  have pos : 0 < 2^d*oddBank d := Nat.mul_pos (by positivity) (odd_bank d).pos
  have above : 1 < R := by omega
  have one : (R-1).Coprime 2 :=
    Nat.coprime_two_right.mpr ⟨2^d*oddBank d-1,by omega⟩
  have other : (R-1+2).Coprime 2 :=
    Nat.coprime_two_right.mpr ⟨2^d*oddBank d,by omega⟩
  have root : (R-1).Coprime R := by
    have eq : (R-1).Coprime (R-1+1) := by simp
    rwa [Nat.sub_add_cancel (by omega : 1 ≤ R)] at eq
  have next : (R-1+2).Coprime R := by
    rw [show R-1+2=R+1 by omega]
    simp
  have both : permitted (R-1) (2*R) :=
    ⟨by omega,one.mul_right root,other.mul_right next⟩
  obtain ⟨j,room,low,off⟩ := lower_only both (d+3)
  let p := R-1+2*R*j
  have late : d+3 < p := room.trans_le
    ((Nat.le_mul_of_pos_left j (by omega : 0 < 2*R)).trans (Nat.le_add_left _ _))
  have prime : p.Prime := by
    by_contra bad
    have no : speaker p = 0 := by simp [speaker,bad]
    exact one_ne_zero (low.symm.trans no)
  have fixed : p+1 = R * (2*j+1) := by
    rw [show p+1 = R+2*R*j by unfold p;omega]
    ring
  have power : p+1 = 2^(d+1)*(oddBank d * (2*j+1)) := by
    rw [fixed]; unfold R radius; ring
  have phase : band d p := by
    rw [band,power,show d+2=d+1+1 by omega,pow_succ _ (d+1)]
    refine ⟨dvd_mul_right _ _,?_⟩
    intro excess
    have high := Nat.dvd_of_mul_dvd_mul_left
      (by positivity : 0 < (2:ℕ)^(d+1)) excess
    exact (Odd.not_two_dvd_nat ((odd_bank d).mul (show Odd (2*j+1) from ⟨j,rfl⟩))) high
  refine ⟨p,late,prime,phase,?_,?_,by rw [fixed];exact dvd_mul_right _ _⟩
  · simpa [sample,arm,mark] using (show speaker p = 1 from low)
  · simpa [sample,mark,Nat.add_comm] using (show speaker (p+2) = 0 from off)

def selected (d : ℕ) := Classical.choose (one_on_ring d)

theorem chosen (d : ℕ) :
    d+3 < selected d ∧ (selected d).Prime ∧ band d (selected d) ∧ sample (selected d) arm = 1 ∧
    sample (selected d) ⟨2,1,by decide⟩ = 0 ∧ radius d ∣ selected d+1 :=
  Classical.choose_spec (one_on_ring d)

def tuned (n : ℕ) : Prop := ∃ d, band d n ∧ selected d ∣ n

open Classical in
def clockMask : Rule := fun n _ ↦ if tuned n then 1 else 0

/-- Membership of the d-th shell uses its conductor through d+2
only. It cannot be altered by adding a phase clock at larger depth. -/
theorem band_congr {n u d M : ℕ} (agree : u ≡ n [MOD M]) (high : 2^(d+2) ∣ M) :
    band d u ↔ band d n := by
  have highBit := (agree.of_dvd high).add_right 1
  have lowBit := (agree.of_dvd ((pow_dvd_pow (2:ℕ) (by omega : d+1 ≤ d+2)).trans high)).add_right 1
  rw [band,band,highBit.dvd_iff (dvd_refl _),lowBit.dvd_iff (dvd_refl _)]

/-- The phase period can vary with n. Each physical row does have one.
Branches deeper than n+1 lie outside this row's own phase cylinder. -/
theorem local_period (n : ℕ) : ∃ M > 0, cylinder clockMask n M := by
  let D := n+2
  let Z := ∏ d ∈ range D, selected d
  let M := 2^(D+2)*Z
  have size : 0 < Z := Finset.prod_pos (fun d _ ↦ (chosen d).2.1.pos)
  refine ⟨M,by unfold M;positivity,?_⟩
  intro u _ phase v
  have edge : 2^D ∣ M := dvd_mul_of_dvd_left (pow_dvd_pow _ (by omega)) _
  have too : n+1 < 2^D := lt_trans (by unfold D;omega : n+1 < D) (Nat.lt_two_pow_self)
  have limited (d : ℕ) (near : u ≡ n [MOD 2^D]) (hit : band d u) : d < D := by
    by_contra! far
    have bad : 2^D ∣ u+1 := (pow_dvd_pow _ (by omega : D ≤ d+1)).trans hit.1
    exact (not_le.mpr too) (Nat.le_of_dvd (by omega) (((near.add_right 1).dvd_iff (dvd_refl _)).mp bad))
  have below (d : ℕ) (fit : d < D) :
      (band d u ∧ selected d ∣ u) ↔ (band d n ∧ selected d ∣ n) := by
    have shell : 2^(d+2) ∣ M :=
      dvd_mul_of_dvd_left (pow_dvd_pow _ (by omega)) _
    have tooth : selected d ∣ M :=
      dvd_mul_of_dvd_right (Finset.dvd_prod_of_mem selected (mem_range.mpr fit)) _
    rw [band_congr phase shell,(phase.of_dvd tooth).dvd_iff (dvd_refl _)]
  have law : tuned u ↔ tuned n := by
    constructor
    · rintro ⟨d,h⟩
      exact ⟨d,(below d (limited d (phase.of_dvd edge) h.1)).mp h⟩
    · rintro ⟨d,h⟩
      have fit : d < D := by
        by_contra! far
        exact (not_le.mpr too) (Nat.le_of_dvd (by omega)
          ((pow_dvd_pow _ (by omega : D ≤ d+1)).trans h.1.1))
      exact ⟨d,(below d fit).mpr h⟩
  by_cases ok : tuned n
  · simp only [clockMask,if_pos ok,if_pos (law.mpr ok)]
  · simp only [clockMask,if_neg ok,if_neg (mt law.mp ok)]

/-- There are active rows in every requested future tail on which
every period preserving this same mask must lock out the firing. -/
theorem pin (d : ℕ) (M : ℕ) (pos : 0 < M) (freeze : cylinder clockMask (selected d) M) :
    selected d ∣ M := by
  obtain ⟨late,prime,here,_⟩ := chosen d
  let N := M*2^(d+2)
  have big : 0 < N := by unfold N; positivity
  let u := selected d + N
  have wind : u ≡ selected d [MOD N] := by simp [u,Nat.ModEq]
  have back := freeze u (by unfold u;omega) (wind.of_dvd (dvd_mul_right _ _)) 0
  have old : tuned (selected d) := ⟨d,here,dvd_refl _⟩
  have pulse : tuned u := by
    by_contra silent
    simp [clockMask,old,silent] at back
  obtain ⟨e,whereAt,factor⟩ := pulse
  have held : band d u := (band_congr wind (dvd_mul_left _ _)).mpr here
  rw [single_band whereAt held] at factor
  have divides : selected d ∣ M * 2^(d+2) := by
    exact (Nat.dvd_add_iff_right (dvd_refl (selected d))).mpr factor
  exact (prime.dvd_mul.mp divides).resolve_right (fun pow ↦
    (by omega : ¬ selected d ≤ 2) (Nat.le_of_dvd (by decide) (prime.dvd_of_dvd_pow pow)))

theorem every_cutoff :
    (∀ n, ∃ M > 0, cylinder clockMask n M) ∧
    (∀ B : ℕ, ∃ n > B, sample n arm = 1 ∧
      (∀ M > 0, cylinder clockMask n M → mark arm n ∣ M)) ∧
    ¬ adaptive clockMask ∅ := by
  refine ⟨local_period,?_,?_⟩
  · intro B
    obtain ⟨late,_,_,on,_⟩ := chosen B
    refine ⟨selected B,by omega,on,?_⟩
    simpa [arm,mark] using pin B
  · intro ok
    obtain ⟨B,allClear⟩ := ok.2 arm
    obtain ⟨late,_,_,hit,_⟩ := chosen B
    apply (essential arm _ (local_period (selected B))).mpr _ (allClear _ (by omega))
    exact ⟨hit,by simpa [arm,mark] using pin B⟩

/-- The selected word has a real late firing, but each individual
shell contains exactly one such row on the active source. -/
theorem one_per_band (d n : ℕ) (angle : band d n) (fired : sample n arm = 1) :
    tuned n ↔ n = selected d := by
  constructor
  · rintro ⟨e,phase,div⟩
    rw [single_band phase angle] at div
    have live : Nat.Prime n := by
      by_contra composite
      simp [sample,mark,arm,speaker,composite] at fired
    exact ((Nat.prime_dvd_prime_iff_eq (chosen d).2.1 live).mp div).symm
  · rintro rfl
    exact ⟨d,angle,dvd_refl _⟩

def focused (n : ℕ) : Bit := sample n arm * clockMask n 0

def shifted : Ray := ⟨2,1,by decide⟩

theorem focus_iff {d n : ℕ} (phase : band d n) :
    focused n = 1 ↔ n = selected d := by
  constructor
  · intro on
    have check : sample n arm = 1 ∧ tuned n := by
      by_cases live : sample n arm = 1
      · by_cases inGate : tuned n
        · exact ⟨live,inGate⟩
        · simp [focused,clockMask,inGate] at on
      · have dark : sample n arm = 0 :=
          ((by decide : ∀ x : Bit, x = 0 ∨ x = 1) _).resolve_right live
        simp [focused,dark] at on
    exact (one_per_band d n phase check.1).mp check.2
  · rintro rfl
    have openGate : tuned (selected d) := ⟨d,phase,dvd_refl _⟩
    simp [focused,clockMask,openGate,(chosen d).2.2.2.1]

theorem fresh_locked_mask :
    (∀ B D : ℕ, ∃ d > D, ∃ n > B, band d n ∧ focused n = 1 ∧
      ∀ M > 0, cylinder clockMask n M → mark arm n ∣ M) ∧
    (∀ n, focused n * sample n shifted = 0) := by
  constructor
  · intro B D
    let d := B+D+1
    obtain ⟨late,_,phase,_⟩ := chosen d
    exact ⟨d,by unfold d;omega,selected d,by unfold d at *;omega,phase,
      (focus_iff phase).mpr rfl,by simpa [arm,mark] using pin d⟩
  · intro n
    by_cases claim : tuned n
    · obtain ⟨d,here,_⟩ := claim
      by_cases live : focused n = 1
      · rw [(focus_iff here).mp live]
        rw [shifted,(chosen d).2.2.2.2.1,mul_zero]
      · have off : focused n = 0 := ((by decide : ∀ x : Bit, x = 0 ∨ x = 1) _).resolve_right live
        rw [off,zero_mul]
    · simp [focused,clockMask,claim]

/-- Every finite union of fixed shells loses the entire marked word
after the last selected label on those shells. -/
theorem no_fixed_bank (D : ℕ) :
    ∃ B : ℕ, ∀ n > B, ∀ d < D, band d n → focused n = 0 := by
  refine ⟨(range D).sup selected,?_⟩
  intro n late d small phase
  have bound := Finset.le_sup (f := selected) (mem_range.mpr small)
  have silent : focused n ≠ 1 := fun live ↦ by have := (focus_iff phase).mp live; omega
  exact ((by decide : ∀ x : Bit, x = 0 ∨ x = 1) _).resolve_right silent

/-- Use the actual calibrated word at the two input points at the
same time. Finitely many initial guards are immaterial. -/
theorem active_tail :
    value focused ≠ 0 ∧ value focused * view shifted = 0 := by
  constructor
  · apply (survives _).mpr
    intro B
    obtain ⟨d,_,n,late,_,hit,_⟩ := fresh_locked_mask.1 B 0
    exact ⟨n,late,by rw [hit];decide⟩
  · change value (fun n ↦ focused n * sample n shifted) = value 0
    exact (equal _ _).mpr ⟨0,fun n _ ↦ fresh_locked_mask.2 n⟩

open Core.RotorInput Core.PhaseSlice Core.ProtectedSum Core.CarryTurn
open Core.PhaseFibre Core.ForwardPhase

theorem calibrated_input :
    value lower = view arm ∧ forward 2 (value lower) = view shifted ∧
      value jointAt = view arm * view shifted := by
  have read : value lower = view arm := by
    rw [lower_value]
    simp [lowerRow,view,arm,sample,mark]
  have upper : forward 2 (value lower) = view shifted := by
    rw [lower_value]
    change value (fun n ↦ speaker (n+2)) = _
    simp [shifted,view,sample,mark,Nat.add_comm]
  exact ⟨read,upper,by rw [wired,upper,read]⟩

/-- Even arbitrarily deep locked singleton firings seen by a moving
mask can annihilate the actual product on every marked row. -/
theorem released_but_silent :
    value focused ≠ 0 ∧ value focused * value jointAt = 0 := by
  refine ⟨active_tail.1,?_⟩
  rw [calibrated_input.2.2,mul_comm (view arm),← mul_assoc,active_tail.2,zero_mul]

/-- The two angular readings above relative order B in a future
launch cannot be represented by any first response with row-variable
power clocks, unless the old word already exhausts the germ. -/
theorem angular_boundary :
    (∀ B D : ℕ, ∃ k j, D < k ∧ 4 ≤ 2^k ∧ B < j ∧ j < 2^k ∧
        out lower (2^k) j = 4 ∧ detector lower (2^k) j = 4) ↔
     ¬ ∃ F S q, 0 < q ∧ tower F S q ∧ first F S = value jointAt := by
  rw [rotor_future,calibrated_input.2.2,tower_no_alias arm shifted (by decide)]

/-- The physical shell is registered on one clock, with its actual
+2 label transported inside the same angular chart. -/
def aperture (k : ℕ) : Stream := fun n ↦ if 2^k ∣ n+1 then 1 else 0

def shelf (d : ℕ) : Stream := fun n ↦ if 2^(d+1) ∣ n+1 ∧ ¬ 2^(d+2) ∣ n+1 then 1 else 0

/-- There is ONE observer in the dual above the backward unit at
every dyadic order. It sees the full moving response but no fixed
shell, and it sees the actual transported input as zero. -/
theorem one_shadow_observer :
    ∃ χ : Observer, χ (value focused) = 1 ∧ χ (value lower) = 1 ∧
      χ (forward 2 (value lower)) = 0 ∧ χ (value jointAt) = 0 ∧
      over backwardUnit χ ∧ (∀ k, χ (value (aperture k)) = 1) ∧
      (∀ d, χ (value (shelf d)) = 0) := by
  obtain ⟨χ,law⟩ := character selected (fun d ↦ lt_trans (by omega : d < d+3) (chosen d).1)
  have fixed : χ (value focused) = 1 := law _ _ (Filter.Eventually.of_forall fun d ↦
    (focus_iff (chosen d).2.2.1).mpr rfl)
  have source : χ (view arm) = 1 :=
    law (fun n ↦ sample n arm) _ (Filter.Eventually.of_forall (fun d ↦ (chosen d).2.2.2.1))
  have missed : χ (view shifted) = 0 :=
    law (fun n ↦ sample n shifted) _ (Filter.Eventually.of_forall (fun d ↦ (chosen d).2.2.2.2.1))
  obtain ⟨a,b,c⟩ := calibrated_input
  refine ⟨χ,fixed,?_,?_,?_,?_,?_,?_⟩
  · rw [a,source]
  · rw [b,missed]
  · rw [c,map_mul,missed,mul_zero]
  · intro M pos
    obtain ⟨D,deep⟩ := late_clock pos
    unfold gate
    apply law
    filter_upwards [Filter.eventually_ge_atTop D] with d hd
    apply if_pos
    have posM : M-1 < M := by omega
    change selected d % M = M-1
    have residue := Nat.modEq_zero_iff_dvd.mpr ((deep d hd).trans (chosen d).2.2.2.2.2)
    have cut : selected d ≡ M-1 [MOD M] := by
      apply Nat.ModEq.add_right_cancel' 1
      rw [Nat.sub_add_cancel pos]
      exact residue.trans (Nat.modEq_zero_iff_dvd.mpr (dvd_refl M)).symm
    exact (show selected d % M = (M-1)%M from cut).trans (Nat.mod_eq_of_lt posM)
  · intro k
    apply law
    filter_upwards [Filter.eventually_ge_atTop k] with d above
    exact if_pos ((pow_dvd_pow _ (by omega : k ≤ d+1)).trans (chosen d).2.2.1.1)
  · intro d
    apply law
    filter_upwards [Filter.eventually_gt_atTop d] with e later
    have no : ¬ band d (selected e) := fun hit ↦
      later.ne (single_band hit (chosen e).2.2.1)
    exact if_neg no

end
end Core.MarkedWinding
