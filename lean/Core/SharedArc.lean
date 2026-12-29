import Core.CommonCrossing

/-!
# Opposite turns in the same physical frame

Here each integer t moves the origin of observation. The upper reading
has no independent launch parameter. Windings in the central third of
the lower input force the upper port to be in the central half far out.
-/
namespace Core.SharedArc

open Core.ForwardPhase Core.PrimeShadow Core.PhaseLock Core.CommonCrossing
open Core.AngularLimits Core.MixedClock Core.ReplayEdge Core.AngularRake
open Filter Topology

/-- This law forbids even one *joint* crossing in the full register
after some compatible address. Isolated port crossings are allowed. -/
def quiet (x : Branch) : Prop :=
  ∀ᶠ M in clocks, ¬ (band x M ∧ band (advance x 2) M)

theorem suppression (x : Branch) (n : ℕ) (rep : physical x n) : quiet x := by
  apply onClocks.mpr
  refine ⟨4*n+1,by omega,?_⟩
  intro M pos dvd h
  have tall := Nat.le_of_dvd pos dvd
  have contrad := h.1.1
  rw [rep M pos,Nat.mod_eq_of_lt (by omega : n < M)] at contrad
  omega

/-- Allow any initial silent stretch along refinement. The hypothesis
is eventual absence of simultaneous middle readings without fixed sign. -/
theorem oneJointMove (x : Branch) (B : ℕ) (hx : fresh x B) :
    quiet x ↔ forwardReading x B = 1 := by
  rw [(bothOrders x B).1]
  constructor
  · intro calm
    by_contra gone
    obtain ⟨N,hn,silent⟩ := onClocks.mp calm
    obtain ⟨M,pos,finer,_,_,wide⟩ := commonBlock x B hx gone N 0 hn
    have test := wide 0 le_rfl
    have origin : advance x 0 = x := by
      have cols : (advance x 0).val = x.val := by
        funext m
        by_cases hm : 0 < m
        · change (if m=0 then 0 else (x.val m+0)%m) = _
          rw [if_neg hm.ne',Nat.add_zero,Nat.mod_eq_of_lt (x.lt _ hm)]
        · have z : m = 0 := by omega
          subst m
          exact (advance x 0).zero.trans x.zero.symm
      cases x
      simp only [advance] at cols ⊢
      congr
    rw [origin] at test
    exact silent M pos finer ⟨test.1,test.2.1⟩
  · intro realRow
    obtain ⟨n,_,rep⟩ := (forward_iff _ _).mp realRow
    exact suppression x n rep

/-- The backward control passes this joint test. It is one of the
explicit replay exclusions, rather than evidence that the run is live. -/
theorem backwardQuiet :
    compatiblePair backwardUnit ∧ quiet backwardUnit ∧ ∀ B, ¬ forward backwardUnit B := by
  refine ⟨backward_passes,onClocks.mpr ⟨5,by decide,?_⟩,backward_fails⟩
  intro M pos div see
  have big := Nat.le_of_dvd pos div
  have bad := see.1.2
  change 4*(M-1) ≤ 3*M at bad
  omega

/-- Losing at mixed clocks admits large joint angular departures
even when every binary conductor exactly matches a physical row. -/
theorem mixedLeaves (B : ℕ) :
    fresh mixed B ∧ ¬ quiet mixed ∧ forwardReading mixed B = 0 := by
  obtain ⟨known,miss⟩ := mixedFresh B
  exact ⟨known, fun accepted => miss ((bothOrders _ _).1.mp
    ((oneJointMove mixed B known).mp accepted)), (bothOrders _ _).2.1.mpr miss⟩

/-- There is no obligation for the branch, the first stable cylinder
or the conductor threshold to be uniform as the cutoff changes. -/
theorem angularTarget :
    (∀ B : ℕ, ∃ x, fresh x B ∧ quiet x) ↔
    ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n+2) := by
  rw [←forwardPair]
  refine forall_congr' fun B => exists_congr fun x => ?_
  constructor
  · exact fun h => ⟨h.1.1,(oneJointMove x B h.1).mp h.2⟩
  · rintro ⟨pass,fire⟩
    have f := (bothOrders x B).1.mp fire
    have ctl := (compatibleLock x pass B).mp f
    have ok : fresh x B := ⟨pass,ctl.2⟩
    exact ⟨ok,(oneJointMove x B ok).mpr fire⟩

end Core.SharedArc
