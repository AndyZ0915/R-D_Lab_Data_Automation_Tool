# Run once on a new R installation.
required <- c(
  "shiny", "shinyjs", "shinydashboard", "DT", "dplyr", "tidyr",
  "readr", "readxl", "writexl", "shinyauthr", "ggplot2", "viridis",
  "sodium", "stringr", "purrr", "fs", "glue", "plotly", "testthat"
)
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) install.packages(missing)
cat("R&D Lab dependencies are installed.\n")
