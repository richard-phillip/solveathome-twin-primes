import Core.EarlyLeak

/-!
# An actual cofinal dark competitor to the unregistered tape

The one branch of EarlyLeak has a joint firing at seven. Its binary
future is seven on all depths. The full rake stays dark. Its raw
angular tape beats the ordinary value on cofinal refinement. The
common cold measurement rejects it on that very same clock.
-/
namespace Core.ColdControl

open Core.ForwardPhase Core.EarlyLeak Core.SingleScar Core.StoredInput Core.InitialContact
open Core.SourceWord Core.WholeSource Core.HistoryControl Core.EarlierSelf
open Core.UnaryRotor Core.MovedRegister Core.OriginMaximum Core.FirstDebit
open Core.AngularLimits Core.FullTurnMaximum Core.SelfRegistration Core.FiniteLock
open Filter Topology
open scoped Classical
noncomputable section

theorem oldBinary (s k : ℕ) :
    (advance turnedThree s).val (2^k) = s%(2^k) := by
  have pos := pow_pos (by decide : 0<2) k
  change (if 2^k=0 then 0 else (turnedThree.val (2^k)+s) % (2^k)) = _
  rw [if_neg pos.ne',turnedThree,installed _ _ Nat.prime_two,
    if_neg (by decide : (2:ℕ)≠3),ofNat_val _ _ pos,Nat.zero_mod,Nat.zero_add]

theorem initialLight : awake turnedThree 3 := by
  apply unitAlarm _ 3 _ (by decide) (by decide) (dvd_refl _)
  rw [turnedThree]
  have arrive := moved (ofNat 3) 7 3 (by decide)
  have step := installed (fun p => if p=3 then origin (ofNat 3) 7 else ofNat 0)
    3 (by decide) 1
  rw [pow_one,if_pos rfl] at step
  rw [step]
  have y := (origin (ofNat 3) 7).lt 3 (by decide)
  rw [ofNat_val _ _ (by decide : 0<3)] at arrive
  unfold Nat.ModEq at arrive
  omega

theorem activeThree : compatiblePair (advance turnedThree 7) := by
  rw [offsetPair]
  have see (s : ℕ) (fair : 2≤s) (old : Nat.Prime s ∨ s=9) (limit : s≤9) : hits turnedThree s := by
    obtain ⟨M,h,on⟩ := (positiveClock.and (rowAgrees turnedThree s)).exists
    exact on.mp (shiftThree _ h _ fair old limit)
  exact ⟨see 7 (by decide) (Or.inl (by decide)) (by decide),see 9 (by decide) (Or.inr rfl) le_rfl⟩

theorem noOrdinary (s B : ℕ) : forwardReading (advance turnedThree s) B = 0 := by
  apply (bothOrders _ _).2.1.mpr
  intro desc
  obtain ⟨m,_,real⟩ := (forward_iff _ _).mp desc
  have high := Nat.lt_pow_self (n:=s+m+1) (by decide : 1<2)
  have pay := real _ (by positivity : 0<2^(s+m+1))
  rw [oldBinary,Nat.mod_eq_of_lt (by omega : s < 2^(s+m+1)),
    Nat.mod_eq_of_lt (by omega : m < 2^(s+m+1))] at pay
  subst m
  have error := real 9 (by decide)
  change (if 9=0 then 0 else (turnedThree.val 9+s)%9)=s%9 at error
  rw [if_neg (by decide : (9:ℕ)≠0)] at error
  have key := Nat.ModEq.add_right_cancel' s (show turnedThree.val 9+s ≡ 0+s [MOD 9] by
    rw [Nat.zero_add]; exact error)
  have stamp : turnedThree.val 9=0 := (Nat.mod_eq_of_lt (turnedThree.lt 9 (by decide))).symm.trans
    (Eq.trans key (Nat.zero_mod _))
  have lit := initialLight
  apply baseRest 3 (by decide)
  unfold awake at *
  rwa [ofNat_val _ _ (by decide : 0<3^2),Nat.zero_mod,←stamp]

theorem darkWinsWithoutStart (B : ℕ) :
    response (ofNat 0) B radius < response turnedThree B radius := by
  have gain := (sameSource turnedThree B _ FiniteLock.inside.1 FiniteLock.inside.2).sub
    (sameSource (ofNat 0) B _ FiniteLock.inside.1 FiniteLock.inside.2)
  have high : 0 < radius^10 := pow_pos FiniteLock.inside.1 _
  have bill : (1/3 : ℝ)*radius^10 ≤ response turnedThree B radius - response (ofNat 0) B radius := by
    refine ge_of_tendsto gain ?_
    have old : ∀ᶠ M in clocks, 36 ∣ M := onClocks.mpr ⟨36,by decide,fun _ _ d => d⟩
    filter_upwards [positiveClock,old] with M pos keep
    change (1/3 : ℝ)*radius^10 ≤ trace turnedThree B M - trace (ofNat 0) B M
    have big := Nat.le_of_dvd pos keep
    have early := earlier B M pos keep
    have reward := skips B M pos keep
    have rest := afterPart (ofNat 0) B M 9 (M-10) pos
    have safe : 0 ≤ ∑ i ∈ Finset.range (M-10), dot turnedThree B M (10+i) :=
      Finset.sum_nonneg fun j _ => (under _ _ _ _ pos).1
    have splitTurn (z : Branch) : trace z B M =
        ((∑ s ∈ Finset.range 9, dot z B M s) + dot z B M 9) +
          ∑ i ∈ Finset.range (M-10), dot z B M (10+i) := by
      change (∑ s ∈ Finset.range M, dot z B M s) = _
      rw [← Finset.sum_range_succ,←Finset.sum_range_add,Nat.add_sub_of_le (by omega : 9+1≤M)]
    rw [splitTurn,splitTurn]
    linarith
  linarith

end
end Core.ColdControl
