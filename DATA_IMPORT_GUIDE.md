# Data Import and Harmonization Guide

This application is designed for research data that may come from different instruments, teams, or file templates. You do not need to rename your original export just to make it fit the application.

## Recommended input

The safest starting point is the original instrument or analysis-system export.

For tabular data, one observation or measurement per row is easiest to work with. Useful fields include:

- Sample ID
- Well
- Plate ID
- Treatment or compound
- Concentration
- Concentration unit
- Response or measurement
- Replicate
- Timepoint
- Gene or other biological identifier

Keep units in their own column when possible.

Example:

| Sample ID | Treatment | Concentration | Concentration Unit | Response |
|---|---|---:|---|---:|
| S001 | Compound A | 10 | uM | 1250 |
| S002 | Compound A | 100 | uM | 980 |

## If your labels are different

Do not manually rename the raw file. Upload it as-is and open **Study & Data → Map & Harmonize**.

The application suggests mappings such as:

- `SampleID` → `Sample ID`
- `Drug_Name` → `Treatment`
- `Conc_uM` → `Concentration`
- `RFU` → `Response`
- `Replicate_ID` → `Replicate`

Review every suggestion. The suggestions are convenience features, not scientific decisions.

## Units

Concentrations can be standardized to:

- M
- mM
- uM / µM
- nM
- pM

If a concentration is stored as text such as `10 uM`, the application extracts the numeric value. If a separate unit column is present, the application can convert the concentration to a selected standard unit.

The original columns remain in the harmonized dataset so the conversion can be traced.

## Missing values

Do not replace missing values with zero unless the experimental method explicitly says that zero is appropriate.

A blank measurement, a below-detection result, a failed well, and a true zero are not automatically interchangeable.

## Plate data

For plate processing, include a well identifier such as `A1`, `B12`, or `P24` when available. If plate and set identifiers are present, map them as well.

If the export has an unusual plate layout, review the expected plate size and generated plate assignment before accepting the processed data.

## Gene and expression data

For expression tables, preserve stable identifiers such as gene symbols, Ensembl IDs, transcript IDs, or other identifiers used by the source pipeline. Avoid replacing stable identifiers with display names unless the study requires it.

## What the app does not assume

The application does not assume that:

- every dataset is a 96-well plate
- every response is RFU
- every concentration is in uM
- every control is called "Control"
- every replicate is numbered the same way
- every file has the same column order

When a dataset does not match the expected workflow, use the mapping and review steps first rather than forcing the file into a template.
