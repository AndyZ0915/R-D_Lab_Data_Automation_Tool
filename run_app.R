# Simple launcher for RStudio or an R console.
# Run this file from the project directory.
setwd(dirname(normalizePath("run_app.R", winslash = "/", mustWork = FALSE)))
shiny::runApp("Excel_Automation.R", launch.browser = TRUE)
