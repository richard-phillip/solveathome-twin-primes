import Core.EchoBalance

/-!
# Full registration controls and the missing arithmetic name

The marked composite row is dark in both directions after a square.
The first signed digit can point the wrong way on a true upper.
The binary substitution copies the full signed probe *word*.
-/
namespace Core.EchoControls

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.OutputTrace Core.RegisterPair
open Core.JointPeriod Core.FixedContact Core.SignedPacket Core.TurnControls
open Core.ForcedReturn Core.ContactControl Core.ContactEcho Core.EchoDigits
open Core.SignedEcho Core.EchoBalance Core.SingleSweep Core.UnaryRotor
open Core.LaunchCollection Core.EchoBalance Core.WordPeriod
open scoped Classical
noncomputable section

theorem agreeName (x : Branch) (n : ℕ) (pass : trace x n=1) (m : ℕ) (_pm : 0<m) :
    x.val (3^m) = n % (3^m) := by
  have at3 := (keep ((positive x n).mp pass)).2 3 (by decide) (by decide) m
  exact at3.trans (ofNat_val _ _ (by positivity))

theorem lostWord {x z : Branch} (history : retained x z) (n : ℕ) :
    trace x n=trace z n := by
  have eq (M : ℕ) (row : x.val M=z.val M) :
      (shot (origin x n)).val M = (shot (origin z n)).val M := by
    simp only [shot,origin,reverse,advance,second,row]
  have same : retained (shot (origin x n)) (shot (origin z n)) :=
    ⟨eq _ history.1,fun p hp odd k => eq _ (history.2 p hp odd k)⟩
  rw [trace,trace,D,D,samePair same,samePair (flipped same)]

theorem binaryEcho :
    (∀ n, trace Core.OneBinary.control n = trace (ofNat 11) n) ∧
    trace Core.OneBinary.control 11=1 ∧ trace Core.OneBinary.control 13= -1 ∧
    (∀ B, forwardReading Core.OneBinary.control B=0) ∧
    ¬atTwo Core.OneBinary.y := by
  have same := keep Core.OneBinary.joint.2.1
  have one := (positive _ _).mpr Core.OneBinary.joint.2.1
  exact ⟨lostWord same,one,(dualReturn _ _).mp one,binaryStill.2.2,binaryStill.2.1⟩

theorem mixedEcho (n : ℕ) : trace mixed n ≠ 1 := by
  intro test
  exact (fiveStopped 25 (by decide) (dvd_refl _)).2 (by
    have eq : n=11 := by
      have row := (keep ((positive _ _).mp test)).2 11 (by decide) (by decide)
        (n+12)
      have h : 11^(n+12)>n+12 := Nat.lt_pow_self (by decide)
      have off : ¬ 5 ∣ 11^(n+12) :=
        fun q => (by decide : ¬5∣11) ((by decide : Nat.Prime 5).dvd_of_dvd_pow q)
      rw [mixed,offPrime _ _ _ _ _ (by positivity) off,ofNat_val _ _ (by positivity),
        ofNat_val _ _ (by positivity), Nat.mod_eq_of_lt (by omega : 11<11^(n+12)),
        Nat.mod_eq_of_lt (by omega : n<11^(n+12))] at row
      exact row.symm
    subst n
    have paid := allGates _ |>.mp (((rightSign _).mp test).1) 25 (by decide)
    exact gateDescend _ _ _ _ (dvd_refl _) (paidRow _ _ (by decide)) paid)

/-- The induced current can flip a short reading without retaining it. -/
theorem mixedAt25 : trace mixed 11=0 ∧ trace mixed 13=0 ∧
    ∀ _ : NeZero 25, signal 25 ((shot (origin mixed 11)).val 25)= -1 := by
  have no (n : ℕ) (late : 2≤n) : trace mixed n=0 := by
    rcases threeValues (shot (origin mixed n)) with a|b|c
    · have h : trace mixed (n-2)=1 := (dualReturn _ _).mpr
        (by rw [Nat.sub_add_cancel late];exact a)
      exact (mixedEcho _ h).elim
    · exact b
    · exact (mixedEcho _ c).elim
  refine ⟨no _ (by decide),no _ (by decide),?_⟩
  intro
  have r : mixed.val 25=24 := atPrime 5 (by decide) (ofNat 11) backwardUnit 2
  rw [localResponse mixed 25 9]
  have test (n : ℕ) : front 25 mixed n ↔ 24 ≡ n [MOD 5] := by
    rw [front,r]
    constructor
    · intro ok
      exact ok.2 5 1 (by decide) (by decide) (by decide)
    · intro same
      refine ⟨fun d => ((by decide : ¬2∣25) d).elim,?_⟩
      intro p k hp e d
      have tag := (dvd_pow_self _ (by omega : k+1≠0)).trans d
      have fix : p=5 := by
        have h := hp.dvd_of_dvd_pow (show p∣5^2 from tag)
        exact (Nat.dvd_prime_two_le (by decide : Nat.Prime 5) hp.two_le).mp h
      subst p
      have small : k≤1 := by
        by_contra old
        have huge : 5^3 ∣ 25 := (pow_dvd_pow 5 (by omega : 3≤k+1)).trans d
        exact (by decide : ¬(5:ℕ)^3∣25) huge
      exact same.of_dvd (by simpa using pow_dvd_pow 5 small)
  rw [lightBit,lightBit,test,test,if_neg (by decide),if_pos (by decide)]
  norm_num

