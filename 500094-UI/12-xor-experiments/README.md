# 12 – Final project: what does a small network need to learn XOR?

**Done:** May 2026 · **Tech:** MATLAB / GNU Octave (base only, vectorized backprop)

An independent experimental project built on [my XNOR network from lab 09](../09-neural-net-from-scratch/). The research question: **which design and training choices are necessary and sufficient for a 2-H-1 network to reliably learn XOR, and how much does each one vary across random initializations?**

**Method:**
- I wrote the hypotheses down before running anything ([PLAN.md](PLAN.md), pre-registered).
- One parameterized training core ([trenuj_sit.m](kod/trenuj_sit.m)) is shared by four thin experiment scripts.
- Each variant runs **30 times with different seeds** and is measured by convergence rate, median epochs and final MSE.
- Baseline: 2-2-1, sigmoid, Xavier initialization, lr = 1.0, target MSE 0.01, at most 10 000 epochs.

## Results

| Experiment | Variant | Converged | Median epochs |
|---|---|---|---|
| Baseline | 2-2-1 / sigmoid / Xavier / lr 1 | 76.7 % | 2581 |
| E1 activation | tanh | 63.3 % | 569 |
| | ReLU | 23.3 % | 338 |
| | threshold | 0 % | – |
| E2 hidden neurons | 1 | 0 % | – |
| | **4** | **100 %** | 2236 |
| | 8 | 100 % | 2228 |
| E3 initialization | zeros | 0 % | – |
| | small uniform | 86.7 % | 4410 |
| | He | 76.7 % | 2510 |
| E4 learning rate | 0.01 / 0.1 | 0 % | – |
| | 3.0 | 80.0 % | 876 |
| | 10.0 | 80.0 % | 265 |

![Comparison of all experiments](vysledky/grafy/srovnani_hlavni.png)

## Findings
- **Width matters most.** 2 hidden neurons is the theoretical minimum but fails about 1 run in 4. With 4 or more, every run converged.
- **Zero initialization never learns.** All 30 runs ended at exactly MSE = 0.25 with zero variance. That's the symmetry problem shown empirically.
- **The threshold activation can't be trained,** because its derivative is zero, so backprop has nothing to propagate.
- **A large learning rate didn't diverge.** Sigmoid + lr = 10 converged faster than lr = 1, the opposite of what I predicted. Sigmoid saturation acts like a self-limiting step size.
- **Xavier and He were indistinguishable** on a network this small.
- **5 of 13 hypotheses were refuted.** The full discussion is in the report.

## Files
- [REPORT.md](REPORT.md) is the full report in Czech: hypotheses, every experiment, conclusions.
- [PLAN.md](PLAN.md) has the pre-registered hypotheses.
- [prezentace/prezentace.pdf](prezentace/prezentace.pdf) is the presentation.
- `vysledky/` has the raw `.mat` results, plots (`grafy/`) and summary tables (`tabulky/`).

## Run
```matlab
cd kod
baseline
experiment_01_aktivace
experiment_02_architektura
experiment_03_inicializace
experiment_04_learning_rate
srovnani_vsech        % summary plot and table, needs the 5 scripts above
```
Each experiment takes about a minute. Results are reproducible through `rng(seed)`.
