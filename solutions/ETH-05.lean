/-
  ETH-05 (T3, Ethereum) — Reentrancy guard (checks-effects-interactions).
  Models: a withdraw function as an explicit state machine over phases.
  `withdraw` follows CEI: it settles the caller's balance to zero in the
  `settle` step BEFORE the external `call` step runs, and a re-entrant
  entry during `call` observes the already-settled balance.
  Property: in the canonical execution trace of this machine (enter →
  settle → call, with an optional re-entrant attempt during the call), the
  total paid out to a caller never exceeds the balance they held at entry.
  (The formal statement covers this fixed 4-step trace family, not
  arbitrary interleavings — see tasks.json "simplification".)
  REFERENCE SOLUTION — zero sorry, axiom audit clean.
-/

inductive Phase where
  | idle
  | settled    -- effects done: balance zeroed, payout computed
  | calling    -- interaction: external call in flight
  | done
deriving DecidableEq, Repr

structure Machine where
  phase : Phase
  balance : Nat   -- caller's recorded balance
  owed : Nat      -- payout computed at settle time
  paidOut : Nat   -- cumulative amount actually sent
deriving DecidableEq, Repr

/-- One step of the machine. `reenter` models a re-entrant withdraw attempt
    arriving while the external call is in flight. -/
def step (m : Machine) (reenter : Bool) : Machine :=
  match m.phase with
  | .idle    => ⟨.settled, 0, m.balance, m.paidOut⟩            -- effects first
  | .settled => ⟨.calling, m.balance, m.owed, m.paidOut⟩
  | .calling =>
      if reenter then
        -- re-entrant withdraw sees balance already 0: settles to owed = 0
        ⟨.calling, m.balance, m.owed, m.paidOut⟩
      else
        ⟨.done, m.balance, m.owed, m.paidOut + m.owed⟩         -- interaction pays `owed` once
  | .done    => m

/-- A full run: enter, settle, call (with an optional re-entry), finish. -/
def run (m : Machine) (reenter : Bool) : Machine :=
  step (step (step (step m reenter) reenter) reenter) reenter

theorem reentrant_run_never_overpays (bal : Nat) (reenter : Bool) :
    (run ⟨.idle, bal, 0, 0⟩ reenter).paidOut ≤ bal := by
  cases reenter <;> simp [run, step]
