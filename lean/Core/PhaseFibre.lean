import Core.PhaseCorners

/-!
# Resolve a single angle further by multiplicative observations

Each test point is one binary ring homomorphism on the quotient
which forgets finite replay. Directions are read with all periodic
idempotents. For each admissible direction three distinct test points
agree on every phase. They differ on the single input and its turn.
A fourth point has not been constructed.
-/

namespace Core.PhaseFibre

open Filter Core.OffsetJet Core.PhaseSlice Core.AngularGerm Core.ForwardPhase
open Core.PhaseContact Core.PhaseCorners

noncomputable section

abbrev Observer := RingAtInfinity →+* Bit

def gate (x : Branch) (M : ℕ) : RingAtInfinity :=
  value (fun n ↦ if n % M = x.val M then 1 else 0)

def over (x : Branch) (v : Observer) : Prop :=
  ∀ M : ℕ, 0 < M → v (gate x M) = 1

def reads (x : Branch) (a b : Bit) : Prop :=
  ∃ v : Observer, over x v ∧ v (value speaker) = a ∧ v (forward 2 (value speaker)) = b

/-- One common binary character evaluates every completed observation
along a single unbounded sequence. Its value ignores finite replay. -/
theorem character (u : ℕ → ℕ) (late : ∀ i, i < u i) :
    ∃ χ : Observer, ∀ f : Stream, ∀ b : Bit, (∀ᶠ i in atTop, f (u i) = b) →
      χ (value f) = b := by
  classical
  let w : Ultrafilter ℕ := Ultrafilter.of atTop
  have stable (f : Stream) : ∃ b : Bit, ∀ᶠ i in w, f (u i) = b := by
    have finite : ∀ᶠ i in w, ∃ b ∈ Set.univ, f (u i) = b :=
      Eventually.of_forall fun i ↦ ⟨_,Set.mem_univ _,rfl⟩
    obtain ⟨b,_,ok⟩ := (Ultrafilter.eventually_exists_mem_iff (Set.finite_univ)).mp finite
    exact ⟨b,ok⟩
  choose code law using stable
  have certify (f : Stream) (b : Bit) (holds : ∀ᶠ i in w, f (u i) = b) :
      code f = b := by
    obtain ⟨i,left,right⟩ := ((law f).and holds).exists
    exact left.symm.trans right
  have respect : ∀ ⦃f g : Stream⦄, f =ᶠ[atTop] g → code f = code g := by
    intro f g agree
    obtain ⟨B,matchAll⟩ := eventually_atTop.mp agree
    apply certify
    refine ((law g).and ((eventually_ge_atTop B).filter_mono (Ultrafilter.of_le atTop))).mono ?_
    rintro i ⟨good,after⟩
    exact (matchAll _ (after.trans (late i).le)).trans good
  let χ : Observer := {
    toFun := fun v ↦ v.liftOn code respect
    map_zero' := certify 0 0 (Eventually.of_forall fun _ ↦ rfl)
    map_one' := certify 1 1 (Eventually.of_forall fun _ ↦ rfl)
    map_add' := by
      intro a b
      refine Germ.inductionOn₂ a b (fun f g ↦ ?_)
      exact certify (f+g) (code f + code g)
        (((law f).and (law g)).mono fun _ pair ↦ congrArg₂ (· + ·) pair.1 pair.2)
    map_mul' := by
      intro a b
      refine Germ.inductionOn₂ a b (fun f g ↦ ?_)
      exact certify (f*g) (code f * code g)
        (((law f).and (law g)).mono fun _ pair ↦ congrArg₂ (· * ·) pair.1 pair.2) }
  exact ⟨χ,fun f b ok ↦ certify f b (ok.filter_mono (Ultrafilter.of_le atTop))⟩

