/-
  SOL-01 (T1, Solana) — SPL-token-style transfer: balance conservation.
  Models: a two-account slice of an SPL Token ledger. `transfer` moves `amt`
  from Alice to Bob when Alice's balance covers it, and is a no-op otherwise
  (the on-chain program would return an error; the model keeps the state).
  Property: a transfer never creates or destroys tokens.
  REFERENCE SOLUTION — zero sorry, axiom audit clean.
-/

structure Ledger where
  alice : Nat
  bob : Nat
deriving DecidableEq, Repr

def transfer (l : Ledger) (amt : Nat) : Ledger :=
  if amt ≤ l.alice then ⟨l.alice - amt, l.bob + amt⟩ else l

theorem transfer_conserves_total (l : Ledger) (amt : Nat) :
    (transfer l amt).alice + (transfer l amt).bob = l.alice + l.bob := by
  by_cases h : amt ≤ l.alice <;> simp [transfer, h] <;> omega
