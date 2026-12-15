# Preparation for pobecu 0.5.0

This is a working draft. GitHub v0.5.0-rc1 uses the numeric R version
0.4.99.1. Do not upload that tarball as 0.5.0.

## Timing

The 0.4.0 submission on 2026-12-08 committed to a pause of at least six
months except for fixes requested by CRAN. Review a regular 0.5.0 submission
on or after 2027-06-08. Check for new correspondence before submitting.
[Previous comments](https://github.com/f-slg/pobecu/blob/29d5f0862298d83995506fc4b7f5fda33e966029/cran-comments.md)

## Changes from 0.4.0

This release adds urban and rural denominators for rates and joins, optional
validation of matching keys, and row-level provenance. It also extends the
optional fertility scenarios, adds registered mortality adjustments at ages
65 and above, and provides a worked example of direct age standardisation.
The default scenario retains the INEC reference series. Parish estimates and
alternative scenarios are identified separately.

Single-year age data remain in the GitHub data release datos-v0.1.0.
Tests that need externally cached files run conditionally. Mapping is
optional and uses geoecu from Suggests. The cross-package FHIR example
under data-raw is a separate developer check and adds no runtime dependency.
The source distribution omits figures used only on GitHub and the website.

## Final checks for the maintainer

- Review NEWS, DESCRIPTION, CITATION.cff, README and the guides for the final
  version, date, source revisions and installation instructions.
- Rebuild from a clean checkout with R CMD build and verify the source archive.
  Run R CMD check --as-cran on the final tarball, including the manual, on
  current R-devel. Include Windows, macOS, Linux and any relevant reverse
  dependencies. Review the current CRAN check page and explain any notes.
- Exercise the released geoecu version as well as its development branch.
  With the layers cached, run Rscript data-raw/16_integracion_fhir_geoecu.R
  with fhirviews installed separately. Check the six scenario trajectories,
  the cohort adjustments, and the INEC totals against the source release.
- Replace this draft with results for the exact final archive before upload.
  Keep CRAN-SUBMISSION as the record of the last actual submission.
