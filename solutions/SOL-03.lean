/-
  SOL-03 (T2, Solana) — Vault deposit → withdraw accounting (dark-protocol shape).
  Models: a note-pool style vault with 1:1 share accounting (the model fixes
  the exchange rate at 1 share = 1 unit; proportional pricing is out of scope
  for this task — see tasks.json "simplification").
  Property: depositing `amt` and then withdrawing all shares it minted returns
  the pool to exactly its original totals and pays out exactly `amt`.
  REFERENCE SOLUTION — zero sorry, axiom audit clean.
-/

structure Pool where
  totalAssets : Nat
  totalShares : Nat
deriving DecidableEq, Repr

/-- Deposit `amt`, minting `amt` shares (1:1 model). Returns pool and shares minted. -/
def deposit (p : Pool) (amt : Nat) : Pool × Nat :=
  (⟨p.totalAssets + amt, p.totalShares + amt⟩, amt)

/-- Withdraw `shares`, paying out `shares` units (1:1 model), if the pool covers it. -/
def withdrawShares (p : Pool) (shares : Nat) : Pool × Nat :=
  if shares ≤ p.totalShares ∧ shares ≤ p.totalAssets
    then (⟨p.totalAssets - shares, p.totalShares - shares⟩, shares)
    else (p, 0)

theorem deposit_withdraw_roundtrip (p : Pool) (amt : Nat) :
    let (p1, shares) := deposit p amt
    let (p2, out) := withdrawShares p1 shares
    p2 = p ∧ out = amt := by
  rcases p with ⟨a, s⟩
  simp [deposit, withdrawShares]
