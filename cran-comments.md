# pobecu 0.5.0

## Submission

This is a minor release of 'pobecu' (0.4.0 -> 0.5.0). The official figures
returned by default (`escenario = "oficial"`) and the data release
(`datos-v0.1.0`) are unchanged.

## Reason for requesting an exception to the update frequency

I apologise for this early update. Version 0.4.0 was published on 8 December
2026, and in that submission I committed to no further updates for at least six
months. I am aware that this submission departs from that commitment. I ask for
an exception for two reasons.

1. It fixes an error in 0.4.0. In the optional fertility scenarios, five-year
   age groups were weighted with urban and rural areas pooled, so a group did
   not match the sum of its parts. For rural girls aged 0-4 in 2025 the
   difference was 289 persons; it is now 1, due to rounding. These figures are
   used as denominators for young children.

2. Ecuador is going through a national emergency caused by El Niño. The risk
   management authority (SNGR) declared a nationwide red alert on 29 August 2026
   (Resolution SNGR-238-2026) and a 90-day state of national emergency on
   13 December 2026. Its situation report 129 counted 105,089 people affected
   by 6 December, and the ERFEN committee expects the event to remain active in
   the first months of 2027.

   Population by canton, parish, age and sex is needed to estimate how many
   people are exposed and to size health supplies and teams. This release adds
   urban and rural denominators for rates, a strict mode that stops when keys
   are duplicated or unmatched, and the source of each figure in the output.
   These checks can help teams to avoid errors when they allocate limited
   resources during the emergency.

I will respect your decision if you prefer that the update waits. I do not plan
further updates for at least six months, except for fixes requested by CRAN.

Situation report 129 (SNGR, in Spanish):
https://www.gestionderiesgos.gob.ec/wp-content/uploads/2026/12/SitRep_No_129_Lluvias_29082026_al_06122026_19h00.pdf

## Test environments

* Local: Ubuntu 26.04, R 4.5.2, `R CMD check --as-cran --run-donttest` on the
  submitted tarball, including the PDF manual.
* GitHub Actions: Windows, macOS and Ubuntu (R release) and Ubuntu (R-devel).

## R CMD check results

0 errors | 0 warnings | 2 notes

* Possibly invalid URL https://orcid.org/0000-0001-5077-1522 (403). The ORCID
  iD is valid; the site rejects automated requests.
* Two \donttest examples that fit a model (`pob_estimar()` and
  `pob_ajustar()`) take 8 to 9 seconds when run with --run-donttest.

## Notes for the reviewers

* 'geoecu' (Suggests, >= 0.4.1) is the companion package for boundaries. An
  update is submitted at the same time; the two packages can be processed in
  any order. pobecu 0.5.0 was checked locally with geoecu 0.4.2 from CRAN.
* Single-year age data are downloaded on first use, verified and cached with
  `tools::R_user_dir("pobecu", "cache")`. Examples and tests that need them are
  conditional, so checks do not require the internet.
* Documentation is in Spanish (Language: es); Title and Description are in
  English.
