import Core.TurnControls

/-!
# Nonphysical lifts even in the presence of a signed demand

No limit of signs in a cylinder is used to define the sign.
This refines the ordinary splice by paying a new odd self *and*
keeping an independent noninteger obstruction at a second component.
-/
namespace Core.ChargedShadow

open Core.ForwardPhase Core.Midpoint Core.NativeTurn Core.NativeClock
open Core.AngularRake Core.AngularLimits Core.DualOffset Core.PrimePowerSubdivision
open Core.FullDifference Core.SignedCylinder Core.MixedClock Core.WholeSource
open Core.HistoryControl Core.SingleScar Core.PhaseLock Core.EvenSelf
open Core.SingleSweep Core.PulseLoss Core.PrimeShadow Core.LaunchCollection
open Core.FixedContact Core.SignedPacket Core.AngularLift Core.CommonCrossing
open Core.TurnControls Core.Midpoint
open scoped Classical
noncomputable section

/-- Preserve the same actual self tag as well as the entire tape on
every prescribed prime family, through all depths and common turns. -/
theorem nonphysicalCopy (x : Branch) (dx : D x=1) (H : ℕ) (ph : 0<H) :
    ∃ z, D z=1 ∧ (∀ B, forwardReading z B=0) ∧
      (∀ k M, 0<M → M∣H^k → agree x z M) ∧
      (∀ k M, 0<M → M∣H^k → ∀ t,
        (advance (reverse (advance x t)) 2).val M =
        (advance (reverse (advance z t)) 2).val M) := by
  obtain ⟨hx,p,hp,paid⟩ := (rightSign x).mp dx
  obtain ⟨z,hz,gone,same⟩ := shadow x hx (H*p) (Nat.mul_pos ph hp.pos)
  have seen : x.val p = z.val p := (same 1 p hp.pos
    (by rw [pow_one]; exact dvd_mul_left _ _)).1
  rw [seen] at paid
  have keep (k M : ℕ) (pos : 0<M) (cut : M∣H^k) : agree x z M :=
    same k M pos (cut.trans (pow_dvd_pow_of_dvd (dvd_mul_right _ _) _))
  refine ⟨z,(rightSign _).mpr ⟨hz,p,hp,paid⟩,gone,keep,?_⟩
  intro k M pos cut t
  have row := (keep k M pos cut).1
  simp only [advance,reverse,row]

theorem falseSignImage (M n : ℕ) (pm : 0<M) :
    gate M n ↔ ∃ y, y.val M=n%M ∧ D y=1 ∧ (∀ B, forwardReading y B=0) ∧
       ∀ N, 0<N → N∣M → agree (ofNat n) y N := by
  constructor
  · intro h
    obtain ⟨x,obs,hx⟩ := (positiveImage M n pm).mpr h
    obtain ⟨y,dy,dark,keep,_⟩ := nonphysicalCopy x hx M pm
    have fix := (keep 1 M pm (by rw [pow_one])).1
    refine ⟨y,fix.symm.trans obs,dy,dark,?_⟩
    intro N pos sub
    apply exactTape
    rw [←y.reduce N M pos pm sub,←fix,obs,Nat.mod_mod_of_dvd _ sub,ofNat_val _ _ pos]
  · rintro ⟨y,row,hy,_⟩
    exact (positiveImage M n pm).mp ⟨y,row,hy⟩

/-- An exact bounded contact criterion stated purely in subdivision rows.
Only the sign is read. The label can change when the cutoff changes. -/
def returned (B : ℕ) : Prop :=
  ∃ n>B, ∀ D>0, ∃ M>0, D ∣ M ∧ M>n ∧ canSee M n 1

theorem reading (n : ℕ) :
    (∀ D>0, ∃ M>0, D ∣ M ∧ M>n ∧ canSee M n 1) ↔
      compatiblePair (ofNat n) := by
  constructor
  · intro law p k hp
    let Q := p^(k+1)
    have pq : 0<Q := pow_pos hp.pos _
    obtain ⟨M,pos,sub,_,yes⟩ := law Q pq
    have h := gateDescend Q M n n sub (Nat.ModEq.refl _) ((positiveImage _ _ pos).mp yes)
    have good := gateDescend Q Q n ((ofNat n).val Q) (dvd_refl _) (by
      rw [ofNat_val _ _ pq]; exact (Nat.mod_modEq _ _).symm) h
    exact ⟨good.1.2 _ _ hp (dvd_refl _),good.2.2 _ _ hp (dvd_refl _)⟩
  · intro h D pm
    let M := D*(n+1)
    have pos := Nat.mul_pos pm (Nat.succ_pos n)
    exact ⟨M,pos,dvd_mul_right _ _,(Nat.lt_succ_self n).trans_le
      (Nat.le_mul_of_pos_left _ pm), (positiveImage _ _ pos).mpr
      ((exactImage _ _ pos).mpr ⟨ofNat n,h,ofNat_val n M pos⟩)⟩

