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

| `escenario`              | Fertility assumption from 2026                 |
|--------------------------|------------------------------------------------|
| `"oficial"` (default)    | INEC projection, unchanged (implied TFR ≈ 1.6) |
| `"fecundidad_constante"` | TFR stays at the 2025 registered level (1.41)  |
| `"fecundidad_central"`   | TFR converges to 1.20 (half-life 5 years)      |
| `"fecundidad_baja"`      | TFR converges to 1.00                          |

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
| A stress test with a sharp, sustained decline | `"fecundidad_baja"` |

### Comparison with the UN fertility model (bayesTFR, exploratory)

The floors of the central and low scenarios (1.20 and 1.00) are pobecu
assumptions. To check them, Ecuador’s TFR was projected with bayesTFR,
the Bayesian hierarchical model the United Nations (UN) Population
Division uses in *World Population Prospects* (WPP). It was fed with WPP
2024 for all countries and, for Ecuador, with the registered TFR spliced
onto WPP from 2022 (8 Markov chain Monte Carlo chains, 2,000
trajectories to 2050). Results on the registered-births scale:

| TFR (children per woman) | 2030 | 2035 | 2040 | 2050 |
|----|----|----|----|----|
| bayesTFR median | **1.35** | **1.33** | **1.32** | **1.30** |
| bayesTFR 80% interval | 1.14–1.52 | 1.04–1.56 | 1.00–1.59 | 0.93–1.63 |
| INEC official projection | 1.60 | 1.59 | 1.60 | 1.62 |
| WPP 2024 (UN) | 1.69 | 1.67 | 1.65 | 1.63 |
| pobecu central scenario | 1.31 | 1.25 | 1.23 | 1.21 |
| Percentile of INEC’s assumption | 98 | 93 | 91 | 89 |
| Percentile of the central scenario | 39 | 36 | 35 | 37 |
| Percentile of the constant / low scenarios | 68 / 21 | 67 / 15 | 68 / 14 | 66 / 16 |

![Ecuador's TFR projected by bayesTFR with 80% and 95% intervals,
compared with the registered TFR, the INEC projection, WPP 2024 and the
pobecu scenarios](reference/figures/README-escenarios-bayestfr.png)

The model expects the decline to slow down rather than reverse, and
INEC’s assumption lies at the top of the distribution (2% probability of
being exceeded in 2030, 11% in 2050). With the bayesTFR median, Ecuador
would have about 463,000 fewer inhabitants than in the official
projection in 2035 (−2.4%) and 1.2 million fewer in 2050 (−5.7%). This
is an exploratory run: the UN uses chains of 62,000 iterations, and 2 of
112 parameters have not fully converged, although Ecuador’s results
change by 0.02 children per woman or less across chain choices
([details](https://github.com/f-slg/pobecu/blob/main/validacion/estadisticas-vitales/README.md#proyecci%C3%B3n-probabil%C3%ADstica-de-la-fecundidad-con-bayestfr-paso-2-exploratorio)).

**Roadmap** ([issue \#21](https://github.com/f-slg/pobecu/issues/21)):
standard convergence, out-of-sample validation with data up to 2019 and
2022, provinces with their own registered TFR, a
`"fecundidad_bayesiana"` scenario with 80% bounds, allocation of
under-5s to parishes using births registered by the mother’s parish of
residence, and annual updates. Changes go to GitHub first; the next CRAN
release will not be submitted before June 2027.

> The full method, the registered-versus-projected births table, the
> mortality check (cohorts aged 65+), the limitations and the validation
> scripts are in the [Spanish
> README](https://f-slg.github.io/pobecu/README.html#14-escenarios-ajustados-por-la-fecundidad-registrada)
> and in `validacion/estadisticas-vitales/`.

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
