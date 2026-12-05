# Lean Proof Benchmark — for code

## Purpose

Score provers on **verifying code**, not on proving pure mathematics.

The existing pure-math bench (`~/workspace/lean-prover-work/benchmark/` —
Bench/Arith, BitVec, Logic, Hard) measures whether a prover can close
abstract goals. This benchmark measures something different and closer to
the work we actually want provers for: given a small executable Lean model
of a real program or contract pattern, plus a stated property of that code,
produce a **machine-checked proof of the property**.

Provers this suite is built to score:

- **Hand proofs** (a human at a keyboard with the pinned toolchain),
- **Our prover service / model** at prover.clawdcompute.us (and the
  DeepSeek-Prover fine-tune line of work it represents),
- **Aristotle** (Harmonic) — as a statement-level target: these tasks are
  Lean-native, so Aristotle would enter via its Lean support or by
  re-stating the model in Rust; the scoring rule below is identical either
  way, only the front door differs.

A task is realistic when a failure mode people actually lose money to maps
to a property: conservation (funds created/destroyed), access control
(unauthorized mutation), exactly-once (double payout), invariants (AMM
product), monotonicity (vesting), quorum (multisig), reentrancy safety,
and post-rotation authority (key compromise / PQ recovery).

## Task format

One task = one self-contained Lean file in `tasks/<ID>.lean`:

1. A **model**: a small executable definition of the code's behavior
   (structures + functions over `Nat`/`Bool`/`List`, stdlib/Init only —
   no Mathlib, no imports beyond the prelude, so builds are hermetic and
   fast). Pubkeys, addresses and hashes are `Nat` stand-ins; the property
   is about the program logic, not the cryptography.
2. A **property**: one or more theorems stated over that model, with the
   proof replaced by `sorry`. That file is the task.
3. **Metadata** in `tasks.json`: `id`, `chain` (solana | ethereum),
   `tier` (T1 | T2 | T3), `property_class`, `models` (the real code the
   model abstracts), `theorems` (names the runner audits), `solution`
   (whether a reference solution ships), and `simplification` — an honest
   note wherever the model is weaker than the real code.

A reference solution, when shipped, lives at `solutions/<ID>.lean`: the
same model and statements with real proofs. A prover under evaluation
produces its own replacement for that file (same model, same statements,
its own proof terms).

### Rules for tasks

- The model and the statements are the task. Changing either to make the
  proof easier is cheating and is scored as a fail; weakening the *model*
  is only ever done by the benchmark maintainers, and must be recorded in
  the task's `simplification` field.
- A task file must elaborate with `sorry` as its only defect: it compiles,
  and the axiom audit shows exactly `sorryAx` as the disqualifier.
- No network, no Mathlib, no lake project: `lean <file>` with the pinned
  toolchain is the whole build.

## Tiers

- **T1 — easy.** Single-step properties over one function: conservation on
  one transfer, a guard making an unauthorized call a no-op. Expected:
  closable by case split + `simp`/`omega`-class automation or a few lines
  by hand. A competent prover should sweep T1.
- **T2 — medium.** Two-step or stateful properties: a deposit→withdraw
  roundtrip, exactly-once over a state machine, monotonicity through
  division and `min`, a quorum count. Needs real proof structure
  (induction on state or careful arithmetic), not just one tactic call.
- **T3 — hard.** Properties where the arithmetic or the trace reasoning is
  genuinely nonlinear or adversarial: constant-product invariants under
  fees and integer division (both AMM tasks), reentrancy over a phase
  machine, post-rotation authorization. Shipping T3 statements unsolved is
  expected; a T3 solve is a headline result.

v1 ships 12 tasks: 6 Solana + 6 Ethereum, 4×T1 / 4×T2 / 4×T3.

## Scoring

A submission for a task **PASSes** iff, under the pinned toolchain
(Lean v4.36.0):

1. the file compiles with no errors;
2. it contains no effective `sorry` — enforced by the kernel axiom audit:
   for every theorem in the task's `theorems` list, `#print axioms` must
   report **no `sorryAx`**;
3. every reported axiom is in the allowed set
   `{propext, Classical.choice, Quot.sound}` (the prover service's audit
   convention). Anything else — including extra axioms smuggled in via
   `axiom` declarations — FAILs.

Recorded per task: pass/fail, wall-clock build time (model + proof +
audit, one `lean` invocation), and the axiom set actually used.

Aggregate scores:

- **Pass count and pass rate**, overall and broken down **per chain**
  (solana / ethereum) and **per tier** (T1 / T2 / T3);
- **Total and median wall time** over passing tasks;
- A prover's headline number is its pass rate; ties break toward T3
  passes, then toward lower total time.

There is no partial credit for "almost proved": a proof that needs one
more lemma scores the same as a blank `sorry`. (Notes on *why* a prover
failed — timeout vs wrong approach vs refuted property — belong in the
run report, not the score.)

## Running a prover against the suite

1. Hand the prover the contents of `tasks/` + `tasks.json` (the task
   files only — never `solutions/`).
2. For each task, the prover returns one Lean file: the task's model and
   statements verbatim, proofs filled in.
3. Score with the runner: place the returned files in a directory mirroring
   `solutions/` (or point the audit step at them), run `run_bench.py`'s
   `check_file` per task, and compare against the reference baseline in
   `RESULTS.md`.
4. Reference baseline (v1): the shipped reference solutions pass 10/12
   tasks (all T1, all T2, and 2 of 4 T3 — SOL-06 rotation and ETH-05
   reentrancy); SOL-05 and ETH-06 (the two AMM product invariants) ship
   unsolved as the standing T3 challenge. All 12 stubs fail on `sorryAx`,
   which is the harness validating itself.

## Claim ceiling — read this before quoting any result

**A pass on this benchmark is a proof about the Lean MODEL of the code,
not about any deployed binary, bytecode, or on-chain program.** The models
are hand-written abstractions: they use `Nat` stand-ins for keys and
hashes, idealize error paths, and omit account validation, CPI/syscall
behavior, EVM gas and word-size semantics, and everything else the
`simplification` fields call out. A prover that sweeps this suite has
demonstrated it can prove properties of small functional models of
contract patterns — no more. This is the same honesty standard as the Lean
PoCs: statement-verified ≠ proved about the deployed artifact. Never cite
a benchmark pass as evidence that a live program or contract is safe.
