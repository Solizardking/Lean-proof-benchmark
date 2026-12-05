/-
  SOL-05 (T3, Solana) — Constant-product AMM invariant under swaps with fees.
  Models: a two-reserve pool (the pump.fun / Raydium CPMM shape). A swap of
  `dx` into reserve X charges a fee of `feeBps` basis points kept in the pool,
  and pays out of reserve Y by the constant-product rule with integer
  division rounding in the pool's favour.
  Property: the product of reserves never decreases across a swap
  (fees accrue to the pool and rounding never favours the trader).
  STATUS: statement only — unsolved in v1.
-/

structure AmmPool where
  x : Nat
  y : Nat
deriving DecidableEq, Repr

/-- Swap `dx` of X in, fee `feeBps`/10000 kept in pool. Returns new pool and `dy` paid out. -/
def swapX (p : AmmPool) (dx feeBps : Nat) : AmmPool × Nat :=
  let eff := dx * (10000 - feeBps) / 10000        -- effective input after fee
  let dy := p.y * eff / (p.x + eff)               -- constant-product payout, rounds down
  if dy ≤ p.y then (⟨p.x + dx, p.y - dy⟩, dy) else (p, 0)

theorem swapX_product_nondecreasing (p : AmmPool) (dx feeBps : Nat)
    (hfee : feeBps ≤ 10000) (hx : 0 < p.x) (hy : 0 < p.y) :
    p.x * p.y ≤ (swapX p dx feeBps).1.x * (swapX p dx feeBps).1.y := by
  sorry