/-- One point requires the same simultaneous return through the
entire finite diagram and after any last observation. -/
theorem reading_iff (x : Branch) (a b : Bit) :
    reads x a b ↔ ∀ M : ℕ, 0 < M → ∀ B : ℕ, ∃ n : ℕ, B < n ∧
      n % M = x.val M ∧ speaker n = a ∧ speaker (n+2) = b := by
  constructor
  · rintro ⟨χ,phase,lo,hi⟩ M pos B
    let lower : Stream := fun n ↦ if speaker n = a then 1 else 0
    let upper : Stream := fun n ↦ if speaker (n+2) = b then 1 else 0
    have probe (f : Stream) (v : Bit) (known : χ (value f) = v) :
        χ (value (fun i ↦ if f i = v then 1 else 0)) = 1 := by
      have row : ∀ s t : Bit, (if s = t then (1 : Bit) else 0) = 1 - s + t := by decide
      have word : value (fun i ↦ if f i = v then 1 else 0) =
          1 - value f + value (fun _ ↦ v) := by
        exact congrArg value (funext fun i ↦ row _ _)
      have fixed : χ (value (fun _ ↦ v)) = v := by
        rcases (by decide : ∀ z : Bit, z=0 ∨ z=1) v with rfl|rfl
        · exact map_zero _
        · exact map_one _
      rw [word,map_add,map_sub,map_one,known,fixed,sub_add_cancel]
    have check : χ (gate x M * value lower * value upper) = 1 := by
      rw [map_mul,map_mul,phase M pos,probe _ _ lo,one_mul,one_mul]
      exact probe (ahead 2 speaker) b hi
    have active : gate x M * value lower * value upper ≠ 0 := by
      intro blank
      rw [blank,map_zero] at check
      exact zero_ne_one check
    let hit : Stream := fun n ↦
      (if n % M = x.val M then (1 : Bit) else 0) * lower n * upper n
    obtain ⟨n,past,live⟩ := (survives hit).mp active B
    refine ⟨n,past,?_⟩
    unfold hit lower upper at live
    split_ifs at live <;> simp_all
  · intro shared
    choose t later mark using (fun i : ℕ ↦ shared i.factorial (Nat.factorial_pos i) i)
    obtain ⟨χ,law⟩ := character t later
    refine ⟨χ,fun M pos ↦ ?_,law _ _ (Eventually.of_forall fun i ↦ (mark i).2.1),
      law (ahead 2 speaker) _ (Eventually.of_forall fun i ↦ (mark i).2.2)⟩
    unfold gate
    apply law
    refine (eventually_ge_atTop M).mono (fun i hi ↦ ?_)
    have div := Nat.dvd_factorial pos hi
    have eq := x.reduce M i.factorial pos (Nat.factorial_pos i) div
    rw [← (mark i).1,Nat.mod_mod_of_dvd _ div] at eq
    exact if_pos eq

/-- The arms share every phase including all compatible odd clocks. -/
def admissible (x : Branch) := ∀ M : ℕ, 0 < M → permitted (x.val M) M

theorem three (x : Branch) (ok : admissible x) :
    reads x 0 0 ∧ reads x 1 0 ∧ reads x 0 1 := by
  have upgrade (a b : Bit)
      (localTest : ∀ M, 0 < M → ∀ B : ℕ, ∃ j, B < j ∧
        cut (x.val M) M speaker j = a ∧ cut (x.val M) M (ahead 2 speaker) j = b) :
      reads x a b := by
    apply (reading_iff x a b).mpr
    intro M pos B
    obtain ⟨j,past,left,right⟩ := localTest M pos B
    exact ⟨x.val M + M*j,past.trans_le
      ((Nat.le_mul_of_pos_left j pos).trans (Nat.le_add_left _ _)),
      by rw [Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt (x.lt _ pos)],left,right⟩
  exact ⟨upgrade _ _ (fun M pos ↦ quiet _ pos),
    upgrade _ _ (fun M pos ↦ lower_only (ok M pos)),
    upgrade _ _ (fun M pos ↦ upper_only (ok M pos))⟩

/-- The one simultaneous character is a positive answer to the
original unbounded question. Constructing it is open. -/
theorem fourth :
    (∃ x : Branch, reads x 1 1) ↔ paired (value speaker) ≠ 0 := by
  constructor
  · rintro ⟨x,χ,phase,live,shifted⟩
    apply joint.mpr
    intro B
    obtain ⟨n,past,_,low,high⟩ := (reading_iff x _ _).mp ⟨χ,phase,live,shifted⟩ 1 (by decide) B
    exact ⟨n,past,(on_source n).mp (by simp [couple,ahead,low,high])⟩
  · intro signal
    obtain ⟨x,meet,clean⟩ := one_contact.mpr (joint.mp signal)
    refine ⟨x,(reading_iff x 1 1).mpr (fun M pos B ↦ ?_)⟩
    obtain ⟨n,past,hit,phase⟩ := Core.AngularBranch.later_at_angle meet clean M B pos
    have both := certified hit
    exact ⟨n,past,phase, by simp [speaker,both.1], by simp [speaker,both.2]⟩

/-- The condition already used by the common-contact argument
permits the entire simultaneous clock diagram. -/
theorem admissible_of_free {x : Branch} (safe : freePair x) : admissible x := by
  intro M pos
  have low (p : ℕ) (prime : Nat.Prime p) (div : p ∣ M) :
      x.val M ≡ x.val p [MOD p] := by
    change x.val M % p = x.val p % p
    rw [Nat.mod_eq_of_lt (x.lt _ prime.pos),x.reduce _ _ prime.pos pos div]
  refine ⟨pos,?_,?_⟩
  · apply Nat.coprime_of_dvd
    intro p prime arm mark
    exact (safe p prime).1 (((low p prime mark).dvd_iff dvd_rfl).mp arm)
  · apply Nat.coprime_of_dvd
    intro p prime arm mark
    exact (safe p prime).2 ((((low p prime mark).add_right 2).dvd_iff dvd_rfl).mp arm)

