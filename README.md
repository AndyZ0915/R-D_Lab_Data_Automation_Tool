# R&D Scientific Data Automation and Analysis Platform

A configurable R Shiny application for laboratory and pharmaceutical R&D workflows. The project combines data import, plate processing, quality control, assay analysis, statistics, scientific calculators, visualization, annotations, and reproducible experiment manifests in one workspace.

The goal is not to replace scientific judgment. The software makes common calculations and checks easier to run, easier to review, and easier to reproduce while keeping raw data separate from processed results.

## Current capabilities

### Data and plate workflows
- CSV, TSV, Excel import
- Multiple plate and set handling
- Well-position extraction
- Bead normalization
- Adjusted cell calculations
- Plate layouts and heatmaps
- Raw and processed dataset storage

### Scientific quality control
- Missing-data checks
- Mean, median, SD, SEM, and CV
- MAD and Z-score outlier flagging
- Configurable QC warning limits
- Plate-level QC summaries
- Human-readable review messages
- Outliers are flagged rather than silently deleted

### Assay and statistical analysis
- Group summaries
- Two-group t-test
- Welch t-test
- One-way ANOVA
- Kruskal-Wallis
- Four-parameter logistic dose-response fitting
- Log-log standard curves
- Fit diagnostics and residual data
- Kill-rate analysis
- Cytokine workflow support

### Scientific calculators
- Molar solution preparation
- C1V1 dilution calculations
- Serial dilution planning
- Percent change
- Fold change
- Control normalization

### Reproducibility
- Experiment IDs and notes
- Analysis manifests
- User and timestamp tracking
- Saved analysis objects
- Secure first-run authentication
- No experimental data is bundled in the repository

## Design principles

1. **Researcher control**: important thresholds, columns, methods, and workflow choices are configurable.
2. **Transparent calculations**: core methods live in `R/analysis_core.R` and are separated from the Shiny interface.
3. **No silent data deletion**: questionable observations are surfaced for review.
4. **Raw data preservation**: imported data is kept separate from derived data.
5. **Reproducibility**: the application records analysis context so results can be reconstructed later.
6. **Extensibility**: assay-specific workflows can be added without rewriting the core data layer.

## First launch

R 4.4.x is recommended.

Install the required packages from an R console:

```r
install.packages(c(
  "shiny", "shinyjs", "shinydashboard", "DT", "dplyr", "tidyr",
  "readr", "readxl", "writexl", "shinyauthr", "ggplot2", "viridis",
  "sodium", "stringr", "purrr", "fs", "glue", "plotly"
))
```

Then run:

```r
shiny::runApp("Excel_Automation.R")
```

Or run `run_app.R` from RStudio for a simple browser launch.

On first launch, the application creates a local administrator account and prints a generated password in the R console. The password is stored only as a secure hash. For managed deployments, set `RDLAB_ADMIN_PASSWORD` before starting the application.

## Repository structure

```text
Excel_Automation.R        Shiny application
R/analysis_core.R         Scientific calculations and reusable methods
tests/testthat/            Automated tests
user_data/                 Per-user application data, ignored by Git
BUILD_PLAN.md              Development roadmap
LICENSE                    MIT license
```

## Scientific validation note

This project is intended as an R&D productivity and analysis tool. Protocol-specific acceptance criteria, validated methods, regulated reporting requirements, and final scientific decisions must be defined and reviewed by the appropriate laboratory and quality teams. The application does not claim to be GxP validated software.

## GitHub

The repository is released under the MIT License. Do not commit `user_db.rds`, experimental datasets, credentials, or generated user files.

## Product direction

This release organizes the application around the way R&D teams actually work: study setup, data intake, analysis, QC/review, scientific tools, and reporting. Administration is intentionally separated from the scientific workflow so account controls do not compete with experiment controls.

For pharmaceutical and biotech use, the roadmap prioritizes assay templates, plate maps and controls, replicate-aware QC, dose-response and calibration models, gene-expression and pathway workflows, batch effects, reproducible reports, and traceable analysis settings. The application is a research tool and is not represented as GxP-validated software.


## Data harmonization

Different instruments and teams rarely use identical column names. The platform now includes **Study & Data → Map & Harmonize** so researchers can map labels such as `SampleID`, `Drug_Name`, `Conc_uM`, and `RFU` into a common analysis structure without changing the original upload. See `DATA_IMPORT_GUIDE.md` for recommended formats, unit handling, missing-data guidance, and examples.