/-- The exact false origin: a single shift 4 on the entire 7-adic axis.
Insert the name once and reuse its reduction even on the contact clocks. -/
def fake := splice 7 (by decide) (ofNat 47) (ofNat 51)

theorem fakeRegistered :
    origin fake 47 = splice 7 (by decide) (ofNat 0) (ofNat 4) := by
  apply byRows
  intro M pos
  apply fromPowers _ _ _ pos
  intro p hp _ j
  have pj := pow_pos hp.pos j
  have m := moved fake 47 _ pj
  let e := splice 7 (by decide) (ofNat 0) (ofNat 4)
  have high : (origin fake 47).val (p^j) ≡ e.val (p^j) [MOD p^j] := by
    apply Nat.ModEq.add_right_cancel' 47
    refine m.trans ?_
    by_cases meet : p=7
    · subst p
      dsimp only [fake,e]
      rw [atPrime,atPrime,ofNat_val _ _ pj,ofNat_val _ _ pj]
      exact (Nat.mod_modEq _ _).trans ((Nat.mod_modEq 4 (7^j)).add_right 47).symm
    have free : ¬ 7 ∣ p := fun div => meet ((Nat.dvd_prime hp).mp div |>.resolve_left (by decide)).symm
    have none : ¬ 7 ∣ p^j := fun d => free ((by decide : Nat.Prime 7).dvd_of_dvd_pow d)
    dsimp only [fake,e]
    rw [offPrime _ _ _ _ _ pj none,offPrime _ _ _ _ _ pj none,ofNat_val _ _ pj,
      ofNat_val _ _ pj,Nat.zero_mod,Nat.zero_add]
    exact Nat.mod_modEq _ _
  unfold Nat.ModEq at high
  rw [Nat.mod_eq_of_lt ((origin fake 47).lt _ pj),Nat.mod_eq_of_lt (e.lt _ pj)] at high
  exact high

theorem fakePass : compatiblePair fake := by
  intro p k hp
  have pm := pow_pos hp.pos (k+1)
  have basic (n : ℕ) (law : fake.val (p^(k+1)) ≡ n [MOD p^(k+1)])
      (a : localFlank p k n) (b : localFlank p k (n+2)) :
      pairWith And 2 (localFlank p k) (fake.val (p^(k+1))) := by
    have row {s t : ℕ} (h : s ≡ t [MOD p^(k+1)]) : localFlank p k t → localFlank p k s := by
      unfold localFlank
      rw [h.dvd_iff (dvd_pow_self p (by omega : k+1≠0))]
      exact fun top => top.imp_right h.trans
    exact ⟨row law a,row (law.add_right 2) b⟩
  by_cases eq : p=7
  · subst p
    apply basic 51
    · rw [fake,atPrime,ofNat_val _ _ pm];exact Nat.mod_modEq _ _
    · exact Or.inl (by decide)
    · exact Or.inl (by decide)
  have cut : ¬7∣p := mt ((Nat.dvd_prime hp).mp · |>.resolve_left (by decide : 7≠1)) (Ne.symm eq)
  have law : fake.val (p^(k+1)) ≡ 47 [MOD p^(k+1)] := by
    rw [fake,offPrime _ _ _ _ _ pm (fun d => cut
      ((by decide : Nat.Prime 7).dvd_of_dvd_pow d)),ofNat_val _ _ pm]
    exact Nat.mod_modEq _ _
  apply basic 47 law (localFlank_of_prime hp (by decide))
  exact Or.inl (fun d => eq ((Nat.dvd_prime_two_le (by decide : Nat.Prime 7) hp.two_le).mp
    (hp.dvd_of_dvd_pow (show p ∣ 7^2 from d))))

theorem blankAtSeven (x : Branch)
    (n : ℕ) (late : 2≤n) (outside : ¬ x.val 7 ≡ n [MOD 7])
    (outsideTop : ¬ x.val 7 ≡ n-2 [MOD 7]) : trace x n=0 := by
  have loss (s) (same : trace x s=1) : x.val 7 ≡ s [MOD 7] := by
    have h := (keep ((positive _ _).mp same)).2 7 (by decide) (by decide) 1
    rw [pow_one,ofNat_val _ _ (by decide)] at h
    rw [h]
    exact Nat.mod_modEq _ _
  rcases threeValues (shot (origin x n)) with a|b|c
  · exact (outsideTop (loss (n-2) ((dualReturn _ _).mpr
      (by rw [Nat.sub_add_cancel late]; exact a)))).elim
  · exact b
  · exact (outside (loss n c)).elim

