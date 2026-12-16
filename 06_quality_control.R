# Load datasets and results
nh <- read.csv("nhanes_prepared.csv")
nh_sub <- read.csv("results/nh_sub.csv")

models <- read.csv("results/model_comparison.csv")
profiles <- read.csv("results/class_profiles.csv")
sizes <- read.csv("results/class_sizes.csv")
adjusted <- read.csv("results/adjusted_regression.csv")

# Required indicators and covariates
indicators <- c(
  "PAcat", "HEIcat", "Screencat",
  "BMI3cat", "RAcat"
)

covariates <- c(
  "RIDAGEYR", "RIAGENDR",
  "RaceEth", "PIRcat", "HIns4"
)

# Check original survey weights
original <- nh[match(nh_sub$SEQN, nh$SEQN), ]

# Quality control checks
checks <- c(

  "Original population" =
    nrow(nh) == 19931,

  "Age-eligible population" =
    sum(nh$cohort0) == 2057,

  "Known outcome and fasting weight" =
    sum(nh$cohort2) == 812,

  "Complete lifestyle indicators" =
    sum(nh$cohort3) == 646,

  "Final analytical sample" =
    nrow(nh_sub) == 600,

  "Unique participant IDs" =
    !anyDuplicated(nh_sub$SEQN),

  "Eligible age range" =
    all(nh_sub$RIDAGEYR >= 12 &
        nh_sub$RIDAGEYR <= 17),

  "Complete lifestyle indicators" =
    !anyNA(nh_sub[indicators]),

  "Complete covariates" =
    !anyNA(nh_sub[covariates]),

  "Valid outcome" =
    all(nh_sub$preDM2 %in% c(0, 1)),

  "Positive survey weights" =
    all(is.finite(nh_sub$Gwgt) &
        nh_sub$Gwgt > 0),

  "Correct four-year weights" =
    all(abs(nh_sub$Gwgt -
            nh_sub$WTSAF2YR / 2) < 1e-8),

  "Original weights preserved" =
    all(abs(nh_sub$Gwgt -
            original$Gwgt) < 1e-8),

  "Complete survey design" =
    !anyNA(nh_sub[c("SDMVPSU", "SDMVSTRA")]),

  "Six candidate models" =
    identical(models$Classes, 1:6) &&
    all(is.finite(models$AIC)) &&
    all(is.finite(models$BIC)),

  "Valid class assignments" =
    all(nh_sub$latent_class %in% 1:3) &&
    length(unique(nh_sub$latent_class)) == 3,

  "Class proportions" =
    abs(sum(sizes$Estimated_Percent) - 100) < 1e-6,

  "Valid conditional probabilities" =
    all(profiles$Probability >= 0 &
        profiles$Probability <= 1) &&
    all(abs(
      aggregate(
        Probability ~ Indicator + Class,
        data = profiles,
        FUN = sum
      )$Probability - 1
    ) < 1e-6),

  "Valid regression estimates" =
    all(is.finite(adjusted$OR)) &&
    all(adjusted$OR > 0) &&
    all(adjusted$Lower <= adjusted$OR) &&
    all(adjusted$Upper >= adjusted$OR),

  "Required output files" =
    all(file.exists(file.path(
      "results",
      c(
        "model_comparison.csv",
        "class_sizes.csv",
        "class_profiles.csv",
        "crude_regression.csv",
        "adjusted_regression.csv",
        "class_prevalence.csv",
        "overall_prevalence.csv",
        "overall_association.csv",
        "descriptive_report.html"
      )
    )))
)

# Save QC results
qc <- data.frame(
  Check = names(checks),
  Result = ifelse(checks, "PASS", "FAIL")
)

write.csv(qc, "results/quality_control.csv",
          row.names = FALSE)

capture.output(
  sessionInfo(),
  file = "results/session.txt"
)

print(qc)

cat(sum(checks), "/", length(checks),
    "quality checks passed.\n")

stopifnot(all(checks))

cat("Quality control completed.\n")
