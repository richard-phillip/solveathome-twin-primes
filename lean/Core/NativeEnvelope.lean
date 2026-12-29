import Core.NativeClock

/-!
# Refinement of all surviving rows, without combining different ports

Select only the least exponent present (not a branch). It is monotone in
the directed order. An upper cap forces a maximum, and after that maximum
there is a single physical label, even if the finite maximizers vary.
-/
namespace Core.NativeEnvelope

open Core.ForwardPhase Core.AngularRake Core.AngularLimits Core.NativeClock
open Core.DualOffset Filter Topology
noncomputable section
open scoped Classical

def occupied (B M j : ℕ) : Prop := ∃ x : Branch, compatiblePair x ∧ slot x B M = j

private theorem inhabited (B M : ℕ) : ∃ j, occupied B M j :=
  ⟨slot backwardUnit B M,backwardUnit,backward_passes,rfl⟩

def first (B M : ℕ) : ℕ := Nat.find (inhabited B M)

theorem attained (B M : ℕ) : occupied B M (first B M) := Nat.find_spec _

theorem withinClock (B M : ℕ) (pos : 0 < M) : first B M < M := by
  obtain ⟨x,_,eq⟩ := attained B M
  rw [←eq]
  exact Nat.mod_lt _ pos

theorem fromInput (B M : ℕ) (pos : 0 < M) :
    gate M (B+1+first B M) ∧
    ∀ j < first B M, ¬ gate M (B+1+j) := by
  refine ⟨(nativeRow B M _ pos (withinClock B M pos)).mpr (attained B M),?_⟩
  intro j less openRow
  have q := (nativeRow B M j pos (less.trans (withinClock B M pos))).mp openRow
  exact (Nat.find_min (inhabited B M) less) q

theorem cheapest (B M : ℕ) (x : Branch) (live : compatiblePair x) :
    first B M ≤ slot x B M :=
  Nat.find_min' (inhabited B M) ⟨x,live,rfl⟩

theorem firstMono (B M N : ℕ) (pos : 0 < M) (deep : 0 < N) (d : M ∣ N) :
    first B M ≤ first B N := by
  obtain ⟨x,hx,eq⟩ := attained B N
  rw [←eq]
  exact (cheapest B M x hx).trans
    ((projects x B M N pos deep d).symm.le.trans (Nat.mod_le _ _))

def boundedDelay (B : ℕ) : Prop := ∃ D, ∀ M > 0, first B M ≤ D

/-- The least occupied slot can switch branches. A bound on the slot
alone forces a final value on every subsequent common refinement. -/
theorem persistent (B : ℕ) (h : boundedDelay B) :
    ∃ H > 0, ∀ M > 0, H ∣ M → first B M = first B H := by
  obtain ⟨D,top⟩ := h
  let R := fun j => ∃ M > 0, first B M = j
  have taken : R (Nat.findGreatest R D) :=
    Nat.findGreatest_spec (top 1 (by decide)) ⟨1, by decide, rfl⟩
  obtain ⟨H,hH,eq⟩ := taken
  refine ⟨H,hH,?_⟩
  intro M pos d
  refine le_antisymm ?_ (firstMono B H M hH pos d)
  rw [eq]
  exact Nat.le_findGreatest (top M pos) (show R (first B M) from ⟨M,pos,rfl⟩)

/-- The upper port is inspected on the integer of the lower port.
Every refining clock in this proof reads the same physical label. -/
theorem stabilizedInput (B H : ℕ) (hH : 0 < H)
    (flat : ∀ M > 0, H ∣ M → first B M = first B H) :
    compatiblePair (ofNat (B+1+first B H)) := by
  intro p k hp
  let Q := p^(k+1)
  have pos : 0 < Q := pow_pos hp.pos _
  have live := (fromInput B (H*Q) (Nat.mul_pos hH pos)).1
  rw [flat (H*Q) (Nat.mul_pos hH pos) (dvd_mul_right _ _)] at live
  let t := B+1+first B H
  rw [ofNat_val _ _ pos]
  have law : t ≡ t % Q [MOD Q] := (Nat.mod_mod _ _).symm
  have pair := gateDescend Q (H*Q) t (t%Q) (dvd_mul_left _ _) law live
  exact ⟨pair.1.2 p k hp (dvd_refl _),pair.2.2 p k hp (dvd_refl _)⟩

/-- Concentration can be tested *before* choosing a completed branch.
The resulting existential witness is fixed at every conductor. -/
theorem selectOne (B : ℕ) :
    boundedDelay B ↔ ∃ x : Branch, compatiblePair x ∧ forward x B := by
  constructor
  · intro h
    obtain ⟨H,hH,flat⟩ := persistent B h
    exact ⟨ofNat (B+1+first B H), stabilizedInput B H hH flat,
      (forward_iff _ _).mpr ⟨B+1+first B H,by omega,ofNat_val _⟩⟩
  · rintro ⟨x,hx,f⟩
    obtain ⟨cap,small⟩ := (presentation x B).mpr f
    exact ⟨cap,fun M pos => (cheapest B M x hx).trans (small M pos)⟩

