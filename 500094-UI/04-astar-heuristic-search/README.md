# 04 – Informed (heuristic) search

**Done:** March 2026 · **Tech:** MATLAB (`containers.Map` for the closed set)

Adding a heuristic h(n) to guide the search: f(n) = g(n) + h(n).

## sliding-puzzle/
A* on the **8-puzzle** with three admissible heuristics, compared on 20 random solvable instances:
- **Hamming:** number of misplaced tiles (weakest).
- **Manhattan:** sum of tile distances.
- **Linear conflict:** Manhattan + 2 per conflict (strongest, fewest expanded nodes).

All three are admissible, so A* always returns an optimal solution. Only the number of expanded nodes differs.

The extension to the **15-puzzle** shows how the state space explodes, from 9!/2 ≈ 181 k states to 16!/2 ≈ 10¹³. It uses a time limit per instance.

![Heuristic comparison](sliding-puzzle/vysledky/porovnani_heuristik_puzzle.png)

**Run:** in `sliding-puzzle/`, run `run_8puzzle` or `run_15puzzle`.

## city-map/
Dijkstra vs Greedy best-first vs A* on a map of 8 towns.
- Dijkstra and A* both find the optimal route, 350 km. A* visits fewer nodes thanks to the heuristic.
- Greedy follows only the straight-line distance, so it's fast but doesn't guarantee the shortest route.

![Algorithm comparison on the map](city-map/vysledky/mapa_porovnani.png)

**Run:** in `city-map/`, run `run_city_map`.
