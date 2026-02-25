###############################################################################
# 01_generate_dummy_data.R
# ---------------------------------------------------------------------------
# Purpose : Generate three synthetic / dummy CSV datasets that mirror the
#           structure of a cross-sectional health-condition survey.
#           All variable names are generic -- no confidential information.
# Usage   : source("scripts/01_generate_dummy_data.R")
# Output  : data/dummy/survey_participants.csv
#           data/dummy/symptom_matrix.csv
#           data/dummy/subgroup_symptoms.csv
###############################################################################

library(here)

set.seed(42)

# --- Configuration -----------------------------------------------------------
n <- 200                          # number of synthetic participants
ids <- 1001:(1001 + n - 1)       # participant IDs

out_dir <- file.path(here::here(), "data", "dummy")
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)


###############################################################################
# DATASET 1 : survey_participants.csv
# ---------------------------------------------------------------------------
# Demographics, health scores, comorbidities, medications, lab markers.
###############################################################################

# Helper: generate integer vector with optional NAs
gen_int <- function(n, values, probs = NULL, na_frac = 0) {
  x <- sample(values, n, replace = TRUE, prob = probs)
  if (na_frac > 0) {
    na_idx <- sample(seq_len(n), size = round(n * na_frac))
    x[na_idx] <- NA_integer_
  }
  as.integer(x)
}

# Helper: generate numeric vector with optional NAs, clamped to range
gen_num <- function(n, mean, sd, lo = -Inf, hi = Inf, na_frac = 0) {
  x <- rnorm(n, mean, sd)
  x <- pmin(pmax(x, lo), hi)
  if (na_frac > 0) {
    na_idx <- sample(seq_len(n), size = round(n * na_frac))
    x[na_idx] <- NA_real_
  }
  round(x, 1)
}

# Helper: generate binary (0/1) vector
gen_bin <- function(n, prob1 = 0.3, na_frac = 0) {
  x <- rbinom(n, 1, prob1)
  if (na_frac > 0) {
    na_idx <- sample(seq_len(n), size = round(n * na_frac))
    x[na_idx] <- NA_integer_
  }
  as.integer(x)
}

