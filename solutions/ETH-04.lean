/-
  ETH-04 (T2, Ethereum) — Multisig threshold: m-of-n distinct signers.
  Models: a Gnosis-Safe-style multisig wallet. An execution request carries
  a list of approver ids; it executes only if the number of DISTINCT
  approvers who are owners reaches the threshold (duplicate approvals from
  the same signer must not count twice).
  Property: if `execute` reports success, at least `threshold` distinct
  owners approved.
  Note: the model hand-rolls `dedupIds` (the pinned toolchain's prelude
  exposes no list dedup), and the counting function is shared between the
  `execute` definition and the property — see tasks.json "simplification".
  REFERENCE SOLUTION — zero sorry, axiom audit clean (no axioms at all).
-/

/-- Remove duplicate ids, keeping one copy of each. -/
def dedupIds : List Nat → List Nat
  | [] => []
  | x :: xs => if xs.contains x then dedupIds xs else x :: dedupIds xs

structure Multisig where
  owners : List Nat     -- owner ids
  threshold : Nat
deriving DecidableEq, Repr

/-- Count distinct approvers that are owners. -/
def distinctOwnerApprovals (m : Multisig) (approvers : List Nat) : Nat :=
  ((dedupIds approvers).filter (fun a => m.owners.contains a)).length

def execute (m : Multisig) (approvers : List Nat) : Bool :=
  m.threshold ≤ distinctOwnerApprovals m approvers

theorem execute_requires_threshold_distinct_owners
    (m : Multisig) (approvers : List Nat)
    (h : execute m approvers = true) :
    m.threshold ≤ ((dedupIds approvers).filter (fun a => m.owners.contains a)).length := by
  exact of_decide_eq_true h
