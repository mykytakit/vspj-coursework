# 11 – Reinforcement learning: Q-learning in GridWorld

**Done:** April 2026 · **Tech:** MATLAB (no toolboxes)

Tabular reinforcement learning written from scratch. An agent learns to cross a 10×10 GridWorld from rewards alone: −0.1 per step, −10 for a trap, +10 at the goal. Every script uses `rng(42)` for reproducibility.

![Episode of the trained agent](visualization/vysledky/animace.gif)

## environment/
The grid with walls, traps, the transition function and visualization. **Run:** `test_prostredi`

## q-learning/
Q-learning with ε-greedy exploration (ε decays exponentially from 1.0 to 0.01), α = 0.1, γ = 0.9, over 1000 episodes.

- The average reward over the last 100 episodes is **+8.27**. The optimum for the shortest 18-step path is +8.20, so the agent found an optimal path.
- Training takes 0.12 s.

**Run:** `test_qlearning`. It saves the Q-table that the other folders use.

## visualization/
Policy arrows, a Q-value heatmap per action and an animated GIF of one episode.

![Learned policy](visualization/vysledky/policy_sipky.png)

**Run:** `spusteni_vizualizaci`

## benchmark/
Hyperparameter sensitivity, measured as average reward over the last 100 episodes:
- **α:** 0.01 is too slow (+7.25). Values from 0.1 to 0.9 all reach about +8.26.
- **γ:** 0.5 to 0.99 all reach about +8.26. This map is small, so γ hardly matters.
- **ε:** constant 0.1 gives +8.08 against +8.26 with decay, because constant exploration never fully uses what the agent has learned.

**Run:** `benchmark_parametry`

## sarsa-stochastic/
- **Stochastic environment** (20 % chance an action slips): the reward drops from +8.26 to +7.38, and the policy keeps further away from traps.
- **Q-learning vs SARSA:** both reach +8.26 here. The off-policy vs on-policy difference shows up mainly with high ε or stochastic transitions, where SARSA learns the safer path.

**Run:** `run_sarsa_stochastic`
