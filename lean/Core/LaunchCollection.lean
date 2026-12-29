import Core.MovingName

/-!
# A fixed false registration that pays any finite list of positive observations

Each phase in the finite collection is a full compatible address, chosen
before the experiment. All its conductor projections and all upper turns
are included. Ordinary lower and upper names are coupled on one source.
-/
namespace Core.LaunchCollection

open Core.ForwardPhase Core.NativeClock Core.PrimePowerSubdivision Core.DualOffset
open Core.MixedClock Core.WordPeriod Core.SourceTime Core.PulseLoss Core.SingleScar
open Core.OutputTrace Core.SingleSweep Core.WholeSource Core.UnaryRotor Core.SilentTrace
open Core.InitialContact Core.JointPeriod Core.FixedContact Core.HistoryControl Core.AngularLimits
open Core.ContactEcho Core.SilentOrder Core.EvenSelf Core.JointAlias
open Finset
open scoped Classical
noncomputable section

def safe (S : Finset Branch) (p d : ℕ) : Prop :=
  ∀ z∈S, ¬p ∣ d+z.val p ∧ ¬p ∣ d+z.val p+2

/-- One local input, before any precision or test is chosen. -/
theorem avoid (S : Finset Branch) (p : ℕ) (hp : Nat.Prime p) (room : S.card+S.card<p) :
    ∃ d, safe S p d := by
  let A := S.image (fun z => z.val p)
  let B := S.image (fun z => (z.val p+2)%p)
  have free : ∃ a<p, a ∉ A ∪ B := by
    by_contra! all
    have sub : range p ⊆ A ∪ B := fun i hi => all i (mem_range.mp hi)
    have size := (card_le_card sub).trans ((card_union_le _ _).trans
      (Nat.add_le_add (card_image_le (s:=S)) (card_image_le (s:=S))))
    rw [card_range] at size
    omega
  obtain ⟨a,short,free⟩ := free
  have avoidRow (v : ℕ) (tag : v%p ∈ A ∪ B) : ¬p ∣ p-a+v := by
    intro d
    have back : p-a+v ≡ p-a+a [MOD p] :=
      (Nat.modEq_zero_iff_dvd.mpr d).trans (Nat.modEq_zero_iff_dvd.mpr
        (by rw [Nat.sub_add_cancel short.le])).symm
    have h := Nat.ModEq.add_left_cancel' (p-a) back
    unfold Nat.ModEq at h
    rw [Nat.mod_eq_of_lt short] at h
    exact free (h ▸ tag)
  refine ⟨p-a,fun z inS => ⟨avoidRow _ ?_,?_⟩⟩
  · rw [Nat.mod_eq_of_lt (z.lt _ hp.pos)]
    exact mem_union_left _ (mem_image_of_mem _ inS)
  rw [Nat.add_assoc]
  exact avoidRow _ (mem_union_right _ (mem_image_of_mem _ inS))

def delta (S : Finset Branch) (p : ℕ) : ℕ :=
  if h : ∃ d, safe S p d then h.choose else 0

def source (S : Finset Branch) (n : ℕ) :=
  assemble (fun p => ofNat (if p ∣ n+2 then delta S p else 0))

theorem safer (S : Finset Branch) (p : ℕ) (hp : Nat.Prime p) (room : S.card+S.card<p) :
    safe S p (delta S p) := by
  have ex := avoid S p hp room
  rw [delta,dif_pos ex]
  exact ex.choose_spec

theorem valueAt (S : Finset Branch) (n p : ℕ) (hp : Nat.Prime p) (k : ℕ) :
    (source S n).val (p^k) =
      (if p∣n+2 then delta S p else 0) % (p^k) := by
  rw [source,installed _ _ hp _,ofNat_val _ _ (pow_pos hp.pos _)]

theorem intact (S : Finset Branch) (n p : ℕ) (hp : Nat.Prime p)
    (miss : ¬p∣n+2) : clean (source S n) p := by
  intro k
  rw [valueAt _ _ _ hp _,if_neg miss,Nat.zero_mod]

def spare (S : Finset Branch) (n : ℕ) : Prop :=
  ∀ p, Nat.Prime p → p ∣ n+2 → S.card+S.card < p

theorem effect (S : Finset Branch) (n : ℕ) (clear : spare S n)
    (z : Branch) (inside : z∈S) (M : ℕ) (pm : 0<M) (p : ℕ) (hp : Nat.Prime p)
    (sub : p ∣ M) (charged : p ∣ n+2) :
    ¬p ∣ (source S n).val M+z.val M ∧ ¬p ∣ (source S n).val M+z.val M+2 := by
  have row := (reduceRow (source S n) hp.pos pm sub).add (reduceRow z hp.pos pm sub)
  have digit := valueAt S n p hp 1
  rw [pow_one,if_pos charged] at digit
  rw [digit] at row
  have tag := row.trans ((Nat.mod_modEq _ _).add_right _)
  have ok := safer S p hp (clear _ hp charged) z inside
  exact ⟨mt (tag.dvd_iff (dvd_refl _)).mp ok.1,
    mt ((tag.add_right 2).dvd_iff (dvd_refl _)).mp ok.2⟩

end
end Core.LaunchCollection
