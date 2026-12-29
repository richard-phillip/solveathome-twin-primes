import Core.HiddenContact

/-!
# Fixed completed subtraction tests can be copied exactly

Keep an old failure digit on each extinguished orientation. Choose
new bright-list displacements only on other components. At every
changed prime both ports of both orientations are units.
-/
namespace Core.SignedPresets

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
open scoped Classical
noncomputable section

def passAt (z : Branch) (p : ℕ) : Prop :=
  ∀ k : ℕ, pairWith And 2 (localFlank p k) (z.val (p^(k+1)))

def markedAt (z : Branch) (p : ℕ) : Prop := p∣z.val p ∨ p∣z.val p+2

def observe (z : Branch) (b : ℕ) : Prop :=
  (¬compatiblePair z → ∃ p≤b, Nat.Prime p ∧ ¬ passAt z p) ∧
  (hasCharge z → ∃ p≤b, Nat.Prime p ∧ markedAt z p)

theorem ticket (z : Branch) : ∃ b, observe z b := by
  have kill : ∃ b, ¬compatiblePair z → ∃ p≤b, Nat.Prime p ∧ ¬passAt z p := by
    by_cases h : compatiblePair z
    · exact ⟨0,fun no => False.elim (no h)⟩
    unfold compatiblePair at h
    push Not at h
    obtain ⟨p,k,hp,dark⟩ := h
    exact ⟨p,fun _ => ⟨p,le_rfl,hp,fun law => dark (law k)⟩⟩
  have paid : ∃ b, hasCharge z → ∃ p≤b, Nat.Prime p ∧ markedAt z p := by
    by_cases h : hasCharge z
    · obtain ⟨p,hp,t⟩ := h
      exact ⟨p,fun _ => ⟨p,le_rfl,hp,t⟩⟩
    exact ⟨0,fun ok => False.elim (h ok)⟩
  obtain ⟨j,left⟩ := kill
  obtain ⟨k,right⟩ := paid
  refine ⟨j+k,fun unlit => ?_,fun contact => ?_⟩
  · obtain ⟨p,size,hp,dark⟩ := left unlit
    exact ⟨p,by omega,hp,dark⟩
  · obtain ⟨p,size,hp,hot⟩ := right contact
    exact ⟨p,by omega,hp,hot⟩

/-- If a component actually changes, both the old address and its
projection are part of one prescribed tape. A new stencil misses
both marked residues, so no new contact in either orientation arises. -/
theorem conservation (x w : Branch) (b : ℕ) (limit : observe x b)
    (old : ∀ p, Nat.Prime p → p≤b → ∀ k, w.val (p^k)=x.val (p^k))
    (rule : ∀ p, Nat.Prime p → (∀ k, w.val (p^k)=x.val (p^k)) ∨ ¬markedAt w p) :
    compatiblePair w ↔ compatiblePair x := by
  constructor
  · intro lit
    by_contra dead
    obtain ⟨p,small,hp,dark⟩ := limit.1 dead
    apply dark
    intro k
    have h := lit p k hp
    rwa [old p hp small _] at h
  · intro ok p k hp
    obtain hold | avoid := rule p hp
    · rw [hold];exact ok p k hp
    have step := reduceRow w hp.pos (pow_pos hp.pos (k+1))
      (dvd_pow_self _ (by omega : k+1≠0))
    exact ⟨Or.inl fun tag => avoid (Or.inl ((step.dvd_iff (dvd_refl _)).mp tag)),
      Or.inl fun tag => avoid (Or.inr (((step.add_right 2).dvd_iff (dvd_refl _)).mp tag))⟩

theorem mirrorFee (x : Branch) (p : ℕ) (hp : Nat.Prime p)
    (free : ¬markedAt x p) : ¬ markedAt (reverse x) p := by
  have row := reflection x p hp.pos
  intro mark
  rcases mark with lo|hi
  · apply free
    right
    apply (Nat.dvd_add_left lo).mp
    rw [show x.val p+2+(reverse x).val p=x.val p+((reverse x).val p+2) by omega]
    exact row
  exact free (Or.inl ((Nat.dvd_add_left hi).mp row))

