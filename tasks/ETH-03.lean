/-
  ETH-03 (T2, Ethereum) — Vesting schedule monotonicity.
  Models: a linear vesting contract (OpenZeppelin VestingWallet shape,
  cliff folded into `start`): the vested amount at time `t` is the total
  scaled by elapsed/total duration, capped at the total, with integer
  division as in Solidity.
  Property: the vested amount is monotone in time — waiting never un-vests.
  (Times are modeled as seconds since `start`; the pre-start/cliff region
  is represented by duration arithmetic only — see tasks.json.)
-/

def vested (total duration t : Nat) : Nat :=
  if duration = 0 then total
  else min total (total * t / duration)

theorem vested_mono (total duration t1 t2 : Nat) (h : t1 ≤ t2) :
    vested total duration t1 ≤ vested total duration t2 := by
  sorry
