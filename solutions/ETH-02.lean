/-
  ETH-02 (T1, Ethereum) — Ownable access control.
  Models: an OpenZeppelin-Ownable-style contract whose `setValue` setter is
  guarded by `onlyOwner`.
  Property: a caller who is not the owner can never change the state.
  REFERENCE SOLUTION — zero sorry, axiom audit clean (no axioms at all).
-/

structure Owned where
  owner : Nat  -- addresses as ids
  value : Nat
deriving DecidableEq, Repr

def setValue (o : Owned) (caller newVal : Nat) : Owned :=
  if caller = o.owner then ⟨o.owner, newVal⟩ else o

theorem setValue_nonowner_noop (o : Owned) (caller newVal : Nat)
    (h : caller ≠ o.owner) :
    setValue o caller newVal = o := by
  unfold setValue
  rw [if_neg h]
