import Core.SignedPresets

/-!
# The sign also pays the one joint binary digit

The contact pairs themselves are blind at two. A charged odd component
supplies a physical self name once the odd rows share an ordinary value.
Both ordinary numbers are odd. The ambiguity at later binary digits
continues to require an independent historical raw port for this branch.
-/
namespace Core.PaidParity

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
open Core.SignedPresets Core.JointAlias
open scoped Classical
noncomputable section

theorem oddName (p m : ℕ) (hp : Nat.Prime p) (_odd : p≠2) (contact : p∣m)
    (mark : ∀ k, localFlank p k m) : m=p :=
  (localFlank_all_depths_iff hp.two_le).mp mark |>.resolve_left (not_not.mpr contact)

theorem contactPrice (x : Branch) (n p : ℕ) (hp : Nat.Prime p) (odd : p≠2)
    (survive : compatiblePair x) (aliasFree : contactLaw (origin x n))
    (touch : markedAt x p) : n=p ∨ n+2=p := by
  have row (k : ℕ) : x.val (p^k) ≡ n [MOD p^k] := by
    have law := moved x n (p^k) (pow_pos hp.pos k)
    rw [(recover _).mp aliasFree p hp odd k,Nat.zero_add] at law
    exact law.symm
  have move (k : ℕ) {s r : ℕ} (eq : s ≡ r [MOD p^(k+1)]) (seen : localFlank p k s) :
      localFlank p k r := by
    unfold localFlank at *
    rw [←eq.dvd_iff (dvd_pow_self p (by omega : k+1≠0))]
    exact seen.imp_right eq.symm.trans
  have red := row 1
  rw [pow_one] at red
  rcases touch with bill|bill
  · exact Or.inl (oddName p n hp odd ((red.dvd_iff (dvd_refl _)).mp bill)
      (fun k => move k (row _) (survive _ k hp).1))
  exact Or.inr (oddName p (n+2) hp odd (((red.add_right 2).dvd_iff (dvd_refl _)).mp bill)
      (fun k => move k ((row _).add_right 2) (survive _ k hp).2))

/-- Once the *full* sign stages this calibrated label, even parity
is impossible. No independent spare bit is requested for transfer. -/
theorem paidDigit (x : Branch) (n : ℕ) (lit : D x=1)
    (marks : contactLaw (origin x n)) :
    n%2=1 ∧ (origin x n).val 2=0 ∧ trace x n=1 := by
  obtain ⟨live,p,hp,tag⟩ := (rightSign _).mp lit
  have binary := binaryInput _ live
  have odd : p≠2 := by
    intro eq
    subst p
    rw [binary] at tag
    norm_num at tag
  have named := contactPrice x n p hp odd live marks tag
  have oddSelf : p%2=1 := Nat.mod_two_ne_zero.mp
    (fun t => odd ((Nat.dvd_prime_two_le hp (by decide : 2≤2)).mp (Nat.dvd_of_mod_eq_zero t)).symm)
  have law := moved x n 2 (by decide)
  have size := (origin x n).lt 2 (by decide)
  rw [binary] at law
  unfold Nat.ModEq at law
  have bit : (origin x n).val 2=0 := by omega
  exact ⟨by omega,bit,(fixedCharge x n).mpr ⟨bit,marks⟩⟩

/-- A charge completely names the lower or the upper self. -/
theorem paysWhich (x : Branch) (n : ℕ) (lit : D x=1)
    (marks : contactLaw (origin x n)) (p : ℕ) (hp : Nat.Prime p) :
    markedAt x p ↔ n=p ∨ n+2=p := by
  have h := keep ((SignedEcho.positive _ _).mp (paidDigit _ _ lit marks).2.2)
  by_cases even : p=2
  · subst p
    have old := binaryInput _ ((rightSign _).mp lit).1
    have odd := (paidDigit _ _ lit marks).1
    unfold markedAt
    omega
  have row := h.2 _ hp even 1
  rw [pow_one,ofNat_val _ _ hp.pos] at row
  constructor
  · exact contactPrice _ _ _ hp even ((rightSign _).mp lit).1 marks
  · intro hit
    unfold markedAt
    rw [row,(Nat.mod_modEq n p).dvd_iff (dvd_refl _),
      ((Nat.mod_modEq n p).add_right 2).dvd_iff (dvd_refl _)]
    rcases hit with lo|hi
    · exact Or.inl (by rw [lo])
    · exact Or.inr (by rw [hi])

