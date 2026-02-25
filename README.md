# Cross-Sectional Health Survey -- Analysis Pipeline

## Overview

This repository contains the **analysis pipeline** for a cross-sectional
health survey study. It demonstrates the statistical methodology and
reproducible workflow used for a scientific publication.

> **Note:** All data in this repository are **synthetic / dummy data**.
> The real datasets are confidential and not included.
> Variable names, categories, and values are generic and do not correspond
> to any real study or patient data.

## Project Structure

```
.
├── README.md                        # This file
├── .gitignore                       # Git ignore rules
├── analysis_project.Rproj           # RStudio project file
├── scripts/
│   ├── 00_setup.R                   # Package installation and path config
│   ├── 01_generate_dummy_data.R     # Generate synthetic datasets (seed=42)
│   ├── 02_load_and_clean.R          # Data loading, joining, cleaning
│   ├── 03_descriptive_statistics.Rmd # Descriptive statistics
│   ├── 04_subgroup_analysis.Rmd     # Score-threshold subgroup analysis
│   ├── 05_regression_models.Rmd     # Logistic + multinomial regression
│   ├── 06_factor_analysis.Rmd       # Exploratory Factor Analysis (EFA)
│   ├── 07_combination_analysis.Rmd  # Symptom pair/triplet frequencies
│   ├── 08_venn_diagram.R            # Venn diagrams and nested circles
│   ├── 09_visualizations.Rmd        # Multi-panel publication figures
│   └── 10_sample_size_calc.Rmd      # Power / sample size calculations
├── data/
│   └── dummy/                       # Synthetic datasets (CSV)
├── docs/
│   ├── data_dictionary.md           # Variable definitions and schema
│   └── methodology.md               # Method-to-script mapping
└── output/                          # Generated figures and tables (gitignored)
```

## Getting Started

### Prerequisites

- **R** >= 4.1.0
- **RStudio** (recommended)

### Setup

1. Clone this repository:
   ```bash
   git clone <repository-url>
   cd analysis_project
   ```

2. Open the `.Rproj` file in RStudio.

3. Install all required packages:
   ```r
   source("scripts/00_setup.R")
   ```

4. Generate the dummy data:
   ```r
   source("scripts/01_generate_dummy_data.R")
   ```

5. Run the data cleaning pipeline:
   ```r
   source("scripts/02_load_and_clean.R")
   ```

6. Knit any analysis notebook (e.g., in RStudio: open the `.Rmd` file and
   click "Knit"), or run scripts directly:
   ```r
   source("scripts/08_venn_diagram.R")
   ```

### Execution Order

The scripts are numbered to indicate the intended execution order:

| Order | Script | Purpose |
|---|---|---|
| 0 | `00_setup.R` | Install packages, set paths |
| 1 | `01_generate_dummy_data.R` | Create synthetic datasets |
| 2 | `02_load_and_clean.R` | Load and clean data |
| 3+ | `03_*` through `10_*` | Individual analyses (independent) |

Scripts `03` through `10` are **independent** of each other and can be
run in any order. Each sources `00_setup.R` and `02_load_and_clean.R`
internally.

## Analyses Included

- **Descriptive statistics**: Demographics, health score distributions,
  symptom and comorbidity prevalences
- **Subgroup analysis**: Threshold-based group comparisons
- **Regression models**: Binary logistic and multinomial logistic regression
- **Factor analysis**: Exploratory Factor Analysis (EFA) with parallel analysis
- **Combination analysis**: Symptom co-occurrence patterns (pairs, triplets)
- **Venn diagrams**: Participant overlap visualisation
- **Publication figures**: Multi-panel charts with `patchwork` and `ggplot2`
- **Sample size calculations**: Power analysis with `pwr`

## Data

All datasets in `data/dummy/` are **synthetically generated** using
`set.seed(42)` for full reproducibility. They replicate the **structure**
(schema, data types, value ranges, missingness patterns) of a real
cross-sectional health survey but contain no real patient data.

See `docs/data_dictionary.md` for the complete variable documentation.

## License

This project is shared for methodological transparency and reproducibility.

## Citation

If you use this pipeline or methodology, please cite the associated
publication.

