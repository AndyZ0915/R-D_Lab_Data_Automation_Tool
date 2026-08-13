# v5.0 Quality Review

This release consolidates the application around a clearer R&D workflow and removes UI that did not drive real analysis.

## Removed or consolidated
- Removed the unused Analysis Type / Custom Protocol preference screen.
- Removed hard-coded kill-rate reference-row choices. The choices now come from the loaded dataset.
- Removed generic default study/report identifiers that could be mistaken for real experiment metadata.
- Kept file management, annotations, QC, reporting, and export because they support real research workflows.

## Workflow improvements
- Study context is now a first-class workspace object.
- Navigation follows Study & Data -> Analysis -> Quality & Reporting -> Tools -> Administration.
- Append Rows is the safer default for combining files.
- Researchers are encouraged to review results before saving or exporting.

## Deployment note
This is research-use software, not validated GxP software. Production pharmaceutical deployment would require organization-specific validation, controlled infrastructure, appropriate access controls, audit/e-signature requirements where applicable, method verification, and SOPs.


## v6.0 review

The v6 pass focused on usability and data variability. Redundant plate re-uploading was removed from the main processing workflow so researchers have one clear import path. A mapping and harmonization step was added for instrument-specific labels and units. Plate processing can use a dedicated well column instead of trying to extract wells from a sample name, and common plate sizes now include 1536 wells. Input guidance was added to the import screen and to `DATA_IMPORT_GUIDE.md` and `PHARMA_RND_WORKFLOW_GUIDE.md`.

The original upload is kept separate from the harmonized analysis copy. The application does not silently discard source columns during mapping.