theorem returnTransfer (B : ℕ) (pos : 0<B) :
    returned B ↔ ∃ n>B, Nat.Prime n ∧ Nat.Prime (n+2) := by
  unfold returned
  refine exists_congr fun n => and_congr_right fun late => ?_
  rw [reading,←and_iff_left (a := compatiblePair (ofNat n)) (onePositiveSelf _ n (ofNat_val n)),←rightSign,
    naturalName _ (by omega)]

/-- At a finite request the charge and sign and the old rows of even
an ordinary survivor can always be retained by a fixed forward-dark lift. -/
theorem noFiniteSeal (B : ℕ) (rule : Branch → Prop)
    (tested : ∀ x, D x=1 → rule x → ∃ H>0, ∀ y, D y=1 →
        (∀ k M, 0<M → M ∣ H^k → agree x y M) → rule y)
    (pays : ∀ x, D x=1 → rule x → forwardReading x B=1) :
    ∀ x, D x=1 → ¬ rule x := by
  intro x sign hit
  obtain ⟨H,pos,transfer⟩ := tested x sign hit
  obtain ⟨z,dz,dead,keep,_⟩ := nonphysicalCopy x sign H pos
  exact zero_ne_one ((dead B).symm.trans (pays z dz (transfer z dz keep)))


/-- The quotient is the physical time lost when only the row is reported.
It is not reset between subdivision and either shared reading. -/
def carry (x : Branch) (t M : ℕ) := (x.val M + t)/M

theorem withCarry (x : Branch) (t M : ℕ) (pm : 0<M) :
    (advance x t).val M + M*carry x t M = x.val M+t := by
  simp only [advance,if_neg pm.ne',carry,Nat.mod_add_div]

theorem internalCarry (x : Branch) (t M : ℕ) (pm : 0<M) :
    carry x (t+2) M = carry x t M + carry (advance x t) 2 M := by
  have a := withCarry x t M pm
  have b := withCarry (advance x t) 2 M pm
  have z := withCarry x (t+2) M pm
  have same : advance (advance x t) 2 = advance x (t+2) := by
    apply byRows
    intro L pos
    simp only [advance,if_neg pos.ne',Nat.mod_add_mod,Nat.add_assoc]
  rw [same] at b
  exact Nat.eq_of_mul_eq_mul_left pm (by rw [mul_add];omega)

/-- Common refinement preserves the quotient digit, including wraps of +2.
A distinct digit on one arm would violate this integer equation. -/
theorem subdivision (x : Branch) (t M N : ℕ) (pm : 0<M) (pn : 0<N) (d : M∣N) :
    (advance x t).val N / M + (N/M) * carry x t N
       = x.val N / M + carry x t M := by
  have a := Nat.mod_add_div (x.val N) M
  have b := Nat.mod_add_div ((advance x t).val N) M
  rw [x.reduce _ _ pm pn d] at a
  rw [(advance x t).reduce _ _ pm pn d] at b
  have h := withCarry x t N pn
  have g := withCarry x t M pm
  apply Nat.eq_of_mul_eq_mul_left pm
  rw [mul_add,mul_add,←mul_assoc,Nat.mul_div_cancel' d]
  omega

/-- The backward subtraction sees exactly the same registered motion. -/
theorem reflectedCarry (x : Branch) (t M : ℕ) (pm : 0<M) :
    (reverse (advance x t)).val M+t =
      (reverse x).val M+M*carry (reverse (advance x t)) t M := by
  have h := withCarry (reverse (advance x t)) t M pm
  rw [undoTurn] at h
  exact h.symm

/-- A dark alias at any finite stage can be chosen at the original
address without changing any requested old reading. -/
theorem fixedAlias (H : ℕ) (ph : 0<H) :
    ∃ x, D x=1 ∧ (∀ k M, 0<M → M∣H^k → agree (ofNat 11) x M) ∧
      (∀ B, forwardReading x B=0) ∧ (∀ B, reversedReading x B=1) := by
  obtain ⟨x,hx,dark,keep,_⟩ := nonphysicalCopy _ ordinaryEleven.1 H ph
  exact ⟨x,hx,keep,dark,fun B => (bothOrders x B).2.2⟩

end
end Core.ChargedShadow
