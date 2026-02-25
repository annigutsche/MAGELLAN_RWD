###############################################################################
# 02_load_and_clean.R
# ---------------------------------------------------------------------------
# Purpose : Load the three dummy datasets, join them, recode factors,
#           handle missing values, and produce a clean analysis-ready
#           data frame.
# Usage   : source("scripts/02_load_and_clean.R")
# Assumes : 00_setup.R has been sourced (packages loaded, paths set).
# Outputs : data_clean     -- cleaned participant data (data.frame)
#           symptom_data   -- symptom matrix joined with participant IDs
#           subgroup_data  -- subgroup-assigned symptom data
###############################################################################

# --- 1) Load raw data --------------------------------------------------------
survey_raw  <- read.csv(file.path(data_dir, "survey_participants.csv"),
                        stringsAsFactors = FALSE)
symptom_raw <- read.csv(file.path(data_dir, "symptom_matrix.csv"),
                        stringsAsFactors = FALSE)
subgroup_raw <- read.csv(file.path(data_dir, "subgroup_symptoms.csv"),
                         stringsAsFactors = FALSE)

message("Loaded: survey_participants (", nrow(survey_raw), " rows)")
message("Loaded: symptom_matrix (", nrow(symptom_raw), " rows)")
message("Loaded: subgroup_symptoms (", nrow(subgroup_raw), " rows)")


# --- 2) Join survey + symptom data via participant_id ------------------------
# Extract participant IDs from symptom matrix (acts as inclusion filter)
symptom_ids <- symptom_raw %>%
  dplyr::select(participant_id) %>%
  dplyr::mutate(participant_id = as.numeric(participant_id))

# Left join: keep only participants present in both datasets
merged_data <- dplyr::left_join(symptom_ids, survey_raw, by = "participant_id")

# Visualise missingness before cleaning
naniar::vis_miss(merged_data, warn_large_data = FALSE)


# --- 3) Select analysis variables --------------------------------------------
data_subset <- merged_data %>%
  dplyr::select(
    participant_id,
    age, sex, region, employment,
    primary_dx, secondary_dx,
    biomarker_A,
    score_physical, score_mental, score_anxiety,
    n_medications, n_comorbidities,
    dx_criteria, treatment_effect,
    onset_category, dx_duration,
    max_intensity,
    dplyr::starts_with("comorbid_"),
    dplyr::starts_with("med_"),
    treatment_response,
    dplyr::starts_with("lab_"),
    diagnostic_test,
    screen_q1, screen_q2,
    symptom_pattern
  )


# --- 4) Factor recoding ------------------------------------------------------

# 4a) Sex: 1=male, 2=female, 3=other, NA -> "unknown"
data_subset$sex <- tidyr::replace_na(data_subset$sex, -99L)
data_subset$sex_fac <- factor(data_subset$sex,
                              levels = c(1, 2, 3, -99),
                              labels = c("male", "female", "other", "unknown"))

# 4b) Region: 1-4 -> generic region labels
data_subset$region_fac <- factor(data_subset$region,
                                 levels = 1:4,
                                 labels = c("Region A", "Region B",
                                            "Region C", "Region D"))

# 4c) Employment: 1-3
data_subset$employment_fac <- factor(data_subset$employment,
                                     levels = c(1, 2, 3),
                                     labels = c("employed", "not employed",
                                                "not applicable"))

# 4d) Onset category: 1-5
data_subset$onset_category <- tidyr::replace_na(data_subset$onset_category, -99L)
data_subset$onset_fac <- factor(data_subset$onset_category,
                                levels = c(1, 2, 3, 4, 5, -99),
                                labels = c("<1 yr", "1-3 yrs", "4-7 yrs",
                                           "8-10 yrs", ">10 yrs", "unknown"))

# 4e) Duration to diagnosis: 1-5
data_subset$dx_duration <- tidyr::replace_na(data_subset$dx_duration, -99L)
data_subset$dx_duration_fac <- factor(data_subset$dx_duration,
                                      levels = c(1, 2, 3, 4, 5, -99),
                                      labels = c("<1 yr", "1-3 yrs", "4-7 yrs",
                                                 "8-10 yrs", ">10 yrs", "unknown"))

# 4f) Symptom pattern: 1-6
data_subset$symptom_pattern <- tidyr::replace_na(data_subset$symptom_pattern, -99L)
data_subset$symptom_pattern_fac <- factor(
  data_subset$symptom_pattern,
  levels = c(1, 2, 3, 4, 5, 6, -99),
  labels = c("only_episodic", "mostly_episodic", "episodic_and_permanent",
             "mostly_permanent", "only_permanent", "other", "unknown")
)


