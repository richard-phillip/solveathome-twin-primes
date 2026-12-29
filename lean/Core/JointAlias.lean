import Core.OutputTrace

/-!
# Exact bright/dark collision after the angular readout

These are common times, on every clock, with both turns of one input.
Even all raw coefficients of the resulting sampled word are identical.
This does not equate the freely turned input arrays before observation.
-/
namespace Core.JointAlias

open Core.ForwardPhase Core.NativeClock Core.JointPeriod Core.AngularLimits
open Core.MixedClock Core.PulseLoss Core.SingleSweep Core.OutputTrace
open Core.AngularRake Filter Topology
open scoped Classical
noncomputable section

def darken (x : Branch) := splice 2 Nat.prime_two x backwardUnit

theorem shadow (x : Branch) (h : compatiblePair x) :
    compatiblePair (darken x) ∧ agrees x (darken x) ∧
    ∀ B, forwardReading (darken x) B = 0 := by
  have ok := splicePair 2 Nat.prime_two _ _ h backward_passes
  refine ⟨ok,(exactHistory _ _).mpr ⟨(binaryInput x h).trans
    (binaryInput _ ok).symm,?_⟩,fun B =>
      (bothOrders _ _).2.1.mpr (spliceEscapes _ _ _ B)⟩
  intro p hp odd k
  have avoid := Nat.prime_two.coprime_iff_not_dvd.mp
    ((Nat.coprime_primes Nat.prime_two hp).mpr (Ne.symm odd))
  exact (offPrime 2 Nat.prime_two _ _ _ (pow_pos hp.pos _)
    (fun e => avoid (Nat.prime_two.dvd_of_dvd_pow e))).symm

/-- Directly on the rotated Fourier input, before reading either port. -/
theorem commonRead {x y : Branch} (h : agrees x y) (M t : ℕ) [NeZero M] :
    portRead (turn (rotor M) (x.val M)) t = portRead (turn (rotor M) (y.val M)) t := by
  have eq (u : ℕ) := (fullWord (T:=0)
    ((angular _ _ _ _).mpr (showAt (keep h) M (NeZero.pos _))) u).1
  rw [portRead,portRead,compose,compose,compose,compose,compose,compose]
  rw [Nat.add_comm t (x.val M),Nat.add_comm t (y.val M),
    Nat.add_comm (t+2) (x.val M),Nat.add_comm (t+2) (y.val M),eq,eq]

theorem packetAlias {x y : Branch} (h : agrees x y) (M B : ℕ) [NeZero M] (r : ℝ) :
    packet M (x.val M+B) r = packet M (y.val M+B) r := by
  rw [packetWord,packetWord]
  congr 1
  unfold whole
  refine Finset.sum_congr rfl fun j _ => ?_
  simp only [Nat.add_assoc,allTimes h M (NeZero.pos M)]

theorem doubleControl :
    compatiblePair (ofNat 11) ∧ compatiblePair (darken (ofNat 11)) ∧
    agrees (ofNat 11) (darken (ofNat 11)) ∧
    forwardReading (ofNat 11) 10=1 ∧
    (∀ B, forwardReading (darken (ofNat 11)) B=0) ∧
    (∀ M : ℕ, ∀ _ : NeZero M, ∀ t, portRead (rotor M) ((ofNat 11).val M+t) =
      portRead (rotor M) ((darken (ofNat 11)).val M+t)) := by
  obtain ⟨lit,word,dead⟩ := shadow _ lowPair
  refine ⟨lowPair,lit,word,(bothOrders _ _).1.mpr
    ((forward_iff _ _).mpr ⟨11,by decide,ofNat_val _⟩),dead,?_⟩
  intro M pm t
  have comp := allTimes word M (NeZero.pos _) t
  rw [twoFromOne,twoFromOne,comp]

theorem mixedDetected : ¬ agrees (ofNat 11) mixed := by
  intro h
  have one := (keep h).2 5 (by decide) (by decide) 1
  rw [mixed,atPrime,pow_one,ofNat_val _ _ (by decide : 0<5)] at one
  change 11%5=5-1 at one
  omega

theorem rejectsBackward (n : ℕ) : ¬ agrees backwardUnit (ofNat n) := by
  intro h
  have big : n+1 < 3^(n+1) := Nat.lt_pow_self (by decide : 1<3)
  have e := (keep h).2 3 (by decide) (by decide) (n+1)
  rw [ofNat_val _ _ (by omega : 0<3^(n+1)),Nat.mod_eq_of_lt
    (by omega : n < 3^(n+1))] at e
  change 3^(n+1)-1=n at e
  omega

end
end Core.JointAlias
