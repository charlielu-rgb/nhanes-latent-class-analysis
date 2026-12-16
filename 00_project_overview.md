# Uncovering Youth Profiles of Prediabetes and Diabetes Risk

**SAS | R | Biostatistics | Latent Class Analysis | Complex Survey Analysis**

## Project Overview

This study examines behavioral and lifestyle profiles associated
with prediabetes and diabetes among adolescents aged 12–17 years
using NHANES 2011–2014 data.

## Study Population

| Selection criteria | Participants |
|---|---:|
| Original population | 19,931 |
| Adolescents aged 12–17 | 2,057 |
| Known outcome and fasting weight | 812 |
| Complete lifestyle indicators | 646 |
| Final analytical sample | 600 |

## Statistical Methods

- Latent class analysis using five lifestyle indicators.
- Model comparison using AIC and BIC.
- Survey-weighted descriptive statistics.
- Survey-weighted logistic regression.
- Adjustment for age, sex, race/ethnicity, income and insurance.

## Lifestyle Indicators

- Body mass index.
- Physical activity.
- Healthy Eating Index.
- Screen time.
- Relative amplitude of rest-activity rhythm.

## Original Findings

Three lifestyle profiles were identified:

| Profile | Estimated proportion |
|---|---:|
| Rhythm-active | 40.5% |
| High BMI, high screen time, low activity | 21.3% |
| Good diet, low rhythm | 38.2% |

The original analysis did not identify a statistically
significant association between latent class membership
and prediabetes/diabetes.

| Comparison | Original OR | 95% CI |
|---|---:|---:|
| Class 2 vs Class 1 | 1.32 | 0.65–2.71 |
| Class 3 vs Class 1 | 0.92 | 0.48–1.78 |

The original overall association p-value was 0.46.

Survey-weighted estimates require verification after
correction of the original weight conversion error.

## Programming Workflow

```mermaid
flowchart TD
    A[NHANES 2011–2014] --> B[SAS Data Preparation]
    B --> C[R Latent Class Analysis]
    C --> D[R Survey Regression]
    C --> E[SAS Statistical Tables]
    D --> F[Quality Control]
    E --> F
```

## Repository Structure

| File | Purpose |
|---|---|
| [01_statistical_analysis_plan.md](01_statistical_analysis_plan.md) | Statistical methods |
| [02_data_preparation.sas](02_data_preparation.sas) | Cohort construction |
| [03_latent_class_analysis.R](03_latent_class_analysis.R) | Latent class modeling |
| [04_survey_regression.R](04_survey_regression.R) | Logistic regression |
| [05_tables_figures.sas](05_tables_figures.sas) | Descriptive reporting |
| [06_quality_control.R](06_quality_control.R) | Validation |
| [07_run_analysis.md](07_run_analysis.md) | Execution instructions |

## Limitations

- Cross-sectional study design.
- Complete-case selection.
- Unweighted latent class estimation.
- Uncertainty in latent class assignment.
- Limited analytical sample size.
- Associations do not establish causality.

## Data Source

https://wwwn.cdc.gov/nchs/nhanes/

The analysis requires previously prepared NHANES datasets
and accelerometer summaries. Participant-level data are
not included in this repository.