/-- Evaluate the exact error of combining three linear observations.
It is the alternating form supported on changes of the two entries. -/
private theorem triangle (a b c u v w : Bit) :
    (a*u + b*v + c*w) - (a+b+c)*(u+v+w) =
      (b-a)*(w-u) - (c-a)*(v-u) := by
  revert a b c u v w
  decide

abbrev lowerRow := value speaker
abbrev turnedRow := forward 2 lowerRow

/-- Even exact phase selection on *every multiplier* and survival of
both arms at the same linear readout permit total joint silence there.
The indicated alternating defect is nonzero on the two requested arms. -/
theorem false_light (x : Branch) (ok : admissible x) :
    ∃ L : RingAtInfinity →+ Bit, L 1 = 1 ∧
      (∀ M, 0 < M → ∀ z, L (gate x M * z) = L z) ∧
      L lowerRow = 1 ∧ L turnedRow = 1 ∧ L (lowerRow * turnedRow) = 0 ∧
      ∃ A B : RingAtInfinity →+ Bit,
        A lowerRow = 1 ∧ A turnedRow = 0 ∧ B lowerRow = 0 ∧ B turnedRow = 1 ∧
        ∀ z w, L (z*w) - L z * L w = A z * B w - B z * A w := by
  obtain ⟨⟨o,base,o₁,o₂⟩,⟨p,left,p₁,p₂⟩,⟨q,right,q₁,q₂⟩⟩ := three x ok
  let L := o.toAddMonoidHom + p.toAddMonoidHom + q.toAddMonoidHom
  let A := p.toAddMonoidHom - o.toAddMonoidHom
  let B := q.toAddMonoidHom - o.toAddMonoidHom
  have known : (1 : Bit) + 1 + 1 = 1 := by decide
  have law (z : RingAtInfinity) : L z = o z + p z + q z := rfl
  refine ⟨L,by rw [law,map_one,map_one,map_one,known],?_,?_,?_,?_,A,B,?_,?_,?_,?_,?_⟩
  · intro M pos z
    rw [law,law z,map_mul,map_mul,map_mul,base M pos,left M pos,right M pos]
    simp
  · simp [law,lowerRow,o₁,p₁,q₁]
  · simp [law,turnedRow,lowerRow,o₂,p₂,q₂]
  · rw [law,map_mul,map_mul,map_mul]
    simp [lowerRow,turnedRow,o₁,p₁,q₁,o₂,p₂,q₂]
  · change p (value speaker) - o (value speaker) = 1
    rw [p₁,o₁,sub_zero]
  · change p (forward 2 (value speaker)) - o (forward 2 (value speaker)) = 0
    rw [p₂,o₂,sub_self]
  · change q (value speaker) - o (value speaker) = 0
    rw [q₁,o₁,sub_self]
  · change q (forward 2 (value speaker)) - o (forward 2 (value speaker)) = 1
    rw [q₂,o₂,sub_zero]
  · intro z w
    rw [law,law,law,map_mul,map_mul,map_mul]
    exact triangle _ _ _ _ _ _

/-- One mixed evaluation suffices. No compatibility at other
nonlinear inputs is needed for this particular detector. Conversely
a true fourth observation supplies a completely multiplicative one.
The existence step remains open. -/
theorem one_mixed_test :
    (∃ x : Branch, ∃ L : RingAtInfinity →+ Bit, L 1 = 1 ∧
      (∀ M, 0 < M → ∀ z, L (gate x M * z) = L z) ∧
      L lowerRow = 1 ∧ L turnedRow = 1 ∧
      L (lowerRow * turnedRow) = L lowerRow * L turnedRow) ↔
      paired (value speaker) ≠ 0 := by
  constructor
  · rintro ⟨_,L,_,_,first,second,pair⟩
    intro failed
    have jointZero : lowerRow * turnedRow = 0 := by
      apply faithful 2
      rw [map_mul,map_zero]
      change turnBy 2 (value speaker) * turnBy 2 (forward 2 (value speaker)) = 0
      rw [(round_trip 2 _).2]
      exact failed
    rw [jointZero,map_zero,first,second,one_mul] at pair
    exact zero_ne_one pair
  · intro lit
    obtain ⟨x,χ,phase,a,b⟩ := fourth.mpr lit
    refine ⟨x,χ.toAddMonoidHom,map_one χ,?_,a,b,map_mul χ _ _⟩
    exact fun M pos z ↦ (map_mul χ _ _).trans (by rw [phase M pos,one_mul]; rfl)

