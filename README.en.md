# pobecu

**Ecuadorian population denominators for rates, coverage indicators and
maps in R.** Query population by territory, year, sex, age and urban or
rural residence. National, provincial and canton figures come from
**INEC’s 2024 Revision, including the 2025 urban/rural update**. Parish
figures are pobecu estimates based on the 2010 and 2022 censuses and the
official canton projection.

[![CRAN](https://www.r-pkg.org/badges/version/pobecu)](https://cran.r-project.org/package=pobecu)
[![R-CMD-check](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml)
[DOI](https://doi.org/10.32614/CRAN.package.pobecu) ·
[Documentation](https://f-slg.github.io/pobecu/) · [Detailed English
guide](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md) ·
[Español](https://github.com/f-slg/pobecu/blob/main/README.md)

[Install](#installation-and-first-query) · [Coverage](#coverage) ·
[Rates](#joining-denominators-and-computing-rates) ·
[Maps](#territorial-codes-and-maps-with-geoecu) ·
[Scenarios](#fertility-adjusted-scenarios) ·
[Scripts](#ready-to-use-scripts)

## What’s new

| Version | Features |
|----|----|
| **CRAN 0.4.0** | Official population, parish estimates, rates, DPA code harmonisation, maps, 1900–2100 territorial scenarios and three deterministic fertility scenarios. |
| **GitHub 0.4.0.9000** | Row-level provenance, bayesTFR-based scenarios, optional registered mortality and fertility weights by age, sex and area. |

The default `escenario = "oficial"` uses the INEC baseline. For parish
queries, it uses pobecu’s estimate based on the official canton
projection.
[Changelog](https://github.com/f-slg/pobecu/blob/main/NEWS.md)

## Installation and first query

``` r

install.packages("pobecu")
library(pobecu)
poblacion("nacional", anio = c(2022, 2025, 2030))
```

Figures refer to **30 June**. INEC provides demographic estimates
through 2022 and projections from 2023. The 2022 census count is a
separate measurement.

## Coverage

| Level | Years | Ages | Urban/rural residence | Source |
|----|----|----|----|----|
| National | 1950–2050 | Single years and five-year groups, through 100+ | 2010–2035 | INEC |
| Province | 1990–2035 | Single years and five-year groups, through 100+ | 2010–2035 | INEC |
| Canton | 2010–2035 | Single years and five-year groups, through 100+ | 2010–2035 | INEC |
| Parish | 2010–2035 | Five-year groups, through 85+ | — | pobecu estimate |

``` r

poblacion("canton", provincia = "Loja", canton = "Loja",
          anio = 2025, sexo = TRUE, edad = c(0, 5, 65))
```

Keep DPA territorial codes as text to preserve leading zeros. The age
cuts above return ages 0–4, 5–64 and 65 or older. Five-year data are
included. Single-year ages and cuts such as `c(0, 1, 5)` require an
initial download. [Age groups, pyramids and offline
use](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#ages-groups-and-pyramids)

## Joining denominators and computing rates

``` r

cases <- data.frame(dpa_canton = c("1101", "1102"), anio = 2025,
                    casos = c(120, 8))  # Synthetic counts
pob_tasa(cases, "casos", por = 100000)
```

Match the territory, year and population group for counts and
denominators. Request age and sex breakdowns explicitly. For a combined
rate, divide the sum of counts by the sum of their compatible
denominators. Unmatched records and zero denominators produce `NA` and a
warning. [Age-specific rates and
coverage](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#joining-denominators-and-computing-rates)

## Parishes: estimate and consistency

The 1,042 units of the 2022 Census comprise 221 canton seats and 821
rural parishes. pobecu allocates each official canton projection using
census shares and adjusts its age and sex structure. The estimates add
up to their parent canton. Their local accuracy needs separate evidence;
this method provides no parish-level uncertainty intervals. [Parish
estimation](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#parishes-estimate-and-consistency)

## Territorial codes and maps with geoecu

`geoecu` uses **2026 CONALI** boundaries; `pobecu` uses **2022 Census**
units. Harmonise the event codes before aggregating. For example, add
Borbón (`0809`) to Eloy Alfaro (`0802`) to match its census denominator.

``` r

events <- data.frame(dpa_canton = c("0809", "0802"),
                     anio = 2025, casos = c(8, 17))  # Synthetic counts
events$dpa_canton <- homologar_canton(events$dpa_canton)
events <- aggregate(casos ~ dpa_canton + anio, events, sum)
pob_tasa(events, "casos", por = 100000)
```

``` r

install.packages(c("geoecu", "sf"))
loja <- pob_mapa("canton", provincia = "Loja", anio = 2025)
plot(loja["densidad"], main = "Loja | Residents per km², 2025")
```

[`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)
groups polygons into census units and calculates density using the full
area of each unit. The first map can download boundaries into geoecu’s
separate cache. [Maps with
geoecu](https://f-slg.github.io/pobecu/articles/pobecu-geoecu.html)

## Fertility-adjusted scenarios

| Option | Interpretation | Version |
|----|----|----|
| `"oficial"` | INEC baseline for official comparisons. | CRAN and GitHub |
| `"fecundidad_constante"`, `"fecundidad_central"`, `"fecundidad_baja"` | Three planning assumptions for cohorts born since 2023, adjusted using registered births. | CRAN 0.4.0 and GitHub |
| `"fecundidad_bayesiana"`, `"fecundidad_bayesiana_p10"`, `"fecundidad_bayesiana_p90"` | Median and two percentile paths for total fertility, with approximate population bounds. | GitHub 0.4.0.9000 |
| `mortalidad = "registrada"` | Optional adjustment for ages 65 and older, combinable with fertility scenarios. | GitHub 0.4.0.9000 |

![Percentage difference in the 2030 population aged 0–4 relative to the
official projection for six provinces. The central scenario is lower in
all six.](reference/figures/README-menores-2030-en.png)

Percentage difference in the 2030 population aged 0–4 relative to the
official projection for six provinces. The central scenario is lower in
all six.

With **CRAN 0.4.0**, the official projection gives **35,513** children
aged 0–4 in Loja province in 2030. The central scenario gives
**26,067**, **26.6%** fewer. The calculation uses the bundled five-year
groups.

``` r

under_five <- function(scenario) {
  x <- poblacion("provincia", provincia = "Loja", anio = 2030,
                 edad = c(0, 5), escenario = scenario)
  x$poblacion[x$edad == "0-4"]
}
official <- under_five("oficial")
central <- under_five("fecundidad_central")
data.frame(official, central, difference_pct = round(100 * (central / official - 1), 1))
```

The central scenario is a planning assumption whose prospective
performance remains to be evaluated. It uses provisional 2025 birth
registrations. In the reported evaluation for Ecuador, the calibrated
bayesTFR fertility interval covered 3 of 7 observations. [Method and
validation](https://f-slg.github.io/pobecu/articles/registered-fertility.html)
· [Figure
script](https://github.com/f-slg/pobecu/blob/main/data-raw/15_figura_escenarios_readme.R)

## Test the GitHub version before CRAN

Start a fresh R session to try the development version in a temporary
library.

``` r

install.packages("remotes")
test_library <- tempfile("pobecu-github-")
dir.create(test_library)
remotes::install_github("f-slg/pobecu", lib = test_library, upgrade = "never")
library(pobecu, lib.loc = test_library)
result <- poblacion("nacional", anio = c(2022, 2025), edad = c(0, 5),
                    escenario = "fecundidad_central", procedencia = TRUE)
result[c("anio", "edad", "poblacion", "origen_poblacion")]
```

Row-level provenance records the source, INEC revision, selected
adjustments and package version. The 2022 rows are `estimacion_inec`,
while ages 0–4 in 2025 are `escenario_pobecu`. [Provenance and export
examples](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#exporting-figures-with-their-provenance)

## Reconstruction and scenarios 1900–2100

[`pob_ajustar()`](https://f-slg.github.io/pobecu/reference/pob_ajustar.md)
and
[`pob_estimar()`](https://f-slg.github.io/pobecu/reference/pob_estimar.md)
extend territorial totals on 2022 Census units. Figures outside the
reference years are conditional scenarios or reconstructions. Their
bands describe simulated innovations and exclude parameter uncertainty,
changes to boundaries and future assumptions. [Model and
validation](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#reconstruction-and-scenarios-19002100)

## Ready-to-use scripts

With the **GitHub version**,
`system.file("scripts", package = "pobecu")` locates examples for
vaccination coverage, parish rates, territorial scenarios, population
exports and children under one. [Worked
scripts](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#ready-to-use-scripts)

## Methodology, citation and contributing

- [Detailed English guide and
  glossary](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md) ·
  [Reproducible Spanish
  guide](https://github.com/f-slg/pobecu/blob/main/GUIA.md)
- [INEC source
  tables](https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/)
  · [Source audit](https://github.com/f-slg/pobecu/tree/main/validacion)
- Use `citation("pobecu")`, record `packageVersion("pobecu")`, and
  report your denominator source and scenario. [Package
  DOI](https://doi.org/10.32614/CRAN.package.pobecu)
- [Issues and contributions](https://github.com/f-slg/pobecu/issues) ·
  [MIT licence](https://github.com/f-slg/pobecu/blob/main/LICENSE.md)
