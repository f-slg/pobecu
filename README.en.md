# pobecu

**Population of Ecuador by province, canton and parish, ready to analyse
in R.**

[Español](https://f-slg.github.io/pobecu/README.md) · **English**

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

> **About the language.** This is a shortened translation of the Spanish
> README, which is generated from
> [README.Rmd](https://github.com/f-slg/pobecu/blob/main/README.Rmd) and
> shows the real R output of every example. The package is aimed at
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
# remotes::install_github("f-slg/pobecu")

# For the plots and maps in this guide
install.packages(c("ggplot2", "scales", "geoecu", "sf"))
```

``` r

library(pobecu)

poblacion("nacional", anio = c(2022, 2025, 2030))
pob_fuentes()                                   # available coverage
```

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

## Parishes: estimate and consistency

The package covers **1,042 units of the 2022 Census**: 221 cantonal
seats and 821 rural parishes (urban parishes are grouped into the
cantonal seat, code suffix `50`). The official cantonal projection is
distributed among parishes using their shares in the 2010 and 2022
censuses (logit extrapolation), and sex and age are adjusted by
iterative proportional fitting (IPF) from the 2022 census structure.
Parish figures always add up exactly to the official canton total; that
proves accounting consistency, **not** the accuracy of each parish.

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
> README](https://f-slg.github.io/pobecu/README.html#13-reconstrucci%C3%B3n-y-escenarios-de-poblaci%C3%B3n-19002100).

## Fertility-adjusted scenarios (pobecu 0.4.0)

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
| `"fecundidad_bayesiana_p10"`, `"fecundidad_bayesiana_p90"` | Bounds of the bayesTFR 80% interval (0.96 and 1.57 in 2035); the lower one calibrated on the out-of-sample validation |

``` r

pob_escenarios()   # assumptions and method (?pob_escenarios)
poblacion("nacional", anio = c(2030, 2035, 2050), escenario = "fecundidad_central")
pob_tasa(datos, "casos", nivel = "provincia", escenario = "fecundidad_central")
```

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
| Planning services for children (vaccines, well-child visits, school places, supplies) | `"fecundidad_central"`, alongside `"oficial"` |
| A plausible upper bound if fertility stops falling | `"fecundidad_constante"` |
| An 80% probability interval for future fertility | `"fecundidad_bayesiana"` with `"fecundidad_bayesiana_p10"` and `"fecundidad_bayesiana_p90"` (the median is a high reference, see the validation below) |
| A stress test with a sharp, sustained decline | `"fecundidad_baja"` |
| Denominators for older people, especially 80+ | `mortalidad = "registrada"`, alongside the official one |

**Registered mortality (ages 65+).** `mortalidad = "registrada"`
corrects the projection’s mortality at ages 65 and over: following
cohorts from one year to the next, the projection assumes about 8% more
deaths in 2022–2024 than registered (after calibrating
under-registration on 2015–2019). The gap is halved every 5 years, since
only two post-COVID years are available. It adds 2.4% to the population
aged 80+ in 2030 and 2.2% in 2035, and under 0.1% to the total; it
combines with any fertility scenario (see
[`?pob_mortalidad`](https://f-slg.github.io/pobecu/reference/pob_mortalidad.md)).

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
a country-specific double-logistic curve, $`f_{c,t+1} = f_{c,t} -
g(f_{c,t}\mid\boldsymbol\theta_c) + \varepsilon_{c,t}`$, whose
parameters are drawn from world-level distributions; the error variance
depends on the TFR level and errors are autocorrelated. In phase III
(post-transition) the TFR follows a hierarchical AR(1) around a
long-term level, $`f_{c,t+1}-\mu_c =
\rho_c(f_{c,t}-\mu_c)+\varepsilon_{c,t}`$, estimated from countries that
have completed the decline. Ecuador enters with WPP 2024 up to 2019 and,
from 2022, the relative change of the registered TFR applied to the WPP
level (`use.wpp.data = FALSE`, because WPP 2024 still puts 2023 at 1.82
versus 1.63 registered). Trajectories are multiplied by 0.9695
(registered / WPP ratio) and each one goes through the same
births-and-cohorts computation as the deterministic scenarios.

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
| bayesTFR 80% interval | 1.14–1.53 | 1.03–1.57 | 0.99–1.59 | 0.93–1.62 |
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
reference for Ecuador, and `"fecundidad_central"` remains the
recommended planning scenario. Caveats: the central rule’s floor and
half-life were chosen knowing 2025, INEC’s Revision 2024 is not fully
out of sample for the 2019 cut-off, and the validation runs are shorter
(10,000 iterations; the 2022 cut-off has 38 of 106 parameters above
1.1), so their intervals are approximate
([details](https://github.com/f-slg/pobecu/blob/main/validacion/estadisticas-vitales/README.md)).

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

> The full method (including the model equations), the
> registered-versus-projected births table, the mortality check (cohorts
> aged 65+), the limitations and the validation scripts are in the
> [Spanish
> README](https://f-slg.github.io/pobecu/README.html#14-escenarios-ajustados-por-la-fecundidad-registrada)
> and in `validacion/estadisticas-vitales/`.

## Ready-to-use scripts

The package installs five commented scripts for common public health
tasks (comments in Spanish). Each runs as is with example data; change
the variables at the top and replace the fictitious data with your own.

``` r

dir(system.file("scripts", package = "pobecu"))
# Copy one to the working directory before editing it
file.copy(system.file("scripts", "02_tasas_parroquiales.R", package = "pobecu"), ".")
```

| Script | Purpose |
|----|----|
| `01_coberturas_vacunacion.R` | Vaccination coverage among children under one, by province, with the official and the central-scenario denominators; flags coverage above 100% and draws a dumbbell chart |
| `02_tasas_parroquiales.R` | Parish rates with exact Poisson confidence intervals and a correct canton rate (sum of cases and population, not an average of rates); accepts urban and CONALI parish codes |
| `03_escenarios_territorio.R` | The four scenarios for a province or canton, total population and under-5s, as a table, chart and PNG |
| `04_exportar_poblacion.R` | Exports the four territorial levels by sex and age group to Excel-friendly UTF-8 CSV and, with `writexl`, to .xlsx (Power BI, Looker Studio, QGIS), with a parish–canton consistency check |
| `05_menores_un_anio.R` | Under-1 population, 2020–2030: official projection versus the scenarios, with the 80% interval, registered births and the difference by province or canton |

The Spanish README has an **examples section** with each script’s chart
and output, and the full code in a collapsible block below each one
([Ejemplos de los
scripts](https://f-slg.github.io/pobecu/README.html#ejemplos-de-los-scripts)).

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
