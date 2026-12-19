# 07 – Logical agents: Minesweeper, Hitori, Wumpus

**Done:** April 2026 · **Tech:** MATLAB (GUI figures, keyboard and mouse input)

Three games, each with a playable GUI and a **knowledge-based agent** that solves the same instance. The script then prints a player vs agent comparison: moves, time, result.

## minesweeper/
9×9, 10 mines, flood-fill reveal. The agent keeps a knowledge base and applies three rules until nothing new follows:
1. number = hidden neighbours → all of them are mines
2. number = flags → the remaining neighbours are safe
3. comparing two neighbouring numbers → deduce shared cells

It guesses only when no safe deduction exists. In the logged run ([vystup.txt](minesweeper/vystup.txt)), the agent found 9 of 10 mines with 16 deduced moves before it had to guess.

![Agent at the end of a Minesweeper game](minesweeper/screenshot_agent_konec.png)

**Run:** `miny_hra` (left click reveals, right click flags; the agent plays after you).

## hitori/
A Japanese logic puzzle with three constraints: unique numbers per row and column, black cells not adjacent, white cells connected. The agent uses **constraint propagation** with four rules until nothing changes, then **backtracking** for whatever is left.

![Agent's Hitori solution](hitori/screenshot_agent_konec.png)

**Run:** `hitori_priklad` (4×4 and 5×5 demo) or `hitori_hra` (interactive).

## wumpus/
5×5 Wumpus World with stench, breeze and glitter percepts. Each step the agent runs a `perceive → update KB → plan action` cycle on the same map the player played.

![Wumpus world](wumpus/screenshot_zacatek.png)

**Run:** `wumpus_hra` (W/A/D to move and turn, G to grab, Q to quit), then `wumpus_simulace` for the agent and the comparison.