# --- Build data frame --------------------------------------------------------
survey <- data.frame(
  participant_id = ids,

  # Demographics
  age        = gen_num(n, mean = 45, sd = 12, lo = 18, hi = 80),
  sex        = gen_int(n, 1:3, probs = c(0.15, 0.80, 0.05), na_frac = 0.02),
  region     = gen_int(n, 1:4, probs = c(0.70, 0.12, 0.12, 0.06)),
  employment = gen_int(n, 1:3, probs = c(0.55, 0.30, 0.15), na_frac = 0.03),

  # Diagnosis flags
  primary_dx   = gen_bin(n, 0.60),
  secondary_dx = gen_bin(n, 0.35),

  # Lab / biomarker

  biomarker_A = gen_num(n, mean = 8, sd = 5, lo = 0, hi = 50, na_frac = 0.10),

  # Health scores (continuous composites, range approx 0-100)
  score_physical = gen_num(n, mean = 40, sd = 12, lo = 5, hi = 70, na_frac = 0.05),
  score_mental   = gen_num(n, mean = 42, sd = 14, lo = 5, hi = 70, na_frac = 0.05),

  # Anxiety score (integer, 0-21)
  score_anxiety = as.integer(pmin(rpois(n, lambda = 7), 21)),

  # Screening questions (binary)
  screen_q1 = gen_bin(n, 0.30, na_frac = 0.03),
  screen_q2 = gen_bin(n, 0.28, na_frac = 0.03),

  # Counts
  n_medications   = as.integer(rpois(n, lambda = 3)),
  n_comorbidities = as.integer(rpois(n, lambda = 2)),

  # Diagnostic / clinical categorical
  dx_criteria       = gen_int(n, 0:1, probs = c(0.40, 0.60)),
  treatment_effect  = gen_int(n, 1:3, probs = c(0.50, 0.30, 0.20), na_frac = 0.05),
  onset_category    = gen_int(n, 1:5, probs = c(0.15, 0.25, 0.25, 0.20, 0.15), na_frac = 0.08),
  dx_duration       = gen_int(n, 1:5, probs = c(0.20, 0.25, 0.25, 0.15, 0.15), na_frac = 0.08),
  max_intensity     = gen_num(n, mean = 6, sd = 2, lo = 1, hi = 10, na_frac = 0.05),

  # Comorbidities (14 binary flags)
  comorbid_01 = gen_bin(n, 0.08, na_frac = 0.05),
  comorbid_02 = gen_bin(n, 0.05, na_frac = 0.05),
  comorbid_03 = gen_bin(n, 0.03, na_frac = 0.05),
  comorbid_04 = gen_bin(n, 0.02, na_frac = 0.05),
  comorbid_05 = gen_bin(n, 0.15, na_frac = 0.05),
  comorbid_06 = gen_bin(n, 0.12, na_frac = 0.05),
  comorbid_07 = gen_bin(n, 0.10, na_frac = 0.05),
  comorbid_08 = gen_bin(n, 0.18, na_frac = 0.05),
  comorbid_09 = gen_bin(n, 0.20, na_frac = 0.05),
  comorbid_10 = gen_bin(n, 0.22, na_frac = 0.05),
  comorbid_11 = gen_bin(n, 0.07, na_frac = 0.05),
  comorbid_12 = gen_bin(n, 0.04, na_frac = 0.05),
  comorbid_13 = gen_bin(n, 0.06, na_frac = 0.05),
  comorbid_14 = gen_bin(n, 0.05, na_frac = 0.05),

  # Medications (14 binary flags)
  med_01 = gen_bin(n, 0.35),
  med_02 = gen_bin(n, 0.25),
  med_03 = gen_bin(n, 0.10),
  med_04 = gen_bin(n, 0.08),
  med_05 = gen_bin(n, 0.05),
  med_06 = gen_bin(n, 0.04),
  med_07 = gen_bin(n, 0.20),
  med_08 = gen_bin(n, 0.15),
  med_09 = gen_bin(n, 0.12),
  med_10 = gen_bin(n, 0.06),
  med_11 = gen_bin(n, 0.03),
  med_12 = gen_bin(n, 0.02),
  med_13 = gen_bin(n, 0.08),
  med_14 = gen_bin(n, 0.04),

  # Treatment response
  treatment_response = gen_int(n, 1:2, probs = c(0.65, 0.35), na_frac = 0.10),

  # Lab markers (binary: elevated yes/no)
  lab_01 = gen_bin(n, 0.20, na_frac = 0.10),
  lab_02 = gen_bin(n, 0.25, na_frac = 0.10),
  lab_03 = gen_bin(n, 0.15, na_frac = 0.10),
  lab_04 = gen_bin(n, 0.18, na_frac = 0.10),

  # Diagnostic test result
  diagnostic_test = gen_bin(n, 0.30, na_frac = 0.10),

  # Symptom pattern (categorical 1-6)
  symptom_pattern = gen_int(n, 1:6,
                            probs = c(0.10, 0.20, 0.30, 0.20, 0.15, 0.05),
                            na_frac = 0.08),

  stringsAsFactors = FALSE
)

# --- Add correlated anxiety to screen_q1/q2 ---------------------------------
# If both screening questions are positive -> higher anxiety score
both_positive <- which(!is.na(survey$screen_q1) &
                       !is.na(survey$screen_q2) &
                       survey$screen_q1 == 1 &
                       survey$screen_q2 == 1)
survey$score_anxiety[both_positive] <- pmin(
  survey$score_anxiety[both_positive] + sample(3:8, length(both_positive), replace = TRUE),
  21L
)

write.csv(survey, file.path(out_dir, "survey_participants.csv"), row.names = FALSE)
message("Created: ", file.path(out_dir, "survey_participants.csv"),
        "  (", nrow(survey), " rows, ", ncol(survey), " cols)")


