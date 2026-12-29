import Core.RotorChecks

/-!
# A fixed word which is positive in full and fails as soon as
a new contact is read in its own square channel

The bit J and the subtraction D live on the same branch. A single
fixed prescribed contact can make the other ordinary success look
correct on every refinement of a paid clock. All the missed contacts
in this theorem are detected by actual native orientation measurements.
-/
namespace Core.HiddenContact

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open Core.SignedEcho Core.EchoBalance Core.EchoControls Core.ContactSigns
open Core.SourceTime Core.FiniteLights Core.InitialContact Core.LaunchCollection
open Core.PositiveLaunch Core.RotorChecks Core.UnaryRotor
open scoped Classical
noncomputable section

/-- A common phase motion. The same construction will be used for zero
time, the anchor and the following internal contact. -/
def together (x z : Branch) : Branch where
  val M := if M=0 then 0 else (x.val M+z.val M)%M
  zero := rfl
  lt M pos := by rw [if_neg pos.ne'];exact Nat.mod_lt _ pos
  reduce D M pd pm d := by
    rw [if_neg pd.ne',if_neg pm.ne',Nat.mod_mod_of_dvd _ d]
    exact (reduceRow x pd pm d).add (reduceRow z pd pm d)

theorem joinRow (x z : Branch) (M : ℕ) (pm : 0<M) :
    (together x z).val M ≡ x.val M+z.val M [MOD M] := by
  simp only [together,if_neg pm.ne']
  exact Nat.mod_modEq _ _

theorem togetherTurn (x z : Branch) (t : ℕ) :
    together x (advance z t)=advance (together x z) t := by
  apply byRows
  intro M pm
  simp only [together,advance,if_neg pm.ne',Nat.add_mod_mod,Nat.mod_add_mod,Nat.add_assoc]

theorem atNameRow (y : Branch) (n : ℕ) : together y (ofNat n)=advance y n := by
  apply byRows
  intro M pm
  simp only [together,advance,if_neg pm.ne',ofNat_val _ _ pm,Nat.add_mod_mod]

theorem oldProbe {y z : Branch} (h : copies y z) (ok : compatiblePair z) :
    compatiblePair (together y z) := by
  rw [allGates]
  intro M pm
  have chart := nativeProjects _ ok M pm
  have hold := h M pm
  exact gateDescend M M _ _ (dvd_refl _) (joinRow y z M pm).symm
    ⟨hold.1 chart.1,hold.2 chart.2⟩

theorem anchorRow (p : ℕ) (hp : Nat.Prime p) (odd : p≠2) (j : ℕ) :
    (advance beacon 2).val (p^j) ≡ p [MOD p^j] := by
  have pm := pow_pos hp.pos j
  simp only [advance,if_neg pm.ne']
  exact (Nat.mod_modEq _ _).trans (upperSelf p hp odd j)

theorem twoUnits : compatiblePair (advance beacon 2) := by
  intro p k hp
  by_cases cut : p=2
  · subst p
    have law : (advance beacon 2).val (2^(k+1)) ≡ 1 [MOD 2] := by
      have eq := reduceRow (advance beacon 2) (by decide : 0<2) (by positivity)
        (dvd_pow_self 2 (by omega : k+1≠0))
      rw [show (advance beacon 2).val 2=1 by
        simp only [advance, if_neg (by decide : 2≠0),binaryInput _ allowed]] at eq
      exact eq
    exact ⟨Or.inl (fun paid => (by decide : ¬ 2∣1) ((law.dvd_iff (dvd_refl _)).mp paid)),
      Or.inl (fun paid => (by decide : ¬2∣1+2) (((law.add_right 2).dvd_iff (dvd_refl _)).mp paid))⟩
  have due := anchorRow p hp cut (k+1)
  refine ⟨Or.inr due,Or.inl ?_⟩
  intro paid
  have over := ((due.add_right 2).dvd_iff (dvd_pow_self _ (by omega : k+1≠0))).mp paid
  exact cut ((Nat.dvd_prime_two_le Nat.prime_two hp.two_le).mp
    ((Nat.dvd_add_right (dvd_refl _)).mp over))

theorem contactHere : hasCharge beacon ∧ hasCharge (advance beacon 2) := by
  have h := upperSelf 3 (by decide) (by decide) 1
  have b := anchorRow 3 (by decide) (by decide) 1
  rw [pow_one] at h b
  exact ⟨⟨3,by decide,Or.inr ((h.dvd_iff (dvd_refl _)).mpr (dvd_refl _))⟩,
    3,by decide,Or.inl ((b.dvd_iff (dvd_refl _)).mpr (dvd_refl _))⟩

theorem transferSmall (y z : Branch) (p : ℕ) (hy : clean y p) :
    (together y z).val p=z.val p := by
  have digit := hy 1
  rw [pow_one] at digit
  simp only [together,digit,Nat.zero_add]
  split
  · rename_i h
    rw [h,z.zero]
  · rename_i nz
    exact Nat.mod_eq_of_lt (z.lt _ (Nat.pos_of_ne_zero nz))

theorem replayBank (y z : Branch) (pass : copies y z)
    (lit : D z=1) (p : ℕ) (hp : Nat.Prime p) (fixed : clean y p)
    (self : p∣z.val p ∨ p∣z.val p+2) :
    D (together y z)=1 := by
  have live := oldProbe pass ((rightSign _).mp lit).1
  exact (rightSign _).mpr ⟨live,p,hp,by rw [transferSmall _ _ _ fixed];exact self⟩

theorem zeroSide (y : Branch) (p : ℕ) (hp : Nat.Prime p) (alarm : awake y p) :
    y.val (p^2) ≠ 0 := by
  intro e
  apply baseRest p hp.two_le
  unfold awake at *
  rwa [ofNat_val _ _ (pow_pos hp.pos _),Nat.zero_mod,←e]

/-- One dark fixed label hides from all completed presets and every old
isolated orientation. It still loses the orientation at a fresh square. -/
theorem hiddenContact (S : Finset Branch) (B W : ℕ) :
    ∃ n>B, Nat.Prime n ∧ ¬Nat.Prime (n+2) ∧ ∃ y : Branch,
      compatiblePair (advance y n) ∧ (∀ b, forwardReading (advance y n) b=0) ∧
      y.val 2=0 ∧ atTwo y ∧
      (∀ z∈S, copies y z) ∧
      (∀ z∈S, compatiblePair z → ∀ M, ∀ _ : NeZero M, 4 ∣ M →
        portRead (turn (head M) (y.val M)) (z.val M)=1) ∧
      D (together y beacon)=1 ∧ D (advance (together y beacon) 2)=1 ∧
      (∀ p, Nat.Prime p → p≠2 → p≤W → ∀ k : ℕ, twoSelf y (p^(k+2))) ∧
      (∃ p>W+2, Nat.Prime p ∧ p ∣ n+2 ∧ ∀ k : ℕ, ¬twoSelf y (p^(k+2))) := by
  classical
  let V := insert beacon (insert (advance beacon 2) S)
  obtain ⟨n,late,prime,bad,y,ok,none,old,two,bank,light,q,big,hq,bill,sound⟩ :=
    falseLamp V B (W+1)
  have row := old 2 Nat.prime_two (by omega) 1
  rw [pow_one] at row
  have has (z : Branch) (okz : compatiblePair z) (self : hasCharge z) (inside : z∈V)
      (digit : 3∣z.val 3 ∨ 3∣z.val 3+2) :
      D (together y z)=1 :=
    replayBank _ _ (bank z inside) ((rightSign _).mpr ⟨okz,self⟩)
      3 (by decide) (old 3 (by decide) (by omega)) digit
  have one := upperSelf 3 (by decide) (by decide) 1
  have after := anchorRow 3 (by decide) (by decide) 1
  rw [pow_one] at one after
  have pay : 3 ∣ beacon.val 3+2 := (one.dvd_iff (dvd_refl _)).mpr (dvd_refl _)
  have secondPay : 3 ∣ (advance beacon 2).val 3 :=
    (after.dvd_iff (dvd_refl _)).mpr (dvd_refl _)
  refine ⟨n,late,prime,bad,y,ok,none,row,two,
    fun z h => bank z (by simp [V,h]),fun z h => light z (by simp [V,h]),
    has beacon allowed contactHere.1 (by simp [V]) (Or.inr pay),?_,?_,
    q,by omega,hq,bill,?_⟩
  · rw [←togetherTurn]
    exact has _ twoUnits contactHere.2 (by simp [V]) (Or.inl secondPay)
  · intro p hp odd size k
    exact (digit _ _ _ hp odd).mpr (old _ hp (by omega) _)
  · intro k openPair
    have value := (digit _ _ k hq (by omega)).mp openPair
    have base := y.reduce _ _ (pow_pos hq.pos 2) (pow_pos hq.pos (k+2))
      (pow_dvd_pow q (by omega))
    rw [value,Nat.zero_mod] at base
    exact zeroSide _ _ hq sound base.symm

end
end Core.HiddenContact
