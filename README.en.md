# pobecu <img src="man/figures/logo.png" align="right" height="120" alt="pobecu logo" />

**Ecuadorian population denominators for rates, coverage indicators and maps in R.**
Query population by territory, year, sex, age and urban or rural residence.
National, provincial and canton figures come from **INEC's 2024 Revision,
including the 2025 urban/rural update**. Parish figures are pobecu estimates
based on the 2010 and 2022 censuses and the official canton projection.

[![CRAN](https://www.r-pkg.org/badges/version/pobecu)](https://cran.r-project.org/package=pobecu)
[![R-CMD-check](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml)
[DOI](https://doi.org/10.32614/CRAN.package.pobecu) ·
[Documentation](https://f-slg.github.io/pobecu/) ·
[Detailed English guide](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md) ·
[Español](https://github.com/f-slg/pobecu/blob/main/README.md)

[Install](#installation-and-first-query) · [Coverage](#coverage) ·
[Rates](#joining-denominators-and-computing-rates) ·
[Maps](#territorial-codes-and-maps-with-geoecu) ·
[Scenarios](#fertility-adjusted-scenarios) · [Gallery](#population-gallery) · [Scripts](#ready-to-use-scripts)

![Age distribution by sex in Ecuador in 2025 and 2050. Older age groups account for a larger share of the projected population in 2050.](man/figures/README-piramide-portada-en.png)

## What's new

**Release candidate 0.5.0-rc1** is available on GitHub for testing.
R displays `0.4.99.1` so the final `0.5.0` will sort above this build.
The stable release on CRAN is `0.4.0`.

| Version | Features |
|---|---|
| **CRAN 0.4.0** | Official population, parish estimates, rates, DPA code harmonisation, maps, 1900–2100 territorial scenarios and three deterministic fertility scenarios. |
| **GitHub 0.5.0-rc1** | Rates by urban/rural residence, strict checks, provenance in tables and maps, bayesTFR-based scenarios, optional registered mortality and fertility weights by age, sex and area. |

The default `escenario = "oficial"` uses the INEC baseline. For parish queries,
it uses pobecu's estimate based on the official canton projection.
[Changelog](https://github.com/f-slg/pobecu/blob/main/NEWS.md)

## Installation and first query

```r
install.packages("pobecu")
library(pobecu)
poblacion("nacional", anio = c(2022, 2025, 2030))
```

Figures refer to **30 June**. INEC provides demographic estimates through 2022
and projections from 2023. The 2022 census count is a separate measurement.

## Coverage

| Level | Years | Ages | Urban/rural residence | Source |
|---|---|---|---|---|
| National | 1950–2050 | Single years and five-year groups, through 100+ | 2010–2035 | INEC |
| Province | 1990–2035 | Single years and five-year groups, through 100+ | 2010–2035 | INEC |
| Canton | 2010–2035 | Single years and five-year groups, through 100+ | 2010–2035 | INEC |
| Parish | 2010–2035 | Five-year groups, through 85+ | — | pobecu estimate |

```r
poblacion("canton", provincia = "Loja", canton = "Loja",
          anio = 2025, sexo = TRUE, edad = c(0, 5, 65))
```

Keep DPA territorial codes as text to preserve leading zeros. The age cuts
above return ages 0–4, 5–64 and 65 or older. Five-year data are included.
Single-year ages and cuts such as `c(0, 1, 5)` require an initial download.
[Age groups, pyramids and offline use](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#ages-groups-and-pyramids)

## Joining denominators and computing rates

```r
cases <- data.frame(dpa_canton = c("1101", "1102"), anio = 2025,
                    casos = c(120, 8))  # Synthetic counts
pob_tasa(cases, "casos", por = 100000)
```

Match the territory, year and population group for counts and denominators.
Request age and sex breakdowns explicitly. For a combined rate, divide the
sum of counts by the sum of their compatible denominators. Unmatched records
and zero denominators produce `NA` and a warning.
[Age-specific rates and coverage](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#joining-denominators-and-computing-rates)

### A rural rate in Loja

**GitHub 0.5.0-rc1**. In a fresh session, [install the development version](#test-the-github-version-before-cran).
These three cases are synthetic.

```r
rural <- data.frame(dpa_provin = "11", anio = 2025, area = "rural", casos = 3)
resultado <- pob_tasa(rural, "casos", nivel = "provincia", area = TRUE,
                      procedencia = TRUE, estricto = TRUE)
resultado[c("area", "anio_denominador", "poblacion", "tasa", "origen_poblacion")]
```

The 2025 rural denominator is **194,948** and the rate is **1.54 per 100,000**.
With CRAN 0.4.0, obtain the breakdown with `poblacion("provincia", anio = 2025,
area = TRUE)` and join by DPA code, year and area. The CRAN rate function
uses the full province if you pass a table with an `area` column.

Development builds warn about unused strata and conflicting years.
`estricto = TRUE` turns those warnings, unmatched keys and duplicate
denominators into errors. Select `sexo = TRUE` or an age breakdown as needed.

## Parishes: estimate and consistency

The 1,042 units of the 2022 Census comprise 221 canton seats and 821 rural
parishes. pobecu allocates each official canton projection using census
shares and adjusts its age and sex structure. Under the official baseline, estimates add up exactly to the parent canton.
Adjusted scenarios can differ by a few people because of rounding. Their local accuracy needs separate evidence; this method
provides no parish-level uncertainty intervals.
[Parish estimation](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#parishes-estimate-and-consistency)

## Territorial codes and maps with geoecu

`geoecu` uses **2026 CONALI** boundaries; `pobecu` uses **2022 Census**
units. Harmonise the event codes before aggregating. For example, add
Borbón (`0809`) to Eloy Alfaro (`0802`) to match its census denominator.

The example uses one synthetic count per source canton and year.

```r
eventos <- data.frame(dpa_canton = c("0809", "0802"), anio = 2025,
                      casos = c(8, 17))
stopifnot(!anyNA(eventos[c("dpa_canton", "anio")]),
          !anyDuplicated(eventos[c("dpa_canton", "anio")]))
eventos$dpa_canton <- pobecu::homologar_canton(eventos$dpa_canton)
stopifnot(!anyNA(eventos$dpa_canton))
agrupados <- aggregate(casos ~ dpa_canton + anio, eventos,
                       FUN = sum, na.action = na.pass)
tasas <- pobecu::pob_tasa(agrupados, "casos", por = 100000)
tasas
```

The 25 cases correspond to 52,040 residents, **48.04 per 100,000**.
Check reporting completeness first. `na.pass` preserves an unknown
count as `NA`. An absent row requires a separate check against the list
of expected units.

For population maps, `pob_mapa()` groups the polygons before computing
density. The census unit includes Borbón. In 2026 its 52,520 residents
occupy 4,477.30 km², giving 11.73 residents per km². A direct join on
the smaller current polygon would give 112.94. Combine Sevilla Don Bosco
(`1413`) and Morona (`1401`) on the same principle.

```r
install.packages(c("geoecu", "sf"))
loja <- pob_mapa("canton", provincia = "Loja", anio = 2025)
plot(loja["densidad"], main = "Loja | Residents per km², 2025")
```

`pob_mapa()` groups polygons into census units and calculates density
using the full area of each unit. The first map can download boundaries
into geoecu's separate cache. [Maps with geoecu](https://f-slg.github.io/pobecu/articles/pobecu-geoecu.html)

## Fertility-adjusted scenarios

| Option | Interpretation | Version |
|---|---|---|
| `"oficial"` | INEC baseline for official comparisons. | CRAN and GitHub |
| `"fecundidad_constante"`, `"fecundidad_central"`, `"fecundidad_baja"` | Three planning assumptions for cohorts born since 2023, adjusted using registered births. | CRAN 0.4.0 and GitHub |
| `"fecundidad_bayesiana"`, `"fecundidad_bayesiana_p10"`, `"fecundidad_bayesiana_p90"` | Median and two percentile paths for total fertility, with approximate population bounds. | GitHub 0.5.0-rc1 |
| `mortalidad = "registrada"` | Optional adjustment for ages 65 and older, combinable with fertility scenarios. | GitHub 0.5.0-rc1 |

![Percentage difference in the 2030 population aged 0–4 relative to the official projection for six provinces. The central scenario is lower in all six.](man/figures/README-menores-2030-en.png)

For all of Ecuador the official projection gives **1,273,862** children
under five. The central scenario gives **1,064,178**. The dashed line
shows the national change of **−16.5%**, calculated from both totals.

<details>
<summary>Compare all 24 provinces</summary>

![Percentage changes for 24 provinces, ranging from −33.8% in Azuay to −3.8% in Zamora Chinchipe.](man/figures/README-menores-2030-provincias-en.png)

</details>

With **CRAN 0.4.0**, the official projection gives **35,513** children aged
0–4 in Loja province in 2030. The central scenario gives **26,067**,
**26.6%** fewer. The calculation uses the bundled five-year groups.

```r
under_five <- function(scenario) {
  x <- poblacion("provincia", provincia = "Loja", anio = 2030,
                 edad = c(0, 5), escenario = scenario)
  x$poblacion[x$edad == "0-4"]
}
official <- under_five("oficial")
central <- under_five("fecundidad_central")
data.frame(official, central, difference_pct = round(100 * (central / official - 1), 1))
```

The central scenario is a planning assumption whose prospective performance
remains to be evaluated. It uses provisional 2025 birth registrations.
In the reported evaluation for Ecuador, the calibrated bayesTFR fertility
interval covered 3 of 7 observations.
[Method and validation](https://f-slg.github.io/pobecu/articles/registered-fertility.html) ·
[Figure script](https://github.com/f-slg/pobecu/blob/main/data-raw/15_figura_escenarios_readme.R)

## Test the GitHub version before CRAN

Start a fresh R session to try the development version in a temporary library.

```r
install.packages("remotes")
test_library <- tempfile("pobecu-github-")
dir.create(test_library)
remotes::install_github("f-slg/pobecu", ref = "v0.5.0-rc1", lib = test_library, upgrade = "never")
library(pobecu, lib.loc = test_library)
result <- poblacion("nacional", anio = c(2022, 2025), edad = c(0, 5),
                    escenario = "fecundidad_central", procedencia = TRUE)
result[c("anio", "edad", "poblacion", "origen_poblacion")]
```

Row-level provenance records the source, INEC revision, selected adjustments
and package version. The 2022 rows are `estimacion_inec`, while ages 0–4
in 2025 are `escenario_pobecu`. [Provenance and export examples](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#exporting-figures-with-their-provenance)

## Reconstruction and scenarios 1900–2100

`pob_ajustar()` and `pob_estimar()` extend territorial totals on 2022 Census
units. Figures outside the reference years are conditional scenarios or
reconstructions. Their bands describe simulated innovations and exclude
parameter uncertainty, changes to boundaries and future assumptions.
[Model and validation](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#reconstruction-and-scenarios-19002100)

## Population gallery

Open a group to view the figures with Spanish labels. INEC provides the national, provincial and canton series. Parish estimates, reconstructions and alternative scenarios come from pobecu.

<details>
<summary><strong>National population and provincial comparisons</strong></summary>

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-principal.png" width="100%" alt="Ecuador from 1950 to 2050, age pyramids in 2025 and 2050 and density in 221 census cantons" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-serie-1.png" width="100%" alt="INEC national estimates through 2022 and projections from 2023" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-provincias-1.png" width="100%" alt="The ten most populous provinces in 2025" />

</details>

<details>
<summary><strong>Population pyramids, ageing and urban or rural residence</strong></summary>

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-piramides.png" width="100%" alt="Age and sex distribution over time as a share of the population" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-piramide-1.png" width="100%" alt="Population by age and sex in 2025 and 2050" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-estructura.png" width="100%" alt="Ageing in Ecuador and urban and rural population structure in Chimborazo" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-areas-1.png" width="100%" alt="Urban and rural shares in three provinces in 2025" />

</details>

<details>
<summary><strong>Canton density and parish estimates</strong></summary>

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-mapa-1.png" width="100%" alt="Population density in Loja’s cantons in 2025 using census boundaries" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-parroquias.png" width="100%" alt="Estimated parish growth from 2025 to 2035 and parish population shares in Salinas" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-parroquias-1.png" width="100%" alt="Parish estimates for Puyango from pobecu" />

</details>

<details>
<summary><strong>Historical reconstruction and scenarios to 2100</strong></summary>

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-modelo-nacional-1.png" width="100%" alt="National series and simulation bands from the pobecu model" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-modelo-territorios-1.png" width="100%" alt="Reconstruction and scenarios for Ecuador and its territories" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-modelo-sensibilidad-1.png" width="100%" alt="Sensitivity of national totals to four model assumptions" />

</details>

<details>
<summary><strong>Fertility and children under five</strong></summary>

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-escenarios-bayestfr.png" width="100%" alt="Fertility trajectories from bayesTFR and pobecu compared with INEC and United Nations series" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-escenarios-nacional-1.png" width="100%" alt="National INEC projection compared with fertility-adjusted scenarios" />

<img src="https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-escenarios-provincias-1.png" width="100%" alt="Provincial differences in the number of children under five in 2030 between the central scenario and official projection" />

</details>

## Ready-to-use scripts

With the **GitHub version**, `system.file("scripts", package = "pobecu")`
locates examples for vaccination coverage, parish rates, territorial
scenarios, population exports, children under one and [direct age standardisation](https://github.com/f-slg/pobecu/blob/main/inst/scripts/06_tasa_ajustada_edad.R).
[Worked scripts](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md#ready-to-use-scripts)

## Methodology, citation and contributing

- [Detailed English guide and glossary](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md) · [Reproducible Spanish guide](https://github.com/f-slg/pobecu/blob/main/GUIA.md)
- [INEC source tables](https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/) · [Source audit](https://github.com/f-slg/pobecu/tree/main/validacion)
- Use `citation("pobecu")`, record `packageVersion("pobecu")`, and report your denominator source and scenario. [Package DOI](https://doi.org/10.32614/CRAN.package.pobecu)
- [Issues and contributions](https://github.com/f-slg/pobecu/issues) · [MIT licence](https://github.com/f-slg/pobecu/blob/main/LICENSE.md)
