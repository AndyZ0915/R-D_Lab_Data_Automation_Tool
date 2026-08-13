# Pharmaceutical R&D Workflow Guide

This project is designed as a research-use analysis platform. It is not a validated GxP system.

## Typical workflow

1. **Study Setup**
   - Record the study or experiment ID.
   - Add the project/program and relevant notes.
   - Record assumptions or deviations that matter to interpretation.

2. **Import & Review**
   - Upload the original instrument or analysis-system export.
   - Preview the data.
   - Save the raw copy if you want it available in the user's workspace.

3. **Map & Harmonize**
   - Review suggested mappings.
   - Standardize labels such as sample, treatment, concentration, response, replicate, plate, and gene.
   - Standardize concentration units when appropriate.
   - Keep the original columns visible in the harmonized copy.

4. **Quality Review**
   - Look for missing values, duplicated identifiers, unexpected data types, and plate-size mismatches.
   - A warning is a reason to investigate, not an automatic decision to exclude data.

5. **Analysis**
   - Choose the workflow appropriate for the experiment.
   - For plate data, confirm the well, plate, set, bead, and cell fields before processing.
   - For statistical analysis, select the grouping and response fields deliberately.
   - For dose-response analysis, verify concentration units and response direction before fitting a model.

6. **QC and Interpretation**
   - Review replicate variability, missingness, outliers, controls, and model diagnostics.
   - Do not silently remove observations.
   - Record scientific decisions in annotations or study notes.

7. **Reporting**
   - Generate an experiment manifest and export the analysis results.
   - Keep the raw source and analysis outputs together in the study record.

## Common data differences

The same concept may appear under many labels:

| Concept | Examples |
|---|---|
| Sample | SampleID, Sample_ID, Specimen, Sample Name |
| Treatment | Drug, Compound, Test Article, Treatment Group |
| Concentration | Conc, Dose, Conc_uM, Dose_Value |
| Response | RFU, OD, Absorbance, Signal, Readout |
| Plate | Plate, PlateNumber, Plate_ID |
| Replicate | Rep, Replicate_ID, Replicate Number |
| Gene | Gene Symbol, Gene_ID, Ensembl, Symbol |

Use the mapping screen rather than changing the original export.

## Data that needs extra care

### Missing values

Do not turn blanks into zero unless the method defines a blank as a measured zero.

### Below-quantification results

A result below a detection or quantification limit is not automatically the same thing as zero. Keep the original value and qualification information where available.

### Units

Do not mix nM and µM in the same concentration column without a unit field or an explicit conversion.

### Replicates

Distinguish biological replicates from technical replicates when the study design requires that distinction. The application can analyze groups, but the scientific interpretation still depends on the experimental design.

### Controls

Use explicit control labels when possible. Vehicle, untreated, negative, positive, blank, and reference controls can have different meanings and should not be treated as interchangeable.

### Gene identifiers

Preserve stable identifiers such as Ensembl IDs or approved gene symbols when available. Keep the source identifier column rather than replacing it with a display label.

## What this platform is not

The application does not automatically make a dataset suitable for a regulated submission. Production use in a GxP environment would require organization-specific requirements, validation, access controls, audit expectations, SOPs, and method verification.
