/-
  ETH-06 (T3, Ethereum) — Uniswap-style constant-product invariant.
  Models: a Uniswap V2 pair's `swap` at the reserve level, including the
  0.3% fee: the input amount is scaled by 997/1000 inside the invariant
  check, exactly as the pair contract does.
  Property: after a swap, the fee-adjusted product of reserves is at least
  the product before the swap (the pair's `kLast`-style invariant never
  decreases) — stated here on the raw reserves with the fee-adjusted input
  folded into the output amount.
  STATUS: statement only — unsolved in v1.
-/

structure Pair where
  reserve0 : Nat
  reserve1 : Nat
deriving DecidableEq, Repr

/-- Swap `amountIn` of token0 in; output priced by the 997/1000 rule,
    integer division rounding in the pair's favour. -/
def swap0 (p : Pair) (amountIn : Nat) : Pair × Nat :=
  let inWithFee := amountIn * 997
  let out := inWithFee * p.reserve1 / (p.reserve0 * 1000 + inWithFee)
  if out ≤ p.reserve1 then (⟨p.reserve0 + amountIn, p.reserve1 - out⟩, out) else (p, 0)

theorem swap0_product_nondecreasing (p : Pair) (amountIn : Nat)
    (h0 : 0 < p.reserve0) (h1 : 0 < p.reserve1) :
    p.reserve0 * p.reserve1 ≤ (swap0 p amountIn).1.reserve0 * (swap0 p amountIn).1.reserve1 := by
  sorry
