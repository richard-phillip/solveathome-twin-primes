import Core.JointPeriod

/-!
# Which joint angular histories identify a branch?

The observation may begin at a different turn on each clock.
Only cofinal occurrences of one-way transmission are required.
-/
namespace Core.OutputTrace

open Core.ForwardPhase Core.NativeClock Core.JointPeriod Core.AngularLimits
open Core.MixedClock Core.PulseLoss Core.PrimePowerSubdivision Core.DualOffset
open Filter Topology

def agrees (x y : Branch) : Prop :=
  ∀ D > 0, ∃ M > 0, D ∣ M ∧ ∃ T, Core.WordPeriod.passes (gate M) (x.val M) (y.val M) T

def retained (x y : Branch) : Prop :=
  x.val 2 = y.val 2 ∧
  ∀ p, Nat.Prime p → p≠2 → ∀ k : ℕ, x.val (p^k) = y.val (p^k)

theorem project {x y : Branch} (h : agrees x y) (D : ℕ) (pos : 0<D)
    (seen : ∀ M a b, D ∣ M → visible M a b → a ≡ b [MOD D]) :
    x.val D = y.val D := by
  obtain ⟨M,pm,sub,T,pass⟩ := h D pos
  have r := seen M _ _ sub (extract pm pass)
  exact (x.reduce _ _ pos pm sub).symm.trans (Eq.trans r (y.reduce _ _ pos pm sub))

theorem keep {x y : Branch} (h : agrees x y) : retained x y := by
  refine ⟨project h 2 (by decide) (fun _ _ _ d v => v.1 d),?_⟩
  intro p hp odd k
  have pos := pow_pos hp.pos k
  have deeper := project h (p^(k+2)) (pow_pos hp.pos _)
    (fun _ _ _ d v => v.2 p k hp odd d)
  have sub := pow_dvd_pow p (by omega : k ≤ k+2)
  rw [←x.reduce _ _ pos (pow_pos hp.pos _) sub,deeper,y.reduce _ _ pos (pow_pos hp.pos _) sub]

theorem showAt {x y : Branch} (h : retained x y) (M : ℕ) (pos : 0<M) :
    visible M (x.val M) (y.val M) := by
  constructor
  · intro d
    exact (reduceRow x (by decide) pos d).trans
      (h.1 ▸ (reduceRow y (by decide) pos d).symm)
  · intro p k hp odd d
    have law := reduceRow x (pow_pos hp.pos _) pos d
    rw [h.2 p hp odd _] at law
    exact law.trans (reduceRow y (pow_pos hp.pos _) pos d).symm

theorem exactHistory (x y : Branch) : agrees x y ↔ retained x y := by
  refine ⟨keep,fun h D pos => ⟨D,pos,dvd_refl _,0,?_⟩⟩
  exact (sharp _ _ _ _ pos).mpr (showAt h D pos)

theorem allTimes {x y : Branch} (h : agrees x y) (M : ℕ) (pos : 0<M) (t : ℕ) :
    gate M (x.val M+t) ↔ gate M (y.val M+t) := (every (showAt (keep h) M pos) t).2

theorem image {x y : Branch} (h : agrees x y) (hx : compatiblePair x) : compatiblePair y := by
  intro p k hp
  let Q := p^(k+1)
  have pos : 0<Q := pow_pos hp.pos _
  have lit := both (showAt (keep h) Q pos) (nativeProjects x hx Q pos)
  exact ⟨lit.1.2 _ _ hp (dvd_refl _),lit.2.2 _ _ hp (dvd_refl _)⟩

/-- Test the *same* ordinary label on every retained shadow.
A new physical branch may be obtained even when x is dark. -/
theorem reassign (B : ℕ) :
    (∃ x, compatiblePair x ∧ ∃ n>B, agrees x (ofNat n)) ↔
      ∃ z, compatiblePair z ∧ forwardReading z B = 1 := by
  constructor
  · rintro ⟨x,hx,n,late,hold⟩
    exact ⟨ofNat n,image hold hx,(bothOrders _ _).1.mpr
      ((forward_iff _ _).mpr ⟨n,late,ofNat_val _⟩)⟩
  · rintro ⟨z,hz,read⟩
    obtain ⟨n,late,all⟩ := (forward_iff _ _).mp ((bothOrders _ _).1.mp read)
    have row (D : ℕ) (pos : 0<D) : z.val D = (ofNat n).val D :=
      (all _ pos).trans (ofNat_val _ _ pos).symm
    exact ⟨z,hz,n,late,(exactHistory _ _).mpr
      ⟨row 2 (by decide),fun _ hp _ _ => row _ (pow_pos hp.pos _)⟩⟩

theorem remaining :
    (∀ B : ℕ, ∃ x, compatiblePair x ∧ ∃ n>B, agrees x (ofNat n)) ↔
      ∀ B : ℕ, ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  simp only [reassign,forwardPair]

end Core.OutputTrace