/-- Uniform escape of the entire register if the requested hit fails.
The bad conductor is allowed to depend on D. -/
theorem uniformLoss (B : ℕ) (absent : ¬ boundedDelay B) (D : ℕ) :
    ∀ᶠ M in clocks, ∀ x, compatiblePair x → D < slot x B M := by
  unfold boundedDelay at absent
  push Not at absent
  obtain ⟨H,hH,late⟩ := absent D
  refine onClocks.mpr ⟨H,hH,?_⟩
  intro M hm d x hx
  exact late.trans_le ((firstMono B H M hH hm d).trans (cheapest B M x hx))

/-- Native finite register, independent of an observer distribution. -/
def peak (B M : ℕ) (r : ℝ) : ℝ := (r^(first B M+1))^2

theorem maximum (B M : ℕ) (pos : 0 < M) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    IsGreatest {s : ℝ | ∃ x, compatiblePair x ∧ energy x B M r = s} (peak B M r) := by
  constructor
  · obtain ⟨x,hx,eq⟩ := attained B M
    exact ⟨x,hx,by rw [exactEnergy x B M pos r hr,eq,peak]⟩
  · rintro s ⟨x,hx,rfl⟩
    rw [exactEnergy x B M pos r hr,peak,←pow_mul,←pow_mul]
    exact pow_le_pow_of_le_one hr.le cut.le (Nat.mul_le_mul_right 2 (Nat.succ_le_succ
      (cheapest B M x hx)))

theorem uniformDark (B : ℕ) (absent : ¬ boundedDelay B)
    (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Tendsto (fun M => peak B M r) clocks (𝓝 0) := by
  apply tendsto_order.mpr
  refine ⟨fun z neg => Eventually.of_forall fun _ => neg.trans_le (sq_nonneg _),?_⟩
  intro ε good
  obtain ⟨k,small⟩ := exists_pow_lt_of_lt_one good (show r^2 < 1 by nlinarith)
  filter_upwards [uniformLoss B absent k,positiveClock] with M allx hM
  obtain ⟨x,hx,slotEq⟩ := attained B M
  have g := allx x hx
  rw [slotEq] at g
  rw [peak,←pow_mul,mul_comm,pow_mul]
  exact lt_of_le_of_lt (pow_le_pow_of_le_one (sq_nonneg r) (by nlinarith)
    (g.le.trans (Nat.le_succ _))) small

def sweep (B : ℕ) (r : ℝ) : ℝ := limUnder clocks (fun M => peak B M r)

def nativeReading (B : ℕ) : ℝ := limUnder (𝓝[<] (1:ℝ)) (sweep B)

theorem flatEnergy (B H : ℕ) (hH : 0 < H) (law : ∀ M > 0, H ∣ M → first B M = first B H)
    (r : ℝ) :
    Tendsto (fun M => peak B M r) clocks (𝓝 ((r^(first B H+1))^2)) := by
  refine tendsto_const_nhds.congr' (onClocks.mpr ⟨H,hH,?_⟩)
  intro M pos d
  simp only [peak,law M pos d]

theorem peakLimit (B : ℕ) (r : ℝ) (hr : 0 < r) (cut : r < 1) :
    Tendsto (fun M => peak B M r) clocks (𝓝 (sweep B r)) := by
  apply tendsto_nhds_limUnder
  by_cases h : boundedDelay B
  · obtain ⟨H,pos,fixed⟩ := persistent B h
    exact ⟨_,flatEnergy B H pos fixed r⟩
  · exact ⟨_,uniformDark B h r hr cut⟩

theorem radialPeak (B : ℕ) :
    Tendsto (sweep B) (𝓝[<] 1) (𝓝 (if boundedDelay B then (1:ℝ) else 0)) := by
  by_cases h : boundedDelay B
  · rw [if_pos h]
    obtain ⟨H,pos,fixed⟩ := persistent B h
    refine (leftPower (first B H+1)).congr' (Eventually.of_forall ?_)
    exact fun r => (flatEnergy B H pos fixed r).limUnder_eq.symm
  · rw [if_neg h]
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [inside] with r hr
    exact (uniformDark B h r hr.1 hr.2).limUnder_eq.symm

/-- Lower and upper readings must use the same integer winding.
The maximal reading commutes with complete observation at fixed B.
This is attained even when every address escapes, because −1 survives. -/
theorem wholeSet (B : ℕ) :
    IsGreatest {s : ℝ | ∃ x, compatiblePair x ∧ forwardReading x B = s} (nativeReading B) := by
  rw [nativeReading,(radialPeak B).limUnder_eq]
  by_cases h : boundedDelay B
  · rw [if_pos h]
    obtain ⟨x,hx,f⟩ := (selectOne B).mp h
    refine ⟨⟨x,hx,(bothOrders x B).1.mpr f⟩,?_⟩
    rintro v ⟨y,_,rfl⟩
    by_cases hy : forward y B
    · exact ((bothOrders y B).1.mpr hy).le
    · rw [(bothOrders y B).2.1.mpr hy]
      norm_num
  · rw [if_neg h]
    refine ⟨⟨backwardUnit,backward_passes,(backwardControl B).2.1⟩,?_⟩
    rintro v ⟨y,hy,rfl⟩
    exact ((bothOrders y B).2.1.mpr (fun f => h ((selectOne B).mpr ⟨y,hy,f⟩))).le

theorem nativeTail :
    (∀ B, nativeReading B = 1) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  have e (B : ℕ) : nativeReading B = 1 ↔ boundedDelay B := by
    rw [nativeReading,(radialPeak B).limUnder_eq]
    split <;> simp_all
  simp only [e,selectOne,late_phase_iff]

end
end Core.NativeEnvelope
