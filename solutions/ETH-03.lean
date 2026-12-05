/-
  ETH-03 (T2, Ethereum) — Vesting schedule monotonicity.
  Models: a linear vesting contract (OpenZeppelin VestingWallet shape,
  cliff folded into `start`): the vested amount at time `t` is the total
  scaled by elapsed/total duration, capped at the total, with integer
  division as in Solidity.
  Property: the vested amount is monotone in time — waiting never un-vests.
  (Times are modeled as seconds since `start`; the pre-start/cliff region
  is represented by duration arithmetic only — see tasks.json.)
  REFERENCE SOLUTION — zero sorry, axiom audit clean.
-/

def vested (total duration t : Nat) : Nat :=
  if duration = 0 then total
  else min total (total * t / duration)

theorem vested_mono (total duration t1 t2 : Nat) (h : t1 ≤ t2) :
    vested total duration t1 ≤ vested total duration t2 := by
  unfold vested
  by_cases hd : duration = 0
  · rw [if_pos hd, if_pos hd]
    exact Nat.le_refl total
  · rw [if_neg hd, if_neg hd]
    have hdiv : total * t1 / duration ≤ total * t2 / duration :=
      Nat.div_le_div_right (Nat.mul_le_mul_left total h)
    by_cases hY : total ≤ total * t2 / duration
    · rw [Nat.min_eq_left hY]
      exact Nat.min_le_left _ _
    · have hle : total * t2 / duration ≤ total := by omega
      rw [Nat.min_eq_right hle]
      exact Nat.le_trans (Nat.min_le_right _ _) hdiv
