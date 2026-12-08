## Submission

This is a minor release of 'pobecu' (0.3.1 -> 0.4.0). It adds optional,
non-official population scenarios adjusted to the births registered by
INEC: a new argument `escenario` in poblacion(), pob_unir(), pob_tasa() and
pob_mapa(), and a new function pob_escenarios() that documents the method
and its fertility assumptions. The default (`escenario = "oficial"`)
returns the official INEC figures, which are unchanged, as are the data
release ('datos-v0.1.0') and the existing statistical methods. See NEWS.md.

The scenario factors are stored in R/sysdata.rda (about 220 kB). They are
built from INEC vital statistics by scripts kept in the GitHub repository
(data-raw/ and validacion/, both excluded from the package tarball). No
new dependencies are added.

## Reason for requesting an exception to the update frequency

We apologise for submitting another update 24 days after 0.3.1 (published
2026-11-14), which was itself an exception to the recommended update
frequency. We understand that this is a new feature rather than a bug fix,
and we will fully respect CRAN's decision if it should wait.

We ask now because the package is used to obtain denominators for public
health indicators in Ecuador, and the vital statistics recently published
by INEC show that the official projection overstates the number of young
children. INEC registered 216,360 live births in 2024 and 208,985 in 2025
(provisional), 12-14% fewer than the births implied by the official
projection: the total fertility rate computed from registered births fell
to 1.41 in 2025, while the projection implies about 1.65 for that year.
Indicators that use the official projection as denominator, such as
vaccination coverage of children under one year, are therefore
underestimated. The new scenarios let users quantify that effect; they
are opt-in and do not change any existing result.

We will not submit further updates for at least six months, except for
fixes requested by CRAN.

Official source for the births:
* https://www.ecuadorencifras.gob.ec/nacidos-vivos-y-defunciones-fetales/

## Test environments

* Local Ubuntu 26.04.1 LTS, R 4.5.2: R CMD check --as-cran on the built
  source tarball, including --run-donttest examples and the PDF manual.
* GitHub Actions: Windows, macOS and Ubuntu (R release), Ubuntu (R-devel).
* Local tests with geoecu 0.4.2 and the published data available:
  274 expectations, 0 failures, 0 errors, 0 skips.

## R CMD check results

0 errors | 0 warnings | 0 notes

## Notes for the reviewers

* 'geoecu' (Suggests, >= 0.4.1) is the companion package for geographic
  boundaries. Version 0.4.2 is available on CRAN. All uses are conditional
  on it being installed; map examples and tests also require the layers
  to be available locally.
* Single-year-of-age data are downloaded on first use from the package's
  GitHub data release and cached with tools::R_user_dir("pobecu", "cache").
  Examples needing those data use @examplesIf pobecu_datos_disponibles(),
  and corresponding tests skip when the data are unavailable.
* The cache unit tests use temporary directories and local file://
  sources. A separate end-to-end repair test accesses the published data
  and is skipped on CRAN. Checks do not require downloading the data.
* The examples of pob_ajustar() and pob_estimar() use \donttest{} because
  fitting the model is comparatively expensive.
* Documentation is in Spanish (Language: es); Title and Description are
  in English.
