# Statistical Analysis Plan

## Objective

Identify lifestyle profiles among adolescents and examine
their association with prediabetes and diabetes.

## Data Source

NHANES 2011–2012 and 2013–2014.

## Study Population

Adolescents aged 12–17 years with:

- Positive fasting examination weights.
- Known glycemic outcome.
- Complete lifestyle indicators.
- Complete adjustment covariates.

## Outcome

Prediabetes/diabetes is defined as:

- Fasting plasma glucose >= 100 mg/dL, or
- Hemoglobin A1c >= 5.7%.

The original outcome definition uses available biomarkers.
Participants missing both biomarkers are excluded.

## Lifestyle Indicators

- Physical activity.
- Healthy Eating Index.
- Screen time.
- BMI category.
- Relative amplitude.

Relative amplitude is calculated as:

RA = (M10 - L5) / (M10 + L5)

Continuous lifestyle indicators are categorized using
the original survey-weighted quartile thresholds.

## Latent Class Analysis

Fit one- through six-class models using poLCA.

Compare models using AIC, BIC and interpretability.

Retain the original three-class solution for replication.

Use random seed 8598 and 30 random starts for the final model.

Assign participants to their most likely latent class.

Latent class estimation is unweighted.

## Survey Analysis

Use fasting examination weights divided by two
for the combined four-year survey period.

Account for NHANES strata and primary sampling units.

## Logistic Regression

Fit crude and adjusted survey-weighted logistic models.

Adjustment variables:

- Age.
- Sex.
- Race/ethnicity.
- Poverty income ratio category.
- Health insurance.

Report odds ratios, 95% confidence intervals and p-values.

Use a two-sided significance level of 0.05.

## Limitations

This is a retrospective analysis plan.

Modal class assignment does not account for classification
uncertainty in the subsequent regression.

Survey-weighted estimates must be verified using
the original numeric fasting examination weights.
