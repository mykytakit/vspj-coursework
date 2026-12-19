# 08 – Classical ML: Iris classification

**Done:** April 2026 · **Tech:** MATLAB Classification Learner, Statistics and ML Toolbox

I trained and compared 14 supervised classifiers on the Iris dataset: decision trees, SVMs (linear, quadratic, Gaussian), logistic regression and k-NN with k from 1 to 100. The 3 best were exported and tested on a held-out set of 15 samples.

| Result | Model | Validation accuracy |
|---|---|---|
| Best | Linear SVM, Quadratic SVM | **97.78 %** |
| Worst | Coarse k-NN (k = 100) | 65.93 % |

Coarse k-NN fails because, with 135 training samples, k = 100 votes over almost the whole dataset and drifts toward the majority class. Setosa is linearly separable, so a linear boundary is enough. The full analysis (in Czech) is in [porovnani_modelu.pdf](porovnani_modelu.pdf).

![Overview of trained models](screenshoty/prehled_modelu.png)

**Run:**
1. `priprav_data`: loads `fisheriris`, splits train/test and saves `test_vzorky.mat`.
2. `test_model`: evaluates the exported models in `modely_export.mat` on the holdout set.

The training itself was done in the Classification Learner app (`classificationLearner`).

Also completed: [MATLAB Machine Learning Onramp certificate](ml-onramp-certificate.pdf) (April 2026).