theorem fourReports (x w : Branch) (b : ℕ) (lower : observe x b)
    (upper : observe (reverse x) b)
    (old : ∀ p, Nat.Prime p → p≤b → ∀ k, w.val (p^k)=x.val (p^k))
    (edit : ∀ p, Nat.Prime p → (∀ k, w.val (p^k)=x.val (p^k)) ∨ ¬markedAt w p) :
    J w=J x ∧ J (reverse w)=J (reverse x) ∧ D w=D x := by
  have flip (p : ℕ) (touch : ∀ k, w.val (p^k)=x.val (p^k)) (k : ℕ) :
      (reverse w).val (p^k)=(reverse x).val (p^k) := by simp only [reverse,touch]
  have turn (p : ℕ) (hp : Nat.Prime p) :
      (∀ k, (reverse w).val (p^k)=(reverse x).val (p^k)) ∨ ¬ markedAt (reverse w) p :=
    (edit p hp).imp (flip p) (mirrorFee _ p hp)
  have first : J w=J x := by rw [localRead,localRead,conservation x w b lower old edit]
  have second : J (reverse w)=J (reverse x) := by
    rw [localRead,localRead,conservation _ _ b upper
      (fun p hp paid => flip _ (old _ hp paid)) turn]
  exact ⟨first,second,by rw [D,D,first,second]⟩