###############################################################################
# DATASET 2 : symptom_matrix.csv
# ---------------------------------------------------------------------------
# Binary symptom matrix with category-prefixed column names.
# 13 categories (CAT01-CAT13), 57 symptom columns total.
###############################################################################

# Define how many symptoms per category
cat_sizes <- c(
  CAT01 = 4,   # e.g. cardiovascular-like

  CAT02 = 3,   # e.g. eye-related
  CAT03 = 6,   # e.g. gastrointestinal-like
  CAT04 = 5,   # e.g. general / systemic
  CAT05 = 4,   # e.g. immune-related
  CAT06 = 3,   # e.g. metabolic
  CAT07 = 5,   # e.g. musculoskeletal
  CAT08 = 6,   # e.g. neurological
  CAT09 = 4,   # e.g. psychiatric
  CAT10 = 3,   # e.g. reproductive
  CAT11 = 5,   # e.g. respiratory
  CAT12 = 5,   # e.g. dermatological
  CAT13 = 4    # e.g. vascular
)
# Total: 57 symptom columns

# Build column names
symptom_cols <- character(0)
for (cat_name in names(cat_sizes)) {
  for (s in seq_len(cat_sizes[cat_name])) {
    symptom_cols <- c(symptom_cols,
                      sprintf("%s_S%02d", cat_name, s))
  }
}
stopifnot(length(symptom_cols) == 57)

# Assign varying prevalences -- some symptoms common, most rare
prevalences <- c(
  0.15, 0.08, 0.12, 0.05,                           # CAT01
  0.04, 0.06, 0.03,                                  # CAT02
  0.27, 0.10, 0.08, 0.22, 0.05, 0.12,                # CAT03
  0.45, 0.20, 0.07, 0.30, 0.09,                      # CAT04
  0.06, 0.04, 0.10, 0.03,                             # CAT05
  0.05, 0.07, 0.04,                                   # CAT06
  0.18, 0.12, 0.06, 0.09, 0.04,                       # CAT07
  0.25, 0.15, 0.20, 0.08, 0.10, 0.06,                 # CAT08
  0.12, 0.08, 0.05, 0.03,                             # CAT09
  0.04, 0.03, 0.02,                                   # CAT10
  0.10, 0.08, 0.15, 0.05, 0.06,                       # CAT11
  0.18, 0.14, 0.10, 0.08, 0.20,                       # CAT12
  0.07, 0.05, 0.09, 0.04                              # CAT13
)
stopifnot(length(prevalences) == 57)

# Generate binary matrix
symptom_mat <- matrix(0L, nrow = n, ncol = 57)
for (j in seq_along(prevalences)) {
  symptom_mat[, j] <- rbinom(n, 1, prevalences[j])
}

symptom_df <- as.data.frame(symptom_mat)
names(symptom_df) <- symptom_cols
symptom_df <- cbind(participant_id = ids, symptom_df)

write.csv(symptom_df, file.path(out_dir, "symptom_matrix.csv"), row.names = FALSE)
message("Created: ", file.path(out_dir, "symptom_matrix.csv"),
        "  (", nrow(symptom_df), " rows, ", ncol(symptom_df), " cols)")


###############################################################################
# DATASET 3 : subgroup_symptoms.csv
# ---------------------------------------------------------------------------
# Subset of symptom data with a group assignment variable (group 1 / 2).
###############################################################################

# Assign groups based on symptom burden (total positive symptoms)
total_symptoms <- rowSums(symptom_mat)
subgroup_df <- data.frame(
  participant_id = ids,
  group = ifelse(total_symptoms >= median(total_symptoms), 1L, 2L)
)
subgroup_df <- cbind(subgroup_df, symptom_df[, -1])  # add symptom columns

write.csv(subgroup_df, file.path(out_dir, "subgroup_symptoms.csv"), row.names = FALSE)
message("Created: ", file.path(out_dir, "subgroup_symptoms.csv"),
        "  (", nrow(subgroup_df), " rows, ", ncol(subgroup_df), " cols)")


###############################################################################
message("\nAll dummy datasets generated successfully in: ", out_dir)