theorem nameSignal (x : Branch) (n : ℕ) (lit : D x=1) :
    contactLaw (origin x n) ↔ trace x n=1 :=
  ⟨fun ok => (paidDigit x n lit ok).2.2,fun yes => ((fixedCharge x n).mp yes).2⟩

theorem selfSuffices (B : ℕ) (pos : 0<B) :
    (∃ x, D x=1 ∧ ∃ n>B, contactLaw (origin x n)) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨x,due,n,late,lit⟩
    exact ⟨n,late,ordinaryCharge x n ((nameSignal _ _ due).mp lit)
      ((rightSign _).mp due).1 (by omega)⟩
  · rintro ⟨n,late,truePair⟩
    have self := (naturalName _ (by omega : 2≤n)).mpr truePair
    exact ⟨ofNat n,self,n,late,(nameSignal _ _ self).mpr
      ((SignedEcho.positive _ _).mpr ((exactHistory _ _).mpr ⟨rfl,fun _ _ _ _ => rfl⟩))⟩

theorem historicalOnSigned (x : Branch) (n : ℕ) (lit : D x=1) :
    (contactLaw (origin x n) ∧ atTwo (origin x n)) ↔ x=ofNat n := by
  rw [nameSignal x n lit,loneProof]

/-- A fixed known lower and binary replacements pass every odd payment.
This statement has no bearing on whether some ordinary label exists. -/
theorem aliasWord : D Core.OneBinary.control=1 ∧
    contactLaw (origin Core.OneBinary.control 11) ∧
    (∀ h, forwardReading Core.OneBinary.control h = 0) ∧
    ¬atTwo (origin Core.OneBinary.control 11) :=
  ⟨binaryDifference.1,binaryCopies.1,binaryStill.2.2,binaryCopies.2⟩

/-- Without the lower charge a silent binary unit at the wrong parity
can also pass the raw two test. The natural old labels 2 and 4 are the
relevant all-odd unit row. -/
def binaryTwist := darken (ofNat 0)

theorem missedParity :
    binaryTwist.val 2=1 ∧ contactLaw binaryTwist ∧ atTwo binaryTwist ∧
      binaryTwist≠ofNat 0 := by
  have residue : binaryTwist.val 2=1 :=
    atPrime _ Nat.prime_two (ofNat 0) backwardUnit 1
  have rest (p : ℕ) (hp : Nat.Prime p) (odd : p≠2) (k : ℕ) :
      binaryTwist.val (p^k)=0 := by
    have miss : ¬2∣p := fun d => odd (((Nat.dvd_prime hp).mp d).resolve_left (by decide)).symm
    rw [binaryTwist,darken,offPrime _ _ _ _ _ (pow_pos hp.pos _)
      (fun h => miss (Nat.prime_two.dvd_of_dvd_pow h)),ofNat_val _ _ (pow_pos hp.pos _),
      Nat.zero_mod]
  refine ⟨residue,(recover _).mpr rest,(through _).mpr ?_,?_⟩
  · intro p k hp
    by_cases eq : p=2
    · subst p
      have h := reduceRow binaryTwist (by decide : 0<2) (by positivity : 0<2^(k+1))
        (dvd_pow_self 2 (by omega))
      rw [residue] at h
      exact Or.inl (fun d => (by decide : ¬2∣1+2) (((h.add_right 2).dvd_iff (dvd_refl _)).mp d))
    rw [rest p hp eq _,Nat.zero_add]
    exact localFlank_of_prime hp Nat.prime_two
  · intro eq
    rw [eq,ofNat_val _ _ (by decide),Nat.zero_mod] at residue
    contradiction

/-- Sharpness: keep one contact only. The whole new origin is the
ordinary two. It pays the first directed slot at every odd square
and every deeper prime clock, without passing the adjacent term. -/
theorem singleContactAlias (p k : ℕ) (hp : Nat.Prime p) (odd : p≠2) :
    oriented (p^(k+2)) ((ofNat 2).val (p^(k+2))+beacon.val (p^(k+2))) ∧
    ¬ twoSelf (ofNat 2) (p^(k+2)) := by
  have oddPay : 2<p := by have := hp.two_le;omega
  have pos := pow_pos hp.pos (k+2)
  have seen : 2<p^(k+2) := lt_of_lt_of_le oddPay
    (Nat.le_of_dvd pos (dvd_pow_self _ (by omega : k+2≠0)))
  rw [digit _ _ _ hp odd,ofNat_val _ _ pos,Nat.mod_eq_of_lt seen]
  refine ⟨(oneCharge _ _ _ hp odd).mpr (Or.inl ?_),by decide⟩
  rw [Nat.add_comm 2]
  exact upperSelf _ hp odd _

end
end Core.PaidParity