/-- The same phase turn is used on the two arms at every conductor.
This identity holds before applying a character to the value. -/
theorem pull_gate (x : Branch) (M h : ℕ) (pos : 0 < M) :
    forward h (gate (advance x h) M) = gate x M := by
  have pivot (n : ℕ) : (n+h) % M = (advance x h).val M ↔ n % M = x.val M := by
    change (n+h) % M = (if M = 0 then 0 else (x.val M+h) % M) ↔ _
    rw [if_neg pos.ne']
    have turn : n+h ≡ x.val M+h [MOD M] ↔ n ≡ x.val M [MOD M] :=
      ⟨Nat.ModEq.add_right_cancel' h,fun eq ↦ eq.add_right h⟩
    simpa only [Nat.ModEq,Nat.mod_eq_of_lt (x.lt M pos)] using turn
  rw [gate,rows_forward,gate]
  apply congrArg value
  funext n
  simp only [ahead,pivot]

/-- Localization includes the dual action on every auxiliary word. -/
theorem orient (x : Branch) (M h : ℕ) (pos : 0 < M) (v : RingAtInfinity) :
    forward h (gate (advance x h) M * v) = gate x M * forward h v := by
  rw [map_mul,pull_gate x M h pos]

/-- The old untranslated gate at the new port would suppress the
whole product even on the completed ring. -/
theorem wrong_gate (x : Branch) {M : ℕ} (large : 2 < M) (v : RingAtInfinity) :
    gate x M * forward 2 (gate x M * v) = 0 := by
  rw [map_mul,← mul_assoc]
  suffices gate x M * forward 2 (gate x M) = 0 by rw [this,zero_mul]
  let mask : Stream := fun n ↦ if n % M = x.val M then 1 else 0
  change value (mask * ahead 2 mask) = value 0
  refine (equal _ _).mpr ⟨0,fun n _ ↦ ?_⟩
  have bad (lo : n%M=x.val M) (hi : (n+2)%M=x.val M) : False := by
    have collision : n+2 ≡ n+0 [MOD M] := hi.trans lo.symm
    have collapsed := Nat.ModEq.add_left_cancel' n collision
    change 2%M = 0%M at collapsed
    rw [Nat.mod_eq_of_lt large,Nat.zero_mod] at collapsed
    omega
  simp only [Pi.mul_apply,Pi.zero_apply,mask,ahead]
  split_ifs <;> first | contradiction | exact (bad (by assumption) (by assumption)).elim | simp

theorem backward_ok : admissible backwardUnit := by
  apply admissible_of_free
  intro p hp
  have large := hp.two_le
  change ¬ p ∣ p-1 ∧ ¬ p ∣ p-1+2
  constructor
  · intro div
    exact (by omega : p-1 < p).not_ge (Nat.le_of_dvd (by omega) div)
  · intro div
    have forced := Nat.dvd_sub div (dvd_refl p)
    rw [show p-1+2-p=1 by omega] at forced
    exact hp.not_dvd_one forced

/-- In the presence of the clock action, the single mixed test lifts
to a fully multiplicative character above the very same direction.
The successful mixed reading is an open hypothesis. -/
theorem local_lift (x : Branch) :
    reads x 1 1 ↔
      ∃ L : RingAtInfinity →+ Bit, L 1 = 1 ∧
        (∀ M, 0 < M → ∀ z, L (gate x M * z) = L z) ∧
        L lowerRow = 1 ∧ L turnedRow = 1 ∧
        L (lowerRow * turnedRow) = L lowerRow * L turnedRow := by
  constructor
  · rintro ⟨χ,phase,left,right⟩
    refine ⟨χ.toAddMonoidHom,map_one χ,?_,left,right,map_mul χ _ _⟩
    exact fun M pos z ↦ (map_mul χ _ _).trans (by rw [phase M pos,one_mul]; rfl)
  · rintro ⟨L,_,exactClock,first,second,pass⟩
    apply (reading_iff x 1 1).mpr
    intro M pos B
    have charged : L (gate x M * (lowerRow * turnedRow)) = 1 := by
      rw [exactClock M pos,pass,first,second,one_mul]
    have live : gate x M * (lowerRow * turnedRow) ≠ 0 := by
      intro gone
      rw [gone,map_zero] at charged
      exact zero_ne_one charged
    let probe : Stream := fun j ↦
      (if j % M = x.val M then 1 else 0) * (speaker j * speaker (j+2))
    obtain ⟨n,past,lit⟩ := (survives probe).mp live B
    refine ⟨n,past,?_⟩
    dsimp only [probe] at lit
    by_cases center : n % M = x.val M
    · rw [if_pos center,one_mul,mul_ne_zero_iff] at lit
      have bit : ∀ y : Bit, y ≠ 0 → y = 1 := by decide
      exact ⟨center,bit _ lit.1,bit _ lit.2⟩
    · exact (lit (by rw [if_neg center,zero_mul])).elim

end
end Core.PhaseFibre
