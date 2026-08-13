library(shiny)
library(shinyjs)
library(shinydashboard)
library(DT)
library(dplyr)
library(tidyr)
library(readr)
library(readxl)
library(writexl)
library(shinyauthr)
library(tools)
library(ggplot2)
library(viridis)
library(sodium)
library(stringr)
library(purrr)
library(fs)
library(plotly)

# Keep scientific calculations separate from the UI so methods can be tested and reviewed.
source(file.path("R", "analysis_core.R"))
`%||%` <- function(x, y) if (is.null(x)) y else x

# User database file path
USER_DB_PATH <- "user_db.rds"
USER_DATA_DIR <- "user_data"
if (!dir.exists(USER_DATA_DIR)) dir.create(USER_DATA_DIR, recursive = TRUE)

# UI Design
ui <- dashboardPage(
  dashboardHeader(
    title = "Analysis Platform",
    tags$li(
      class = "dropdown",
      style = "padding: 8px;",
      shinyauthr::logoutUI("logout")
    ),
    tags$li(
      class = "dropdown",
      tags$a(icon("user"), textOutput("user_name"))
    )
    ),
    dashboardSidebar(
      collapsed = FALSE,
      sidebarMenu(
        id = "sidebar",
        menuItem("Dashboard", tabName = "dashboard", icon = icon("dashboard")),
        menuItem("Study & Data", icon = icon("folder-open"),
          menuSubItem("Study Setup", tabName = "study_setup", icon = icon("clipboard")),
          menuSubItem("Import & Review", tabName = "upload", icon = icon("upload")),
          menuSubItem("Map & Harmonize", tabName = "mapping", icon = icon("exchange")),
          menuSubItem("Data Management", tabName = "file_ops", icon = icon("database")),
          menuSubItem("Annotations", tabName = "annotations", icon = icon("sticky-note"))
        ),
        menuItem("Analysis", icon = icon("flask"),
          menuSubItem("Plate Processing", tabName = "process", icon = icon("cogs")),
          menuSubItem("Assay Statistics", tabName = "assay_stats", icon = icon("chart-line")),
          menuSubItem("Kill Rate", tabName = "killrate", icon = icon("percentage")),
          menuSubItem("Cytokine Profile", tabName = "cytokine", icon = icon("chart-line")),
          menuSubItem("Results", tabName = "results", icon = icon("table"))
        ),
        menuItem("Quality & Reporting", icon = icon("check-circle"),
          menuSubItem("Scientific QC", tabName = "scientific_qc", icon = icon("check-circle")),
          menuSubItem("Experiment Report", tabName = "report", icon = icon("file-alt")),
          menuSubItem("Export", tabName = "export", icon = icon("download"))
        ),
        menuItem("Scientific Tools", icon = icon("calculator"),
          menuSubItem("Calculators", tabName = "calculators", icon = icon("calculator"))
        ),
        menuItem("Administration", icon = icon("cog"),
          menuSubItem("My Settings", tabName = "user_settings", icon = icon("user-cog")),
          conditionalPanel(
            condition = "output.is_admin",
            menuSubItem("User Management", tabName = "user_mgmt", icon = icon("users"))
          )
        )
      )
    ),
    dashboardBody(
      useShinyjs(),
      tags$head(
        tags$style(HTML("
        /* Theme classes */
        .dark-theme {
          background-color: #222D32;
        }
        .dark-theme .content-wrapper, 
        .dark-theme .right-side {
          background-color: #222D32;
        }
        .dark-theme .box,
        .dark-theme .box-header,
        .dark-theme .box-body {
          background-color: #1A2226;
          color: #FFFFFF;
          border-color: #444;
        }
        .dark-theme .box-title {
          color: #FFFFFF;
        }
        .dark-theme .sidebar-menu > li > a {
          color: #B8C7CE;
          border-left: 3px solid transparent;
        }
        .dark-theme .sidebar-menu > li:hover > a,
        .dark-theme .sidebar-menu > li.active > a {
          color: #FFFFFF;
          background: #1E282C;
          border-left-color: #3C8DBC;
        }
        
        .light-theme {
          background-color: #F9F9F9;
        }
        .light-theme .box {
          background-color: #FFFFFF;
          border-color: #D2D6DE;
        }
        
        .cosmo-theme {
          background-color: #F5F5F5;
        }
        .cosmo-theme .box {
          background-color: #FFFFFF;
          border-color: #DDD;
        }
        .cosmo-theme .box-header {
          background-color: #2780E3;
          color: #FFFFFF;
        }
        
        .flatly-theme {
          background-color: #F8F9FA;
        }
        .flatly-theme .box {
          background-color: #FFFFFF;
          border-color: #E9ECEF;
        }
        .flatly-theme .box-header {
          background-color: #2C3E50;
          color: #FFFFFF;
        }
        
        /* Compact mode */
        .compact-mode .box {
          margin-bottom: 5px;
        }
        .compact-mode .box-body {
          padding: 8px;
        }
        .compact-mode .form-group {
          margin-bottom: 8px;
        }
        
        /* Other styling */
        .btn {
          margin-right: 5px;
          margin-bottom: 5px;
        }
        
        /* Hide tabs before login */
        .nav-tabs-custom .nav-tabs li.disabled a {
          color: #999 !important;
          cursor: not-allowed !important;
        }
      "))
      ),
      shinyauthr::loginUI("login"),
      tabItems(
        tabItem(
          tabName = "dashboard",
          h2("R&D Scientific Analysis Platform"),
          fluidRow(
            box(
              width = 12,
              status = "primary",
              "This application helps researchers move from raw experimental data to reviewed, reproducible results:",
              tags$ol(
                tags$li("Set study context and experimental metadata"),
                tags$li("Import the original instrument or analysis export"),
                tags$li("Map different labels and units into a common structure"),
                tags$li("Review data quality before analysis"),
                tags$li("Run assay-specific processing, statistics, and QC"),
                tags$li("Review results, record notes, and export a reproducible analysis")
              )
            )
          )
        ),
        
        # Scientific QC and assay workbench
        tabItem(
          tabName = "scientific_qc",
          h2("Scientific QC"),
          fluidRow(
            box(width = 5, title = "QC Setup", status = "info",
                uiOutput("qc_column_ui"),
                numericInput("qc_cv_limit", "CV warning limit (%)", value = 20, min = 0, step = 1),
                numericInput("qc_missing_limit", "Missing-data warning limit (%)", value = 5, min = 0, step = 0.5),
                actionButton("run_qc", "Run QC", class = "btn-info")),
            box(width = 7, title = "QC Metrics", DTOutput("qc_metrics_table"))
          ),
          fluidRow(
            box(width = 12, title = "QC Interpretation", status = "primary", verbatimTextOutput("qc_message"))
          )
        ),

        tabItem(
          tabName = "assay_stats",
          h2("Assay & Statistics"),
          fluidRow(
            box(width = 5, title = "Analysis Setup", status = "primary",
                uiOutput("stats_column_ui"),
                selectInput("stats_test", "Statistical method", choices = c(
                  "Two-group t-test" = "t-test", "Welch t-test" = "Welch t-test",
                  "One-way ANOVA" = "ANOVA", "Kruskal-Wallis" = "Kruskal-Wallis")),
                actionButton("run_stats", "Run Analysis", class = "btn-primary")),
            box(width = 7, title = "Group Summary", DTOutput("stats_summary_table"))
          ),
          fluidRow(
            box(width = 12, title = "Statistical Output", verbatimTextOutput("stats_output"))
          ),
          fluidRow(
            box(width = 12, title = "Dose Response / 4PL", status = "info",
                uiOutput("curve_column_ui"),
                actionButton("fit_4pl_btn", "Fit 4PL Curve", class = "btn-info"),
                plotOutput("curve_plot", height = "400px"),
                DTOutput("curve_results"))
          )
        ),

        tabItem(
          tabName = "calculators",
          h2("Scientific Calculators"),
          fluidRow(
            box(width = 4, title = "Molar Solution", status = "info",
                numericInput("calc_molarity", "Target molarity (mol/L)", 0.001, min = 0),
                numericInput("calc_volume", "Final volume (L)", 0.1, min = 0),
                numericInput("calc_mw", "Molecular weight (g/mol)", 100, min = 0),
                actionButton("calc_solution_btn", "Calculate mass", class = "btn-info"),
                verbatimTextOutput("calc_solution_out")),
            box(width = 4, title = "C1V1 = C2V2", status = "info",
                numericInput("calc_c1", "Stock concentration", 10, min = 0),
                numericInput("calc_c2", "Target concentration", 1, min = 0),
                numericInput("calc_v2", "Final volume", 100, min = 0),
                actionButton("calc_dilution_btn", "Calculate stock volume", class = "btn-info"),
                verbatimTextOutput("calc_dilution_out")),
            box(width = 4, title = "Serial Dilution", status = "info",
                numericInput("calc_stock", "Starting concentration", 1000, min = 0),
                numericInput("calc_factor", "Dilution factor", 10, min = 1.01),
                numericInput("calc_steps", "Number of steps", 6, min = 1, max = 100, step = 1),
                numericInput("calc_final_volume", "Final volume per tube", 100, min = 0),
                actionButton("calc_serial_btn", "Build dilution", class = "btn-info"),
                DTOutput("calc_serial_table"))
          )
        ),

        tabItem(
          tabName = "report",
          h2("Experiment Report"),
          fluidRow(
            box(width = 4, title = "Report Metadata", status = "primary",
                textInput("report_experiment_id", "Experiment ID", value = "", placeholder = "Uses Study ID when available"),
                textInput("report_title", "Experiment title", value = "", placeholder = "Uses Study Title when available"),
                textAreaInput("report_notes", "Researcher notes", rows = 6),
                actionButton("generate_report_btn", "Generate Report Data", class = "btn-primary")),
            box(width = 8, title = "Analysis Manifest", DTOutput("report_manifest"))
          ),
          fluidRow(
            box(width = 12, title = "Download", downloadButton("download_report", "Download CSV Report", class = "btn-success"))
          )
        ),

        # Data Upload Tab
        tabItem(
          tabName = "upload",
          h2("Import & Review"),
          fluidRow(
            box(
              width = 12,
              status = "primary",
              fileInput("file_upload", "Upload Data File",
                        accept = c(".csv", ".txt", ".xlsx", ".xls"),
                        multiple = FALSE),
              tags$div(class = "well",
                h4("What should I upload?"),
                p("Use the raw export from the instrument or analysis system when possible. Do not manually rename columns just to make them fit this app."),
                tags$ul(
                  tags$li("CSV, TXT, XLSX, and XLS files are supported."),
                  tags$li("Keep one observation or measurement per row when possible."),
                  tags$li("Include identifiers such as sample, plate, well, treatment, concentration, replicate, or gene when they exist."),
                  tags$li("Keep units in their own column when possible, for example Concentration = 10 and Unit = µM."),
                  tags$li("If your format is unusual, upload it as-is and use Map & Harmonize Data before analysis.")
                ),
                p(strong("Tip: "), "Do not remove rows or replace missing values before import unless your study method specifically requires it.")
              ),
              actionButton("preview_btn", "Preview Data", class = "btn-primary"),
              actionButton("save_raw_data", "Save Raw Data", class = "btn-success"),
              hr(),
              h4("Saved Files"),
              uiOutput("saved_files_ui")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Raw Data Preview",
              DTOutput("raw_preview"),
              style = "overflow-x: scroll;"
            )
          )
        ),
        
        # Data mapping keeps the original instrument export intact while creating
        # a clearly named analysis copy. This is useful when different instruments
        # or teams use slightly different column names.
        tabItem(
          tabName = "mapping",
          h2("Map & Harmonize Data"),
          fluidRow(
            box(width = 7, title = "Column Mapping", status = "primary",
                p("Different instruments and teams often use different labels for the same measurement. Review the suggested mappings below, then apply only the fields you need."),
                uiOutput("mapping_ui"),
                actionButton("apply_mapping", "Apply Mapping", class = "btn-primary"),
                actionButton("save_harmonized_data", "Save Harmonized Copy", class = "btn-success")),
            box(width = 5, title = "Before You Map", status = "info",
                tags$ol(
                  tags$li(strong("Keep the original file unchanged."), " The app stores the raw upload separately."),
                  tags$li(strong("Map concepts, not just names."), " For example, RFU can be a Response, while Drug_Name can be Treatment."),
                  tags$li(strong("Check units."), " Concentrations can be standardized to M, mM, µM, nM, or pM."),
                  tags$li(strong("Review the preview."), " A mapping is a suggestion, not a scientific decision.")
                ),
                hr(),
                h4("Common examples"),
                tags$ul(
                  tags$li("SampleID / Sample_Name → Sample ID"),
                  tags$li("Drug / Compound / Treatment_Group → Treatment"),
                  tags$li("Conc_uM / Dose → Concentration"),
                  tags$li("RFU / OD / Absorbance → Response"),
                  tags$li("Rep / Replicate_ID → Replicate")
                ),
                selectInput("mapping_conc_target_unit", "Standard concentration unit",
                            choices = c("Do not convert" = "", "M", "mM", "µM", "nM", "pM"),
                            selected = "")
            )
          ),
          fluidRow(
            box(width = 6, title = "Mapping Suggestions", DTOutput("mapping_table")),
            box(width = 6, title = "Harmonized Preview", DTOutput("harmonized_preview"),
                style = "overflow-x: auto;")
          ),
          fluidRow(
            box(width = 12, title = "Data Quality Checks", status = "warning",
                DTOutput("harmonized_quality"),
                helpText("REVIEW means the app found something worth checking. It does not mean the experiment is invalid."))
          )
        ),

        # Study setup: this is the context used throughout an analysis session.
        tabItem(
          tabName = "study_setup",
          h2("Study Setup"),
          fluidRow(
            box(width = 6, title = "Study Information", status = "primary",
                textInput("study_id", "Study / Experiment ID", value = "", placeholder = "e.g. EXP-2026-0042"),
                textInput("study_title", "Study Title", value = "", placeholder = "Short descriptive title"),
                textInput("study_program", "Program / Project", value = "", placeholder = "Optional project or program"),
                selectInput("study_status", "Status", choices = c("Draft", "In Progress", "Review", "Complete")),
                textAreaInput("study_notes", "Study Notes", rows = 5, placeholder = "Record relevant experimental context, assumptions, or deviations."),
                actionButton("save_study_context", "Save Study Context", class = "btn-primary")
            ),
            box(width = 6, title = "Recommended Workflow", status = "info",
                tags$ol(
                  tags$li("Set the study context and experimental metadata."),
                  tags$li("Import the raw dataset and review its structure."),
                  tags$li("Validate data quality before processing."),
                  tags$li("Configure the analysis method and process the data."),
                  tags$li("Review QC, statistics, plots, and exceptions."),
                  tags$li("Export results and generate the experiment manifest.")
                ),
                hr(), h4("Current session"), verbatimTextOutput("study_context_status")
            )
          )
        ),
        
        # Plate Processing Tab
        tabItem(
          tabName = "process",
          h2("Plate Data Processing"),
          fluidRow(
            box(
              width = 12,
              status = "info",
              h4("Processing Options"),
              p("Use the dataset from Import & Review. If your file uses different labels, map it first. Keeping one import path avoids accidental analysis of a different file."),
              uiOutput("plate_config_ui"),
              uiOutput("column_selectors"),
              actionButton("process_btn", "Process Plate Data", class = "btn-info"),
              actionButton("save_processed_data", "Save Processed Data", class = "btn-success")
            )
          ),
          fluidRow(
            box(
              width = 6,
              title = "Beads Plate Layout",
              DTOutput("beads_layout"),
              div(style = "display:inline-block; float:right", 
                  downloadButton("dl_beads", "Download", class = "btn-sm"))
            ),
            box(
              width = 6,
              title = "Cells Plate Layout",
              DTOutput("cells_layout"),
              div(style = "display:inline-block; float:right", 
                  downloadButton("dl_cells", "Download", class = "btn-sm"))
            )
          ),
          fluidRow(
            box(
              width = 6,
              title = "Normalized Beads",
              DTOutput("norm_beads_layout"),
              div(style = "display:inline-block; float:right", 
                  downloadButton("dl_norm_beads", "Download", class = "btn-sm"))
            ),
            box(
              width = 6,
              title = "Adjusted Cells",
              DTOutput("adj_cells_layout"),
              div(style = "display:inline-block; float:right", 
                  downloadButton("dl_adj_cells", "Download", class = "btn-sm"))
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Processing Log",
              verbatimTextOutput("process_log")
            )
          )
        ),
        
        # Results Tab
        tabItem(
          tabName = "results",
          h2("Analysis Results"),
          fluidRow(
            box(
              width = 12,
              status = "success",
              h4("Plate Statistics"),
              DTOutput("plate_stats_table"),
              actionButton("save_plate_stats", "Save Plate Stats", class = "btn-success")
            )
          ),
          fluidRow(
            box(
              width = 6,
              title = "Beads Heatmap",
              plotOutput("beads_heatmap")
            ),
            box(
              width = 6,
              title = "Adjusted Cells Heatmap",
              plotOutput("adj_cells_heatmap")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Complete Results",
              DTOutput("complete_results"),
              actionButton("save_complete_results", "Save Complete Results", class = "btn-success")
            )
          )
        ),
        
        # Kill Rate Analysis Tab
        tabItem(
          tabName = "killrate",
          h2("Kill Rate Analysis"),
          fluidRow(
            box(
              width = 12,
              status = "info",
              h4("Analysis Parameters"),
              radioButtons("killrate_data_source", "Data Source:",
                           choices = c("Use processed data" = "processed", 
                                       "Upload new file" = "upload"),
                           selected = "processed"),
              conditionalPanel(
                condition = "input.killrate_data_source == 'upload'",
                fileInput("killrate_file_upload", "Upload Plate Data File",
                          accept = c(".csv", ".txt", ".xlsx", ".xls"),
                          multiple = FALSE)
              ),
              p("This analysis identifies wells where the selected row value is greater than the majority of values above it in the same column."),
              p("For these wells, we calculate an average of qualified values, then compute kill rate as (1-(cell/avg))*100"),
              uiOutput("reference_row_ui"),
              actionButton("calc_killrate", "Calculate Kill Rates", class = "btn-info"),
              actionButton("save_killrate_data", "Save Kill Rate Data", class = "btn-success")
            )
          ),
          fluidRow(
            box(
              width = 6,
              title = "Qualified Reference Values",
              DTOutput("qualified_ref_table"),
              div(style = "display:inline-block; float:right", 
                  downloadButton("dl_qualified_ref", "Download", class = "btn-sm"))
            ),
            box(
              width = 6,
              title = "Reference Value Statistics",
              verbatimTextOutput("ref_stats")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Kill Rate Results",
              DTOutput("killrate_table"),
              div(style = "display:inline-block; float:right", 
                  downloadButton("dl_killrate", "Download", class = "btn-sm"))
            )
          )
        ),
        
        # Cytokine Profile Tab - Completely redesigned
        tabItem(
          tabName = "cytokine",
          h2("Cytokine Profile Analysis"),
          fluidRow(
            box(
              width = 12,
              status = "info",
              h4("Data Input"),
              radioButtons("cytokine_data_source", "Data Source:",
                           choices = c("Use processed data" = "processed", 
                                       "Upload new file" = "upload"),
                           selected = "processed"),
              conditionalPanel(
                condition = "input.cytokine_data_source == 'upload'",
                fileInput("cytokine_file_upload", "Upload Cytokine Data File",
                          accept = c(".csv", ".txt", ".xlsx", ".xls"),
                          multiple = FALSE)
              ),
              actionButton("analyze_cytokines", "Analyze Cytokine Data", class = "btn-info"),
              actionButton("save_cytokine_data", "Save Cytokine Data", class = "btn-success")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Standard Curve Configuration",
              status = "primary",
              uiOutput("cytokine_std_ui")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Cytokine Analysis Results",
              DTOutput("cytokine_results_table"),
              plotlyOutput("cytokine_plot"),
              downloadButton("download_cytokine", "Download Results")
            )
          )
        ),
        
        # Annotations Tab - Redesigned with table view
        tabItem(
          tabName = "annotations",
          h2("Data Annotations"),
          fluidRow(
            box(
              width = 12,
              status = "primary",
              solidHeader = TRUE,
              h4("Select Dataset to Annotate"),
              radioButtons("annotation_data_source", "Data Source:",
                           choices = c("Use processed data" = "processed", 
                                       "Upload new file" = "upload"),
                           selected = "processed"),
              conditionalPanel(
                condition = "input.annotation_data_source == 'upload'",
                fileInput("annotation_file_upload", "Upload Data File",
                          accept = c(".csv", ".txt", ".xlsx", ".xls"),
                          multiple = FALSE)
              ),
              uiOutput("annotation_dataset_ui"),
              actionButton("save_annotated_data", "Save Annotated Data", class = "btn-success")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Annotated Data",
              status = "info",
              solidHeader = TRUE,
              DTOutput("annotation_table"),
              style = "overflow-x: scroll;"
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Add Annotation",
              status = "warning",
              solidHeader = TRUE,
              textAreaInput("annotation_text", "Annotation Text:", 
                            rows = 2, width = "100%", resize = "vertical"),
              actionButton("add_annotation", "Add Annotation", 
                           class = "btn-primary", icon = icon("plus")),
              actionButton("clear_annotation", "Clear Annotation", 
                           class = "btn-danger", icon = icon("eraser"))
            )
          )
        ),
        
        # File Operations Tab
        tabItem(
          tabName = "file_ops",
          h2("Data Management"),
          fluidRow(
            box(
              width = 12,
              status = "primary",
              h4("Combine Multiple Files"),
               p("Append Rows is the safest default when files share a schema. Joins use matching column names, so review the result before saving."),
              fileInput("merge_files", "Upload Files to Combine",
                        multiple = TRUE,
                        accept = c(".csv", ".txt", ".xlsx", ".xls")),
              radioButtons("merge_method", "Merge Method:",
                           choices = c("Full Join (all columns)" = "full",
                                       "Inner Join (common columns)" = "inner",
                                       "Left Join (first file's columns)" = "left",
                                       "Right Join (last file's columns)" = "right",
                                       "Bind Rows (stack tables)" = "bind_rows",
                                       "Bind Columns (side by side)" = "bind_cols"),
                           selected = "bind_rows"),
              actionButton("merge_btn", "Combine Files", class = "btn-primary"),
              actionButton("save_merged_data", "Save Merged Data", class = "btn-success")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Combined Data Preview",
              DTOutput("merged_preview"),
              style = "overflow-x: scroll;"
            )
          )
        ),
        
        # Export Tab
        tabItem(
          tabName = "export",
          h2("Export Results"),
          fluidRow(
            box(
              width = 12,
              status = "primary",
              h4("Export Options"),
              uiOutput("export_table_selector"),
              selectInput("export_format", "Export Format:",
                          choices = c("Excel", "CSV", "TSV")),
              textInput("export_filename", "File Name (without extension):",
                        value = paste0("plate_results_", Sys.Date())),
              downloadButton("download_results", "Download Results",
                             class = "btn-success")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Data Preview",
              DTOutput("export_preview")
            )
          )
        ),
        
        # User Management Tab (Admin Only)
        tabItem(
          tabName = "user_mgmt",
          h2("User Management"),
          fluidRow(
            box(
              width = 12,
              title = "User List",
              status = "primary",
              DTOutput("user_table"),
              actionButton("refresh_users", "Refresh List", icon = icon("sync"))
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "User Actions",
              status = "info",
              selectInput("selected_user", "Select User:", choices = NULL),
              passwordInput("current_pw_admin", "Admin Password (for changes)"),
              passwordInput("new_pw1", "New Password"),
              passwordInput("new_pw2", "Confirm New Password"),
              actionButton("change_pw_admin", "Change Password", icon = icon("key")),
              textOutput("pw_change_msg_admin")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Add New User (Admin Only)",
              status = "danger",
              collapsible = TRUE,
              collapsed = TRUE,
              textInput("new_user_name", "Full Name"),
              textInput("new_user_id", "Username"),
              selectInput("new_user_role", "Role", 
                          choices = c("standard" = "standard", "admin" = "admin")),
              passwordInput("new_user_pw", "Temporary Password"),
              actionButton("create_user", "Create User", icon = icon("save"))
            )
          )
        ),
        
        # User Settings Tab
        tabItem(
          tabName = "user_settings",
          h2("Personal Settings"),
          fluidRow(
            box(
              width = 6,
              title = "Account Settings",
              status = "primary",
              solidHeader = TRUE,
              passwordInput("current_pw_user", "Current Password"),
              passwordInput("new_pw1_user", "New Password"),
              passwordInput("new_pw2_user", "Confirm New Password"),
              actionButton("change_pw_user", "Change Password", 
                           class = "btn-primary", icon = icon("key")),
              textOutput("pw_change_msg_user")
            ),
            box(
              width = 6,
              title = "Display Preferences",
              status = "info",
              solidHeader = TRUE,
              selectInput("theme_pref", "Theme:", 
                          choices = c("Default", "Dark", "Light", "Cosmo", "Flatly")),
              numericInput("rows_per_page", "Rows per page in tables:", 
                           value = 10, min = 5, max = 100),
              checkboxInput("compact_mode", "Compact display mode", value = FALSE),
              actionButton("save_prefs", "Save Preferences", class = "btn-primary")
            )
          ),
          fluidRow(
            box(
              width = 12,
              title = "Saved Analyses",
              status = "info",
              solidHeader = TRUE,
              DTOutput("user_saved_analyses"),
              actionButton("load_analysis", "Load Selected", 
                           class = "btn-info", icon = icon("folder-open")),
              actionButton("delete_analysis", "Delete Selected", 
                           class = "btn-danger", icon = icon("trash"))
            )
          )
        )
      )
    )
  )
  
  server <- function(input, output, session) {
    # Initialize user database.
    # Never ship credentials with the repository. On a fresh deployment, set
    # RDLAB_ADMIN_PASSWORD in the server environment before starting the app.
    if (file.exists(USER_DB_PATH)) {
      user_base <- readRDS(USER_DB_PATH)
    } else {
      # First launch should be easy for a local researcher, but we still avoid
      # shipping a known password in the repository. A deployment can provide
      # its own password through RDLAB_ADMIN_PASSWORD. For a local first run,
      # generate a one-time password and print it to the R console.
      admin_password <- Sys.getenv("RDLAB_ADMIN_PASSWORD")
      generated_password <- FALSE

      if (!nzchar(admin_password)) {
        password_chars <- c(LETTERS, letters, 0:9)
        admin_password <- paste0(sample(password_chars, 20, replace = TRUE), collapse = "")
        generated_password <- TRUE
      }

      user_base <- tibble(
        user = "admin",
        password = sodium::password_store(admin_password),
        permissions = "admin",
        name = "Administrator",
        created = as.character(Sys.time()),
        last_login = NA_character_,
        active = TRUE
      )
      saveRDS(user_base, USER_DB_PATH)

      if (generated_password) {
        cat("\n============================================================\n")
        cat("R&D LAB AUTOMATION TOOL - FIRST RUN\n")
        cat("============================================================\n")
        cat("Username: admin\n")
        cat("Temporary first-run password:", admin_password, "\n")
        cat("Save this password. Change it after signing in if needed.\n")
        cat("The password is stored only as a secure hash in user_db.rds.\n")
        cat("============================================================\n\n")
      }
    }
    
    # Reactive values
    rv <- reactiveValues(
      user_base = user_base,
      raw_data = NULL,
      processed_data = NULL,
      plate_stats = NULL,
      normalized_data = NULL,
      process_log = NULL,
      plate_layouts = list(),
      merged_data = NULL,
      user_files = NULL,
      qualified_ref = NULL,
      avg_ref = NULL,
      kill_rates = NULL,
      cytokine_data = NULL,
      cytokine_std_curves = NULL,
      annotations = list(),
      user_saved_analyses = NULL,
      annotated_data = NULL,
      qc_metrics = NULL,
      stats_summary = NULL,
      stats_result = NULL,
      curve_fit = NULL,
      report_manifest = NULL
    )
    
    # Authentication
    logout_init <- shinyauthr::logoutServer(
      id = "logout",
      active = reactive(credentials()$user_auth)
    )
    
    credentials <- shinyauthr::loginServer(
      id = "login",
      data = user_base,
      user_col = "user",
      pwd_col = "password",
      sodium_hashed = TRUE,
      log_out = reactive(logout_init())
    )
    
    # User interface controls
    output$is_admin <- reactive({
      req(credentials()$user_auth)
      user_info <- rv$user_base %>% filter(user == credentials()$info$user)
      user_info$permissions == "admin"
    })
    outputOptions(output, "is_admin", suspendWhenHidden = FALSE)
    
    output$user_name <- renderText({
      req(credentials()$user_auth)
      user_info <- rv$user_base %>% filter(user == credentials()$info$user)
      user_info$name
    })

    # Study metadata stays separate from raw data so changing a file does not erase context.
    rv$study_context <- reactiveValues(data = list())
    observeEvent(input$save_study_context, {
      req(credentials()$user_auth)
      rv$study_context$data <- list(id = trimws(input$study_id), title = trimws(input$study_title),
        program = trimws(input$study_program), status = input$study_status, notes = input$study_notes, updated = Sys.time())
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
      saveRDS(rv$study_context$data, file.path(user_dir, "study_context.rds"))
      showNotification("Study context saved.", type = "message")
    })

    output$study_context_status <- renderPrint({
      ctx <- rv$study_context$data
      if (!length(ctx)) { cat("No study context saved for this session."); return() }
      cat("Study:", ifelse(nzchar(ctx$id), ctx$id, "Not specified"), "\n")
      cat("Title:", ifelse(nzchar(ctx$title), ctx$title, "Not specified"), "\n")
      cat("Status:", ctx$status, "\n")
      if (nzchar(ctx$program)) cat("Program:", ctx$program, "\n")
    })
    
    # Tab visibility control - hide all tabs before login
    observe({
      # Hide all tabs initially
      items <- c("dashboard", "upload", "mapping", "process", "results", "scientific_qc", "assay_stats", "calculators", "report", "killrate", "file_ops", 
                 "export", "user_mgmt", "study_setup", "cytokine", "annotations", "user_settings")
      
      for (item in items) {
        hideTab(inputId = "sidebar", target = item)
      }
      
      # Show tabs after login
      if (!is.null(credentials()$user_auth) && credentials()$user_auth) {
        # Always show these tabs for authenticated users
        showTab(inputId = "sidebar", target = "dashboard")
        showTab(inputId = "sidebar", target = "upload")
        showTab(inputId = "sidebar", target = "process")
        showTab(inputId = "sidebar", target = "results")
        showTab(inputId = "sidebar", target = "scientific_qc")
        showTab(inputId = "sidebar", target = "assay_stats")
        showTab(inputId = "sidebar", target = "calculators")
        showTab(inputId = "sidebar", target = "report")
        showTab(inputId = "sidebar", target = "killrate")
        showTab(inputId = "sidebar", target = "cytokine")
        showTab(inputId = "sidebar", target = "annotations")
        showTab(inputId = "sidebar", target = "file_ops")
        showTab(inputId = "sidebar", target = "export")
        showTab(inputId = "sidebar", target = "study_setup")
        showTab(inputId = "sidebar", target = "user_settings")
        
        # Only show user management to admins
        if (credentials()$info$permissions == "admin") {
          showTab(inputId = "sidebar", target = "user_mgmt")
        }
        
        updateTabItems(session, "sidebar", "dashboard")
      }
    })
    
    # Update last login time
    observeEvent(credentials()$user_auth, {
      req(credentials()$user_auth)
      rv$user_base <- rv$user_base %>%
        mutate(
          last_login = ifelse(user == credentials()$info$user, 
                              as.character(Sys.time()), 
                              last_login)
        )
      saveRDS(rv$user_base, USER_DB_PATH)
      
      # Initialize user directory
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
    })
    
    # File upload handling
    observeEvent(input$file_upload, {
      req(input$file_upload)
      tryCatch({
        ext <- tools::file_ext(input$file_upload$name)
        rv$raw_data <- switch(ext,
                              "csv" = read_csv(input$file_upload$datapath),
                              "xlsx" = read_excel(input$file_upload$datapath),
                              "xls" = read_excel(input$file_upload$datapath),
                              "txt" = read_tsv(input$file_upload$datapath),
                              stop("Invalid file type")
        )
        # A new upload starts a fresh data stage. Keeping the previous mapping
        # would be confusing and could accidentally apply the wrong schema.
        rv$harmonized_data <- NULL
        rv$processed_data <- NULL
        rv$normalized_data <- NULL
        rv$plate_stats <- NULL
        showNotification("File uploaded successfully. Review Map & Harmonize Data before analysis.", type = "message")
      }, error = function(e) {
        showNotification(paste("Error uploading file:", e$message), type = "error")
      })
    })
    
    # Save raw data
    observeEvent(input$save_raw_data, {
      req(rv$raw_data, credentials()$user_auth)
      
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
      
      filename <- paste0("raw_data_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
      saveRDS(rv$raw_data, file.path(user_dir, filename))
      showNotification(paste("Raw data saved as", filename), type = "message")
    })
    
    # Data preview
    output$raw_preview <- renderDT({
      req(rv$raw_data)
      datatable(head(rv$raw_data, 20), options = list(scrollX = TRUE))
    })
    
    # Saved files UI
    output$saved_files_ui <- renderUI({
      req(credentials()$user_auth)
      
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) {
        return(p("No saved files yet"))
      }
      
      files <- list.files(user_dir, pattern = "\\.rds$")
      if (length(files) == 0) {
        return(p("No saved files yet"))
      }
      
      tagList(
        selectInput("saved_file_select", "Choose a saved file:", choices = files),
        actionButton("load_saved", "Load Selected File", icon = icon("folder-open")),
        actionButton("delete_saved", "Delete Selected File", icon = icon("trash"))
      )
    })
    
    # Load saved file
    observeEvent(input$load_saved, {
      req(input$saved_file_select, credentials()$info$user)
      
      file_path <- file.path(USER_DATA_DIR, credentials()$info$user, input$saved_file_select)
      
      tryCatch({
        loaded_data <- readRDS(file_path)
        
        if (grepl("raw_data", input$saved_file_select)) {
          rv$raw_data <- loaded_data
          showNotification("Raw data loaded", type = "message")
        } else if (grepl("processed_data", input$saved_file_select)) {
          rv$processed_data <- loaded_data
          showNotification("Processed data loaded", type = "message")
        } else if (grepl("plate_stats", input$saved_file_select)) {
          rv$plate_stats <- loaded_data
          showNotification("Plate stats loaded", type = "message")
        }
      }, error = function(e) {
        showNotification(paste("Error loading file:", e$message), type = "error")
      })
    })
    
    # Delete saved file
    observeEvent(input$delete_saved, {
      req(input$saved_file_select, credentials()$info$user)
      
      file_path <- file.path(USER_DATA_DIR, credentials()$info$user, input$saved_file_select)
      if (file.exists(file_path)) {
        file.remove(file_path)
        showNotification("File deleted", type = "message")
      }
    })
    
    # Plate configuration UI
    output$plate_config_ui <- renderUI({
      req(mapping_data())
      fluidRow(
        column(4,
               numericInput("num_sets", "Number of Plate Sets:",
                            value = 1, min = 1, max = 100)
        ),
        column(4,
               numericInput("num_plates", "Number of Plates per Set:",
                            value = 1, min = 1, max = 100)
        ),
        column(4,
               selectInput("wells_per_plate", "Wells per Plate:",
                           choices = c("24" = 24, "48" = 48, "96" = 96,
                                       "384" = 384, "1536" = 1536),
                           selected = 96)
        )
      )
    })
    
    mapping_data <- reactive({
      if (!is.null(rv$harmonized_data)) rv$harmonized_data else rv$raw_data
    })

    # Column selection UI
    output$column_selectors <- renderUI({
      dat <- mapping_data()
      req(dat)
      cols <- names(dat)
      
      tagList(
        helpText("Map & Harmonize can create standard fields such as Well, Sample ID, Plate ID, and Treatment. Use those standardized fields here when available."),
        fluidRow(
          column(3,
                 selectInput("well_col", "Well Column (preferred)", 
                             choices = c("None" = "", cols),
                             selected = if ("Well" %in% cols) "Well" else "")
          ),
          column(3,
                 selectInput("sample_col", "Sample Name Column", 
                             choices = c("Select column..." = "", cols),
                             selected = if ("Sample ID" %in% cols) "Sample ID" else "")
          ),
          column(3,
                 selectInput("beads_col", "Beads Count Column", 
                             choices = c("Select column..." = "", cols),
                             selected = if ("Beads" %in% cols) "Beads" else "")
          ),
          column(3,
                 selectInput("cells_col", "Cells Count Column", 
                             choices = c("Select column..." = "", cols),
                             selected = if ("Cells" %in% cols) "Cells" else "")
          )
        ),
        fluidRow(
          column(6,
                 selectInput("plate_col", "Plate Column (optional)", 
                             choices = c("None" = "", cols),
                             selected = if ("Plate ID" %in% cols) "Plate ID" else "")
          ),
          column(6,
                 selectInput("set_col", "Set Column (optional)", 
                             choices = c("None" = "", cols),
                             selected = if ("Set ID" %in% cols) "Set ID" else "")
          )
        )
      )
    })
    
    # Process data
    observeEvent(input$process_btn, {
      dat_source <- mapping_data()
      req(dat_source, input$beads_col, input$cells_col)
      if (is.null(input$well_col) || !nzchar(input$well_col)) req(input$sample_col)

      tryCatch({
        wells_per_plate <- input$wells_per_plate
        total_sets <- input$num_sets
        plates_per_set <- input$num_plates
        total_wells <- nrow(dat_source)
        expected_wells <- total_sets * plates_per_set * wells_per_plate

        if (total_wells != expected_wells) {
          showNotification(
            paste("Data contains", total_wells, "rows; the selected plate layout expects",
                  expected_wells, "rows. Processing will continue, but review the layout."),
            type = "warning", duration = 10
          )
        }

        # Convert measurements explicitly so Excel-formatted numbers do not
        # quietly remain character values and contaminate downstream analysis.
        processed <- dat_source %>%
          mutate(
            Well = if (!is.null(input$well_col) && nzchar(input$well_col))
              toupper(parse_well_identifier(.data[[input$well_col]]))
            else
              toupper(stringr::str_extract(as.character(.data[[input$sample_col]]), "[A-P]\\d{1,2}")),
            Row = stringr::str_extract(Well, "[A-P]"),
            Column = as.numeric(stringr::str_extract(Well, "\\d+")),
            Beads = suppressWarnings(as.numeric(.data[[input$beads_col]])),
            Cells = suppressWarnings(as.numeric(.data[[input$cells_col]]))
          )

        if (input$plate_col != "") {
          processed <- processed %>% mutate(Plate = as.factor(.data[[input$plate_col]]))
        } else {
          processed <- processed %>%
            mutate(Plate = as.factor(rep(1:plates_per_set,
                                         each = wells_per_plate,
                                         length.out = n())))
        }

        if (input$set_col != "") {
          processed <- processed %>% mutate(Set = as.factor(.data[[input$set_col]]))
        } else {
          processed <- processed %>%
            mutate(Set = as.factor(rep(1:total_sets,
                                       each = plates_per_set * wells_per_plate,
                                       length.out = n())))
        }

        # Run the scientific normalization through the tested core method.
        method <- if (input$outlier_method == "None") "MAD" else input$outlier_method
        threshold <- if (input$outlier_method == "None") 1e12 else input$outlier_threshold

        normalized <- normalize_plate(
          processed,
          beads_col = "Beads",
          cells_col = "Cells",
          outlier_method = method,
          outlier_threshold = threshold,
          normalization = input$normalization_method
        )

        if (input$outlier_method == "None") {
          normalized$Beads_Outlier <- FALSE
          normalized$Cells_Outlier <- FALSE
        }

        # Keep the familiar well-by-well layout separate from the long-form
        # results so researchers can inspect either representation.
        create_plate_layout <- function(data, value_col) {
          data %>%
            select(Set, Plate, Row, Column, !!sym(value_col)) %>%
            filter(!is.na(Row), !is.na(Column)) %>%
            pivot_wider(names_from = Column, values_from = !!sym(value_col),
                        values_fill = NA) %>%
            arrange(Set, Plate, Row)
        }

        rv$plate_layouts <- list(
          beads = create_plate_layout(normalized, "Beads"),
          cells = create_plate_layout(normalized, "Cells"),
          norm_beads = create_plate_layout(normalized, "Norm_Beads"),
          adj_cells = create_plate_layout(normalized, "Adjusted_Cells")
        )

        plate_stats <- plate_qc_summary(normalized)

        rv$processed_data <- processed
        rv$normalized_data <- normalized
        rv$plate_stats <- plate_stats

        qc_issues <- validation_report(normalized)
        rv$process_log <- paste(
          "Processing completed successfully.",
          paste0("Normalization: ", input$normalization_method, "."),
          paste0("Outlier method: ", input$outlier_method, "."),
          if (length(qc_issues)) paste0("Review: ", paste(qc_issues, collapse = " "))
          else "Basic validation checks passed."
        )

        showNotification("Data processed successfully", type = "message")
      }, error = function(e) {
        rv$process_log <- paste("Processing error:", e$message)
        showNotification(paste("Error processing data:", e$message), type = "error")
      })
    })

    # ---------------- Data mapping and harmonization ----------------
    output$mapping_ui <- renderUI({
      dat <- rv$raw_data
      req(dat)
      suggestions <- suggest_column_mapping(dat)
      tagList(
        lapply(seq_len(nrow(suggestions)), function(i) {
          target <- suggestions$Standard_Field[i]
          selected <- suggestions$Source_Column[i]
          selectInput(
            inputId = paste0("map_", make.names(target)),
            label = target,
            choices = c("Do not map" = "", names(dat)),
            selected = if (nzchar(selected)) selected else ""
          )
        })
      )
    })

    mapping_reactive <- reactive({
      dat <- rv$raw_data
      req(dat)
      fields <- standard_data_fields()
      rows <- lapply(fields, function(target) {
        value <- input[[paste0("map_", make.names(target))]] %||% ""
        data.frame(Standard_Field = target, Source_Column = value,
                   stringsAsFactors = FALSE)
      })
      dplyr::bind_rows(rows)
    })

    output$mapping_table <- renderDT({
      dat <- rv$raw_data
      req(dat)
      suggestion <- suggest_column_mapping(dat)
      datatable(suggestion, options = list(pageLength = 15, scrollX = TRUE),
                rownames = FALSE)
    })

    observeEvent(input$apply_mapping, {
      dat <- rv$raw_data
      req(dat)
      mapping <- mapping_reactive()
      tryCatch({
        harmonized <- harmonize_dataset(
          dat, mapping,
          concentration_target_unit = input$mapping_conc_target_unit %||% ""
        )
        rv$harmonized_data <- harmonized
        showNotification(
          paste("Mapping applied. The original upload remains unchanged.",
                ncol(harmonized), "columns are available in the harmonized dataset."),
          type = "message", duration = 6
        )
      }, error = function(e) {
        showNotification(paste("Mapping could not be applied:", e$message),
                         type = "error", duration = 8)
      })
    })

    observeEvent(input$save_harmonized_data, {
      req(rv$harmonized_data, credentials()$user_auth)
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
      filename <- paste0("harmonized_data_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
      saveRDS(rv$harmonized_data, file.path(user_dir, filename))
      showNotification(paste("Saved harmonized copy as", filename), type = "message")
    })

    output$harmonized_preview <- renderDT({
      dat <- rv$harmonized_data
      req(dat)
      datatable(utils::head(dat, 25), options = list(scrollX = TRUE, pageLength = 10),
                rownames = FALSE)
    })

    output$harmonized_quality <- renderDT({
      dat <- rv$harmonized_data %||% rv$raw_data
      req(dat)
      datatable(data_quality_summary(dat), options = list(dom = "t"),
                rownames = FALSE)
    })

    # Scientific QC helpers use either processed data or the latest upload.
    analysis_data <- reactive({
      # Prefer the latest processed results, then the harmonized dataset, and
      # finally the untouched upload. This keeps each stage predictable.
      if (!is.null(rv$normalized_data)) rv$normalized_data
      else if (!is.null(rv$harmonized_data)) rv$harmonized_data
      else rv$raw_data
    })

    output$qc_column_ui <- renderUI({
      dat <- analysis_data(); req(dat)
      selectInput("qc_value_col", "Measurement column", choices = names(dat), selected = if ("Adjusted_Cells" %in% names(dat)) "Adjusted_Cells" else names(dat)[1])
    })

    observeEvent(input$run_qc, {
      dat <- analysis_data(); req(dat, input$qc_value_col)
      tryCatch({
        rv$qc_metrics <- qc_metrics(dat, input$qc_value_col, cv_limit = input$qc_cv_limit, missing_limit = input$qc_missing_limit)
        showNotification("QC completed. Review metrics before accepting the dataset.", type = "message")
      }, error = function(e) showNotification(paste("QC error:", e$message), type = "error"))
    })

    output$qc_metrics_table <- renderDT({
      req(rv$qc_metrics)
      datatable(rv$qc_metrics, rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
    })

    output$qc_message <- renderPrint({
      req(rv$qc_metrics)
      review <- rv$qc_metrics$Metric[rv$qc_metrics$Status == "REVIEW"]
      if (length(review)) cat("REVIEW REQUIRED:\n", paste(review, collapse = ", "), "\n\nThese flags are warnings, not automatic exclusions. Review the raw data and assay context before deciding what to exclude.\n")
      else cat("QC checks passed the configured warning limits. This does not replace scientific review of controls, assay validity, or protocol-specific acceptance criteria.\n")
    })

    output$stats_column_ui <- renderUI({
      dat <- analysis_data(); req(dat)
      numeric_choices <- names(dat)[vapply(dat, function(x) is.numeric(x) || is.character(x), logical(1))]
      group_choices <- names(dat)
      tagList(
        selectInput("stats_value_col", "Measurement", choices = numeric_choices),
        selectInput("stats_group_col", "Grouping variable", choices = group_choices)
      )
    })

    observeEvent(input$run_stats, {
      dat <- analysis_data(); req(dat, input$stats_value_col, input$stats_group_col)
      tryCatch({
        rv$stats_summary <- assay_summary(dat, input$stats_value_col, input$stats_group_col)
        rv$stats_result <- choose_statistical_test(dat, input$stats_value_col, input$stats_group_col, input$stats_test)
        showNotification("Statistical analysis completed. Inspect assumptions and group sizes before interpretation.", type = "message")
      }, error = function(e) showNotification(paste("Statistics error:", e$message), type = "error"))
    })

    output$stats_summary_table <- renderDT({ req(rv$stats_summary); datatable(rv$stats_summary, rownames = FALSE, options = list(scrollX = TRUE)) })
    output$stats_output <- renderPrint({ req(rv$stats_result); print(rv$stats_result) })

    output$curve_column_ui <- renderUI({
      dat <- analysis_data(); req(dat)
      tagList(
        selectInput("curve_conc_col", "Concentration column", choices = names(dat)),
        selectInput("curve_response_col", "Response column", choices = names(dat))
      )
    })

    observeEvent(input$fit_4pl_btn, {
      dat <- analysis_data(); req(dat, input$curve_conc_col, input$curve_response_col)
      tryCatch({
        fit <- fit_4pl(suppressWarnings(as.numeric(dat[[input$curve_conc_col]])), suppressWarnings(as.numeric(dat[[input$curve_response_col]])))
        rv$curve_fit <- fit
        showNotification("4PL fit completed.", type = "message")
      }, error = function(e) showNotification(paste("4PL error:", e$message), type = "error"))
    })

    output$curve_plot <- renderPlot({
      req(rv$curve_fit)
      d <- rv$curve_fit$data
      ggplot(d, aes(x = Concentration, y = Response)) +
        geom_point() +
        geom_line(aes(y = Fitted), linewidth = 0.8) +
        scale_x_log10() +
        labs(title = paste0("4PL dose-response fit, R² = ", round(rv$curve_fit$r_squared, 4)), x = "Concentration", y = "Response") +
        theme_minimal()
    })
    output$curve_results <- renderDT({ req(rv$curve_fit); datatable(rv$curve_fit$data, rownames = FALSE, options = list(scrollX = TRUE)) })

    observeEvent(input$calc_solution_btn, {
      mass <- solution_from_molarity(input$calc_molarity, input$calc_volume, input$calc_mw)
      output$calc_solution_out <- renderPrint({ cat("Required mass:", signif(mass, 6), "g\n") })
    })
    observeEvent(input$calc_dilution_btn, {
      v1 <- dilution_volume(input$calc_c1, input$calc_c2, input$calc_v2)
      output$calc_dilution_out <- renderPrint({ cat("Stock volume:", signif(v1, 6), "units of volume\n", "Diluent volume:", signif(input$calc_v2 - v1, 6), "units of volume\n") })
    })
    observeEvent(input$calc_serial_btn, {
      tryCatch({
        output$calc_serial_table <- renderDT(datatable(serial_dilution_table(input$calc_stock, input$calc_factor, input$calc_steps, input$calc_final_volume), rownames = FALSE))
      }, error = function(e) showNotification(paste("Dilution error:", e$message), type = "error"))
    })

    observeEvent(input$generate_report_btn, {
      dat <- analysis_data(); req(dat)
      manifest <- data.frame(
        Item = c("Experiment ID", "Title", "Generated", "User", "Rows", "Columns", "Data objects", "Notes"),
        Value = c(input$report_experiment_id, input$report_title, as.character(Sys.time()), credentials()$info$user,
                  nrow(dat), ncol(dat), paste(c(if (!is.null(rv$raw_data)) "raw", if (!is.null(rv$normalized_data)) "normalized", if (!is.null(rv$plate_stats)) "plate_qc"), collapse = ", "), input$report_notes),
        stringsAsFactors = FALSE
      )
      rv$report_manifest <- manifest
      showNotification("Report manifest generated. It records the analysis context without modifying the source data.", type = "message")
    })
    output$report_manifest <- renderDT({ req(rv$report_manifest); datatable(rv$report_manifest, rownames = FALSE, options = list(scrollX = TRUE)) })
    output$download_report <- downloadHandler(
      filename = function() paste0("rdlab_report_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv"),
      content = function(file) {
        dat <- rv$report_manifest
        if (is.null(dat)) dat <- data.frame(Item = "Status", Value = "Generate the report first.")
        write.csv(dat, file, row.names = FALSE, na = "")
      }
    )

    # Save processed data
    observeEvent(input$save_processed_data, {
      req(rv$processed_data, credentials()$user_auth)
      
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
      
      filename <- paste0("processed_data_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
      saveRDS(rv$processed_data, file.path(user_dir, filename))
      showNotification(paste("Processed data saved as", filename), type = "message")
    })
    
    # Save plate stats
    observeEvent(input$save_plate_stats, {
      req(rv$plate_stats, credentials()$user_auth)
      
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
      
      filename <- paste0("plate_stats_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
      saveRDS(rv$plate_stats, file.path(user_dir, filename))
      showNotification(paste("Plate stats saved as", filename), type = "message")
    })
    
    # Save complete results
    observeEvent(input$save_complete_results, {
      req(rv$normalized_data, credentials()$user_auth)
      
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
      
      filename <- paste0("complete_results_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
      saveRDS(rv$normalized_data, file.path(user_dir, filename))
      showNotification(paste("Complete results saved as", filename), type = "message")
    })
    
    # Plate layout outputs
    output$beads_layout <- renderDT({
      req(rv$plate_layouts$beads)
      datatable(rv$plate_layouts$beads, 
                options = list(scrollX = TRUE, pageLength = 10)) %>%
        formatRound(columns = 3:ncol(rv$plate_layouts$beads), digits = 0)
    })
    
    output$cells_layout <- renderDT({
      req(rv$plate_layouts$cells)
      datatable(rv$plate_layouts$cells, 
                options = list(scrollX = TRUE, pageLength = 10)) %>%
        formatRound(columns = 3:ncol(rv$plate_layouts$cells), digits = 0)
    })
    
    output$norm_beads_layout <- renderDT({
      req(rv$plate_layouts$norm_beads)
      datatable(rv$plate_layouts$norm_beads, 
                options = list(scrollX = TRUE, pageLength = 10)) %>%
        formatRound(columns = 3:ncol(rv$plate_layouts$norm_beads), digits = 4)
    })
    
    output$adj_cells_layout <- renderDT({
      req(rv$plate_layouts$adj_cells)
      datatable(rv$plate_layouts$adj_cells, 
                options = list(scrollX = TRUE, pageLength = 10)) %>%
        formatRound(columns = 3:ncol(rv$plate_layouts$adj_cells), digits = 4)
    })
    
    # Results outputs
    output$plate_stats_table <- renderDT({
      req(rv$plate_stats)
      datatable(rv$plate_stats, options = list(scrollX = TRUE)) %>%
        formatRound(columns = c('Mean_Beads', 'Median_Beads', 'Mean_Cells', 'Median_Cells',
                                'Mean_Adjusted_Cells', 'Median_Adjusted_Cells',
                                'Beads_CV', 'Cells_CV'), digits = 4)
    })
    
    output$complete_results <- renderDT({
      req(rv$normalized_data)
      display_data <- rv$normalized_data %>%
        select(Set, Plate, Well, Row, Column, 
               Beads, Cells, Norm_Beads, Adjusted_Cells,
               Beads_Outlier) %>%
        mutate(
          Norm_Beads = signif(Norm_Beads, 4),
          Adjusted_Cells = signif(Adjusted_Cells, 4)
        )
      
      datatable(
        display_data, 
        options = list(
          scrollX = TRUE, 
          pageLength = 10,
          lengthMenu = c(5, 10, 20, 50, 100),
          dom = 'Bfrtip',
          buttons = c('copy', 'csv', 'excel')
        )
      ) %>%
        formatRound(columns = c('Beads', 'Cells'), digits = 0) %>%
        formatRound(columns = 'Norm_Beads', digits = 4) %>%
        formatRound(columns = 'Adjusted_Cells', digits = 4)
    })
    
    # Heatmap visualization function
    plot_heatmap <- function(data, value_col, title) {
      ggplot(data, aes(x = factor(Column), y = Row, fill = !!sym(value_col))) +
        geom_tile(color = "white", size = 0.5) +
        scale_fill_viridis(na.value = "gray90", option = "plasma") +
        labs(title = title, x = "Column", y = "Row", fill = title) +
        theme_minimal() +
        theme(
          panel.grid = element_blank(),
          axis.text = element_text(size = 10),
          strip.text = element_text(size = 10)
        ) +
        facet_grid(Set ~ Plate)
    }
    
    output$beads_heatmap <- renderPlot({
      req(rv$normalized_data)
      plot_heatmap(rv$normalized_data, "Beads", "Beads Count")
    })
    
    output$adj_cells_heatmap <- renderPlot({
      req(rv$normalized_data)
      plot_heatmap(rv$normalized_data, "Adjusted_Cells", "Adjusted Cells Count")
    })
    
    output$process_log <- renderPrint({
      req(rv$process_log)
      cat(rv$process_log)
    })
    
    output$reference_row_ui <- renderUI({
      dat <- analysis_data(); req(dat)
      rows <- sort(unique(as.character(dat$Row)))
      rows <- rows[nzchar(rows) & !is.na(rows)]
      if (!length(rows)) return(helpText("Process plate data first to identify reference rows."))
      selectInput("reference_row", "Reference row / control row",
                          choices = rows, selected = tail(rows, 1))
    })

    # Kill rate analysis
    observeEvent(input$calc_killrate, {
      req(rv$normalized_data, input$reference_row)

      tryCatch({
        result <- calculate_kill_rate(
          rv$normalized_data,
          reference_row = input$reference_row,
          tolerance = 1e-3
        )

        rv$qualified_ref <- result$qualified_ref
        rv$avg_ref <- result$average_reference
        rv$kill_rates <- result$results

        if (!is.finite(rv$avg_ref)) {
          showNotification(
            "No qualified reference wells were found. Review the reference row and plate layout.",
            type = "warning", duration = 10
          )
        } else {
          showNotification(
            paste("Kill rate calculation completed. Qualified reference mean:",
                  signif(rv$avg_ref, 6)),
            type = "message"
          )
        }
      }, error = function(e) {
        showNotification(paste("Error calculating kill rates:", e$message), type = "error")
      })
    })

    # Save kill rate data
    observeEvent(input$save_killrate_data, {
      req(rv$kill_rates, credentials()$user_auth)
      
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
      
      filename <- paste0("killrate_data_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
      saveRDS(rv$kill_rates, file.path(user_dir, filename))
      showNotification(paste("Kill rate data saved as", filename), type = "message")
    })
    
    # Kill rate outputs
    output$qualified_ref_table <- renderDT({
      req(rv$qualified_ref)
      datatable(
        rv$qualified_ref,
        options = list(scrollX = TRUE, pageLength = 10)
      ) %>%
        formatRound(columns = "Qualified_Ref", digits = 5)
    })
    
    output$ref_stats <- renderPrint({
      req(rv$avg_ref, rv$qualified_ref)
      cat("Reference Row:", input$reference_row, "\n")
      cat("Number of Qualified Wells:", nrow(rv$qualified_ref), "\n")
      cat("Average of Qualified Values:", signif(rv$avg_ref, 5), "\n")
      cat("Standard Deviation:", signif(sd(rv$qualified_ref$Qualified_Ref, na.rm = TRUE), 5), "\n")
      cat("Minimum Value:", signif(min(rv$qualified_ref$Qualified_Ref, na.rm = TRUE), 5), "\n")
      cat("Maximum Value:", signif(max(rv$qualified_ref$Qualified_Ref, na.rm = TRUE), 5), "\n")
    })
    
    output$killrate_table <- renderDT({
      req(rv$kill_rates)
      display_data <- rv$kill_rates %>%
        select(Set, Plate, Well, Row, Column, Adjusted_Cells, Kill_Rate) %>%
        mutate(
          Adjusted_Cells = signif(Adjusted_Cells, 5),
          Kill_Rate = signif(Kill_Rate, 4)
        )
      
      datatable(
        display_data,
        options = list(
          scrollX = TRUE,
          pageLength = 10,
          lengthMenu = c(5, 10, 20, 50, 100),
          dom = 'Bfrtip',
          buttons = c('copy', 'csv', 'excel')
        )
      ) %>%
        formatRound(columns = 'Adjusted_Cells', digits = 5) %>%
        formatRound(columns = 'Kill_Rate', digits = 4)
    })
    
    # Cytokine data processing
    output$cytokine_std_ui <- renderUI({
      req(rv$raw_data)
      
      # Check if data looks like cytokine data (has standard curve rows)
      if (!any(grepl("standard|std|curve", names(rv$raw_data), ignore.case = TRUE))) {
        return(p("The uploaded data doesn't appear to contain standard curve information."))
      }
      
      # Assume first column contains cytokine names
      cytokine_col <- names(rv$raw_data)[1]
      cytokines <- unique(rv$raw_data[[cytokine_col]])
      cytokines <- cytokines[!is.na(cytokines)]
      
      tagList(
        selectInput("selected_cytokine", "Select Cytokine:", choices = cytokines),
        numericInput("std_curve_points", "Number of Standard Curve Points:", 
                     value = 8, min = 3, max = 12),
        uiOutput("std_curve_concentrations"),
        actionButton("fit_std_curve", "Fit Standard Curve", class = "btn-primary")
      )
    })
    
    output$std_curve_concentrations <- renderUI({
      req(input$std_curve_points)
      
      fluidRow(
        lapply(1:input$std_curve_points, function(i) {
          column(
            width = 2,
            numericInput(paste0("std_conc_", i), paste("Concentration", i),
                         value = NA, min = 0)
          )
        })
      )
    })
    
    observeEvent(input$fit_std_curve, {
      req(input$selected_cytokine, rv$raw_data)
      
      tryCatch({
        # Get standard curve concentrations from inputs
        concentrations <- sapply(1:input$std_curve_points, function(i) {
          input[[paste0("std_conc_", i)]]
        })
        
        # Filter data for selected cytokine
        cytokine_data <- rv$raw_data %>%
          filter(.[[1]] == input$selected_cytokine)
        
        # Assume first row after cytokine name is standard curve
        std_curve_data <- cytokine_data[1:2, -1]  # Exclude first column (cytokine name)
        
        # Create standard curve data frame
        std_curve <- data.frame(
          Concentration = concentrations,
          Readout = as.numeric(colMeans(std_curve_data, na.rm = TRUE))
        )
        
        # Fit model (log-log)
        model <- lm(log10(Concentration) ~ log10(Readout), data = std_curve)
        
        # Calculate sample concentrations
        sample_data <- cytokine_data[-(1:2), ]  # Assume rest are samples
        sample_readouts <- as.numeric(sample_data[, -1])
        sample_concentrations <- 10^predict(model, newdata = data.frame(Readout = sample_readouts))
        
        # Store results
        rv$cytokine_data <- list(
          std_curve = std_curve,
          model = model,
          sample_concentrations = sample_concentrations,
          sample_data = sample_data
        )
        
        showNotification("Standard curve fitted successfully", type = "message")
      }, error = function(e) {
        showNotification(paste("Error fitting standard curve:", e$message), type = "error")
      })
    })
    
    # Save cytokine data
    observeEvent(input$save_cytokine_data, {
      req(rv$cytokine_data, credentials()$user_auth)
      
      user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
      if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
      
      filename <- paste0("cytokine_data_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
      saveRDS(rv$cytokine_data, file.path(user_dir, filename))
      showNotification(paste("Cytokine data saved as", filename), type = "message")
    })
    
    output$cytokine_results_table <- renderDT({
      req(rv$cytokine_data)
      
      results <- data.frame(
        Sample = rv$cytokine_data$sample_data[[1]],
        Concentration = rv$cytokine_data$sample_concentrations
      )
      
      datatable(
        results,
        options = list(
          scrollX = TRUE,
          pageLength = 10
        )
      ) %>%
        formatRound(columns = "Concentration", digits = 3)
    })
          
          output$cytokine_plot <- renderPlotly({
            req(rv$cytokine_data)
            
            plot_data <- data.frame(
              Sample = rv$cytokine_data$sample_data[[1]],
              Concentration = rv$cytokine_data$sample_concentrations
            )
            
            p <- ggplot(plot_data, aes(x = Sample, y = Concentration, text = paste("Sample:", Sample, "<br>Concentration:", round(Concentration, 3)))) +
              geom_bar(stat = "identity", fill = "steelblue") +
              labs(title = paste(input$selected_cytokine, "Concentrations"),
                   x = "Sample", y = "Concentration") +
              theme_minimal() +
              theme(axis.text.x = element_text(angle = 45, hjust = 1))
            
            ggplotly(p, tooltip = "text")
          })
          
          output$download_cytokine <- downloadHandler(
            filename = function() {
              paste0("cytokine_results_", input$selected_cytokine, "_", Sys.Date(), ".csv")
            },
            content = function(file) {
              req(rv$cytokine_data)
              
              results <- data.frame(
                Sample = rv$cytokine_data$sample_data[[1]],
                Concentration = rv$cytokine_data$sample_concentrations
              )
              
              write.csv(results, file, row.names = FALSE)
            }
          )
          
          # Annotations system - completely redesigned
          output$annotation_dataset_ui <- renderUI({
            req(input$annotation_data_source)
            
            if (input$annotation_data_source == "processed") {
              datasets <- c("Processed Data" = "processed_data",
                            "Normalized Data" = "normalized_data",
                            "Kill Rate Data" = "kill_rates",
                            "Plate Stats" = "plate_stats")
            } else {
              req(rv$raw_data)
              datasets <- "Uploaded Data"
            }
            
            selectInput("annotation_dataset", "Select Dataset:", choices = datasets)
          })
          
          output$annotation_table <- renderDT({
            req(input$annotation_dataset)
            
            if (input$annotation_data_source == "processed") {
              data_to_show <- rv[[input$annotation_dataset]]
            } else {
              data_to_show <- rv$raw_data
            }
            
            if (!is.null(data_to_show)) {
              # Add Notes column if it doesn't exist
              if (!"Notes" %in% names(data_to_show)) {
                data_to_show$Notes <- NA_character_
              }
              
              datatable(
                data_to_show,
                selection = 'single',
                options = list(
                  scrollX = TRUE,
                  pageLength = 10
                )
              )
            }
          })
          
          observeEvent(input$add_annotation, {
            req(input$annotation_dataset, input$annotation_text)
            
            if (input$annotation_data_source == "processed") {
              dataset <- input$annotation_dataset
            } else {
              dataset <- "raw_data"
            }
            
            # Get selected row
            selected_row <- input$annotation_table_rows_selected
            
            if (!is.null(selected_row)) {
              # Initialize Notes column if it doesn't exist
              if (!"Notes" %in% names(rv[[dataset]])) {
                rv[[dataset]]$Notes <- NA_character_
              }
              
              # Add annotation
              rv[[dataset]]$Notes[selected_row] <- input$annotation_text
              
              # Clear input
              updateTextAreaInput(session, "annotation_text", value = "")
              
              showNotification("Annotation added", type = "message")
            } else {
              showNotification("Please select a row to annotate", type = "warning")
            }
          })
          
          observeEvent(input$clear_annotation, {
            req(input$annotation_dataset, input$annotation_table_rows_selected)
            
            if (input$annotation_data_source == "processed") {
              dataset <- input$annotation_dataset
            } else {
              dataset <- "raw_data"
            }
            
            selected_row <- input$annotation_table_rows_selected
            
            if (!is.null(selected_row) && "Notes" %in% names(rv[[dataset]])) {
              rv[[dataset]]$Notes[selected_row] <- NA_character_
              showNotification("Annotation cleared", type = "message")
            }
          })
          
          # Save annotated data
          observeEvent(input$save_annotated_data, {
            req(input$annotation_dataset, credentials()$user_auth)
            
            if (input$annotation_data_source == "processed") {
              dataset <- input$annotation_dataset
            } else {
              dataset <- "raw_data"
            }
            
            user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
            if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
            
            filename <- paste0("annotated_", dataset, "_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
            saveRDS(rv[[dataset]], file.path(user_dir, filename))
            showNotification(paste("Annotated data saved as", filename), type = "message")
          })
          
          # File operations
          observeEvent(input$merge_btn, {
            req(input$merge_files)
            
            tryCatch({
              files <- input$merge_files
              
              data_list <- map(files$datapath, function(path) {
                ext <- tools::file_ext(path)
                if (ext %in% c("xlsx", "xls")) {
                  readxl::read_excel(path)
                } else {
                  readr::read_delim(path, delim = ifelse(ext == "csv", ",", "\t"))
                }
              })
              
              if (input$merge_method == "full") {
                merged <- reduce(data_list, full_join)
              } else if (input$merge_method == "inner") {
                merged <- reduce(data_list, inner_join)
              } else if (input$merge_method == "left") {
                merged <- reduce(data_list, left_join, by = names(data_list[[1]]))
              } else if (input$merge_method == "right") {
                merged <- reduce(data_list, right_join, by = names(data_list[[length(data_list)]]))
              } else if (input$merge_method == "bind_rows") {
                merged <- bind_rows(data_list)
              } else if (input$merge_method == "bind_cols") {
                merged <- bind_cols(data_list)
              }
              
              rv$merged_data <- merged
              showNotification("Files merged successfully", type = "message")
            }, error = function(e) {
              showNotification(paste("Error merging files:", e$message), type = "error")
            })
          })
          
          # Save merged data
          observeEvent(input$save_merged_data, {
            req(rv$merged_data, credentials()$user_auth)
            
            user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
            if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
            
            filename <- paste0("merged_data_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
            saveRDS(rv$merged_data, file.path(user_dir, filename))
            showNotification(paste("Merged data saved as", filename), type = "message")
          })
          
          output$merged_preview <- renderDT({
            req(rv$merged_data)
            datatable(
              head(rv$merged_data, 20), 
              options = list(
                scrollX = TRUE,
                pageLength = 5
              )
            )
          })
          
          # Export functionality
          output$export_table_selector <- renderUI({
            tables <- c("Processed Data" = "processed_data",
                        "Normalized Data" = "normalized_data",
                        "Plate Stats" = "plate_stats",
                        "Kill Rates" = "kill_rates",
                        "Qualified References" = "qualified_ref",
                        "Merged Data" = "merged_data",
                        "Cytokine Data" = "cytokine_data",
                        "Annotated Data" = "annotated_data")
            
            if (!is.null(rv$plate_layouts)) {
              tables <- c(tables,
                          "Beads Layout" = "beads_layout",
                          "Cells Layout" = "cells_layout",
                          "Normalized Beads" = "norm_beads_layout",
                          "Adjusted Cells" = "adj_cells_layout")
            }
            
            selectInput("export_table", "Select Table to Export:",
                        choices = tables)
          })
          
          output$export_preview <- renderDT({
            req(input$export_table)
            
            export_data <- switch(input$export_table,
                                  "processed_data" = rv$processed_data,
                                  "normalized_data" = rv$normalized_data,
                                  "plate_stats" = rv$plate_stats,
                                  "kill_rates" = rv$kill_rates,
                                  "qualified_ref" = rv$qualified_ref,
                                  "merged_data" = rv$merged_data,
                                  "cytokine_data" = rv$cytokine_data,
                                  "annotated_data" = rv$annotated_data,
                                  "beads_layout" = rv$plate_layouts$beads,
                                  "cells_layout" = rv$plate_layouts$cells,
                                  "norm_beads_layout" = rv$plate_layouts$norm_beads,
                                  "adj_cells_layout" = rv$plate_layouts$adj_cells
            )
            
            req(export_data)
            
            datatable(
              head(export_data, 20),
              options = list(
                scrollX = TRUE,
                pageLength = 5
              )
            )
          })
          
          # Download handlers
          output$download_results <- downloadHandler(
            filename = function() {
              paste(
                gsub("[^a-zA-Z0-9_-]", "", input$export_filename),
                switch(
                  input$export_format,
                  "Excel" = ".xlsx",
                  "CSV" = ".csv",
                  "TSV" = ".tsv"
                ),
                sep = ""
              )
            },
            content = function(file) {
              export_data <- switch(input$export_table,
                                    "processed_data" = rv$processed_data,
                                    "normalized_data" = rv$normalized_data,
                                    "plate_stats" = rv$plate_stats,
                                    "kill_rates" = rv$kill_rates,
                                    "qualified_ref" = rv$qualified_ref,
                                    "merged_data" = rv$merged_data,
                                    "cytokine_data" = rv$cytokine_data,
                                    "annotated_data" = rv$annotated_data,
                                    "beads_layout" = rv$plate_layouts$beads,
                                    "cells_layout" = rv$plate_layouts$cells,
                                    "norm_beads_layout" = rv$plate_layouts$norm_beads,
                                    "adj_cells_layout" = rv$plate_layouts$adj_cells
              )
              
              req(export_data)
              
              switch(
                input$export_format,
                "Excel" = writexl::write_xlsx(export_data, file),
                "CSV" = write.csv(export_data, file, row.names = FALSE),
                "TSV" = write.table(export_data, file, sep = "\t", row.names = FALSE)
              )
            }
          )
          
          # User management - only for admins
          output$user_table <- renderDT({
            req(credentials()$user_auth, credentials()$info$permissions == "admin")
            datatable(
              rv$user_base %>% select(-password),
              options = list(scrollX = TRUE, pageLength = 5),
              selection = "single"
            )
          })
          
          observe({
            req(credentials()$user_auth, credentials()$info$permissions == "admin")
            updateSelectInput(session, "selected_user", 
                              choices = rv$user_base$user,
                              selected = credentials()$info$user)
          })
          
          observeEvent(input$user_table_rows_selected, {
            selected_user <- rv$user_base$user[input$user_table_rows_selected]
            updateSelectInput(session, "selected_user", selected = selected_user)
          })
          
          # Admin password change
          observeEvent(input$change_pw_admin, {
            req(input$selected_user, input$current_pw_admin, input$new_pw1, input$new_pw2)
            
            # Verify admin password
            admin_info <- rv$user_base %>% filter(user == credentials()$info$user)
            if (!sodium::password_verify(admin_info$password, input$current_pw_admin)) {
              output$pw_change_msg_admin <- renderText("Admin password is incorrect")
              return()
            }
            
            if (input$new_pw1 != input$new_pw2) {
              output$pw_change_msg_admin <- renderText("New passwords don't match")
              return()
            }
            
            if (nchar(input$new_pw1) < 6) {
              output$pw_change_msg_admin <- renderText("Password must be at least 6 characters")
              return()
            }
            
            # Update password
            rv$user_base <- rv$user_base %>%
              mutate(
                password = ifelse(user == input$selected_user,
                                  sodium::password_store(input$new_pw1),
                                  password)
              )
            saveRDS(rv$user_base, USER_DB_PATH)
            output$pw_change_msg_admin <- renderText("Password successfully changed")
            updateTextInput(session, "current_pw_admin", value = "")
            updateTextInput(session, "new_pw1", value = "")
            updateTextInput(session, "new_pw2", value = "")
          })
          
          # User password change (non-admin)
          observeEvent(input$change_pw_user, {
            req(credentials()$user_auth, input$current_pw_user, input$new_pw1_user, input$new_pw2_user)
            
            user_info <- rv$user_base %>% filter(user == credentials()$info$user)
            
            if (!sodium::password_verify(user_info$password, input$current_pw_user)) {
              output$pw_change_msg_user <- renderText("Current password is incorrect")
              return()
            }
            
            if (input$new_pw1_user != input$new_pw2_user) {
              output$pw_change_msg_user <- renderText("New passwords don't match")
              return()
            }
            
            if (nchar(input$new_pw1_user) < 6) {
              output$pw_change_msg_user <- renderText("Password must be at least 6 characters")
              return()
            }
            
            # Update password
            rv$user_base <- rv$user_base %>%
              mutate(
                password = ifelse(user == credentials()$info$user,
                                  sodium::password_store(input$new_pw1_user),
                                  password)
              )
            saveRDS(rv$user_base, USER_DB_PATH)
            output$pw_change_msg_user <- renderText("Password successfully changed")
            updateTextInput(session, "current_pw_user", value = "")
            updateTextInput(session, "new_pw1_user", value = "")
            updateTextInput(session, "new_pw2_user", value = "")
          })
          
          # Create new user (admin only)
          observeEvent(input$create_user, {
            req(credentials()$info$permissions == "admin")
            
            # Validate inputs
            if (nchar(input$new_user_id) < 3) {
              showNotification("Username must be at least 3 characters", type = "error")
              return()
            }
            
            if (!grepl("^[a-zA-Z0-9_]+$", input$new_user_id)) {
              showNotification("Username can only contain letters, numbers and underscores", 
                               type = "error")
              return()
            }
            
            if (nchar(input$new_user_pw) < 6) {
              showNotification("Password must be at least 6 characters", type = "error")
              return()
            }
            
            if (input$new_user_id %in% rv$user_base$user) {
              showNotification("Username already exists", type = "error")
              return()
            }
            
            new_user <- tibble(
              user = input$new_user_id,
              password = sodium::password_store(input$new_user_pw),
              permissions = input$new_user_role,
              name = input$new_user_name,
              created = as.character(Sys.time()),
              last_login = as.character(Sys.time()),
              active = TRUE
            )
            
            rv$user_base <- bind_rows(rv$user_base, new_user)
            saveRDS(rv$user_base, USER_DB_PATH)
            
            # Create user directory
            user_dir <- file.path(USER_DATA_DIR, input$new_user_id)
            tryCatch({
              if (!dir.exists(user_dir)) {
                dir.create(user_dir, recursive = TRUE)
              }
            }, error = function(e) {
              showNotification(paste("Failed to create user directory:", e$message), 
                               type = "error", duration = 10)
            })
            
            showNotification(glue("User {input$new_user_id} created successfully"), type = "message")
            
            # Clear form
            updateTextInput(session, "new_user_id", value = "")
            updateTextInput(session, "new_user_name", value = "")
            updateTextInput(session, "new_user_pw", value = "")
          })
          
          observeEvent(input$refresh_users, {
            rv$user_base <- readRDS(USER_DB_PATH)
          })
          
          # User settings
          observe({
            req(credentials()$user_auth)
            
            user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
            if (dir.exists(user_dir)) {
              saved_files <- list.files(user_dir, pattern = "\\.rds$", full.names = TRUE)
              if (length(saved_files) > 0) {
                file_info <- file.info(saved_files)
                rv$user_saved_analyses <- data.frame(
                  File = basename(saved_files),
                  Size = format(file_info$size, units = "KB"),
                  Modified = file_info$mtime,
                  stringsAsFactors = FALSE
                )
              } else {
                rv$user_saved_analyses <- NULL
              }
            }
          })
          
          output$user_saved_analyses <- renderDT({
            req(rv$user_saved_analyses)
            datatable(rv$user_saved_analyses, selection = 'single', options = list(pageLength = 5))
          })
          
          observeEvent(input$load_analysis, {
            req(credentials()$user_auth, input$user_saved_analyses_rows_selected)
            
            user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
            file_to_load <- rv$user_saved_analyses$File[input$user_saved_analyses_rows_selected]
            loaded_data <- readRDS(file.path(user_dir, file_to_load))
            
            rv$loaded_analysis <- loaded_data
            showNotification(paste("Loaded:", file_to_load), type = "message")
          })
          
          observeEvent(input$delete_analysis, {
            req(credentials()$user_auth, input$user_saved_analyses_rows_selected)
            
            user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
            file_to_delete <- rv$user_saved_analyses$File[input$user_saved_analyses_rows_selected]
            
            if (file.exists(file.path(user_dir, file_to_delete))) {
              file.remove(file.path(user_dir, file_to_delete))
              rv$user_saved_analyses <- rv$user_saved_analyses[-input$user_saved_analyses_rows_selected,]
              showNotification("Analysis deleted", type = "message")
            }
          })
          
          # Theme and appearance settings
          observeEvent(input$save_prefs, {
            req(credentials()$user_auth)
            
            user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
            if (!dir.exists(user_dir)) dir.create(user_dir, recursive = TRUE)
            
            user_prefs <- list(
              theme = input$theme_pref,
              rows_per_page = input$rows_per_page,
              compact_mode = input$compact_mode,
              timestamp = Sys.time()
            )
            
            saveRDS(user_prefs, file.path(user_dir, "user_prefs.rds"))
            showNotification("Preferences saved", type = "message")
            
            # Apply theme
            shinyjs::removeClass(selector = "body", class = "dark-theme")
            shinyjs::removeClass(selector = "body", class = "light-theme")
            shinyjs::removeClass(selector = "body", class = "cosmo-theme")
            shinyjs::removeClass(selector = "body", class = "flatly-theme")
            
            if (input$theme_pref != "Default") {
              shinyjs::addClass(selector = "body", class = tolower(paste0(input$theme_pref, "-theme")))
            }
            
            # Apply compact mode
            if (input$compact_mode) {
              shinyjs::addClass(selector = "body", class = "compact-mode")
            } else {
              shinyjs::removeClass(selector = "body", class = "compact-mode")
            }
          })
          
          # Load user preferences on login
          observeEvent(credentials()$user_auth, {
            req(credentials()$user_auth)
            
            user_dir <- file.path(USER_DATA_DIR, credentials()$info$user)
            study_file <- file.path(user_dir, "study_context.rds")
            if (file.exists(study_file)) {
              ctx <- readRDS(study_file)
              rv$study_context$data <- ctx
              updateTextInput(session, "study_id", value = ctx$id %||% "")
              updateTextInput(session, "study_title", value = ctx$title %||% "")
              updateTextInput(session, "study_program", value = ctx$program %||% "")
              updateSelectInput(session, "study_status", selected = ctx$status %||% "Draft")
              updateTextAreaInput(session, "study_notes", value = ctx$notes %||% "")
            }
            prefs_file <- file.path(user_dir, "user_prefs.rds")
            
            if (file.exists(prefs_file)) {
              user_prefs <- readRDS(prefs_file)
              updateSelectInput(session, "theme_pref", selected = user_prefs$theme)
              updateNumericInput(session, "rows_per_page", value = user_prefs$rows_per_page)
              updateCheckboxInput(session, "compact_mode", value = user_prefs$compact_mode)
              
              # Apply theme
              if (user_prefs$theme == "Dark") {
                shinyjs::addClass(selector = "body", class = "dark-theme")
              } else if (user_prefs$theme == "Light") {
                shinyjs::addClass(selector = "body", class = "light-theme")
              } else if (user_prefs$theme == "Cosmo") {
                shinyjs::addClass(selector = "body", class = "cosmo-theme")
              } else if (user_prefs$theme == "Flatly") {
                shinyjs::addClass(selector = "body", class = "flatly-theme")
              }
              
              # Apply compact mode
              if (user_prefs$compact_mode) {
                shinyjs::addClass(selector = "body", class = "compact-mode")
              }
            }
          })
  }
  
  # Run the application
  shinyApp(ui = ui, server = server)