theorem fakePresets : ∀ M>0, oneLight (origin fake 47) M := by
  intro M pos
  have old := nativeProjects _ allowed M pos
  let y := origin fake 47
  have pass (r : ℕ) (source : r=0 ∨ r=2) (w : port M (beacon.val M+r)) :
      port M (y.val M+beacon.val M+r) := by
    have view (p : ℕ) (hp : Nat.Prime p) (away : p≠7) (k : ℕ) (d : p^k ∣ M) :
        y.val M+beacon.val M+r ≡ beacon.val M+r [MOD p^k] := by
      have zero := reduceRow y (pow_pos hp.pos _) pos d
      have prime : ¬7 ∣ p := fun h => away (((Nat.dvd_prime hp).mp h).resolve_left (by decide)).symm
      dsimp only [y] at zero
      rw [fakeRegistered,offPrime _ _ _ _ _ (pow_pos hp.pos _) (fun f => prime
         ((by decide : Nat.Prime 7).dvd_of_dvd_pow f)),ofNat_val _ _ (pow_pos hp.pos _),
         Nat.zero_mod] at zero
      simpa only [y,fakeRegistered,Nat.zero_add] using (zero.add_right (beacon.val M)).add_right r
    refine ⟨fun tag lit => ?_,?_⟩
    · have digit := view 2 Nat.prime_two (by decide) 1 (by simpa using tag)
      rw [pow_one] at digit
      exact w.1 tag ((digit.dvd_iff (dvd_refl _)).mp lit)
    intro p k hp sub
    by_cases id : p=7
    · subst p
      have d := (dvd_pow_self 7 (by omega : k+1≠0)).trans sub
      have row := (reduceRow y hp.pos pos d).add (reduceRow beacon hp.pos pos d)
      have u : y.val 7=4 := by
        dsimp only [y]
        rw [fakeRegistered];exact atPrime 7 (by decide) (ofNat 0) (ofNat 4) 1
      have e : beacon.val 7=5 := by
        have h := address 7 (by decide) (by decide) 1
        rw [pow_one] at h
        exact (Nat.mod_eq_of_lt (beacon.lt 7 (by decide))).symm.trans h
      rw [u,e] at row
      exact Or.inl (fun hit => (by omega : ¬7∣4+5+r)
        (((row.add_right r).dvd_iff (dvd_refl _)).mp hit))
    exact (flankChange (view p hp id _ sub)).mpr (w.2 _ _ hp sub)
  unfold oneLight
  exact ⟨by simpa only [Nat.add_zero] using pass 0 (Or.inl rfl) (by simpa only [Nat.add_zero] using old.1),pass 2 (Or.inr rfl) old.2⟩

theorem fakeRejected :
    D fake=1 ∧ (∀ M>0, oneLight (origin fake 47) M) ∧
    (∀ M>0, 49∣M → ¬shiftedLight (origin fake 47) M) ∧
    trace fake 47=0 ∧ trace fake 49=0 ∧ ¬Nat.Prime (47+2) := by
  have lower : fake.val 47=0 := by
    rw [fake,offPrime _ _ _ _ _ (by decide) (by decide),ofNat_val _ _ (by decide)]
  have seven : fake.val 7=2 := atPrime 7 (by decide) (ofNat 47) (ofNat 51) 1
  have kill : ¬7∣(origin fake 47).val 7 := by
    have mark := moved fake 47 7 (by decide)
    rw [seven] at mark
    change _ %7=2%7 at mark
    omega
  refine ⟨(rightSign _).mpr ⟨fakePass,47,by decide,Or.inl (by rw [lower];exact dvd_zero _)⟩,
    fakePresets,?_,blankAtSeven fake 47 (by decide) (by rw [seven];decide) (by rw [seven];decide),
    blankAtSeven fake 49 (by decide) (by rw [seven];decide) (by rw [seven];decide),by decide⟩
  intro M pos div lit
  have paid := firstPaid pos (by decide : Nat.Prime 7) (by decide) div lit
  have cut : 7 ∣ M := dvd_trans (by decide : 7∣49) div
  apply kill
  rw [←(origin fake 47).reduce _ _ (by decide) pos cut,Nat.mod_eq_zero_of_dvd paid]
  exact dvd_zero _

/-- The upper self can supply a prime label if its registration fires. -/
theorem freshTerminal (B : ℕ) (pos : 0<B) :
    (∃ x, compatiblePair x ∧ ∃ p>B+2, Nat.Prime p ∧ trace x p ≠0) ↔
      ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  constructor
  · rintro ⟨x,ok,p,big,_,self⟩
    exact (nonzeroCut _ pos).mp ⟨x,ok,p,big,self⟩
  · rintro ⟨n,late,native⟩
    have yes := ((rightSign _).mp ((naturalName n (by omega)).mpr native)).1
    have start : trace (ofNat n) n = 1 :=
      (positive _ _).mpr ((exactHistory _ _).mpr ⟨rfl,fun _ _ _ _ => rfl⟩)
    exact ⟨ofNat n,yes,n+2,by omega,native.2,by rw [(dualReturn _ _).mp start];decide⟩


end
end Core.EchoControls
