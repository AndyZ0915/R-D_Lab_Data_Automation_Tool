# R&D Platform Build Plan

## Version 3.0 foundation

The application now has a broader scientific workbench in addition to the original plate workflow:

- Scientific QC
- Configurable group statistics
- 4PL dose-response fitting
- Scientific calculators
- Experiment metadata and analysis manifests
- Tested reusable calculation functions

## Next development phases

### Phase 1: Assay profiles
- Saved assay templates
- Control definitions
- Plate maps
- Replicate definitions
- Protocol-specific acceptance criteria
- Custom normalization rules

### Phase 2: Advanced assay methods
- 5PL fitting
- Weighted standard curves
- LOD and LOQ
- Recovery and accuracy
- Precision studies
- Time-course analysis
- Enzyme kinetics

### Phase 3: Experimental design and batch analysis
- Multi-plate experiments
- Biological versus technical replicate tracking
- Batch effects
- Plate effects
- Mixed-effects models
- Cross-experiment comparisons

### Phase 4: Reporting and reproducibility
- Full PDF/HTML experiment reports
- Analysis manifests
- Method versioning
- Input file hashes
- Change history
- Exportable publication figures

### Phase 5: Instrument ecosystem
- Instrument-specific import adapters
- Mapping presets
- Automated data validation
- Larger dataset handling
- Background processing

The guiding principle is to add scientifically useful workflows while keeping the calculations explicit, testable, configurable, and reviewable.


## v6.0 focus

The platform now treats data harmonization as a first-class step. Raw uploads remain separate from standardized analysis data, common laboratory labels can be mapped into shared fields, common concentration units can be normalized, and researchers receive plain-language input guidance before analysis.

The next development area should be method profiles, assay validation workflows, deeper bioinformatics, and organization-specific review controls rather than adding more disconnected tabs.
