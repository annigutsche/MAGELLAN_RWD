# Methodology

This document maps each analysis script to its scientific purpose and the
statistical methods it employs.

---

## Pipeline Overview

```
01_generate_dummy_data.R   →  Creates synthetic datasets
02_load_and_clean.R        →  Loads, joins, cleans, recodes data
03_descriptive_statistics   →  Frequency tables, distributions
04_subgroup_analysis        →  Score-threshold subgroups
05_regression_models        →  Logistic + multinomial regression
06_factor_analysis          →  Exploratory Factor Analysis (EFA)
07_combination_analysis     →  Symptom co-occurrence (pairs/triplets)
08_venn_diagram             →  Venn & nested circle diagrams
09_visualizations           →  Multi-panel publication figures
10_sample_size_calc         →  Power / sample size estimates
```

---

## Script-to-Method Mapping

### `03_descriptive_statistics.Rmd`

| Step | Method | Purpose |
|---|---|---|
| Age distribution | Histogram + summary stats | Characterise sample |
| Sex / region tables | Frequency + percentage | Demographics |
| Health scores | Mean, SD, min, max | Score distributions |
| Comorbidity prevalence | Binary frequency counts | Comorbidity profile |
| Symptom frequencies | Sum of binary indicators | Symptom prevalence ranking |
| Category frequencies | Organ-system aggregation | System-level involvement |
| Missingness | `naniar::vis_miss` | Data completeness |

### `04_subgroup_analysis.Rmd`

| Step | Method | Purpose |
|---|---|---|
| Threshold definition | Score cut-offs | Define clinical subgroups |
| Symptom profiles | Subgroup-specific frequencies | Compare symptom patterns |
| Demographics comparison | Descriptive stats per group | Group characterisation |
| Score distributions | Group-stratified summaries | Compare health scores |
| Comorbidity comparison | Cross-tabulation | Group differences |

### `05_regression_models.Rmd`

| Step | Method | Purpose |
|---|---|---|
| Binary logistic regression | `glm(family=binomial)` | Predict binary outcomes |
| Odds ratios | `exp(coef())` + CI | Effect size interpretation |
| Multinomial regression | `nnet::multinom()` | Multi-class prediction |
| Coefficient plot | `broom::tidy` + ggplot | Visualise model results |

### `06_factor_analysis.Rmd`

| Step | Method | Purpose |
|---|---|---|
| Full EFA | `psych::fa(fm="minres", rotate="varimax")` | Latent factor structure |
| Scree plot | Eigenvalue visualisation | Factor number selection |
| Subset EFA | High-prevalence symptom subset | Focused factor structure |
| Parallel analysis | `psych::fa.parallel()` | Optimal factor count |

### `07_combination_analysis.Rmd`

| Step | Method | Purpose |
|---|---|---|
| Pair frequencies | Combinatorial co-occurrence | Top symptom pairs |
| Triplet frequencies | Triple co-occurrence | Top symptom triplets |
| Visualisation | Horizontal bar charts | Rank combinations |

### `08_venn_diagram.R`

| Step | Method | Purpose |
|---|---|---|
| Group definition | Category/criteria-based sets | Define overlap groups |
| Venn diagram | `VennDiagram::venn.diagram()` | Visualise 3-set overlap |
| Nested circles | `grid` graphics | Hierarchical subset view |

### `09_visualizations.Rmd`

| Step | Method | Purpose |
|---|---|---|
| Score panels | `patchwork` multi-panel layout | Publication figures |
| Density by group | `geom_density` + facets | Group comparison |
| Category bar chart | `ggplot2 + viridis` | System-level overview |
| Comorbidity histogram | Stratified histogram | Count distributions |

### `10_sample_size_calc.Rmd`

| Step | Method | Purpose |
|---|---|---|
| Chi-square | `pwr::pwr.chisq.test()` | Required N for chi-square |
| Proportion test | `pwr::pwr.2p.test()` | Required N per group |
| Logistic regression | Events-per-variable rule | Minimum sample size |

---

## Key Assumptions

1. **Cross-sectional design**: All data collected at one time point.
2. **Binary symptom coding**: Presence (1) / absence (0) of each symptom.
3. **Score composites**: Physical and mental health scores are pre-computed
   composite scales.
4. **Missing data**: Handled via complete-case analysis for key demographics;
   NA recoded to `-99` / `"unknown"` for categorical variables.
5. **Dummy data**: All analyses in this repository run on synthetic data.
   Results do not reflect real findings.

