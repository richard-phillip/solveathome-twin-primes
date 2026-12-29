import Core.SignedDebt

/-!
# An entire signed displacement word has at most one isolated pulse unless every coefficient pays
-/
namespace Core.UniqueSign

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
open Core.SignedPresets Core.PaidParity Core.ReservedSeat
open Core.DoubleAlias
open Core.LateNames
open Core.OrderedCopies Core.ContactSigns
open Finset
open scoped Classical
noncomputable section
open Core.SignedDebt

open Core.SourceWord Core.SignedPeriod Core.ContactRepeat Core.SeatedWord
open Core.SameDisplacement Core.BothTimestamps Core.MovingRequest Core.UniqueScalar
open Core.CounterTurn

theorem priceEquation {y : Branch} {n p i j : ℕ} (pr : Nat.Prime p)
    (native : aligned y) (s : ℕ) (arm : s=0 ∨ s=2) (bill : p∣n+s)
    (lit : D (play y n i)≠0) (echo : D (play y n j)≠0) :
    ((j:ℤ)-i)*(n+s)=(p:ℤ)*(j*D (play y n i)-i*D (play y n j)) := by
  have law := actualDebt pr native s arm bill lit echo
  have account : (j:ℤ)*(n+s+offsetName (play y n i) p)+i*dueName (play y n j) p =
      i*(n+s+offsetName (play y n j) p)+j*dueName (play y n i) p := by exact_mod_cast law
  have fact (x : Branch) (active : D x≠0) :
      (dueName x p : ℤ) - offsetName x p = p*D x := by
    rcases threeValues x with down|silent|up
    · simp only [dueName,offsetName,down,show (-1:ℤ)≠1 by decide,ite_false];simp
    · exact (active silent).elim
    simp [dueName,offsetName,up]
  have f := congrArg (fun t : ℤ => j*t) (fact _ lit)
  have g := congrArg (fun t : ℤ => i*t) (fact _ echo)
  linear_combination account + f - g

theorem oppositeImpossible {y : Branch} {n i j : ℕ} (old : 2≤n) (native : aligned y)
    (sep : i≠j) (lit : D (play y n i)≠0) (echo : D (play y n j)≠0) :
    Nat.Prime n ∧ Nat.Prime (n+2) := by
  obtain ⟨p,hp,tag⟩ := Nat.exists_prime_and_dvd (show n≠1 by omega)
  obtain ⟨q,hq,high⟩ := Nat.exists_prime_and_dvd (show n+2≠1 by omega)
  have a := priceEquation hp native 0 (Or.inl rfl) (by simpa using tag) lit echo
  have b := priceEquation hq native 2 (Or.inr rfl) high lit echo
  have cost : (j:ℤ)-i≠0 := sub_ne_zero.mpr (by exact_mod_cast sep.symm)
  have cross : (q:ℤ)*n=p*((n:ℤ)+2) := by
    apply mul_left_cancel₀ cost
    rw [Nat.cast_zero,add_zero] at a
    have loan := congrArg (fun t : ℤ => q*t) a
    have still := congrArg (fun t : ℤ => p*t) b
    linear_combination loan-still
  have price : n*q=p*(n+2) := by rw [Nat.mul_comm];exact_mod_cast cross
  have payout : ¬2∣n := by
    intro even
    have first := (launch y n i _ (by decide : 0<2))
    rw [native _ Nat.prime_two,Nat.mul_zero,Nat.add_zero] at first
    have off := (first.dvd_iff (dvd_refl _)).mpr even
    rcases threeValues (play y n i) with left|quiet|right
    · have row := reflection (play y n i) 2 (by decide)
      rw [binaryInput _ ((leftSign _).mp left).1] at row
      omega
    · exact lit quiet
    rw [binaryInput _ ((rightSign _).mp right).1] at off
    norm_num at off
  have cash : n∣p*2 := by
    have heavy : n∣p*(n+2) := price ▸ dvd_mul_right n q
    rw [Nat.mul_add] at heavy
    exact (Nat.dvd_add_right (dvd_mul_left n p)).mp heavy
  have cleanN := ((Nat.prime_two.coprime_iff_not_dvd).mpr payout).symm
  have same := (Nat.dvd_prime hp).mp (cleanN.dvd_of_dvd_mul_right cash)
  have tagName := same.resolve_left (by omega)
  subst p
  exact ⟨hp,by rwa [←Nat.eq_of_mul_eq_mul_left hp.pos price]⟩

def appearsAt (y : Branch) (n : ℕ) : Set ℕ := {j | 0<j ∧ D (play y n j)≠0}

theorem completeRecord (y : Branch) (n : ℕ) (old : 2≤n) (paid : aligned y) :
    (appearsAt y n).Subsingleton ∨
    ((∀ j, D (play y n j)=1) ∧ Nat.Prime n ∧ Nat.Prime (n+2) ∧
      ∀ p, Nat.Prime p → p∣n ∨ p∣n+2 → clean y p) := by
  by_cases short : (appearsAt y n).Subsingleton
  · exact Or.inl short
  obtain ⟨i,⟨early,first⟩,j,⟨later,second⟩,diff⟩ := Set.not_subsingleton_iff.mp short
  have pair := oppositeImpossible old paid diff first second
  have statement := priceEquation pair.1 paid 0 (Or.inl rfl)
    (by rw [Nat.add_zero]) first second
  rw [Nat.cast_zero,add_zero,mul_comm _ (n:ℤ)] at statement
  have cost := mul_left_cancel₀ (show (n:ℤ)≠0 by omega) statement
  have good : D (play y n i)=1 ∧ D (play y n j)=1 := by
    have signA := threeValues (play y n i)
    have signB := threeValues (play y n j)
    rcases signA with down|missing|a <;> rcases signB with bad|erase|b
    · rw [down,bad,mul_neg,mul_one,mul_neg,mul_one] at cost;omega
    · exact (second erase).elim
    · rw [down,b,mul_neg,mul_one,mul_one] at cost;omega
    · exact (first missing).elim
    · exact (first missing).elim
    · exact (first missing).elim
    · rw [a,bad,mul_neg,mul_one,mul_one] at cost;omega
    · exact (second erase).elim
    exact ⟨a,b⟩
  rcases wordShape y n old paid with single|⟨all,marks⟩
  · exact (diff (single good.1 good.2)).elim
  exact Or.inr ⟨fun j => show j∈signedMultipliers y n by rw [all];exact Set.mem_univ _,marks⟩

end
end Core.UniqueSign
