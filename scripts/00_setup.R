###############################################################################
# 00_setup.R
# ---------------------------------------------------------------------------
# Purpose : Install / load all required packages and set project-wide paths.
# Usage   : source("scripts/00_setup.R")
# Note    : Run this once at the start of every session.
###############################################################################

# --- 1) Required packages ---------------------------------------------------
required_packages <- c(

  # Data wrangling
  "dplyr",
  "tidyr",
  "tidyverse",
  "readr",
  "readxl",
  "writexl",


  # Visualisation
  "ggplot2",
  "scales",
  "patchwork",
  "gridExtra",
  "ggpubr",
  "VennDiagram",
  "colorspace",
  "viridis",
  "grid",


  # Statistics
  "stats",
  "psych",       # factor analysis
  "nnet",        # multinomial logistic regression
  "broom",       # tidy model output
  "pwr",         # power / sample size

  # Missing data

  "naniar",

  # Utilities
  "here",
  "stringr",
  "tibble"
)

# Install missing packages
new_packages <- required_packages[!required_packages %in% installed.packages()[, "Package"]]
if (length(new_packages) > 0) {
  message("Installing missing packages: ", paste(new_packages, collapse = ", "))
  install.packages(new_packages, repos = "https://cloud.r-project.org")
}

# Load all packages
invisible(lapply(required_packages, library, character.only = TRUE))

# --- 2) Project paths -------------------------------------------------------
# All paths are relative to the project root (where the .Rproj file lives).
project_root <- here::here()

data_dir     <- file.path(project_root, "data", "dummy")
output_dir   <- file.path(project_root, "output")
scripts_dir  <- file.path(project_root, "scripts")

# Create output directory if it does not exist
if (!dir.exists(output_dir)) dir.create(output_dir, recursive = TRUE)

# --- 3) Global options -------------------------------------------------------
options(scipen = 999)            # avoid scientific notation
theme_set(theme_minimal())       # default ggplot2 theme

message("Setup complete. Project root: ", project_root)

