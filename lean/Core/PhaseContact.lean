import Core.AngularFocus
import Core.ForwardPhase
import Mathlib.Order.Filter.Ultrafilter.Basic
import Mathlib.Order.Filter.Finite

/-!
# One joint phase in the closure of completed launches

A physical certificate need only exist once per observation request.
It can be probed at many towers. A finite visit is pinned at its own
marked conductor. A contact of the measured set avoiding every lower
mark therefore requires arbitrarily late physical launches. Conversely
arbitrarily late launches have a common adherent phase avoiding both
marks. Existence of such a contact is open.
-/

namespace Core.PhaseContact

open Filter Core.ForwardPhase Core.OffsetJet Core.AngularFocus Core.PhaseJet
open Core.RootRing Core.OrbitTone

noncomputable section

/-- A single lower label emitted by a packet, after reattaching its
ordinary launch origin. There is no primality condition in this port. -/
def recorded (n : ℕ) : Prop :=
  ∃ d j : ℕ, 2 ≤ d ∧ focus j (packet d) ≠ 0 ∧
    (∀ i > j, focus i (packet d) = 0) ∧ n = 2 ^ d + j

theorem certified {n : ℕ} (h : recorded n) :
    Nat.Prime n ∧ Nat.Prime (n + 2) := by
  obtain ⟨d,j,start,live,last,rfl⟩ := h
  have width : 4 ≤ 2 ^ d := Nat.pow_le_pow_right (by decide : 0 < 2) start
  have eq : 2 ^ d + 2 ^ (d + 1) = 3 * 2 ^ d := by rw [pow_succ]; ring
  have past : (3 * 2 ^ d).sqrt < 2 ^ d := Nat.sqrt_lt.mpr
    (Nat.mul_lt_mul_of_pos_right (by omega) (by positivity))
  have two : 2 ≤ (3 * 2 ^ d).sqrt := Nat.le_sqrt.mpr (by omega)
  exact (physical past two (Nat.succ_pos d) (by rw [eq]) live last).2.2

theorem cofinal :
    (∀ B : ℕ, ∃ n : ℕ, B < n ∧ recorded n) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  constructor
  · intro h B
    obtain ⟨n, late, witness⟩ := h B
    exact ⟨n, late, certified witness⟩
  · intro h B
    obtain ⟨d,j,late,high,hit⟩ := one_later_packet.mpr h (B + 2)
    obtain ⟨m,_,live,last⟩ := (extract (packet d) 1).mp ⟨j,high,hit⟩
    have : d < 2 ^ d := Nat.lt_pow_self (by decide)
    exact ⟨2 ^ d + m, by omega, d,m,by omega, live, last,rfl⟩

/-- Contact asks for the entire queried finite diagram at once.
There is no lower bound on the source time and no assertion that
this inverse-limit point is itself a time. -/
def touches (A : ℕ → Prop) (x : Branch) : Prop :=
  ∀ M : ℕ, 0 < M → ∃ n, A n ∧ n % M = x.val M

def free (x : Branch) : Prop := ∀ p : ℕ, p.Prime → x.val p ≠ 0

def freePair (x : Branch) : Prop :=
  ∀ p : ℕ, p.Prime → ¬ p ∣ x.val p ∧ ¬ p ∣ x.val p + 2

/-- Even the lower row suffices for escape. Ask at the factorial
conductor. Any reading at or below the cutoff would have its own
prime as a marked coordinate. -/
theorem escape {A : ℕ → Prop} (support : ∀ n, A n → Nat.Prime n)
    {x : Branch} (common : touches A x) (clean : free x) (B : ℕ) :
    ∃ n, B < n ∧ A n := by
  obtain ⟨n, witness, eq⟩ := common B.factorial (Nat.factorial_pos B)
  have prime := support n witness
  refine ⟨n, ?_, witness⟩
  by_contra! small
  have divides := Nat.dvd_factorial prime.pos small
  have reduced := x.reduce n _ prime.pos (Nat.factorial_pos B) divides
  rw [← eq, Nat.mod_mod_of_dvd _ divides, Nat.mod_self] at reduced
  exact clean n prime reduced.symm

