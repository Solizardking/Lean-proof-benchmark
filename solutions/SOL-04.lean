/-
  SOL-04 (T2, Solana) — Escrow release is exactly-once.
  Models: a two-party escrow program account with a state field. `release`
  pays the escrowed amount to the buyer only from the `funded` state and
  moves the account to `released`; from any other state it pays nothing.
  Property: releasing twice pays the amount at most once — the second
  release always pays 0.
  REFERENCE SOLUTION — zero sorry, axiom audit clean.
-/

inductive EscrowState where
  | funded
  | released
  | refunded
deriving DecidableEq, Repr

structure Escrow where
  state : EscrowState
  amount : Nat
deriving DecidableEq, Repr

def release (e : Escrow) : Escrow × Nat :=
  match e.state with
  | .funded => (⟨.released, e.amount⟩, e.amount)
  | _ => (e, 0)

theorem release_twice_second_pays_zero (e : Escrow) :
    (release (release e).1).2 = 0 := by
  rcases e with ⟨s, a⟩
  cases s <;> rfl
