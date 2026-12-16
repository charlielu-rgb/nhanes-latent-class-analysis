library(poLCA)

# Create output folder
dir.create("results", showWarnings = FALSE)
writeLines("*", "results/.gitignore")

# Load prepared NHANES data
nh <- read.csv("nhanes_prepared.csv")

# Select analytical cohort
nh_sub <- subset(nh, Cohort == 1)

# Validate sample
stopifnot(nrow(nh_sub) == 600)

# Define latent class indicators
indicators <- c(
  "PAcat", "HEIcat", "Screencat",
  "BMI3cat", "RAcat"
)

# Convert only LCA indicators to factors
nh_sub[indicators] <- lapply(
  nh_sub[indicators], factor
)

# LCA formula
f <- cbind(
  PAcat, HEIcat, Screencat,
  BMI3cat, RAcat
) ~ 1

# Compare one- through six-class models
set.seed(8598)

models <- data.frame(
  Classes = 1:6,
  AIC = NA_real_,
  BIC = NA_real_
)

for (k in 1:6) {

  model <- poLCA(
    f,
    data = nh_sub,
    nclass = k,
    maxiter = 100000,
    verbose = FALSE
  )

  models$AIC[k] <- model$aic
  models$BIC[k] <- model$bic
}

print(models)

# Final three-class model
set.seed(8598)

lca3 <- poLCA(
  f,
  data = nh_sub,
  nclass = 3,
  maxiter = 100000,
  nrep = 30,
  verbose = FALSE
)

# Assign most likely class
nh_sub$latent_class <- lca3$predclass

# Estimated class proportions
class_sizes <- data.frame(
  Class = 1:3,
  Estimated_Percent = 100 * lca3$P,
  Assigned_N = as.numeric(
    table(factor(nh_sub$latent_class, levels = 1:3))
  )
)

# Conditional probabilities
profiles <- do.call(
  rbind,
  lapply(names(lca3$probs), function(v) {

    p <- lca3$probs[[v]]

    data.frame(
      Indicator = v,
      Class = rep(1:3, each = ncol(p)),
      Category = rep(colnames(p), times = 3),
      Probability = as.vector(t(p))
    )
  })
)

# Display results
print(class_sizes)
print(lca3$probs)

# Export results
write.csv(models, "results/model_comparison.csv",
          row.names = FALSE)

write.csv(class_sizes, "results/class_sizes.csv",
          row.names = FALSE)

write.csv(profiles, "results/class_profiles.csv",
          row.names = FALSE)

# Export class assignments for SAS and R
write.csv(nh_sub, "results/nh_sub.csv",
          row.names = FALSE)

cat("Latent class analysis completed.\n")
