# 09 – Neural networks from scratch

**Semester:** summer 2025/26 · **Tech:** MATLAB (no toolboxes)

Small neural networks written by hand, without any deep learning library.

## xor-threshold/
XOR can't be solved by a single perceptron. Here it's built from **threshold perceptrons** (2 inputs → 1 hidden neuron → output), with weights set by hand. All 4 cases are correct, and [rucni_vypocet.txt](xor-threshold/rucni_vypocet.txt) has the full manual calculation.

**Run:** `test_xor_prah`

## backprop-xnor/
A **2-2-1 sigmoid network** learns XNOR (equivalence) with **hand-written backpropagation**: forward pass, error, gradients and weight updates.

- Learning rate 1.0, target MSE below 0.01.
- It converged at **epoch 599** (MSE = 0.00999), and all 4 outputs are correct.

| x1 | x2 | output | expected |
|---|---|---|---|
| 0 | 0 | 0.888 | 1 |
| 0 | 1 | 0.087 | 0 |
| 1 | 0 | 0.103 | 0 |
| 1 | 1 | 0.904 | 1 |

![Learned decision boundary](backprop-xnor/vysledky/rozhodovaci_hranice.png)

**Run:** `test_ekvivalence` (trains, tests and plots the learning curve and decision boundary).

This network was the starting point for the [final project](../12-xor-experiments/).
