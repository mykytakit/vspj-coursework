# 03 – Uninformed search

**Semester:** summer 2025/26 · **Tech:** MATLAB, Mermaid

Problems formulated as a state space (states, transitions, goal) and solved with search strategies that know nothing about the distance to the goal.

## bfs-dfs-maze/
I implemented BFS and DFS and compared them on **100 random 20×20 mazes** with 15 % obstacles. The comparison covers path length, visited nodes and whether a solution exists.

- BFS (FIFO queue) always finds the **shortest** path.
- DFS (LIFO stack) often reaches the goal while visiting fewer nodes, but its paths are longer and not optimal.

![BFS vs DFS paths in one maze](bfs-dfs-maze/vysledky/bludiste_bfs_vs_dfs.png)

**Run:** in `bfs-dfs-maze/`, run `run_maze`. Outputs go to `vysledky/`.

## wolf-goat-cabbage/
The river-crossing puzzle, worked out by hand as a state space:
- [stavy_tabulka.md](wolf-goat-cabbage/stavy_tabulka.md) lists all 16 states and marks which are valid.
- [graf_stavoveho_prostoru.md](wolf-goat-cabbage/graf_stavoveho_prostoru.md) is the state graph as a Mermaid diagram, which GitHub renders.
- [reseni_cesty.md](wolf-goat-cabbage/reseni_cesty.md) gives the two optimal 7-step solutions.
