/-
  SOL-06 (T3, Solana) — Soltoshi-style authority rotation.
  Models: a vault whose permanent address is a PDA, while the acting
  authority is replaceable state. Every action carries the epoch it was
  authorized in; `rotate` (authorized by the current authority) installs a
  fresh authority AND a fresh PQ (WOTS+-style) commitment, and bumps the
  epoch. An action is applied only if it is signed by the CURRENT authority
  in the CURRENT epoch and bound to the CURRENT commitment.
  Property: after a rotation, an action authorized by the OLD authority
  (old epoch / old commitment) can never mutate the vault.
  REFERENCE SOLUTION — zero sorry, axiom audit clean. (The disjunction is
  the honest form of the claim: post-rotation, an action either no-ops or
  it is a ticket of the NEW authority bound to the NEW commitment.)
-/

structure RotVault where
  authority : Nat    -- current Ed25519 authority (id stands in for pubkey)
  commitment : Nat   -- current PQ recovery commitment (hash stand-in)
  epoch : Nat
  balance : Nat
deriving DecidableEq, Repr

/-- An action ticket: who signed, in which epoch, bound to which commitment, doing what. -/
structure Ticket where
  signer : Nat
  epoch : Nat
  commitment : Nat
  amount : Nat
deriving DecidableEq, Repr

def act (v : RotVault) (t : Ticket) : RotVault :=
  if t.signer = v.authority ∧ t.epoch = v.epoch ∧ t.commitment = v.commitment
      ∧ t.amount ≤ v.balance
    then ⟨v.authority, v.commitment, v.epoch, v.balance - t.amount⟩
    else v

/-- Rotate: current authority installs `newAuth` + fresh `newCommitment`, epoch +1. -/
def rotate (v : RotVault) (signer newAuth newCommitment : Nat) : RotVault :=
  if signer = v.authority
    then ⟨newAuth, newCommitment, v.epoch + 1, v.balance⟩
    else v

theorem old_authority_cannot_act_after_rotation
    (v : RotVault) (newAuth newCommitment : Nat) (t : Ticket)
    (hnew : newCommitment ≠ v.commitment) :
    act (rotate v v.authority newAuth newCommitment) t
      = rotate v v.authority newAuth newCommitment
    ∨ t.signer = newAuth ∧ t.commitment = newCommitment := by
  have hrot : rotate v v.authority newAuth newCommitment
      = ⟨newAuth, newCommitment, v.epoch + 1, v.balance⟩ := by
    simp [rotate]
  rw [hrot]
  unfold act
  by_cases hc : t.signer = newAuth ∧ t.epoch = v.epoch + 1
      ∧ t.commitment = newCommitment ∧ t.amount ≤ v.balance
  · right
    exact ⟨hc.1, hc.2.2.1⟩
  · left
    rw [if_neg hc]
