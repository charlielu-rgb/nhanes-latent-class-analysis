library(survey)

# Load latent class assignments
nh_sub <- read.csv("results/nh_sub.csv")

# Preserve original numeric survey weights
stopifnot(
  is.numeric(nh_sub$Gwgt),
  all(nh_sub$Gwgt > 0),
  all(nh_sub$Gwgt == nh_sub$WTSAF2YR / 2)
)

# Convert categorical variables
nh_sub$latent_class <- factor(nh_sub$latent_class)
nh_sub$RIAGENDR <- factor(nh_sub$RIAGENDR)
nh_sub$RaceEth <- factor(nh_sub$RaceEth)
nh_sub$PIRcat <- factor(nh_sub$PIRcat)
nh_sub$HIns4 <- factor(nh_sub$HIns4)

# Survey design
options(survey.lonely.psu = "adjust")

nh_design <- svydesign(
  id = ~SDMVPSU,
  strata = ~SDMVSTRA,
  weights = ~Gwgt,
  nest = TRUE,
  data = nh_sub
)

# Crude logistic regression
model_crude <- svyglm(
  preDM2 ~ latent_class,
  design = nh_design,
  family = quasibinomial()
)

# Adjusted logistic regression
model_adjusted <- svyglm(
  preDM2 ~ latent_class + RIAGENDR +
    RIDAGEYR + RaceEth + PIRcat + HIns4,
  design = nh_design,
  family = quasibinomial()
)

# Extract odds ratios and confidence intervals
or_table <- function(model) {

  ci <- exp(confint(model))

  data.frame(
    Variable = names(coef(model)),
    OR = exp(coef(model)),
    Lower = ci[, 1],
    Upper = ci[, 2],
    P = summary(model)$coefficients[, 4]
  )
}

crude <- or_table(model_crude)
adjusted <- or_table(model_adjusted)

# Overall latent class association
overall <- regTermTest(
  model_adjusted,
  ~latent_class
)

# Overall weighted prevalence
prevalence <- svymean(
  ~preDM2,
  design = nh_design
)

# Weighted prevalence by class
class_prevalence <- svyby(
  ~preDM2,
  ~latent_class,
  design = nh_design,
  FUN = svymean,
  vartype = "ci"
)

# Display results
print(crude)
print(adjusted)
print(overall)
print(prevalence)
print(class_prevalence)

# Export results
write.csv(crude, "results/crude_regression.csv",
          row.names = FALSE)

write.csv(adjusted, "results/adjusted_regression.csv",
          row.names = FALSE)

write.csv(class_prevalence,
          "results/class_prevalence.csv",
          row.names = FALSE)

write.csv(
  data.frame(
    Prevalence = as.numeric(coef(prevalence)),
    SE = as.numeric(SE(prevalence))
  ),
  "results/overall_prevalence.csv",
  row.names = FALSE
)

write.csv(
  data.frame(P = overall$p),
  "results/overall_association.csv",
  row.names = FALSE
)

cat("Survey regression completed.\n")
