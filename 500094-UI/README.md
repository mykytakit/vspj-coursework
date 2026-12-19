# 500094 – UI: Artificial Intelligence

**Semester:** summer 2025/26 · **Language:** MATLAB · **Code comments:** Czech

These are the lab projects from my university course on artificial intelligence. They follow the classic AI curriculum: agents, search, optimization, game AI, logic, classical ML, neural networks, deep learning and reinforcement learning. The course ended with an independent experimental project (folder 12).

| # | Project | Topic | Highlights |
|---|---|---|---|
| 01 | [llm-prompt-engineering](01-llm-prompt-engineering/) | LLMs | Blind comparison of LLMs (Gemini 3 Pro, Claude, Grok) and a spec-style prompt that generates a tested MATLAB function |
| 02 | [vacuum-world-agent](02-vacuum-world-agent/) | Intelligent agents | PEAS analysis and a simple reflex agent in a simulated grid world |
| 03 | [uninformed-search](03-uninformed-search/) | State-space search | BFS vs DFS on 100 random mazes; the full state space of the wolf-goat-cabbage puzzle |
| 04 | [astar-heuristic-search](04-astar-heuristic-search/) | Informed search | A* on the 8- and 15-puzzle with 3 heuristics; Dijkstra vs Greedy vs A* on a road map |
| 05 | [optimization](05-optimization/) | Optimization | Gradient descent for linear regression; hill climbing and simulated annealing for 8 queens |
| 06 | [game-ai-minimax-mcts](06-game-ai-minimax-mcts/) | Adversarial search | Tic-tac-toe with minimax + alpha-beta (96.2 % fewer nodes) and MCTS |
| 07 | [logic-agents](07-logic-agents/) | Knowledge-based agents | Logical agents for Minesweeper, Hitori and Wumpus World |
| 08 | [iris-classification](08-iris-classification/) | Classical ML | 14 classifiers compared on Iris (best 97.8 % validation accuracy) |
| 09 | [neural-net-from-scratch](09-neural-net-from-scratch/) | Neural networks | XOR with threshold neurons; a 2-2-1 network trained with hand-written backpropagation |
| 10 | [cnn-transfer-learning](10-cnn-transfer-learning/) | Deep learning | SqueezeNet transfer learning on 5 flower classes (88.7 % test accuracy), error analysis, activations |
| 11 | [q-learning-gridworld](11-q-learning-gridworld/) | Reinforcement learning | Q-learning from scratch, hyperparameter benchmark, SARSA and a stochastic environment |
| 12 | [xor-experiments](12-xor-experiments/) | **Final project** | Pre-registered experiments on activation, architecture, initialization and learning rate (30 seeds each) |

## Requirements

- MATLAB R2024a or newer (most labs use only base MATLAB)
- Statistics and Machine Learning Toolbox (lab 08)
- Deep Learning Toolbox (lab 10), plus the USB Webcams support package for the webcam demo

Each folder has its own README with what it does, the results and how to run it. Run scripts from inside their folder, because paths are relative.
