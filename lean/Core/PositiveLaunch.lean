import Core.LaunchCollection

/-!
# All lights at every tested phase and every conductor are transmitted
-/
namespace Core.PositiveLaunch

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open Core.InitialContact Core.JointPeriod Core.FixedContact Core.HistoryControl Core.AngularLimits
open Core.ContactEcho Core.SilentOrder Core.EvenSelf Core.JointAlias Core.LaunchCollection
open Finset
open scoped Classical
noncomputable section

def copies (y z : Branch) : Prop :=
  ∀ M>0, let a := z.val M
         let b := y.val M + a
         (port M a → port M b) ∧ (port M (a+2) → port M (b+2))

theorem ports {S : Finset Branch} {n : ℕ} (room : spare S n) (z : Branch) (seen : z∈S) :
    copies (source S n) z := by
  intro M pos
  let y := source S n
  have arm (a : ℕ) (unitRow : ∀ p, Nat.Prime p → p ∣ M → p ∣ n+2 → ¬p ∣ y.val M+a)
      (lit : port M a) : port M (y.val M+a) := by
    have law (p k : ℕ) (hp : Nat.Prime p) (d : p^k ∣ M) (avoid : ¬p∣n+2) :
        y.val M+a ≡ a [MOD p^k] := by
      have row := reduceRow y (pow_pos hp.pos _) pos d
      rw [show y.val (p^k)=0 from intact _ _ _ hp avoid k] at row
      simpa using row.add_right a
    constructor
    · intro d
      by_cases pay : 2 ∣ n+2
      · exact unitRow _ Nat.prime_two d pay
      have pass := law _ 1 Nat.prime_two (by simpa using d) pay
      rw [pow_one] at pass
      exact mt (pass.dvd_iff (dvd_refl _)).mp (lit.1 d)
    intro p k hp d
    by_cases pay : p ∣ n+2
    · exact Or.inl (unitRow p hp ((dvd_pow_self p (by omega : k+1≠0)).trans d) pay)
    exact (flankChange (law _ _ hp d pay)).mpr (lit.2 _ _ hp d)
  refine ⟨arm _ (fun _ hp d pay => (effect S n room z seen M pos _ hp d pay).1),?_⟩
  change port M (z.val M+2) → port M (y.val M+z.val M+2)
  rw [Nat.add_assoc]
  exact arm _ (fun _ hp d pay => by
    rw [←Nat.add_assoc]
    exact (effect S n room z seen M pos _ hp d pay).2)

theorem positive {y z : Branch} (h : copies y z) (hz : compatiblePair z)
    (M : ℕ) [NeZero M] (look : 4∣M) :
    portRead (turn (head M) (y.val M)) (z.val M)=1 := by
  rw [sameContact _ _ look]
  have lit := nativeProjects _ hz M (NeZero.pos _)
  exact ⟨(h _ (NeZero.pos _)).1 lit.1,(h _ (NeZero.pos _)).2 lit.2⟩

theorem candidate {S : Finset Branch} {n : ℕ} (room : spare S n) (hp : Nat.Prime n)
    (inside : ofNat n ∈ S) : compatiblePair (advance (source S n) n) := by
  rw [offsetPair]
  constructor
  · intro p k h
    let Q := p^(k+1)
    have pos : 0<Q := pow_pos h.pos _
    by_cases look : p∣n+2
    · have r := (effect _ _ room _ inside _ pos _ h
        (dvd_pow_self _ (by omega : k+1≠0)) look).1
      exact Or.inl (mt (((Nat.mod_modEq n Q).add_left ((source S n).val Q)).dvd_iff
          (dvd_pow_self _ (by omega : k+1≠0))).mpr
        (by rwa [ofNat_val _ _ pos] at r))
    rw [intact _ _ _ h look,Nat.zero_add]
    exact localFlank_of_prime h hp
  · intro p k h
    have div := dvd_pow_self p (by omega : k+1≠0)
    by_cases look : p∣n+2
    · have pos := pow_pos h.pos (k+1)
      have r := (effect _ _ room _ inside _ pos _ h div look).2
      rw [ofNat_val _ _ pos] at r
      have carry := ((Nat.mod_modEq n (p^(k+1))).add_left
        ((source S n).val (p^(k+1)))).add_right 2
      rw [Nat.add_assoc] at r
      exact Or.inl (mt (carry.dvd_iff div).mpr r)
    rw [intact _ _ _ h look,Nat.zero_add]
    exact Or.inl look

theorem dark (y : Branch) (n : ℕ) (dead : ¬Nat.Prime (n+2))
    (paid : compatiblePair (advance y n)) (row : clean y 2) (B : ℕ) :
    forwardReading (advance y n) B = 0 := by
  apply (bothOrders _ _).2.1.mpr
  intro live
  obtain ⟨m,_,trueRow⟩ := (forward_iff _ _).mp live
  let H := 2^(m+n+1)
  have big : m+n+1 < H := Nat.lt_pow_self (by decide : 1<2)
  have h := trueRow H (by omega)
  change (if H=0 then 0 else (y.val H+n)%H)=m%H at h
  rw [if_neg (by omega : H≠0),show y.val H=0 from row _,Nat.zero_add,
    Nat.mod_eq_of_lt (by omega : n<H),Nat.mod_eq_of_lt (by omega : m<H)] at h
  have ref : advance y n = ofNat n := by
    refine byRows _ _ fun D pd => ?_
    rw [trueRow D pd,ofNat_val _ _ pd,h]
  rw [ref] at paid
  have self : hits (ofNat n) 2 := fun _ k hp => (paid _ k hp).2
  exact dead ((atName _ _ (by omega : 2≤n+2)).mp self)

end
end Core.PositiveLaunch
