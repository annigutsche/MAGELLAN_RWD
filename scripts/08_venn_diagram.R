###############################################################################
# 08_venn_diagram.R
# ---------------------------------------------------------------------------
# Purpose : Create Venn diagrams and nested-circle diagrams showing overlaps
#           between subgroups defined by diagnostic criteria and symptoms.
# Usage   : source("scripts/08_venn_diagram.R")
# Assumes : 00_setup.R and 02_load_and_clean.R have been sourced.
# Output  : output/venn_diagram.png
#           output/nested_circles.png
###############################################################################

source(here::here("scripts", "00_setup.R"))
source(here::here("scripts", "02_load_and_clean.R"))

library(VennDiagram)
library(grid)

# --- 1) Define subgroups for the Venn diagram --------------------------------
# Use category-level data from organ-system consolidation

# Group A: participants with at least one Category C symptom AND one Category D
group_A <- category_matrix$participant_id[
  category_matrix[["Category C"]] == 1 & category_matrix[["Category D"]] == 1
]

# Group B: participants with diagnosis criteria met
group_B <- data_clean$participant_id[data_clean$dx_criteria == 1]

# Group C: participants with positive screening
group_C <- data_clean$participant_id[data_clean$screen_positive_fac == "yes"]

cat("Group A (Category C + D symptoms):", length(group_A), "\n")
cat("Group B (Diagnosis criteria met):  ", length(group_B), "\n")
cat("Group C (Positive screening):      ", length(group_C), "\n")

# Calculate overlaps
overlap_AB  <- length(intersect(group_A, group_B))
overlap_AC  <- length(intersect(group_A, group_C))
overlap_BC  <- length(intersect(group_B, group_C))
overlap_ABC <- length(Reduce(intersect, list(group_A, group_B, group_C)))

cat("\nOverlaps:\n")
cat("  A ∩ B:", overlap_AB, "\n")
cat("  A ∩ C:", overlap_AC, "\n")
cat("  B ∩ C:", overlap_BC, "\n")
cat("  A ∩ B ∩ C:", overlap_ABC, "\n")


# --- 2) Create Venn diagram ---------------------------------------------------
venn_out <- file.path(output_dir, "venn_diagram.png")

venn.plot <- venn.diagram(
  x = list(
    "Symptom Pattern" = group_A,
    "Dx Criteria"     = group_B,
    "Screen Positive" = group_C
  ),
  filename         = NULL,
  fill             = c("#0073C2FF", "#EFC000FF", "#868686FF"),
  alpha            = 0.5,
  cex              = 1.5,
  cat.cex          = 1.2,
  cat.fontface     = "bold",
  cat.default.pos  = "outer",
  cat.pos          = c(-27, 27, 135),
  cat.dist         = c(0.055, 0.055, 0.085),
  margin           = 0.05,
  main             = "Participant Overlap by Subgroup",
  main.fontface    = "bold",
  main.cex         = 1.5
)

png(venn_out, width = 800, height = 800, res = 150)
grid::grid.draw(venn.plot)
dev.off()
message("Saved Venn diagram: ", venn_out)


# --- 3) Nested circles diagram -----------------------------------------------
# Show how many participants in Group B also belong to A, and then to C

nested_out <- file.path(output_dir, "nested_circles.png")

# Total sample
n_total  <- nrow(data_clean)
n_group_B <- length(group_B)
n_B_and_A <- length(intersect(group_B, group_A))
n_all     <- overlap_ABC

# Draw nested circles
png(nested_out, width = 800, height = 800, res = 150)

grid.newpage()
pushViewport(viewport(x = 0.5, y = 0.5, width = 0.95, height = 0.95))

# Outermost circle: Total
grid.circle(x = 0.5, y = 0.45, r = 0.42,
            gp = gpar(fill = "#D3E8F0", col = "grey40", lwd = 2))
grid.text(paste0("Total Sample (N = ", n_total, ")"),
          x = 0.5, y = 0.92,
          gp = gpar(fontsize = 12, fontface = "bold"))

# Middle circle: Group B
r_B <- 0.42 * sqrt(n_group_B / n_total)
grid.circle(x = 0.5, y = 0.42, r = r_B,
            gp = gpar(fill = "#A8D5E2", col = "grey30", lwd = 2))
grid.text(paste0("Dx Criteria\n(n = ", n_group_B, ")"),
          x = 0.5, y = 0.42 + r_B - 0.05,
          gp = gpar(fontsize = 10, fontface = "bold"))

# Inner circle: Group B AND A
r_BA <- 0.42 * sqrt(n_B_and_A / n_total)
grid.circle(x = 0.5, y = 0.38, r = r_BA,
            gp = gpar(fill = "#5FA8D3", col = "grey20", lwd = 2))
grid.text(paste0("Dx + Symptoms\n(n = ", n_B_and_A, ")"),
          x = 0.5, y = 0.38,
          gp = gpar(fontsize = 9, fontface = "bold", col = "white"))

# Innermost circle: All three
r_all <- 0.42 * sqrt(n_all / n_total)
if (r_all > 0.01) {
  grid.circle(x = 0.5, y = 0.35, r = r_all,
              gp = gpar(fill = "#1B4965", col = "white", lwd = 2))
  grid.text(paste0("All 3\n(n = ", n_all, ")"),
            x = 0.5, y = 0.35,
            gp = gpar(fontsize = 8, fontface = "bold", col = "white"))
}

popViewport()
dev.off()
message("Saved nested circles: ", nested_out)

