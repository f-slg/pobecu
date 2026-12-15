# pobecu

**Population of Ecuador by province, canton and parish, ready to analyse
in R.**

[Quick start](https://f-slg.github.io/pobecu/README.en.md) · [Guía en
español](https://f-slg.github.io/pobecu/GUIA.md) · **English guide**

[![CRAN
status](https://www.r-pkg.org/badges/version/pobecu)](https://CRAN.R-project.org/package=pobecu)
[![DOI](https://img.shields.io/badge/DOI-10.32614%2FCRAN.package.pobecu-0F2233.svg)](https://doi.org/10.32614/CRAN.package.pobecu)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/grand-total/pobecu)](https://cran.r-project.org/package=pobecu)
[![R-CMD-check](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml)
[![Website](https://img.shields.io/badge/docs-f--slg.github.io%2Fpobecu-0F2233.svg)](https://f-slg.github.io/pobecu/)
[![License:
MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/f-slg/pobecu/blob/main/LICENSE.md)
[![Data:
INEC](https://img.shields.io/badge/data-INEC%20%C2%B7%20Revision%202024-F2B705.svg)](https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/)

> **About the language.** This is the companion to the Spanish guide:
> shortened for the basic functions and detailed for the fertility
> scenarios, with worked exercises. The Spanish version is generated
> from [GUIA.Rmd](https://github.com/f-slg/pobecu/blob/main/GUIA.Rmd)
> and shows the real R output of every example. The package is aimed at
> users in Ecuador and Latin America: function names, arguments, column
> names, messages and the vignettes are in Spanish. See the
> [glossary](#glossary) below.

**pobecu** provides population denominators by year, sex, age and
urban/rural area of residence, identified by the codes of Ecuador’s
Political-Administrative Division (DPA). Use it to compute rates and
coverage indicators and to build maps together with the sister package
[geoecu](https://f-slg.github.io/geoecu/).

This is an independent package. National, provincial and cantonal
figures come from **INEC** (National Institute of Statistics and
Censuses), **Revision 2024, updated with areas in 2025**. Parish figures
are **pobecu’s own estimates**, not official INEC projections.

## What’s new

**Release candidate 0.5.0-rc1 · GitHub.**

- **Consistency by age, sex and area.** Fertility scenarios now weight
  each five-year age group using the single-age population within each
  sex and area. For rural girls aged 0 to 4 in 2025, the difference
  between a direct query and the sum of its parts fell from 289 to one
  person. The remaining difference comes from rounding. [Reproduce the
  example](#checking-consistency-between-age-groups).
- **Provenance in CSV and Excel.** `poblacion(procedencia = TRUE)`
  records the origin, INEC revision, fertility and mortality settings,
  and package version. [Query and export with
  provenance](#exporting-figures-with-their-provenance).
- **Scenarios for planning.** The development version includes an
  adjustment for registered deaths. The guide shows how to compare
  scenarios for a single indicator and how to interpret population bands
  derived from fertility percentiles. [Methods and
  examples](#fertility-adjusted-scenarios).

**Stable version 0.4.0 · CRAN.** It includes three scenarios adjusted
for registered births in
[`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
[`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
[`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) and
[`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md).
The official INEC projection is the default.

[Test GitHub](#test-the-github-version-before-cran) · [Installation in
R](#installation-and-first-query) ·
[Changelog](https://f-slg.github.io/pobecu/NEWS.md)

### Test the GitHub version before CRAN

![Loja province in 2030, ages 0 to 4. Official INEC projection, 35,513.
Central pobecu scenario,
26,067.](reference/figures/README-prueba-github.jpg)

[Read the technical note in Spanish
(PDF)](https://github.com/f-slg/pobecu/blob/main/difusion/pobecu-prueba-github.pdf)

The development version is open for testing. Start a new R session and
install it in a temporary library to run this check alongside your usual
installation.

``` r

if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
test_library <- tempfile("pobecu-github-")
dir.create(test_library)
remotes::install_github("f-slg/pobecu", ref = "v0.5.0-rc1", lib = test_library, upgrade = "never")
library(pobecu, lib.loc = test_library)
packageVersion("pobecu", lib.loc = test_library)

check <- poblacion("nacional", anio = c(2022, 2025), edad = c(0, 5),
                    escenario = "fecundidad_central", procedencia = TRUE)
check[c("anio", "edad", "poblacion", "origen_poblacion")]
```

The 2022 rows should show `estimacion_inec`, and ages 0 to 4 in 2025
should show `escenario_pobecu`. The query uses five-year groups supplied
with the package. To share an issue, [include your version, operating
system and reproducible
example](https://github.com/f-slg/pobecu/issues/new/choose). GitHub
checks run on [Linux, macOS and
Windows](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml).

View a reproducible series for children under one

![Population under one in Ecuador from 2020 to 2030, including the
official projection, pobecu scenarios, an approximate band based on
fertility percentiles, and registered births as
points.](reference/figures/README-script-05-serie.png)

Population under one in Ecuador from 2020 to 2030, including the
official projection, pobecu scenarios, an approximate band based on
fertility percentiles, and registered births as points.

[Full R
script](https://github.com/f-slg/pobecu/blob/main/inst/scripts/05_menores_un_anio.R)

![Three panels: population of Ecuador 1950-2050, population pyramids for
2025 and 2050, and population density of the 221 cantons in
2025](reference/figures/README-principal.png)

## Coverage

| Level | Years | Age | Urban/rural | Nature |
|----|----|----|----|----|
| National | 1950–2050 | Single years or 5-year groups, up to 100+ | 2010–2035 | INEC |
| Province | 1990–2035 | Single years or 5-year groups, up to 100+ | 2010–2035 | INEC |
| Canton | 2010–2035 | Single years or 5-year groups, up to 100+ | 2010–2035 | INEC |
| Parish | 2010–2035 | 5-year groups, up to 85+ | Not available | pobecu estimate |

`anio` (year) refers to **30 June**. Figures up to 2022 are demographic
estimates; from 2023 onwards they are projections. The 2022 figures are
not the census count.

## Installation and first query

``` r

# Stable version, from CRAN
install.packages("pobecu")

# Development version, from GitHub
# install.packages("remotes")
# remotes::install_github("f-slg/pobecu", ref = "v0.5.0-rc1")

# For the plots and maps in this guide
install.packages(c("ggplot2", "scales", "geoecu", "sf"))
```

``` r

library(pobecu)

poblacion("nacional", anio = c(2022, 2025, 2030))
pob_fuentes()                                   # available coverage
```

### Exporting figures with their provenance

In the development version, `poblacion(procedencia = TRUE)` includes
five columns that travel with the data in CSV and Excel.

| Column | Meaning |
|----|----|
| `origen_poblacion` | `estimacion_inec` identifies official estimates through 2022, `proyeccion_inec` identifies official projections from 2023, and `estimacion_parroquial_pobecu` identifies parish estimates. `escenario_pobecu` identifies figures that incorporate a fertility or mortality adjustment. `archivo_personalizado` identifies a custom single-age file. |
| `revision_inec` | The INEC revision underlying the figure, or `NA` for a custom file. |
| `escenario` | The fertility setting requested for the query, including rows that retain their base figure. |
| `mortalidad` | The selected mortality setting, `"oficial"` or `"registrada"`. |
| `version_pobecu` | The version of pobecu used to generate the table. |

``` r

population <- poblacion("nacional", anio = c(2022, 2025), edad = c(0, 5, 65),
                        escenario = "fecundidad_central", mortalidad = "registrada",
                        procedencia = TRUE)
population[c("anio", "edad", "poblacion", "origen_poblacion")]
write.csv(population, "population_ecuador.csv", row.names = FALSE, fileEncoding = "UTF-8")
```

The query labels the 2022 estimates, the official 2025 projection for
ages 5 to 64, and the adjusted figures. The [export
script](#ready-to-use-scripts) includes provenance for all four
territorial levels. Five-year scenarios work with the data supplied in
the package. Single-year ages and age breaks within a five-year group
require the single-age file.

## Querying territories and years

Names are matched ignoring case and accents, and numeric codes recover
their leading zeros. For repeated names (e.g. Bolívar, Olmedo) also give
the province or use the DPA code.

``` r

poblacion("provincia", anio = 2025)
poblacion("canton", anio = 2025:2026, canton = "loja", sexo = TRUE)
buscar_pob("olmedo", nivel = "canton")
poblacion("canton", anio = 2025, provincia = "Loja", canton = "Olmedo")
```

`sexo = FALSE` adds up men and women, `edad = NULL` adds up all ages and
`anio = NULL` returns every available year.

![Population of Ecuador: estimates up to 2022 and projections from 2023.
Source: INEC, Revision 2024.](reference/figures/README-serie-1.png)

## Ages, groups and pyramids

| `edad` | Returns | Data needed |
|----|----|----|
| `NULL` | All ages combined | Included |
| `"quinquenal"` | 0–4, 5–9, …, 100+ (parishes up to 85+) | Included |
| `"simple"` | 0, 1, 2, …, 100 (100 means 100+) | One-time download |
| `"etapas"` | Life stages: 0–11, 12–17, 18–29, 30–64, 65+ | One-time download |
| `c(0, 5, 15, 65)` | 0–4, 5–14, 15–64, 65+ | Included |
| `c(0, 1, 5)` | 0, 1–4, 5+ | One-time download |

Breaks are the **start** of each group; the last group is open-ended.

``` r

poblacion("canton", anio = 2026, canton = "Loja", edad = c(0, 1, 5))
poblacion("provincia", anio = 2030, provincia = "Pichincha", edad = "etapas")
poblacion("provincia", anio = 2025, provincia = c("Guayas", "Pichincha"), area = TRUE)
```

![Population structure of Ecuador by sex and age in 2025 and 2050.
Source: INEC.](reference/figures/README-piramide-1.png)

## Joining denominators and computing rates

The numerators below are **made up** for learning purposes; the
denominators are INEC figures. Numerator and denominator must refer to
the same territory, period, sex and age group.

``` r

casos <- data.frame(dpa_canton = c(1101, 1102, 701), anio = 2025,
                    casos = c(120, 8, 40))
pob_tasa(casos, "casos", por = 100000)          # cases per 100,000

# Sex-specific rates: ask for the breakdown explicitly
casos_sexo <- data.frame(dpa_provin = "11", anio = 2025,
                         sexo = c("hombre", "mujer"), casos = c(10, 14))
pob_tasa(casos_sexo, "casos", nivel = "provincia", sexo = TRUE)

# Coverage among children under one year
vacunas <- data.frame(dpa_provin = c("01", "11"), anio = 2025,
                      edad = "0", vacunados = c(11800, 6900))
cobertura <- pob_unir(vacunas, nivel = "provincia", edad = "simple")
cobertura$cobertura_pct <- 100 * cobertura$vacunados / cobertura$poblacion
```

[`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md)
adds the `poblacion` column;
[`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md)
also adds `tasa`. Both keep the original row order and codes. Unmatched
rows give `NA` with a warning that says how many fail because of the
code, the year, or the sex or age, and a zero denominator gives `NA`
(not `Inf` or `NaN`). Do not add or average rates: add the cases and
compatible denominators first.

With **GitHub 0.5.0-rc1**, use `area = TRUE` for urban or rural rates at
the province or canton level in 2010–2035. Use a separate analysis for
each event type when checking the uniqueness of denominator keys.

``` r

rural <- data.frame(dpa_provin = "11", anio = 2025, area = "rural", casos = 3)
resultado <- pob_tasa(rural, "casos", nivel = "provincia", area = TRUE,
                      procedencia = TRUE, estricto = TRUE)
resultado[c("area", "anio_denominador", "poblacion", "tasa", "origen_poblacion")]
```

## Parishes: estimate and consistency

The package covers **1,042 units of the 2022 Census**: 221 cantonal
seats and 821 rural parishes (urban parishes are grouped into the
cantonal seat, code suffix `50`). The official cantonal projection is
distributed among parishes using their shares in the 2010 and 2022
censuses (logit extrapolation), and sex and age are adjusted by
iterative proportional fitting (IPF) from the 2022 census structure. The
baseline adds up to the official canton total. Adjusted scenarios may
differ slightly after rounding. Accounting consistency alone cannot
establish local accuracy.

``` r

poblacion("parroquia", anio = c(2025, 2035), canton = "Puyango")
```

![pobecu estimates for the parishes of Puyango, 2025 and 2035. Not
official INEC figures.](reference/figures/README-parroquias-1.png)

## Territorial codes and maps with geoecu

`geoecu` (≥ 0.4.0) uses the CONALI 2026 DPA, while `pobecu` uses 2022
Census units. Before joining cases with population, convert and
**aggregate** the codes:

``` r

homologar_parroquia(c("010101", "010115", "010151", "131251"))
homologar_canton(c("0809", "1413"))

# Population density: geoecu boundaries grouped to census units
mapa <- pob_mapa("canton", anio = 2025, provincia = "Loja")
ggplot2::ggplot(mapa) + ggplot2::geom_sf(ggplot2::aes(fill = densidad))
```

![Population density by canton in Loja, 2025. Population: INEC;
boundaries: geoecu, grouped to census
units.](reference/figures/README-mapa-1.png)

## Offline use

``` r

poblacion("nacional", anio = 2025, edad = "simple")   # download once
pobecu_cache_dir()
pobecu_datos_disponibles()
pobecu_usar_carpeta("path/to/my_data")                # or set POBECU_CARPETA
```

Since **pobecu 0.3.1**, the file is checked against a checksum when it
is downloaded and the first time it is used in a session: an incomplete
file is downloaded again. In **0.3.0 and earlier**, use
[`pobecu_limpiar_cache()`](https://f-slg.github.io/pobecu/reference/pobecu_limpiar_cache.md)
to remove a damaged cached file before downloading it again.

## Audited against the INEC spreadsheets

[`validacion/`](https://github.com/f-slg/pobecu/tree/main/validacion)
contains a reproducible audit that reads the original INEC Excel files
with a reader independent of the one used to build the package. More
than **six million cells** — every single-year and five-year age group
at the three official levels, sex and area totals, the 2010 and 2022
census counts of the 1,042 parishes and the parish-to-canton sums —
match with **zero differences**.

## Reconstruction and scenarios 1900–2100

[`pob_ajustar()`](https://f-slg.github.io/pobecu/reference/pob_ajustar.md)
and
[`pob_estimar()`](https://f-slg.github.io/pobecu/reference/pob_estimar.md)
extend the **annual totals** of the country, its 24 provinces, 221
cantons and 1,042 parish units to 1900–2100. They use damped local
linear trend models
([`stats::StructTS`](https://rdrr.io/r/stats/StructTS.html), maximum
likelihood) on log national totals and centred log-ratio territorial
shares, a top-down hierarchical distribution that keeps every level
coherent, and conditional Monte Carlo bands. Reference values are
preserved exactly.

``` r

modelo <- pob_ajustar(ventana = 20, phi_total = 0.98, phi_partes = 0.95)
escenarios <- pob_estimar(nivel = "todos", anio = 1900:2100, modelo = modelo,
                          simulaciones = 200, semilla = 2026)
```

![Population of Ecuador 1900-2100: INEC trajectory 1950-2050 and the
model extension with conditional
bands](reference/figures/README-modelo-nacional-1.png)

> **Interpretation.** The 1900 end is a reconstruction on 2022 Census
> units, not a claim about historical jurisdictions; the 2100 end is a
> scenario conditional on assumptions, not an official projection or a
> validated forecast. Bands exclude parameter, source and
> territorial-change uncertainty. The full model description,
> sensitivity analysis and temporal validation are in the [Spanish
> guide](https://f-slg.github.io/pobecu/GUIA.html#13-reconstrucci%C3%B3n-y-escenarios-de-poblaci%C3%B3n-19002100).

## Fertility-adjusted scenarios

INEC’s official projection (Revision 2024) assumes a total fertility
rate (TFR) close to 1.6 children per woman after the 2022 Census. INEC’s
own birth registration shows a faster decline: the TFR computed from
registered births fell from 1.97 in 2019 to 1.41 in 2025, and 12-14%
fewer births were registered in 2024-2025 than the projection implies.
pobecu now offers three **non-official** scenarios that correct the
cohorts born since 2023:

| `escenario` | Fertility assumption from 2026 |
|----|----|
| `"oficial"` (default) | INEC projection, unchanged (implied TFR ≈ 1.6) |
| `"fecundidad_constante"` | TFR stays at the 2025 registered level (1.41) |
| `"fecundidad_central"` | TFR converges to 1.20 (half-life 5 years) |
| `"fecundidad_baja"` | TFR converges to 1.00 |
| `"fecundidad_bayesiana"` | TFR follows the bayesTFR median (UN fertility model fed with the registered TFR; 1.33 in 2035) |
| `"fecundidad_bayesiana_p10"`, `"fecundidad_bayesiana_p90"` | Trajectories based on the 10th and 90th percentiles of bayesTFR’s TFR (0.96 and 1.57 in 2035). The lower TFR bound was calibrated on the out-of-sample validation |

``` r

pob_escenarios()   # assumptions and method (?pob_escenarios)
poblacion("nacional", anio = c(2030, 2035, 2050), escenario = "fecundidad_central")
datos <- data.frame(dpa_provin = "11", anio = 2030, casos = 20)  # Synthetic count
pob_tasa(datos, "casos", nivel = "provincia", escenario = "fecundidad_central")
```

**What was done, how, and the result.**

| What was done | How | Result |
|----|----|----|
| Measure the gap in births | Registered births versus those implied by the projection’s population aged 0, calibrated on 2015–2019 | −12.2% in 2024 and −14.4% in 2025 |
| Compute the registered TFR | Sum of the rates by single age of the mother, 12 to 49 | 1.97 (2019), 1.71 (2022), 1.41 (2025) |
| Build the variants | Constant TFR, or converging to 1.20 or 1.00 with a 5-year half-life; cohorts born since 2023 are adjusted | −2.7% population in 2035 (central) |
| Compare with the UN model | bayesTFR, 8 chains of 62,000 iterations and 2,000 trajectories | Median of 1.33 in 2035; the official assumption is at percentile 92 |
| Validate out of sample | Re-estimate with data up to 2019 and up to 2022 | bayesTFR mean error: 0.32 and 0.15 children per woman; it underestimated the decline |
| Calibrate the interval | Coverage in 112 countries with a TFR of 1.4 to 2.3 | Lower bound widened by a factor of 1.24 |
| Measure the sensitivity | Four variants of Ecuador’s data | The median changes by 0.032 or less |
| Check mortality | Follow the cohorts aged 65 and over | Registered deaths are 8.07% fewer than assumed |

The [worked
exercises](#worked-exercises-recomputing-the-results-step-by-step)
recompute these figures with code.

**Registered births versus the official projection.** INEC does not
publish the annual births of its projection; they are approximated from
the population aged 0 (exercise 1):

| Year   | Registered births | Implied by the projection | Difference | Registered TFR |
|--------|------------------:|--------------------------:|-----------:|---------------:|
| 2015   |           290,264 |                   301,600 |      −3.7% |           2.12 |
| 2016   |           281,814 |                   295,700 |      −4.7% |           2.03 |
| 2017   |           292,059 |                   289,400 |      +0.9% |           2.07 |
| 2018   |           294,518 |                   282,900 |      +4.1% |           2.05 |
| 2019   |           287,092 |                   276,100 |      +4.0% |           1.97 |
| 2020 ¹ |           268,120 |                   268,600 |      −0.2% |              — |
| 2021 ¹ |           252,726 |                   261,100 |      −3.2% |              — |
| 2022   |           251,475 |                   254,700 |      −1.3% |           1.71 |
| 2023   |           240,077 |                   249,900 |      −3.9% |           1.63 |
| 2024   |           216,360 |                   246,500 | **−12.2%** |           1.47 |
| 2025 ² |           208,985 |                   244,100 | **−14.4%** |           1.41 |

¹ COVID-19 pandemic: excluded from every calculation. ² Provisional; it
may rise with late registrations.

**Method.**

1.  **Observed fertility.** Rates by single age of the mother (12 to
    49): registered births, brought to the most complete figure for each
    year, divided by the women in the official projection.
2.  **Births implied by the projection.**
    $`B_t \approx \tfrac{1}{2}[P_0(t) + P_0(t+1)]/k`$, with $`k`$
    calibrated on 2015–2019; it captures survival and the correction of
    under-registration.
3.  **Scenario births.** Registered in 2023–2025. From 2026,
    $`B_t = F_t \sum_a s_a W_{a,t}`$, where $`F_t`$ is the TFR, with the
    2023–2025 age schedule $`s_a`$ and the women $`W_{a,t}`$ of the
    projection, already reduced for those born since 2023 (cohort echo).
4.  **TFR variants.**
    $`F_t = F_\infty + (1.41 - F_\infty) 2^{-(t-2025)/5}`$, with a floor
    $`F_\infty`$ of 1.20 (central) or 1.00 (low).
5.  **Cohort adjustment.** Each cohort is multiplied by
    $`r_t = B^{\text{scenario}}_t / B^{\text{INEC}}_t`$, averaged over
    its two calendar years of birth, and keeps that factor as it ages.
6.  **Territorial consistency.** Each province applies its 2024–2025
    birth differential and is rescaled to the national total by age;
    cantons and parishes inherit the factor of the level above.

**What changes and what does not.** Only people born since 2023 are
adjusted: in year *t*, ages 0 to *t* − 2023 change (0–7 in 2030, 0–12 in
2035) and the rest of the pyramid is INEC’s. Years up to 2022 are
unchanged at every level, including the 2010–2022 parish estimates, so
the scenarios do not revise the past. Cantons inherit their province’s
factor and parishes their canton’s, so each unit keeps its share within
the level above.

Births by single age of the mother come from INEC’s live birth
statistics (2020-2021 excluded because of COVID-19); mortality and
migration are INEC’s. The national level covers 2023-2050 and the other
levels 2023-2035; provinces use their own birth differential and are
rescaled to the national total, cantons and parishes inherit it, so
every level stays coherent. In the central scenario Ecuador would have
about 524,000 fewer inhabitants in 2035 (−2.7%) and 1.45 million fewer
in 2050 (−6.9%) than in the official projection; the effect concentrates
on children (−34% under-5s in Azuay in 2030, −4% in Zamora Chinchipe).

![Population of Ecuador: INEC official projection versus pobecu
fertility-adjusted scenarios,
2015-2050](reference/figures/README-escenarios-nacional-1.png)

![Registered births, births implied by the INEC projection and births in
each pobecu
scenario](reference/figures/README-escenarios-nacimientos.png)

![Difference in the under-5 population in 2030 between the central
scenario and the official projection, by
province](reference/figures/README-escenarios-provincias-1.png)

**Which scenario to use.**

| If you need… | Use |
|----|----|
| Figures comparable with INEC or Ministry of Public Health publications, or historical series | `"oficial"` (default) |
| Planning services for children | `"fecundidad_central"` as a planning assumption, alongside `"oficial"`. Its floor and half-life were chosen using the 2025 data. |
| A plausible upper bound if fertility stops falling | `"fecundidad_constante"` |
| Sensitivity to future fertility | `"fecundidad_bayesiana"` with `"fecundidad_bayesiana_p10"` and `"fecundidad_bayesiana_p90"`. The TFR percentiles yield approximate population bounds. |
| A stress test with a sharp, sustained decline | `"fecundidad_baja"` |
| Denominators for older people, especially 80+ | `mortalidad = "registrada"`, alongside the official one |

**Registered mortality (ages 65+).** `mortalidad = "registrada"`
corrects the projection’s mortality at ages 65 and over: following
cohorts from one year to the next, registered deaths in 2022–2024 (after
calibrating under-registration on 2015–2019) are about 8% fewer than the
projection assumes. The gap is halved every 5 years, since only two
post-COVID years are available. It adds 2.4% to the population aged 80+
in 2030 and 2.2% in 2035, and under 0.1% to the total. It combines with
any fertility scenario. The five-year mortality factors are weighted
using national single-age figures and give an approximation by territory
and area. See
[`?pob_mortalidad`](https://f-slg.github.io/pobecu/reference/pob_mortalidad.md).

### Comparison with the UN fertility model (bayesTFR)

The floors of the central and low scenarios (1.20 and 1.00) are pobecu
assumptions. To check them, Ecuador’s TFR was projected with
**bayesTFR**, the Bayesian hierarchical model the United Nations (UN)
Population Division uses in *World Population Prospects* (WPP). It
learns from the fertility history of about 200 countries and returns
thousands of possible trajectories instead of a single value. The run
uses the UN configuration and has converged; its 10th, 50th and 90th
percentiles are the `"fecundidad_bayesiana_p10"`,
`"fecundidad_bayesiana"` and `"fecundidad_bayesiana_p90"` scenarios
(development version, towards 0.5.0).

``` mermaid
flowchart LR
  A["WPP 2024<br/>annual TFR, ~200 countries<br/>1950-2023"] --> C
  B["INEC live births<br/>registered TFR 2013-2025<br/>2020-2021 excluded"] --> E["Ecuador splice<br/>WPP up to 2019, registered<br/>change from 2022"]
  E --> C["bayesTFR<br/>phase II: 8 chains x 62,000<br/>phase III: 8 chains x 200,000"]
  C --> D{"Diagnostics<br/>stuck chains: z above 10<br/>Gelman-Rubin below 1.1"}
  D --> F["2,000 TFR trajectories<br/>2026-2050"]
  F --> G["Registered-births scale<br/>x 0.9695"]
  G --> H["Births by cohort<br/>2023-2025 age schedule,<br/>INEC women"]
  H --> I["National population<br/>INEC mortality<br/>and migration"]
  F -.-> V["Out-of-sample validation<br/>cut-offs 2019 and 2022"]
```

**Model.** Annual version of bayesTFR (Alkema et al. 2011; Liu and
Raftery 2020). In phase II (fertility decline) the annual change follows
a country-specific double-logistic curve,

``` math
f_{c,t+1} = f_{c,t} - g(f_{c,t}\mid\boldsymbol\theta_c) + \varepsilon_{c,t},
```

whose parameters are drawn from world-level distributions; the error
variance depends on the TFR level and errors are autocorrelated. In
phase III (post-transition) the TFR follows a hierarchical AR(1) around
a long-term level,

``` math
f_{c,t+1}-\mu_c = \rho_c(f_{c,t}-\mu_c)+\varepsilon_{c,t},
```

estimated from countries that have completed the decline. Ecuador enters
with WPP 2024 up to 2019 and, from 2022, the relative change of the
registered TFR applied to the WPP level (`use.wpp.data = FALSE`, because
WPP 2024 still puts 2023 at 1.82 versus 1.63 registered). Trajectories
are multiplied by 0.9695 (registered / WPP ratio) and each one goes
through the same births-and-cohorts computation as the deterministic
scenarios.

**Convergence.** 8 chains of 62,000 iterations in phase II (about 10
hours on 8 cores) and 200,000 in phase III. Chain 7 got stuck (66.8
standard deviations away on `a_sd`) and was dropped by an automatic
rule; with the other seven, **none of the 112 identified parameters
exceeds 1.1** on the Gelman-Rubin diagnostic (largest: `delta_2`,
1.013).

![Gelman-Rubin diagnostic of the 112 identified parameters, all below
1.1](reference/figures/README-bayestfr-convergencia.png)

**Results** (registered-births scale):

| TFR (children per woman) | 2030 | 2035 | 2040 | 2050 |
|----|----|----|----|----|
| bayesTFR median | **1.35** | **1.33** | **1.31** | **1.29** |
| bayesTFR 80% interval | 1.13–1.53 | 1.03–1.57 | 0.99–1.59 | 0.93–1.62 |
| bayesTFR 80% interval, calibrated | 1.08–1.53 | 0.96–1.57 | 0.91–1.59 | 0.84–1.62 |
| bayesTFR 95% interval | 1.01–1.62 | 0.86–1.71 | 0.80–1.75 | 0.71–1.83 |
| INEC official projection | 1.60 | 1.59 | 1.60 | 1.62 |
| WPP 2024 (UN) | 1.69 | 1.67 | 1.65 | 1.63 |
| pobecu central scenario | 1.31 | 1.25 | 1.23 | 1.21 |
| Percentile of INEC’s assumption | 97 | 92 | 91 | 90 |
| Percentile of the central scenario | 40 | 35 | 35 | 37 |
| Percentile of the constant / low scenarios | 67 / 19 | 66 / 15 | 67 / 15 | 68 / 16 |

![Ecuador's registered TFR and bayesTFR projection with 50, 80 and 95%
intervals, compared with the INEC projection and the pobecu scenarios,
2013-2050](reference/figures/README-bayestfr-abanico.png)

The model expects the decline to slow down rather than reverse, and
INEC’s assumption lies at the top of the distribution (3% probability of
being exceeded in 2030, 11% in 2050). With the bayesTFR median, Ecuador
would have about 465,000 fewer inhabitants than in the official
projection in 2035 (−2.4%) and 1.2 million fewer in 2050 (−5.6%).

**Births and national population** (median and 80% interval; population
in millions):

|  | 2030 | 2035 | 2040 | 2050 |
|----|----|----|----|----|
| Births, bayesTFR | 202,300 (170,500–229,400) | 200,000 (155,300–236,700) | 192,300 (145,300–233,400) | 160,800 (112,800–206,100) |
| Births, official projection | 240,800 | 240,500 | 236,100 | 216,000 |
| Births, pobecu central | 196,400 | 189,100 | 180,000 | 148,700 |
| Population, bayesTFR | 18.56 (18.47–18.64) | 19.05 (18.78–19.29) | 19.47 (18.98–19.89) | 19.95 (19.00–20.76) |
| Population, official projection | 18.82 | 19.52 | 20.16 | 21.14 |
| Population, pobecu central | 18.55 | 18.99 | 19.35 | 19.69 |

**Out-of-sample validation.** The model was re-estimated with all
countries truncated at 2019 and at 2022, and its projections were
compared with the TFR INEC registered afterwards (mean absolute error,
children per woman):

| Cut-off (years evaluated) | bayesTFR | Constant | Central rule | INEC | Inside 80% interval | Inside 95% interval |
|----|----|----|----|----|----|----|
| 2019 (2022–2025) | 0.32 | 0.42 | **0.06** | 0.13 | 0 of 4 | 2 of 4 |
| 2022 (2023–2025) | 0.15 | 0.21 | **0.09** | 0.17 | 1 of 3 | 3 of 3 |

![Out-of-sample validation: bayesTFR, INEC, central and constant
projections from 2019 and 2022 compared with the registered
TFR](reference/figures/README-bayestfr-validacion.png)

bayesTFR **underestimated the decline**: from 2019 it expected 1.86
children per woman in 2025, against 1.41 registered, and the 2024–2025
values fell in the 1st–4th percentile of its trajectories. Ecuador’s
decline since 2019 (about 0.09 per year) is faster than almost any the
model learned from. The bayesTFR median is therefore a **high**
reference for Ecuador. `"fecundidad_central"` is a planning assumption
whose prospective performance can be assessed with data after 2025. Its
floor and half-life were chosen using the 2025 data. INEC’s Revision
2024 also draws on data after the 2019 cut-off. The validation runs used
10,000 iterations, and 38 of 106 parameters were above 1.1 for the 2022
cut-off, so their intervals are approximate
([details](https://github.com/f-slg/pobecu/blob/main/validacion/estadisticas-vitales/README.md)).

**Calibration of the interval.** The same runs predict every country, so
they measure the real coverage of the 80% interval. In the 112 countries
with a TFR of 1.4 to 2.3 at the cut-off (520 cases), 13.5% of the values
fell below the 10th percentile and 2.5% above the 90th. The lower bound
is therefore moved away from the median:

``` math
\text{p10}_{\text{cal}} = \text{median} - 1.24 \times (\text{median} - \text{p10})
```

Resampling countries, the 90% interval of the factor is 0.98–1.50. The
upper bound is not narrowed, because WPP figures are smoothed estimates
and the horizon evaluated is only four years. In Ecuador, which was left
out of the estimation, the calibrated interval covers 3 of the 7 years
evaluated (1 of 7 before).

**Sensitivity to the data and replication.** Four decisions about
Ecuador’s series are open to debate. They were compared in a dedicated
run (10,000 iterations, 8 chains) in which Ecuador does not influence
the world parameters:

| Variant | What changes | Median 2030 | Median 2050 | Calibrated p10, 2030 |
|----|----|---:|---:|---:|
| `base` | Splice in 2019, 2020–2021 interpolated, provisional 2025 | 1.344 | 1.305 | 1.092 |
| `empalme_2017` | Splice in 2017 | +0.013 | +0.010 | −0.005 |
| `covid_registrado` | 2020–2021 with the registered TFR | +0.002 | −0.007 | −0.022 |
| `sin_2025` | Without the provisional 2025 figure | **−0.030** | **−0.028** | **−0.072** |
| `registro_tardio` | 2025 increased by 0.55% for late registration | +0.014 | +0.014 | +0.001 |

The first row shows values; the others, differences from it, in children
per woman. The 2025 figure matters most, so the calculation should be
repeated when INEC publishes the final one. A second full run of 62,000
iterations with the same seed changed the median TFR by 0.013 or less
between 2030 and 2050, and the 10th and 90th percentiles by 0.015 or
less (Monte Carlo variation).

**Limitations.** The TFR floors are scenario assumptions; the 2025
figures are provisional and the long-term level of bayesTFR is estimated
from few countries. The single-age factor is shared across sexes and
areas within each province or canton. From 2023 to 2035, national
figures sum provincial figures by sex and area. Five-year factors are
weighted within each sex and area, and parishes use the canton factor
weighted over both areas. Cantons inherit their province’s adjustment.
Migration follows the official projection.

#### Checking consistency between age groups

The central scenario for girls aged 0 to 4 in rural Ecuador in 2025 can
be queried directly or calculated by adding ages 0 and 1 to 4. The
second query uses the single-age file because the age break at 1 splits
a five-year group.

``` r

rural_girls <- function(age_breaks) {
  x <- poblacion("nacional", anio = 2025, sexo = TRUE, area = TRUE,
                 edad = age_breaks, escenario = "fecundidad_central")
  subset(x, sexo == "mujer" & area == "rural")
}
grouped <- rural_girls(c(0, 5))
split <- rural_girls(c(0, 1, 5))
c(age_0_to_4 = grouped$poblacion[grouped$edad == "0-4"],
  summed = sum(split$poblacion[split$edad %in% c("0", "1-4")]))
```

The direct query gives 247,977 and the sum gives 247,976. Each output
row is rounded after aggregation. In version 0.4.0 the difference was
289 because the five-year factor was weighted across both areas
together.

### Worked exercises: recomputing the results step by step

These nine exercises recompute the main figures of this section with
short code. Each one states the question, the calculation, the result
and how to read it, and ends with a variation to practise, with the
answer hidden. The output is what R produces when this document is
built. Function, argument and column names are in Spanish (see the
[glossary](#glossary)).

| Exercise | What is checked | Published figure |
|----|----|----|
| 1 | Births assumed by the projection | −14.4% in 2025 |
| 2 | TFR from age-specific rates | 1.41 in 2025 |
| 3 | Paths of the central and low variants | 1.31 and 1.21 in 2030 |
| 4 | Factor of one cohort, from births to population | −14.8% for those born in 2025–2026 |
| 5 | Consistency between territorial levels | Provinces add up to the country |
| 6 | Calibration factor of the 10th percentile | 1.24 |
| 7 | Out-of-sample error and coverage | 0.32 and 0.15 children per woman |
| 8 | Mortality gap at ages 65 and over | 8.07% |
| 9 | Use in a vaccination coverage | — |

The intermediate data are in the repository, not in the package. The
code reads them from the local copy or, if there is none, from GitHub:

``` r

library(pobecu)
results <- "validacion/estadisticas-vitales/resultados"
if (!dir.exists(results)) {
  results <- paste0("https://raw.githubusercontent.com/f-slg/pobecu/main/", results)
}
read_result <- function(file) read.csv(paste0(results, "/", file))
```

#### Exercise 1. How many births does the official projection assume?

**Question.** INEC publishes the projected population, but not the
births of each year. How many does it assume, and how far are they from
registered births?

**How it is done.** Children aged 0 in the middle of years $`t`$ and
$`t+1`$ were mostly born in year $`t`$. Their average divided by a
constant $`k`$ estimates births:
$`B_t \approx \tfrac12[P_0(t)+P_0(t+1)]/k`$. The constant is calibrated
on 2015–2019, before the pandemic.

``` r

registered <- c("2015" = 290264, "2016" = 281814, "2017" = 292059,
                "2018" = 294518, "2019" = 287092, "2022" = 251475,
                "2023" = 240077, "2024" = 216360, "2025" = 208985)

# Population aged 0 in each year, and average of two consecutive years
single <- poblacion("nacional", anio = 2015:2027, edad = "simple")
p0 <- with(subset(single, edad == 0), setNames(poblacion, anio))
p0_mean <- (head(p0, -1) + tail(p0, -1)) / 2

# k: ratio of that population to registered births, 2015-2019
calib <- as.character(2015:2019)
k <- sum(p0_mean[calib]) / sum(registered[calib])
round(k, 4)
```

    #> [1] 1.0574

``` r

implied <- p0_mean / k
years <- names(registered)
data.frame(year = years, registered = unname(registered),
           implied = round(unname(implied[years])),
           diff_pct = round(100 * unname(registered / implied[years] - 1), 1))
```

    #>   year registered implied diff_pct
    #> 1 2015     290264  301571     -3.7
    #> 2 2016     281814  295729     -4.7
    #> 3 2017     292059  289366      0.9
    #> 4 2018     294518  282945      4.1
    #> 5 2019     287092  276136      4.0
    #> 6 2022     251475  254737     -1.3
    #> 7 2023     240077  249947     -3.9
    #> 8 2024     216360  246525    -12.2
    #> 9 2025     208985  244124    -14.4

**Reading.** In the calibration years the difference changes sign and
stays under 5%: that is the margin of the method. In 2024 and 2025 it is
more than twice as large and always negative. A $`k`$ above 1 means that
the projection counts more children than the registers, because it
corrects under-registration.

**Practise.** Calibrate $`k`$ on 2017–2019 only. Does the conclusion for
2025 change?

**Show the answer**

``` r

k2 <- sum(p0_mean[c("2017", "2018", "2019")]) / sum(registered[c("2017", "2018", "2019")])
round(100 * (registered[["2025"]] / (p0_mean[["2025"]] / k2) - 1), 1)
```

    #> [1] -16.9

The gap is somewhat larger. The conclusion does not depend on the
calibration years.

#### Exercise 2. Where does the TFR of 1.41 come from?

**Question.** What total fertility rate do registered births give, and
at which ages did it fall the most?

**How it is done.** For each single age $`a`$ of the mother, the rate is
$`f_a = B_a / W_a`$: births divided by women of that age. The TFR is the
sum of the rates from 12 to 49 years.

``` r

rates <- read_result("fecundidad_tef_observadas.csv")  # b: births; tef: rate

# One rate by hand: mothers aged 25 in 2025
subset(rates, anio == 2025 & edad == 25)
```

    #>     anio edad        b mujeres        tef
    #> 508 2025   25 11814.15  149426 0.07906354

``` r

# The TFR is the sum of the age-specific rates
tfr <- tapply(rates$tef, rates$anio, sum)
round(tfr[c("2019", "2022", "2023", "2024", "2025")], 2)
```

    #> 2019 2022 2023 2024 2025
    #> 1.97 1.71 1.63 1.47 1.41

``` r

# Contribution of each age group to the fall from 2019 to 2025
rates$group <- cut(rates$edad, c(11, 19, 24, 29, 34, 49),
                   labels = c("12-19", "20-24", "25-29", "30-34", "35-49"))
g <- tapply(rates$tef, list(rates$group, rates$anio), sum)[, c("2019", "2025")]
data.frame(group = rownames(g), children_2019 = round(g[, 1], 3),
           children_2025 = round(g[, 2], 3),
           change_pct = round(100 * (g[, 2] / g[, 1] - 1), 1),
           contribution_pct = round(100 * (g[, 2] - g[, 1]) / sum(g[, 2] - g[, 1]), 1),
           row.names = NULL)
```

    #>   group children_2019 children_2025 change_pct contribution_pct
    #> 1 12-19         0.344         0.197      -42.9             26.4
    #> 2 20-24         0.492         0.345      -29.7             26.1
    #> 3 25-29         0.465         0.360      -22.6             18.8
    #> 4 30-34         0.371         0.288      -22.4             14.9
    #> 5 35-49         0.301         0.223      -25.7             13.8

**Reading.** The TFR fell from 1.97 to 1.41 in six years. It fell at
every age, but most of all before age 20 (−43%). Women under 25 account
for slightly more than half of the total decline.

**Practise.** What would the 2025 TFR be if women under 20 had kept
their 2019 rates?

**Show the answer**

``` r

round(sum(g[-1, "2025"]) + g["12-19", "2019"], 2)
```

    #> [1] 1.56

It would still be below the 1.65 implied by the official projection for
2025: adolescent fertility alone does not explain the gap.

#### Exercise 3. Where do the central and low variants come from?

**Question.** What TFR does each variant assume in 2030, 2035 and 2050?

**How it is done.** From the 2025 TFR, the distance to the floor halves
every 5 years: $`F_t = F_\infty + (F_{2025}-F_\infty) 2^{-(t-2025)/5}`$,
where $`F_t`$ is the TFR.

``` r

variant <- function(year, floor, half_life = 5) {
  floor + (tfr[["2025"]] - floor) * 2^(-(year - 2025) / half_life)
}
horizon <- c(2030, 2035, 2050)
rbind(central = round(variant(horizon, floor = 1.20), 2),
      low     = round(variant(horizon, floor = 1.00), 2))
```

    #>         [,1] [,2] [,3]
    #> central 1.31 1.25 1.21
    #> low     1.21 1.10 1.01

``` r

# What the package declares
subset(pob_escenarios(), escenario %in% c("fecundidad_central", "fecundidad_baja"),
       select = c(escenario, tgf_2030, tgf_2035, tgf_2050))
```

    #>            escenario tgf_2030 tgf_2035 tgf_2050
    #> 3 fecundidad_central     1.31     1.25     1.21
    #> 4    fecundidad_baja     1.21     1.10     1.01

**Reading.** The formula and the package agree. Most of the decline
happens in the first ten years; after that the TFR is almost stable. The
floor and the half-life are assumptions, not estimates.

**Practise.** What TFR would the central variant give in 2030 with a
half-life of 10 years?

**Show the answer**

``` r

round(variant(2030, floor = 1.20, half_life = 10), 2)
```

    #> [1] 1.35

The difference from the 5-year half-life is small in 2030, because the
initial distance to the floor is only 0.21 children per woman.

#### Exercise 4. From the TFR to the population: the factor of one cohort

**Question.** How does the 2026 TFR become the population aged 0 in the
central scenario?

**How it is done.** In four steps:

1.  Schedule $`s_a`$: distribution of fertility by age, average of
    2023–2025.
2.  Births: $`B_{2026} = F_{2026} \sum_a s_a W_{a,2026}`$.
3.  Ratio to the births of the projection:
    $`r_t = B_t / B_t^{\text{INEC}}`$.
4.  Children aged 0 on 30 June 2026 were born between July 2025 and June
    2026, so their factor is the average of $`r_{2025}`$ and
    $`r_{2026}`$.

``` r

# 1. Age schedule, average of 2023-2025
sched <- subset(rates, anio %in% 2023:2025)
sched$s <- sched$tef / ave(sched$tef, sched$anio, FUN = sum)
s <- tapply(sched$s, sched$edad, mean)

# 2. Births in 2026 with the women of the projection
women <- subset(poblacion("nacional", anio = 2026, edad = "simple", sexo = TRUE),
                sexo == "mujer" & edad %in% 12:49)
b_2026 <- variant(2026, floor = 1.20) * sum(s * women$poblacion)

# 3 and 4. Ratios r and cohort factor
r_2025 <- registered[["2025"]] / implied[["2025"]]
r_2026 <- b_2026 / implied[["2026"]]
by_hand <- (r_2025 + r_2026) / 2

# Comparison with the package
infants <- function(e) subset(poblacion("nacional", anio = 2026, edad = "simple",
                                        escenario = e), edad == 0)$poblacion
c(births_2026 = round(b_2026), r_2025 = round(r_2025, 4), r_2026 = round(r_2026, 4))
```

    #> births_2026      r_2025      r_2026
    #> 205605.0000      0.8561      0.8478

``` r

c(by_hand = round(by_hand, 4),
  package = round(infants("fecundidad_central") / infants("oficial"), 4))
```

    #> by_hand package
    #>  0.8519  0.8519

**Reading.** The factor computed by hand matches the package. The
population aged 0 in 2026 is reduced by 14.8%, and that cohort keeps the
same factor as it ages: in 2031 it will apply to children aged 5.

**Practise.** Check that the factor is kept in 2031, at age 5.

**Show the answer**

``` r

five <- function(e) subset(poblacion("nacional", anio = 2031, edad = "simple",
                                     escenario = e), edad == 5)$poblacion
round(five("fecundidad_central") / five("oficial"), 4)
```

    #> [1] 0.8519

#### Exercise 5. Do the territorial levels add up?

**Question.** Each province has its own decline in births. Do they still
add up to the country, and what does a canton receive?

**How it is done.** The under-5s of 2030 summed by province are compared
with the national total, and the factor of the cantons of Loja with that
of their province.

``` r

under5 <- function(level, e, ...) {
  subset(poblacion(level, anio = 2030, edad = c(0, 5), escenario = e, ...),
         edad == "0-4")
}
c(country = under5("nacional", "fecundidad_central")$poblacion,
  sum_provinces = sum(under5("provincia", "fecundidad_central")$poblacion),
  sum_cantons = sum(under5("canton", "fecundidad_central")$poblacion))
```

    #>       country sum_provinces   sum_cantons
    #>       1064178       1064181       1064178

``` r

# Factor of the province of Loja and range of the factor of its cantons
f_prov <- under5("provincia", "fecundidad_central", provincia = "11")$poblacion /
  under5("provincia", "oficial", provincia = "11")$poblacion
f_cant <- under5("canton", "fecundidad_central", provincia = "11")$poblacion /
  under5("canton", "oficial", provincia = "11")$poblacion
round(c(province = f_prov, canton_min = min(f_cant), canton_max = max(f_cant)), 3)
```

    #>   province canton_min canton_max
    #>      0.734      0.733      0.735

**Reading.** The three levels agree, except for rounding to whole
persons. Cantons receive almost the same factor as their province; the
small differences come from rounding and from the distribution by single
age. The scenario therefore does **not** inform about fertility
differences between cantons of the same province.

**Practise.** Which three provinces have the largest reduction?

**Show the answer**

``` r

o <- under5("provincia", "oficial")
ce <- under5("provincia", "fecundidad_central")
o$diff_pct <- round(100 * (ce$poblacion[match(o$dpa_provin, ce$dpa_provin)] /
                             o$poblacion - 1), 1)
head(o[order(o$diff_pct), c("provincia", "diff_pct")], 3)
```

    #>    provincia diff_pct
    #> 1      Azuay    -33.8
    #> 5      Cañar    -32.2
    #> 21      Loja    -26.6

#### Exercise 6. Why was the bayesTFR interval widened?

**Question.** An 80% interval should leave 10% of the cases below it.
Does bayesTFR achieve that in countries similar to Ecuador?

**How it is done.** From the runs truncated at 2019 and 2022, take the
countries with a TFR between 1.4 and 2.3. For each case compute
$`s = (\text{median}-\text{observed})/(\text{median}-\text{p10})`$; if
$`s>1`$, the value fell below the 10th percentile. The 90th percentile
of $`s`$ is the factor that leaves out exactly 10%.

``` r

cases <- subset(read_result("bayestfr_calibracion_casos.csv"),
                tgf_corte >= 1.4 & tgf_corte <= 2.3)
c(countries = length(unique(cases$country_code)), cases = nrow(cases),
  below_p10_pct = round(100 * mean(cases$observada < cases$p10), 1))
```

    #>     countries         cases below_p10_pct
    #>         112.0         520.0          13.5

``` r

cal_factor <- unname(quantile(cases$s, 0.9))
round(cal_factor, 2)
```

    #> [1] 1.24

``` r

# Ecuador's 10th percentile before and after calibration
bt <- subset(read_result("bayestfr_comparacion_tgf.csv"), anio %in% c(2030, 2035, 2050))
data.frame(year = bt$anio, median = round(bt$bayes_p50, 2),
           p10 = round(bt$bayes_p10, 2),
           p10_calibrated = round(bt$bayes_p50 -
                                    cal_factor * (bt$bayes_p50 - bt$bayes_p10), 2))
```

    #>   year median  p10 p10_calibrated
    #> 1 2030   1.35 1.13           1.08
    #> 2 2035   1.33 1.03           0.96
    #> 3 2050   1.29 0.93           0.84

**Reading.** 13.5% fell below instead of 10%: the lower bound was too
close to the median. Moving the 10th percentile 24% further away gives
the values of `"fecundidad_bayesiana_p10"`.

**Practise.** Does the problem get worse further ahead? Compute the
percentage below the 10th percentile by horizon (in years).

**Show the answer**

``` r

round(100 * tapply(cases$observada < cases$p10, cases$horizonte, mean), 1)
```

    #>    1    2    3    4
    #> 11.5 10.6 15.4 18.3

At four years it is clearly higher than at one. The factor was estimated
on horizons of up to four years; beyond that it is an extrapolation.

#### Exercise 7. Which method predicted the decline best?

**Question.** With data only up to 2019 or up to 2022, how wrong is each
method in the following years?

**How it is done.** Compute the mean absolute error,
$`\frac1n\sum|\text{projected}-\text{observed}|`$, and how many values
fell inside the intervals.

``` r

ev <- read_result("bayestfr_validacion_evaluacion.csv")
methods <- c(bayesTFR = "bayes_mediana", constant = "constante",
             central = "central", inec = "inec")
mae <- sapply(methods, function(m) tapply(abs(ev[[m]] - ev$observada), ev$corte, mean))
round(mae, 2)
```

    #>      bayesTFR constant central inec
    #> 2019     0.32     0.42    0.06 0.13
    #> 2022     0.15     0.21    0.09 0.17

``` r

# Years evaluated and how many fell inside the 80% and 95% intervals
aggregate(cbind(years = 1, in_80 = en_80, in_95 = en_95) ~ corte, data = ev, FUN = sum)
```

    #>   corte years in_80 in_95
    #> 1  2019     4     0     2
    #> 2  2022     3     1     3

**Reading.** The central rule had the smallest error at both cut-offs
(`corte`), and bayesTFR did better than a constant TFR. These are only 7
comparisons for one country, and the floor and half-life of the central
rule were chosen knowing 2025: this is an indication in its favour, not
proof.

**Practise.** Was bayesTFR always wrong in the same direction? Compute
the signed error.

**Show the answer**

``` r

data.frame(cutoff = ev$corte, year = ev$anio,
           error = round(ev$bayes_mediana - ev$observada, 2))
```

    #>   cutoff year error
    #> 1   2019 2022  0.18
    #> 2   2019 2023  0.25
    #> 3   2019 2024  0.40
    #> 4   2019 2025  0.45
    #> 5   2022 2023  0.04
    #> 6   2022 2024  0.18
    #> 7   2022 2025  0.22

Every error is positive and grows with the horizon: it is bias, not
noise. That is why its median is treated as a high reference.

#### Exercise 8. How large is the mortality gap at ages 65 and over?

**Question.** Do as many older people die as the projection assumes?

**How it is done.** People aged 65 and over in $`t`$ who are not among
those aged 66 and over in $`t+1`$ are the deaths the projection assumes
(migration is small at those ages). They are compared with registered
deaths, multiplied by a constant calibrated on 2015–2019.

``` r

mort <- subset(read_result("mortalidad_cohortes.csv"), edad_desde == 65 & anio >= 2015)
data.frame(period = mort$periodo, projection = mort$d_inec,
           registered = round(mort$d_reg_aj), diff_pct = round(mort$dif_pct, 1),
           covid = mort$covid)
```

    #>      period projection registered diff_pct covid
    #> 1 2015-2016      39675      40023      0.9 FALSE
    #> 2 2016-2017      40904      41860      2.3 FALSE
    #> 3 2017-2018      39146      43313     10.6 FALSE
    #> 4 2018-2019      41078      44618      8.6 FALSE
    #> 5 2019-2020      69016      60005    -13.1  TRUE
    #> 6 2020-2021      84360      69615    -17.5  TRUE
    #> 7 2021-2022      67067      59937    -10.6  TRUE
    #> 8 2022-2023      57429      52912     -7.9 FALSE
    #> 9 2023-2024      56224      51570     -8.3 FALSE

``` r

# Mean gap of the two post-pandemic periods
gap <- -mean(mort$dif_pct[mort$anio >= 2022])
round(c(gap_pct = gap, package_pct = 100 * pob_mortalidad()$desvio_inicial), 2)
```

    #>     gap_pct package_pct
    #>        8.07        8.07

``` r

# Gap left in each year: it halves every 5 years
year <- c(2022, 2027, 2035, 2050)
setNames(round(gap * 2^(-(year - 2022) / 5), 1), year)
```

    #> 2022 2027 2035 2050
    #>  8.1  4.0  1.3  0.2

**Reading.** Registered deaths in 2022–2024 are 8.07% fewer than those
of the projection. In 2017–2019 the gap had the opposite sign and a
similar size, so two periods are not enough to assume it is permanent:
that is why the scenario fades it out.

**Practise.** Express the same gap the other way round: how many more
deaths does the projection assume than those registered?

**Show the answer**

``` r

post <- mort[mort$anio >= 2022, ]
round(100 * (mean(post$d_inec / post$d_reg_aj) - 1), 1)
```

    #> [1] 8.8

The base of the percentage changes, so it is not 8.07%. Always state the
denominator when reporting it.

#### Exercise 9. Does a vaccination coverage change?

**Question.** A programme records 190,000 vaccinated children under 1 in
2026 (**fictitious figure**). What is its coverage, and how uncertain is
it?

**How it is done.** The same numerator is divided by the denominator of
each scenario.

``` r

doses <- 190000
scen <- c("oficial", "fecundidad_constante", "fecundidad_central", "fecundidad_baja",
          "fecundidad_bayesiana_p90", "fecundidad_bayesiana",
          "fecundidad_bayesiana_p10")
denominator <- sapply(scen, infants)
data.frame(scenario = scen, under_1 = unname(denominator),
           coverage_pct = round(100 * doses / unname(denominator), 1))
```

    #>                   scenario under_1 coverage_pct
    #> 1                  oficial  257108         73.9
    #> 2     fecundidad_constante  221207         85.9
    #> 3       fecundidad_central  219034         86.7
    #> 4          fecundidad_baja  216998         87.6
    #> 5 fecundidad_bayesiana_p90  224597         84.6
    #> 6     fecundidad_bayesiana  219036         86.7
    #> 7 fecundidad_bayesiana_p10  212320         89.5

**Reading.** With the official denominator coverage is below 75%; with
the adjusted scenarios it lies between 85% and 90%. Most of the
difference comes from correcting births that are already registered; the
choice of variant matters much less, because in 2026 they all start from
the same point. Report both the official coverage and that of the
central scenario.

**Practise.** How many children remain to be vaccinated to reach 95%
under the official projection and under the central scenario?

**Show the answer**

``` r

round(0.95 * denominator[c("oficial", "fecundidad_central")] - doses)
```

    #>            oficial fecundidad_central
    #>              54253              18082

The operational gap is very different: with the official denominator the
programme would be looking for children who, according to the registers,
were never born.

### Roadmap and references

**Roadmap** ([issue \#21](https://github.com/f-slg/pobecu/issues/21)):
~~standard convergence~~, ~~out-of-sample validation~~, ~~sensitivity~~
(done: alternative choices for the splice, 2020–2021, the provisional
2025 figure and late registration move the 2030 and 2050 median by 0.03
children per woman or less; a second full 62,000-iteration run
reproduced the first within 0.015) and ~~provinces~~ (done: the central
scenario falls inside bayesTFR’s 80% interval for under-5s in all 24
provinces in 2030 and 2035) and ~~the `"fecundidad_bayesiana"`
scenarios~~ (done, development version), with ~~calibrated intervals~~
(done: across 112 low-fertility countries, 13.5% of out-of-sample values
fell below the 10th percentile, so its distance to the median is scaled
by 1.24; the 90th percentile is kept). ~~Parishes~~ (diagnosis done): in
2025, cantonal seats register 6% more births than pobecu estimates and
rural parishes 13% fewer. The gap already existed in 2023, the year
after the census, so it mostly reflects the mother’s declared residence,
and parishes keep their canton’s factor. Next: annual updates. Changes
go to GitHub first; the next CRAN release will not be submitted before
June 2027.

> **Article in English:** [Scenarios adjusted to registered fertility:
> method and
> validation](https://f-slg.github.io/pobecu/articles/registered-fertility.html).
> The full equations of the bayesTFR model and the list of validation
> scripts are in the [Spanish
> README](https://f-slg.github.io/pobecu/GUIA.html#14-escenarios-ajustados-por-la-fecundidad-registrada)
> and in `validacion/estadisticas-vitales/`.

**References.**

- Alkema, L., Raftery, A. E., Gerland, P., Clark, S. J., Pelletier, F.,
  Buettner, T. and Heilig, G. K. (2011). Probabilistic projections of
  the total fertility rate for all countries. *Demography*, 48(3),
  815–839.
- Gelman, A. and Rubin, D. B. (1992). Inference from iterative
  simulation using multiple sequences. *Statistical Science*, 7(4),
  457–472.
- Instituto Nacional de Estadística y Censos (2024). *Proyecciones
  poblacionales, Revisión 2024*. Quito: INEC.
- Instituto Nacional de Estadística y Censos (2026). *Estadísticas de
  Nacidos Vivos y Defunciones Fetales, 2025*. Quito: INEC.
  <https://www.ecuadorencifras.gob.ec/nacidos-vivos-y-defunciones-fetales/>
- Liu, P. and Raftery, A. E. (2020). Accounting for uncertainty about
  past values in probabilistic projections of the total fertility rate
  for most countries. *The Annals of Applied Statistics*, 14(2),
  685–705.
- Raftery, A. E., Alkema, L. and Gerland, P. (2014). Bayesian population
  projections for the United Nations. *Statistical Science*, 29(1),
  58–68.
- Ševčíková, H., Alkema, L. and Raftery, A. E. (2011). bayesTFR: An R
  package for probabilistic projections of the total fertility rate.
  *Journal of Statistical Software*, 43(1), 1–29.
- Ševčíková, H., Raftery, A. E. and Gerland, P. (2018). Probabilistic
  projection of subnational total fertility rates. *Demographic
  Research*, 38(60), 1843–1884.
- United Nations, Department of Economic and Social Affairs, Population
  Division (2024). *World Population Prospects 2024*. New York: United
  Nations.

## Ready-to-use scripts

The GitHub version installs six commented scripts for common public
health tasks (comments in Spanish). Each runs as is with example data;
change the variables at the top and replace the fictitious data with
your own.

``` r

dir(system.file("scripts", package = "pobecu"))
# Copy one to the working directory before editing it
file.copy(system.file("scripts", "02_tasas_parroquiales.R", package = "pobecu"), ".")
```

| Script | Purpose |
|----|----|
| `01_coberturas_vacunacion.R` | Vaccination coverage among children under one, by province, with the official and the central-scenario denominators; flags coverage above 100% and draws a dumbbell chart |
| `02_tasas_parroquiales.R` | Groups counts after code harmonisation, computes Poisson intervals and checks census reporting completeness before computing a canton rate |
| `03_escenarios_territorio.R` | The four scenarios for a province or canton, total population and under-5s, as a table, chart and PNG |
| `04_exportar_poblacion.R` | Exports the four territorial levels by sex and age group to Excel-friendly UTF-8 CSV and, with `writexl`, to .xlsx (Power BI, Looker Studio, QGIS), with row-level provenance and a parish–canton consistency check |
| `05_menores_un_anio.R` | Under-1 population, 2020–2030: official projection versus the scenarios, with approximate population bounds, registered births and the difference by province or canton |
| `06_tasa_ajustada_edad.R` | Crude and directly age-standardised rates for Cuenca and Loja using synthetic counts and national weights for 2025 |

The Spanish guide has an **examples section** with each script’s chart
and output, and the full code in a collapsible block below each one
([Ejemplos de los
scripts](https://f-slg.github.io/pobecu/GUIA.html#ejemplos-de-los-scripts)).

## Glossary

| Spanish | English |
|----|----|
| [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md) | query population |
| [`pob_fuentes()`](https://f-slg.github.io/pobecu/reference/pob_fuentes.md) | available sources and coverage |
| [`buscar_pob()`](https://f-slg.github.io/pobecu/reference/buscar_pob.md) | search the pobecu catalogue by name |
| [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md), [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) | join denominators / compute rates |
| [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md) | map with population and density (needs geoecu) |
| [`homologar_parroquia()`](https://f-slg.github.io/pobecu/reference/homologar_parroquia.md), [`homologar_canton()`](https://f-slg.github.io/pobecu/reference/homologar_canton.md) | convert CONALI 2026 codes to 2022 Census units |
| [`agrupar_unidades()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md), [`agrupar_cabeceras()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md) | convert a geoecu layer to 2022 Census units |
| [`pob_ajustar()`](https://f-slg.github.io/pobecu/reference/pob_ajustar.md), [`pob_estimar()`](https://f-slg.github.io/pobecu/reference/pob_estimar.md) | fit the scenario model / estimate 1900–2100 |
| `nivel = "nacional" / "provincia" / "canton" / "parroquia"` | national / province / canton / parish |
| `anio`, `sexo`, `edad`, `area` | year, sex, age, urban/rural area |
| `hombre`, `mujer`, `urbana`, `rural` | male, female, urban, rural |
| `casos`, `tasa`, `por` | cases, rate, rate base (e.g. 100,000) |

## Methodology, citation and contributing

- [Methodology
  vignette](https://f-slg.github.io/pobecu/articles/metodologia.html)
  and [maps with
  geoecu](https://f-slg.github.io/pobecu/articles/pobecu-geoecu.html)
  (Spanish).
- Primary sources: [INEC population estimates and
  projections](https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/)
  and the [2022 Census population
  structure](https://www.censoecuador.gob.ec/wp-content/uploads/2024/04/01_2022_CPV_Estructura_poblacional.xlsx).
- Cite with `citation("pobecu")` or the **Cite this repository** button:
  Salas Guerrero, R. F. (2026). *pobecu: Population of Ecuador by
  Province, Canton and Parish*. R package version 0.4.0.
  <https://doi.org/10.32614/CRAN.package.pobecu>. When using parish
  data, state that they are pobecu estimates and also cite the INEC
  census and cantonal projections.

Bugs and proposals are welcome in
[Issues](https://github.com/f-slg/pobecu/issues), in English or Spanish.
See the [contributing
guide](https://github.com/f-slg/pobecu/blob/main/.github/CONTRIBUTING.md)
and the [code of
conduct](https://github.com/f-slg/pobecu/blob/main/.github/CODE_OF_CONDUCT.md).
Code under the
[MIT](https://github.com/f-slg/pobecu/blob/main/LICENSE.md) licence;
data from INEC publications.
