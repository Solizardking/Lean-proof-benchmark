# Lean Proof Benchmark — baseline results

Toolchain: Lean leanprover--lean4---v4.36.0 (pinned). Allowed axioms: Classical.choice, Quot.sound, propext. A file PASSes iff it compiles clean and every theorem's axiom set is sorry-free and within the allowed set.

| Task | Chain | Tier | Property class | Stub | Solution | Stub time | Sol time |
|---|---|---|---|---|---|---|---|
| SOL-01 | solana | T1 | conservation | FAIL | PASS | 0.52s | 0.57s |
| SOL-02 | solana | T1 | access-control | FAIL | PASS | 0.87s | 1.1s |
| SOL-03 | solana | T2 | accounting-roundtrip | FAIL | PASS | 1.1s | 0.8s |
| SOL-04 | solana | T2 | exactly-once | FAIL | PASS | 0.82s | 1.1s |
| SOL-05 | solana | T3 | invariant | FAIL | — (none shipped) | 1.07s | — |
| SOL-06 | solana | T3 | access-control-after-rotation | FAIL | PASS | 0.75s | 0.83s |
| ETH-01 | ethereum | T1 | conservation + allowance-accounting | FAIL | PASS | 0.49s | 0.8s |
| ETH-02 | ethereum | T1 | access-control | FAIL | PASS | 0.53s | 0.55s |
| ETH-03 | ethereum | T2 | monotonicity | FAIL | PASS | 0.35s | 0.45s |
| ETH-04 | ethereum | T2 | threshold-quorum | FAIL | PASS | 0.51s | 0.53s |
| ETH-05 | ethereum | T3 | reentrancy-safety | FAIL | PASS | 0.49s | 0.43s |
| ETH-06 | ethereum | T3 | invariant | FAIL | — (none shipped) | 0.37s | — |

## Summary

- solana: 5/6 tasks have a passing reference solution.
- ethereum: 5/6 tasks have a passing reference solution.
- T1: 4/4 solved.
- T2: 4/4 solved.
- T3: 2/4 solved.
- Total: 10/12 tasks solved by the reference solutions; 12/12 stubs correctly FAIL (sorry present), which is the harness validating itself.

## Per-theorem axiom audit (solutions)

- `SOL-01.transfer_conserves_total`: axioms = [propext, Quot.sound] — PASS
- `SOL-02.withdraw_unauthorized_noop`: axioms = [propext] — PASS
- `SOL-03.deposit_withdraw_roundtrip`: axioms = [propext] — PASS
- `SOL-04.release_twice_second_pays_zero`: axioms = [propext] — PASS
- `SOL-06.old_authority_cannot_act_after_rotation`: axioms = [propext] — PASS
- `ETH-01.transferFrom_conserves_total`: axioms = [propext, Quot.sound] — PASS
- `ETH-01.transferFrom_allowance_exact`: axioms = [propext] — PASS
- `ETH-02.setValue_nonowner_noop`: axioms = [(none)] — PASS
- `ETH-03.vested_mono`: axioms = [propext, Quot.sound] — PASS
- `ETH-04.execute_requires_threshold_distinct_owners`: axioms = [(none)] — PASS
- `ETH-05.reentrant_run_never_overpays`: axioms = [propext, Quot.sound] — PASS
