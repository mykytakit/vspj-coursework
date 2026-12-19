# 05 – Optimization: gradient descent and local search

**Done:** March 2026 · **Tech:** MATLAB

Two optimization paradigms: gradient-based search for smooth functions, and local search for discrete problems.

## gradient-descent/
Linear regression (MSE loss) trained with gradient descent and compared with the analytic solution. I ran experiments with four learning rates (0.001, 0.01, 0.05, 0.5):
- A small rate converges reliably but slowly.
- A rate that's too large overshoots the minimum and diverges. For this data the stability limit is around α ≈ 0.025.

![MSE convergence for different learning rates](gradient-descent/vysledky/konvergence_1r.png)

**Run:** in `gradient-descent/`, run `run_gradient_descent`.

## n-queens/
The **8 queens** problem as a permutation vector, so only diagonal conflicts need checking:
- **Steepest-ascent hill climbing** checks all 28 swap neighbours per step and often gets stuck in local minima.
- **Simulated annealing** (T₀ = 10, α = 0.995) accepts worse moves with probability exp(−Δh/T), which lets it escape local minima.

Both were run 100 times and compared. A histogram shows the final conflict counts.

![A solved 8-queens board](n-queens/vysledky/sachovnice_8dam.png)

**Run:** in `n-queens/`, run `run_n_queens`.