/-- The probes are fixed complete phases, and can include silent or
reversed observations. The same label and launch remain fixed throughout. -/
theorem exactBank (S : Finset Branch) (B W : ℕ) :
    ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ ∃ y : Branch,
      D (advance y n)=1 ∧ (∀ b, forwardReading (advance y n) b=0) ∧
      y.val 2=0 ∧ atTwo y ∧
      (∀ z∈S, copies y z) ∧
      (∀ z∈S, J (together y z)=J z ∧ J (reverse (together y z))=J (reverse z) ∧
        D (together y z)=D z) ∧
      (∀ p, Nat.Prime p → p≤W+2 → clean y p) ∧
      (∀ p, Nat.Prime p → p≠2 → p≤W → ∀ k, twoSelf y (p^(k+2))) ∧
      (∃ p>W+2, Nat.Prime p ∧ p ∣ n+2 ∧ ∀ k, ¬twoSelf y (p^(k+2))) := by
  classical
  choose bound holds using ticket
  let T := W + S.sup (fun z => bound z + bound (reverse z))
  obtain ⟨n,late,hp,dead,clear,above⟩ := roomFor S B T
  let A := insert (ofNat n) (insert (ofNat 0) S)
  let y := source A n
  have tag : ofNat n∈A := Finset.mem_insert_self _ _
  have pair := candidate clear hp tag
  have old (p : ℕ) (prime : Nat.Prime p) (tiny : p≤T+2) : clean y p :=
    intact _ _ _ prime (fun hit => tiny.not_gt (above _ prime hit))
  have within : W≤T := Nat.le_add_right _ _
  have light (z : Branch) (ok : z∈S) : copies y z :=
    ports clear z (Finset.mem_insert_of_mem (Finset.mem_insert_of_mem ok))
  obtain ⟨q,pr,bill⟩ := Nat.exists_prime_and_dvd (by omega : n+2≠1)
  have hot := siren clear tag pr bill
  have two := old 2 Nat.prime_two (by omega)
  have row : y.val 2=0 := by simpa only [pow_one] using two 1
  have base : ¬ n∣n+2 := by
    intro d
    have high := above _ hp d
    have tiny := Nat.le_of_dvd (by decide : 0<2) ((Nat.dvd_add_right (dvd_refl n)).mp d)
    omega
  have paid : hasCharge (advance y n) := by
    have h : y.val (n^1)=0 := intact A _ _ hp base 1
    rw [pow_one] at h
    have proj : (advance y n).val n=0 := by simp only [advance,if_neg hp.pos.ne',h,Nat.zero_add,Nat.mod_self]
    exact ⟨n,hp,Or.inl (by rw [proj];exact dvd_zero _)⟩
  refine ⟨n,late,hp,dead,y,(rightSign _).mpr ⟨pair,paid⟩,dark y n dead pair two,
    row,?_,light,?_,fun p prime tiny => old _ prime (by omega),?_,q,
    lt_of_le_of_lt (by omega) (above _ pr bill),pr,bill,?_⟩
  · apply (through _).mpr
    intro p k prime
    by_cases even : p=2
    · subst p
      rw [two,Nat.zero_add]
      exact localFlank_of_prime prime Nat.prime_two
    have pos := pow_pos prime.pos (k+1)
    have free : ¬p∣2 := fun d => even ((Nat.dvd_prime_two_le Nat.prime_two prime.two_le).mp d)
    by_cases fee : p∣n+2
    · have z : ofNat 0∈A := Finset.mem_insert_of_mem (Finset.mem_insert_self _ _)
      have lit := (effect _ _ clear _ z _ pos p prime (dvd_pow_self _ (by omega : k+1≠0)) fee).2
      rw [ofNat_val _ _ pos,Nat.zero_mod,Nat.add_zero] at lit
      exact Or.inl lit
    rw [show y.val _=0 from intact _ _ _ prime fee _,Nat.zero_add]
    exact Or.inl free
  · intro z inS
    have chosen : z∈A := Finset.mem_insert_of_mem (Finset.mem_insert_of_mem inS)
    have boundAt : bound z + bound (reverse z) ≤ S.sup (fun z => bound z + bound (reverse z)) :=
      Finset.le_sup (f:=fun z => bound z + bound (reverse z)) inS
    have promise (p : ℕ) (prime : Nat.Prime p) (unit : ¬p∣n+2) (k : ℕ) :
        (together y z).val (p^k) = z.val (p^k) := by
      have pos := pow_pos prime.pos k
      simp only [together,if_neg pos.ne',show y.val (p^k)=0 from intact _ _ _ prime unit k,
        Nat.zero_add,Nat.mod_eq_of_lt (z.lt _ pos)]
    have monitor (probe : Branch) (cap : bound probe≤T+2) : observe probe (T+2) := by
      constructor
      · intro dead
        obtain ⟨p,low,h,f⟩ := (holds probe).1 dead
        exact ⟨p,low.trans cap,h,f⟩
      · intro contact
        obtain ⟨p,low,h,f⟩ := (holds probe).2 contact
        exact ⟨p,low.trans cap,h,f⟩
    refine fourReports _ _ (T+2) (monitor z (by unfold T;omega))
      (monitor _ (by unfold T;omega)) (fun p prime tiny => promise p prime
        (fun h => tiny.not_gt (above p prime h))) ?_
    intro p prime
    by_cases fee : p∣n+2
    · have ok := effect _ _ clear z chosen _ prime.pos p prime (dvd_refl _) fee
      have projection := joinRow y z p prime.pos
      exact Or.inr (fun touch => touch.elim
        (fun law => ok.1 ((projection.dvd_iff (dvd_refl _)).mp law))
        (fun law => ok.2 (((projection.add_right 2).dvd_iff (dvd_refl _)).mp law)))
    exact Or.inl (promise _ prime fee)
  · intro p prime odd small k
    exact (digit _ _ _ prime odd).mpr (old _ prime (by omega) _)
  · intro k openPair
    have tall := above q pr bill
    have value := (digit _ _ k pr (by omega)).mp openPair
    have square := y.reduce _ _ (pow_pos pr.pos 2) (pow_pos pr.pos (k+2))
      (pow_dvd_pow q (by omega))
    rw [value,Nat.zero_mod] at square
    exact zeroSide _ _ pr hot square.symm

end
end Core.SignedPresets
