# 500085 – BP: Bachelor's thesis, obesity level classification

**Academic year:** 2026/27 · **Tech:** Python, scikit-learn, XGBoost, SHAP, Plotly · **Notebook language:** Czech · **Status:** work in progress

The practical part of my bachelor's thesis: a full data science workflow (cleaning, EDA, modelling, evaluation, interpretation) that classifies people into 7 obesity levels. The thesis text isn't included here.

> **Work in progress:** I still have to go through the work with my supervisor, so the notebook, results and conclusions may change.

**[Run it on Kaggle](https://www.kaggle.com/code/mykytakotlenko/v-pj-anal-za-stupn-obezity)** · [Notebook](obesity-classification.ipynb)

## The question

The obesity level in this dataset is derived from BMI, so a model that sees height and weight mostly rebuilds the BMI formula. I therefore compared two scenarios:

- **Full:** all 16 features
- **Without height and weight:** eating habits, physical activity, transport, age, gender and family history (called "Pouze návyky", habits only, in the notebook)

## Results

2,087 records after removing 24 duplicates, stratified 80/20 split, 5-fold cross-validation on the training part. Test accuracy with default or hand-picked settings:

| Model | Full | Without height and weight |
|---|---|---|
| Logistic regression | 89.7 % | 62.7 % |
| Decision tree | 93.3 % | 73.4 % |
| k-NN | 82.8 % | 75.1 % |
| SVM | 91.1 % | 76.8 % |
| Random forest | 94.3 % | **84.7 %** |
| XGBoost | **97.6 %** | 84.2 % |

![Model comparison](figures/07_srovnani_modelu.png)

- Grid search raised XGBoost to 98.3 % and random forest to 96.7 % in the full scenario. It didn't improve test accuracy without height and weight.
- All 10 errors of the default XGBoost model in the full scenario are between neighbouring levels ([confusion matrix](figures/08_matice_zamen.png)).
- SHAP shows weight and height dominating the full scenario ([chart](figures/09_shap_dulezitost.png)). Without them, XGBoost relies most on age, vegetable consumption (FCVC) and gender ([chart](figures/10_shap_navyky.png)).

## Limitations

- **The 84.7 % is probably too optimistic.** About 77 % of the records are synthetic (SMOTE), and they were generated before the train/test split, so test records can be interpolated from training ones.
- **Gender is partly a data artifact.** Obesity II is almost only men (295 of 297) and Obesity III almost only women (323 of 324).
- The respondents come from Mexico, Peru and Colombia, so the results may not carry over to other populations.
- SHAP describes how the model behaves, not what causes obesity.

The next step would be to evaluate on the original, non-synthetic records only.

## How to run

The easiest way is Kaggle. To run it locally with Python 3.12:

1. `pip install -r requirements.txt`
2. Download `ObesityDataSet_raw_and_data_sinthetic.arff` from the [dataset page](https://www.kaggle.com/datasets/jayitabhattacharyya/estimation-of-obesity-levels-uci-dataset) and put it next to the notebook.
3. Open the notebook and run all cells.

XGBoost results depend on the library version: with xgboost 3.4.1 and other newer libraries, the full scenario gave 96.9 % instead of 97.6 %.

> **Note:** GitHub doesn't show the interactive Plotly charts in the notebook. Use Kaggle or the images in [figures/](figures/).

## Use of AI

I used Claude (Anthropic) while creating the notebook, as stated in the notebook and the thesis.
