# Run the Analysis

## Required Software

- SAS
- R
- R packages: poLCA and survey

Install the R packages:

```r
install.packages(c("poLCA", "survey"))
```

## Required Input Files

- dat114.sas7bdat
- lca_bl.sas7bdat
- NHANES Preliminary Day Level Output.xlsx

These files contain previously prepared NHANES data
and accelerometer summaries.

Place them in the project directory.

## Step 1: SAS Data Preparation

Run:

02_data_preparation.sas

Update the root directory in the SAS program.

Output:

nhanes_prepared.csv

## Step 2: R Latent Class Analysis

Set the R working directory to the project directory.

```r
source("03_latent_class_analysis.R")
```

Outputs:

- Model comparison.
- Class proportions.
- Conditional probabilities.
- Participant class assignments.

## Step 3: R Survey Regression

```r
source("04_survey_regression.R")
```

Outputs:

- Crude odds ratios.
- Adjusted odds ratios.
- Weighted prevalence.
- Overall class association test.

## Step 4: SAS Statistical Reporting

Run:

05_tables_figures.sas

Output:

results/descriptive_report.html

## Step 5: Quality Control

```r
source("06_quality_control.R")
```

Output:

results/quality_control.csv

## Expected Cohort

- Original population: 19,931.
- Adolescents: 2,057.
- Known outcome and fasting weight: 812.
- Complete lifestyle indicators: 646.
- Final analytical sample: 600.

## Reproducibility Notes

The original three-class model uses seed 8598.

Class numbers may vary between software versions or model
solutions. Interpret classes using conditional probabilities.

The original survey-weighted findings require verification
after correcting the weight conversion error.

The repository does not contain participant-level datasets.
