import Core.ContactEcho

/-!
# Why the quiet reading and a fixed launch matter

Use exactly the requested splice. Without the old prime-square
measurement it copies the new one-point test on all conductors.
-/
namespace Core.ContactControl

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open Core.InitialContact Core.JointPeriod Core.FixedContact Core.HistoryControl Core.AngularLimits
open Core.ContactEcho Core.SilentOrder Core.EvenSelf Core.JointAlias
open scoped Classical
noncomputable section

def fiveLaunch := origin mixed 11

theorem sameElsewhere (p : ℕ) (hp : Nat.Prime p) (avoid : p≠5) :
    clean fiveLaunch p := by
  intro k
  have law := moved mixed 11 _ (pow_pos hp.pos k)
  have free := (by decide : Nat.Prime 5).coprime_iff_not_dvd.mp
    ((Nat.coprime_primes (by decide : Nat.Prime 5) hp).mpr (Ne.symm avoid))
  rw [mixed,offPrime 5 (by decide) _ _ _ (pow_pos hp.pos k)
    (fun hd => free ((by decide : Nat.Prime 5).dvd_of_dvd_pow hd)),
    ofNat_val _ _ (pow_pos hp.pos _)] at law
  have eq : fiveLaunch.val (p^k)+11 ≡ 0+11 [MOD p^k] := by
    rw [Nat.zero_add]
    exact law.trans (Nat.mod_modEq _ _)
  have sub := Nat.ModEq.add_right_cancel' 11 eq
  exact (Nat.mod_eq_of_lt (fiveLaunch.lt _ (pow_pos hp.pos _))).symm.trans
    (Eq.trans sub (Nat.zero_mod _))

theorem labelFive : fiveLaunch.val 5=3 ∧ beacon.val 5=3 := by
  have back := moved mixed 11 5 (by decide)
  rw [mixed] at back
  have sp := atPrime 5 (by decide) (ofNat 11) backwardUnit 1
  rw [pow_one] at sp
  rw [sp] at back
  have tag := address 5 (by decide) (by decide) 1
  rw [pow_one] at tag
  change fiveLaunch.val 5+11 ≡ 5-1 [MOD 5] at back
  have i := fiveLaunch.lt 5 (by decide)
  have j := beacon.lt 5 (by decide)
  unfold Nat.ModEq at back tag
  omega

theorem deceptive (M : ℕ) (pos : 0<M) : oneLight fiveLaunch M := by
  have old := nativeProjects _ allowed M pos
  have pass (r : ℕ) (source : r=0 ∨ r=2) (w : port M (beacon.val M+r)) :
      port M (fiveLaunch.val M+beacon.val M+r) := by
    have showRow (p : ℕ) (hp : Nat.Prime p) (avoid : p≠5) (k : ℕ) (sub : p^k∣M) :
        fiveLaunch.val M + beacon.val M + r ≡ beacon.val M+r [MOD p^k] := by
      have zero := reduceRow fiveLaunch (pow_pos hp.pos _) pos sub
      rw [sameElsewhere p hp avoid k] at zero
      simpa only [Nat.zero_add] using (zero.add_right (beacon.val M)).add_right r
    constructor
    · intro d paid
      have tag := showRow _ Nat.prime_two (by decide) 1 (by simpa using d)
      rw [pow_one] at tag
      exact w.1 d ((tag.dvd_iff (dvd_refl _)).mp paid)
    intro p k hp sub
    by_cases five : p=5
    · subst p
      have d := (dvd_pow_self 5 (by omega : k+1≠0)).trans sub
      have mark := (reduceRow fiveLaunch hp.pos pos d).add (reduceRow beacon hp.pos pos d)
      rw [labelFive.1,labelFive.2] at mark
      left
      exact fun cost => (by omega : ¬5∣3+3+r)
        (((mark.add_right r).dvd_iff (dvd_refl _)).mp cost)
    exact (flankChange (showRow _ hp five _ sub)).mpr (w.2 _ _ hp sub)
  unfold oneLight
  exact ⟨by simpa only [Nat.add_zero] using pass 0 (Or.inl rfl) (by simpa only [Nat.add_zero] using old.1),
    pass 2 (Or.inr rfl) old.2⟩

theorem unregistered :
    compatiblePair mixed ∧ (∀ B, forwardReading mixed B = 0) ∧
    (∀ M>0, oneLight fiveLaunch M) ∧ awake fiveLaunch 5 ∧ ¬ sampled fiveLaunch := by
  have alarm := unitAlarm fiveLaunch 5 5 (by decide) (by decide) (dvd_refl _)
    (by rw [labelFive.1];decide)
  refine ⟨mixedPasses,requestedControl.2.1,deceptive,alarm,?_⟩
  exact fun h => requestedControl.2.2.2.1 ((sameTest _ _).mp h)

theorem registeredShadow :
    compatiblePair Core.OneBinary.control ∧ sampled Core.OneBinary.y ∧
    (∀ B, forwardReading Core.OneBinary.control B=0) ∧ ¬atTwo Core.OneBinary.y :=
  ⟨darkMatch.1,(sameTest _ _).mpr darkMatch.2.1,darkMatch.2.2⟩

end
end Core.ContactControl
