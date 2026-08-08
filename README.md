# R&D Lab Automation & Data Processing

A collection of software tools built to automate repetitive data processing and analysis workflows in a research environment.

This work was part of my Software & Data Engineering internship at Simcere of America. The main goal was pretty straightforward: take workflows that researchers were doing manually in Excel or across disconnected data sources and turn them into repeatable software pipelines.

The work covered clinical data processing, laboratory quality control, and research data analysis.

## What I Built

The work included several related automation systems:

* Python and R ETL pipelines for clinical data
* An R Shiny application for laboratory data quality control
* Automated bioassay analysis and normalization
* Data validation and transformation workflows
* Multi-format file processing and export
* Automated testing for data processing and analysis components

## Clinical Data Pipelines

Clinical data was coming from more than 15 external sources, with different formats and conventions.

The pipeline standardized this process into four stages:

```text
Extract
   |
   v
Transform
   |
   v
Validate
   |
   v
Load
```

Each source was implemented as its own extractor using a shared interface. This meant that adding another source did not require rewriting the rest of the pipeline.

Transformations included:

* Date parsing
* Unit normalization
* Missing-value handling
* Field mapping
* Data validation
* Loading into a central staging database

Python handled orchestration, HTTP requests, and database operations, while R was used for statistical transformations and existing data-wrangling workflows.

The automation reduced manual processing time by approximately 40% across three active clinical studies.

## R&D Lab QC Dashboard

Another part of the work involved replacing a manual Excel-based quality control process with an R Shiny application.

The application allows researchers to upload experimental data and run analysis workflows directly through a web interface.

Supported workflows include:

* Plate layout extraction
* Bead count normalization
* Kill rate analysis
* Cytokine standard curve fitting
* Data annotation
* Multi-file merging
* Data export

The application supports CSV, Excel, and TXT input and can export processed results in Excel, CSV, and TSV formats.

## Authentication & Data Management

Because multiple researchers needed to use the application, the dashboard included user authentication and access controls.

The application used:

* JWT-based authentication
* Role-based permissions
* Bcrypt password hashing
* Per-user data storage
* Administrator account management

Standard users could access their own saved data while administrators could manage user accounts.

The application was deployed on AWS EC2 and supported 20+ researchers.

## Analysis Workflows

Some of the more interesting automation was in the analysis itself.

For kill rate analysis, the application identifies reference values using MAD-based outlier detection, calculates a qualified average, and then uses the normalized values to calculate kill rates.

For cytokine analysis, the application fits log-log standard curves and back-calculates sample concentrations from fluorescence measurements.

Bead normalization was also automated to account for differences in bead loading between wells.

The goal was not just to move an Excel spreadsheet into a web interface. The analysis itself needed to be reproducible and consistent.

## Testing & Deployment

The internship also involved automated and integration testing as part of the development workflow.

Testing was used to catch issues in data processing and model pipelines before release, and CI/CD work helped reduce release cycle time by approximately 60%.

The R Shiny application was deployed to AWS EC2 with persistent per-user data storage.

## Tech Stack
# R&D Lab Automation & Data Processing

A collection of software tools built to automate repetitive data processing and analysis workflows in a research environment.

This work was part of my Software & Data Engineering internship at Simcere of America. The main goal was pretty straightforward: take workflows that researchers were doing manually in Excel or across disconnected data sources and turn them into repeatable software pipelines.

The work covered clinical data processing, laboratory quality control, and research data analysis.

## What I Built

The work included several related automation systems:

* Python and R ETL pipelines for clinical data
* An R Shiny application for laboratory data quality control
* Automated bioassay analysis and normalization
* Data validation and transformation workflows
* Multi-format file processing and export
* Automated testing for data processing and analysis components

## Clinical Data Pipelines

Clinical data was coming from more than 15 external sources, with different formats and conventions.

The pipeline standardized this process into four stages:

```text
Extract
   |
   v
Transform
   |
   v
Validate
   |
   v
Load
```

Each source was implemented as its own extractor using a shared interface. This meant that adding another source did not require rewriting the rest of the pipeline.

Transformations included:

* Date parsing
* Unit normalization
* Missing-value handling
* Field mapping
* Data validation
* Loading into a central staging database

Python handled orchestration, HTTP requests, and database operations, while R was used for statistical transformations and existing data-wrangling workflows.

The automation reduced manual processing time by approximately 40% across three active clinical studies.

## R&D Lab QC Dashboard

Another part of the work involved replacing a manual Excel-based quality control process with an R Shiny application.

The application allows researchers to upload experimental data and run analysis workflows directly through a web interface.

Supported workflows include:

* Plate layout extraction
* Bead count normalization
* Kill rate analysis
* Cytokine standard curve fitting
* Data annotation
* Multi-file merging
* Data export

The application supports CSV, Excel, and TXT input and can export processed results in Excel, CSV, and TSV formats.

## Authentication & Data Management

Because multiple researchers needed to use the application, the dashboard included user authentication and access controls.

The application used:

* JWT-based authentication
* Role-based permissions
* Bcrypt password hashing
* Per-user data storage
* Administrator account management

Standard users could access their own saved data while administrators could manage user accounts.

The application was deployed on AWS EC2 and supported 20+ researchers.

## Analysis Workflows

Some of the more interesting automation was in the analysis itself.

For kill rate analysis, the application identifies reference values using MAD-based outlier detection, calculates a qualified average, and then uses the normalized values to calculate kill rates.

For cytokine analysis, the application fits log-log standard curves and back-calculates sample concentrations from fluorescence measurements.

Bead normalization was also automated to account for differences in bead loading between wells.

The goal was not just to move an Excel spreadsheet into a web interface. The analysis itself needed to be reproducible and consistent.

## Testing & Deployment

The internship also involved automated and integration testing as part of the development workflow.

Testing was used to catch issues in data processing and model pipelines before release, and CI/CD work helped reduce release cycle time by approximately 60%.

The R Shiny application was deployed to AWS EC2 with persistent per-user data storage.

## Tech Stack

* Python
* R
* R Shiny
* pandas
* dplyr
* tidyr
* SQLAlchemy
* readr
* readxl
* AWS EC2
* JWT authentication
* pytest
* Git / CI/CD

## What I Learned

The biggest lesson from this work was that research software has to handle a lot of messy real-world data.

Different teams and data sources rarely produce perfectly consistent inputs, so the software needs to be flexible without becoming unpredictable.

I also learned that automation is not always about building something complicated. Sometimes the most useful improvement is taking a repetitive workflow that people perform every week and making it reliable, repeatable, and much easier to run.

* Python
* R
* R Shiny
* pandas
* dplyr
* tidyr
* SQLAlchemy
* readr
* readxl
* AWS EC2
* JWT authentication
* pytest
* Git / CI/CD

## What I Learned

The biggest lesson from this work was that research software has to handle a lot of messy real-world data.

Different teams and data sources rarely produce perfectly consistent inputs, so the software needs to be flexible without becoming unpredictable.

I also learned that automation is not always about building something complicated. Sometimes the most useful improvement is taking a repetitive workflow that people perform every week and making it reliable, repeatable, and much easier to run.
