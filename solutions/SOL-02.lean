/-
  SOL-02 (T1, Solana) — PDA / authority-gated instruction.
  Models: a vault account whose `withdraw` instruction checks the signer
  against the stored authority (the Anchor `has_one = authority` pattern).
  Property: an unauthorized signer can never change the vault.
  REFERENCE SOLUTION — zero sorry, axiom audit clean.
-/

structure Vault where
  authority : Nat  -- account ids stand in for pubkeys
  balance : Nat
deriving DecidableEq, Repr

def withdraw (v : Vault) (signer amt : Nat) : Vault :=
  if signer = v.authority ∧ amt ≤ v.balance then ⟨v.authority, v.balance - amt⟩ else v

theorem withdraw_unauthorized_noop (v : Vault) (signer amt : Nat)
    (h : signer ≠ v.authority) :
    withdraw v signer amt = v := by
  unfold withdraw
  rw [if_neg (by simp [h])]