# --- 5) Screening composite score -------------------------------------------
# Positive screening = both questions answered with 1
data_subset$screen_positive <- ifelse(
  data_subset$screen_q1 == 1 & data_subset$screen_q2 == 1, 1L, 0L
)
data_subset$screen_positive <- tidyr::replace_na(data_subset$screen_positive, -99L)
data_subset$screen_positive_fac <- factor(
  data_subset$screen_positive,
  levels = c(0, 1, -99),
  labels = c("no", "yes", "unknown")
)


# --- 6) Recode binary comorbidity/medication columns to factors ---------------
clean_and_factorize <- function(column) {
  if (is.factor(column)) {
    column <- as.numeric(as.character(column))
  }
  column[is.na(column)] <- -99L
  factor(column, levels = c(0, 1, -99), labels = c("no", "yes", "unknown"))
}

# Comorbidity columns
comorbid_cols <- grep("^comorbid_\\d+$", names(data_subset), value = TRUE)
for (col_name in comorbid_cols) {
  data_subset[[col_name]] <- clean_and_factorize(data_subset[[col_name]])
}

# Medication columns
med_cols <- grep("^med_\\d+$", names(data_subset), value = TRUE)
for (col_name in med_cols) {
  data_subset[[col_name]] <- clean_and_factorize(data_subset[[col_name]])
}

# Lab marker columns
lab_cols <- grep("^lab_\\d+$", names(data_subset), value = TRUE)
for (col_name in lab_cols) {
  data_subset[[col_name]] <- clean_and_factorize(data_subset[[col_name]])
}

# Treatment response
data_subset$treatment_response <- tidyr::replace_na(data_subset$treatment_response, -99L)
data_subset$treatment_response_fac <- factor(
  data_subset$treatment_response,
  levels = c(1, 2, -99),
  labels = c("yes", "no", "unknown")
)

# Diagnostic test
data_subset$diagnostic_test <- tidyr::replace_na(data_subset$diagnostic_test, -99L)
data_subset$diagnostic_test_fac <- factor(
  data_subset$diagnostic_test,
  levels = c(0, 1, -99),
  labels = c("negative", "positive", "unknown")
)


# --- 7) Remove rows with missing key variables (age, sex) --------------------
data_clean <- data_subset[complete.cases(data_subset$age, data_subset$sex), ]
message("Rows after complete-cases filter: ", nrow(data_clean),
        " (removed ", nrow(data_subset) - nrow(data_clean), ")")

# Visualise missingness after cleaning
naniar::vis_miss(data_clean, warn_large_data = FALSE)


# --- 8) Prepare symptom data joined with clean IDs ---------------------------
clean_ids <- data_clean %>%
  dplyr::select(participant_id) %>%
  dplyr::mutate(participant_id = as.numeric(participant_id))

symptom_data <- dplyr::left_join(clean_ids, symptom_raw, by = "participant_id")
subgroup_data <- subgroup_raw


# --- 9) Organ-system consolidation -------------------------------------------
# Group symptom columns by their category prefix (CAT01-CAT13)
# For each participant, flag = 1 if ANY symptom in that category is positive

category_labels <- c(
  CAT01 = "Category A",
  CAT02 = "Category B",
  CAT03 = "Category C",
  CAT04 = "Category D",
  CAT05 = "Category E",
  CAT06 = "Category F",
  CAT07 = "Category G",
  CAT08 = "Category H",
  CAT09 = "Category I",
  CAT10 = "Category J",
  CAT11 = "Category K",
  CAT12 = "Category L",
  CAT13 = "Category M"
)

# Build category-level binary matrix
category_matrix <- data.frame(participant_id = symptom_data$participant_id)

for (cat_code in names(category_labels)) {
  cat_cols <- grep(paste0("^", cat_code, "_S"), names(symptom_data), value = TRUE)
  if (length(cat_cols) > 0) {
    category_matrix[[category_labels[cat_code]]] <- as.integer(
      rowSums(symptom_data[, cat_cols, drop = FALSE], na.rm = TRUE) > 0
    )
  }
}


# --- 10) Summary message -----------------------------------------------------
message("\n--- Data loading and cleaning complete ---")
message("  data_clean     : ", nrow(data_clean), " rows x ", ncol(data_clean), " cols")
message("  symptom_data   : ", nrow(symptom_data), " rows x ", ncol(symptom_data), " cols")
message("  category_matrix: ", nrow(category_matrix), " rows x ", ncol(category_matrix), " cols")
message("  subgroup_data  : ", nrow(subgroup_data), " rows x ", ncol(subgroup_data), " cols")

