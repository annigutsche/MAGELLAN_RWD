# Data Dictionary

This document describes the schema of all datasets used in the analysis pipeline.
All variable names are generic -- no confidential or study-specific identifiers are used.

---

## 1. `survey_participants.csv`

Main participant-level dataset with demographics, health scores, comorbidities, medications, and lab markers.

| Variable | Type | Values / Range | Description |
|---|---|---|---|
| `participant_id` | integer | 1001–1200 | Unique participant identifier |
| `age` | numeric | 18–80 | Age in years |
| `sex` | integer | 1=male, 2=female, 3=other | Biological sex |
| `region` | integer | 1–4 | Geographic region (A–D) |
| `employment` | integer | 1=employed, 2=not employed, 3=n/a | Employment status |
| `primary_dx` | binary | 0/1 | Primary diagnosis flag |
| `secondary_dx` | binary | 0/1 | Secondary diagnosis flag |
| `biomarker_A` | numeric | 0–50 | Laboratory biomarker value |
| `score_physical` | numeric | 5–70 | Composite physical health score |
| `score_mental` | numeric | 5–70 | Composite mental health score |
| `score_anxiety` | integer | 0–21 | Anxiety screening score |
| `screen_q1` | binary | 0/1 | Screening question 1 |
| `screen_q2` | binary | 0/1 | Screening question 2 |
| `n_medications` | integer | 0+ | Number of current medications |
| `n_comorbidities` | integer | 0+ | Number of comorbid conditions |
| `dx_criteria` | binary | 0/1 | Diagnostic criteria met (yes/no) |
| `treatment_effect` | integer | 1–3 | Treatment effect category |
| `onset_category` | integer | 1–5 | Time since symptom onset category |
| `dx_duration` | integer | 1–5 | Time to diagnosis category |
| `max_intensity` | numeric | 1–10 | Maximum symptom intensity |
| `comorbid_01`–`comorbid_14` | binary | 0/1 | 14 individual comorbidity flags |
| `med_01`–`med_14` | binary | 0/1 | 14 individual medication flags |
| `treatment_response` | integer | 1=yes, 2=no | Treatment response |
| `lab_01`–`lab_04` | binary | 0/1 | 4 laboratory marker flags (elevated y/n) |
| `diagnostic_test` | binary | 0/1 | Diagnostic test result |
| `symptom_pattern` | integer | 1–6 | Temporal symptom pattern category |

### Missing values

- ~2–10% NA across variables (varies by column)
- NAs are recoded to `-99` and labeled `"unknown"` during cleaning

---

## 2. `symptom_matrix.csv`

Binary symptom presence matrix (0/1) across 57 symptoms grouped into 13 categories.

| Variable | Type | Values | Description |
|---|---|---|---|
| `participant_id` | integer | 1001–1200 | Links to survey_participants |
| `CAT01_S01`–`CAT01_S04` | binary | 0/1 | Category A symptoms (4 items) |
| `CAT02_S01`–`CAT02_S03` | binary | 0/1 | Category B symptoms (3 items) |
| `CAT03_S01`–`CAT03_S06` | binary | 0/1 | Category C symptoms (6 items) |
| `CAT04_S01`–`CAT04_S05` | binary | 0/1 | Category D symptoms (5 items) |
| `CAT05_S01`–`CAT05_S04` | binary | 0/1 | Category E symptoms (4 items) |
| `CAT06_S01`–`CAT06_S03` | binary | 0/1 | Category F symptoms (3 items) |
| `CAT07_S01`–`CAT07_S05` | binary | 0/1 | Category G symptoms (5 items) |
| `CAT08_S01`–`CAT08_S06` | binary | 0/1 | Category H symptoms (6 items) |
| `CAT09_S01`–`CAT09_S04` | binary | 0/1 | Category I symptoms (4 items) |
| `CAT10_S01`–`CAT10_S03` | binary | 0/1 | Category J symptoms (3 items) |
| `CAT11_S01`–`CAT11_S05` | binary | 0/1 | Category K symptoms (5 items) |
| `CAT12_S01`–`CAT12_S05` | binary | 0/1 | Category L symptoms (5 items) |
| `CAT13_S01`–`CAT13_S04` | binary | 0/1 | Category M symptoms (4 items) |

### Prevalences

Symptom prevalences range from ~2% to ~45%. The most common symptoms are
in categories C, D, and H.

---

## 3. `subgroup_symptoms.csv`

Same as `symptom_matrix.csv` plus a group assignment variable.

| Variable | Type | Values | Description |
|---|---|---|---|
| `participant_id` | integer | 1001–1200 | Links to survey_participants |
| `group` | integer | 1 or 2 | Subgroup assignment (based on symptom burden) |
| `CAT01_S01`–`CAT13_S04` | binary | 0/1 | Same 57 symptom columns as symptom_matrix |

---

## Relationships

```
survey_participants.csv  ──┐
                           ├── JOIN on participant_id
symptom_matrix.csv       ──┘

subgroup_symptoms.csv = symptom_matrix + group variable
```

