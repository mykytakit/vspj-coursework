# 06 – Game AI: minimax and MCTS

**Done:** March 2026 · **Tech:** MATLAB (console game)

Tic-tac-toe 3×3 against three different AI opponents, with automated tournaments between them.

## minimax/
Minimax with **alpha-beta pruning**. It plays perfectly: it never loses, and its worst result is a draw.

| Search from the empty board | Nodes |
|---|---|
| Minimax without pruning | 549 946 |
| Minimax with alpha-beta | 20 866 |
| **Saved** | **96.2 %** |

**Run:** in `minimax/`, run `play_minimax` (interactive game + pruning statistics).

## mcts/
**Monte Carlo Tree Search**: UCB1 selection, expansion, random simulation and backpropagation. It was tested against minimax over 50 games per setting:

| MCTS simulations | Draws | MCTS losses |
|---|---|---|
| 100 | 18 | 32 |
| 500 | 43 | 7 |
| 1000 | 47 | 3 |
| 5000 | 50 | 0 |

MCTS needs about 5000 simulations to match minimax.

I also wrote a **rule-based agent** (win, block, centre, corner) and ran 100 games per pair. It never lost: it drew every game against both minimax and MCTS-1000. Minimax vs MCTS-1000 ended 5 wins for minimax and 95 draws.

**Run:** in `mcts/`, run `play_mcts` (interactive) or `compare_agents` (tournament, about 5 min with 5000 simulations).