/-- A single filter is used for all angles, including composite clocks.
Thus the argument preserves correlations across primes. -/
theorem adhere {A : ℕ → Prop} (support : ∀ n, A n → Nat.Prime n ∧ Nat.Prime (n + 2))
    (unbounded : ∀ B : ℕ, ∃ n, B < n ∧ A n) :
    ∃ x : Branch, touches A x ∧ freePair x := by
  classical
  choose u late hit using unbounded
  let f : Ultrafilter ℕ := Ultrafilter.of atTop
  have atHeight (B : ℕ) : ∀ᶠ i in f, B < u i := by
    exact ((eventually_ge_atTop B).filter_mono (Ultrafilter.of_le atTop)).mono
      (fun i hi ↦ hi.trans_lt (late i))
  have cell (n : ℕ) : ∃ a : ℕ, ∀ᶠ i in f, 0 < n → u i % n = a := by
    by_cases hn : 0 < n
    · have someCell : ∀ᶠ i in f, ∃ a ∈ Set.Iio n, u i % n = a :=
        Eventually.of_forall (fun i ↦ ⟨u i % n, Nat.mod_lt _ hn, rfl⟩)
      obtain ⟨a, _, stable⟩ :=
        (Ultrafilter.eventually_exists_mem_iff (Set.finite_Iio n)).mp someCell
      exact ⟨a,stable.mono fun _ h _ ↦ h⟩
    · exact ⟨0, Eventually.of_forall fun _ h ↦ (hn h).elim⟩
  choose a stable using cell
  let x : Branch := {
    val := fun M ↦ if M = 0 then 0 else a M
    zero := rfl
    lt := by
      intro M pos
      obtain ⟨i, hi⟩ := ((stable M).mono (fun _ h ↦ h pos)).exists
      rw [if_neg pos.ne', ← hi]
      exact Nat.mod_lt _ pos
    reduce := by
      intro n N hn hN div
      obtain ⟨i,lo,hi⟩ := ((stable n).and (stable N)).exists
      rw [if_neg hn.ne', if_neg hN.ne', ← hi hN, ← lo hn, Nat.mod_mod_of_dvd _ div] }
  refine ⟨x, ?_, ?_⟩
  · intro M pos
    obtain ⟨i,hi⟩ := ((stable M).mono (fun _ h ↦ h pos)).exists
    exact ⟨u i, hit i, by simpa [x,pos.ne'] using hi⟩
  · intro p hp
    obtain ⟨i,hi,big⟩ := ((stable p).and (atHeight p)).exists
    obtain ⟨left,right⟩ := support _ (hit i)
    have link : u i ≡ x.val p [MOD p] := by
      show u i % p = x.val p % p
      rw [Nat.mod_eq_of_lt (x.lt p hp.pos)]
      simpa [x,hp.ne_zero] using hi hp.pos
    exact ⟨fun div ↦ Nat.not_prime_of_dvd_of_lt ((link.dvd_iff dvd_rfl).mpr div) hp.one_lt big left,
      fun div ↦ Nat.not_prime_of_dvd_of_lt (((link.add_right 2).dvd_iff dvd_rfl).mpr div)
        hp.one_lt (by omega) right⟩

theorem one_contact :
    (∃ x, touches recorded x ∧ free x) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  rw [← cofinal]
  constructor
  · rintro ⟨x, joint, openArm⟩
    exact escape (fun _ h ↦ (certified h).1) joint openArm
  · intro late
    obtain ⟨x, joint, ok⟩ := adhere (fun _ ↦ certified) late
    exact ⟨x, joint, fun p hp eq ↦ (ok p hp).1 (by rw [eq]; exact dvd_zero p)⟩

/-- A unit pair cannot be a natural angle. In particular the upper
row rules out the small exceptional lower label 1. -/
theorem outside_time {x : Branch} (ok : freePair x) (m : ℕ) :
    ∃ M : ℕ, 0 < M ∧ m % M ≠ x.val M := by
  obtain ⟨p,hp,div⟩ := Nat.exists_prime_and_dvd (show m + 2 ≠ 1 by omega)
  refine ⟨p,hp.pos,fun same ↦ (ok p hp).2 ?_⟩
  have congr : m ≡ x.val p [MOD p] := by
    show m % p = x.val p % p
    rw [Nat.mod_eq_of_lt (x.lt p hp.pos)]
    exact same
  exact ((congr.add_right 2).dvd_iff dvd_rfl).mp div

/-- A point of contact which lies outside ordinary time already
forces unbounded labels. One modulus can expose any finite deception. -/
theorem leave_finite {A : ℕ → Prop} {x : Branch} (joint : touches A x)
    (other : ∀ m : ℕ, ∃ M : ℕ, 0 < M ∧ m % M ≠ x.val M) (B : ℕ) :
    ∃ n : ℕ, B < n ∧ A n := by
  choose clock pos no using other
  let M := ∏ m ∈ Finset.range (B + 1), clock m
  have large : 0 < M := Finset.prod_pos (fun i _ ↦ pos i)
  obtain ⟨n,active,seen⟩ := joint M large
  refine ⟨n, ?_, active⟩
  by_contra! small
  have divides : clock n ∣ M :=
    Finset.dvd_prod_of_mem clock (Finset.mem_range.mpr (by omega))
  have lower := x.reduce (clock n) M (pos n) large divides
  rw [← seen, Nat.mod_mod_of_dvd _ divides] at lower
  exact no n lower

/-- The contact criterion can be stated without any local mark,
without an ordinary prime predicate, and without a time cutoff. -/
theorem one_new_phase :
    (∃ x : Branch, touches recorded x ∧
      ∀ m : ℕ, ∃ M : ℕ, 0 < M ∧ m % M ≠ x.val M) ↔
      ∀ B : ℕ, ∃ n : ℕ, B < n ∧ Nat.Prime n ∧ Nat.Prime (n + 2) := by
  rw [← cofinal]
  constructor
  · rintro ⟨x,close,off⟩
    exact leave_finite close off
  · intro late
    obtain ⟨x,close,clean⟩ := adhere (fun _ ↦ certified) late
    exact ⟨x,close,outside_time clean⟩

end
end Core.PhaseContact
