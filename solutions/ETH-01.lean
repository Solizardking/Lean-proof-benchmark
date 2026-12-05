/-
  ETH-01 (T1, Ethereum) — ERC-20 transferFrom: conservation + allowance decrement.
  Models: a two-account slice of an ERC-20 ledger plus the spender's
  allowance over the sender. `transferFrom` moves `amt` only when both the
  balance and the allowance cover it, and decrements the allowance by
  exactly `amt` (the pre-`type(uint256).max` infinite-approval pattern is
  out of scope — see tasks.json "simplification").
  Properties: (1) total supply across the two accounts is conserved;
  (2) on a successful transfer the allowance drops by exactly `amt`.
  REFERENCE SOLUTION — zero sorry, axiom audit clean.
-/

structure Erc20 where
  fromBal : Nat
  toBal : Nat
  allowance : Nat  -- spender's allowance over `fromBal`
deriving DecidableEq, Repr

def transferFrom (t : Erc20) (amt : Nat) : Erc20 :=
  if amt ≤ t.allowance ∧ amt ≤ t.fromBal
    then ⟨t.fromBal - amt, t.toBal + amt, t.allowance - amt⟩
    else t

theorem transferFrom_conserves_total (t : Erc20) (amt : Nat) :
    (transferFrom t amt).fromBal + (transferFrom t amt).toBal
      = t.fromBal + t.toBal := by
  by_cases h : amt ≤ t.allowance ∧ amt ≤ t.fromBal <;> simp [transferFrom, h] <;> omega

theorem transferFrom_allowance_exact (t : Erc20) (amt : Nat)
    (h1 : amt ≤ t.allowance) (h2 : amt ≤ t.fromBal) :
    (transferFrom t amt).allowance + amt = t.allowance := by
  simp [transferFrom, h1, h2]
