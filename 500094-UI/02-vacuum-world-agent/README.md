# 02 – Vacuum world agent

**Semester:** summer 2025/26 · **Tech:** MATLAB (classes, simulation)

A first look at intelligent agents. I built a simulated grid world with randomly placed dirt, wrote a PEAS analysis of the problem, and implemented a simple reflex agent.

- [svet_vysavace.m](svet_vysavace.m) is the environment: grid, dirt placement, visualization, statistics and cleaning.
- [muj_agent.m](muj_agent.m) is the agent function: percept in, action out.
- [simulace.m](simulace.m) runs the agent until the room is clean or the move limit is reached, and writes the results.
- [PEAS_analyza.txt](PEAS_analyza.txt) covers Performance, Environment, Actuators and Sensors.
- [strategie.txt](strategie.txt) is the strategy and its weaknesses.

**Agent rules (reflex agent "Zátočka"):**
```
IF dirt      -> SUCK
ELSE IF wall -> TURN RIGHT
ELSE         -> MOVE FORWARD
```
It's simple and never stands still, but it can loop forever along the edge of an empty map. That limitation is a good argument for agents with internal state.

**Run:** `test_svet` (environment test), then `simulace`.
