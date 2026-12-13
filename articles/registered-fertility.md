# Scenarios adjusted to registered fertility: method and validation

[Español](https://f-slg.github.io/pobecu/articles/fecundidad-registrada.md)
· **English**

This article brings together the method and the validation of pobecu’s
fertility scenarios (the `escenario` argument of
[`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
[`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
[`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) and
[`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)).
It is written for readers who need to decide whether to use these
scenarios, cite them or review them. The details of each calculation and
the scripts are in
[`validacion/estadisticas-vitales/`](https://github.com/f-slg/pobecu/tree/main/validacion/estadisticas-vitales)
(in Spanish); for practical use, see the [English
README](https://github.com/f-slg/pobecu/blob/main/README.en.md).
Function names, arguments and column names are in Spanish.

**The scenarios are not official figures.** The INEC projection
(`escenario = "oficial"`) remains the default.

## 1. The problem

The official projection of Ecuador’s National Institute of Statistics
and Censuses (INEC), Revision 2024, was built from the 2022 Census with
the cohort-component method. It assumes a total fertility rate (TFR, the
mean number of children a woman would have at the age-specific rates of
a given year) close to **1.6 children per woman** up to 2050. INEC’s own
live birth statistics show something else: the TFR computed from
registered births fell from 1.97 in 2019 to 1.71 in 2022 and **1.41 in
2025** (provisional figure).

| Year | Registered births | Implied by the projection | Difference |
|------|------------------:|--------------------------:|-----------:|
| 2019 |           287,092 |                   276,100 |      +4.0% |
| 2022 |           251,475 |                   254,700 |      −1.3% |
| 2023 |           240,077 |                   249,900 |      −3.9% |
| 2024 |           216,360 |                   246,500 | **−12.2%** |
| 2025 |           208,985 |                   244,100 | **−14.4%** |

Between 2015 and 2019 the difference ranged from −4.7% to +4.1% with no
consistent direction; since 2024 it has exceeded 12%. For child
indicators (vaccination coverage, infant mortality rates, planning of
school places), the official denominator for the coming years is
therefore overestimated.

## 2. Deterministic scenarios

pobecu adjusts only people **born since 2023**, the first year the 2022
Census did not observe:

1.  **Observed fertility.** Rates by single year of the mother’s age (12
    to 49): registered births, brought to the most complete figure for
    each year, divided by the women in the official projection. 2020 and
    2021 (COVID-19) are excluded from every fit.
2.  **Births implied by the projection.** INEC does not publish them;
    they are approximated from the population aged 0,
    $`B_t \approx \tfrac{1}{2}[P_0(t) + P_0(t+1)]/k`$, with $`k`$
    calibrated on 2015–2019.
3.  **Scenario births.** Registered births in 2023–2025; from 2026,
    $`B_t = \mathrm{TFR}_t \sum_a s_a W_{a,t}`$, with the 2023–2025 age
    schedule $`s_a`$ and the women $`W_{a,t}`$ of the projection (those
    born since 2023 are already reduced: a cohort echo).
4.  **Cohort adjustment.** Each cohort is multiplied by
    $`r_t = B^{\text{scenario}}_t / B^{\text{INEC}}_t`$ and keeps that
    factor as it ages. Mortality and migration are those of INEC.
5.  **Territorial consistency.** Each province applies its own 2024–2025
    birth differential and is rescaled to the national total; cantons
    and parishes inherit the factor of their province or canton.

The central and low variants approach a floor exponentially,
$`\mathrm{TFR}_t = \mathrm{TFR}_\infty + (1.41 - \mathrm{TFR}_\infty)\,2^{-(t-2025)/5}`$,
with $`\mathrm{TFR}_\infty`$ equal to 1.20 or 1.00. These floors are
pobecu’s assumptions, which is why they were compared with a
probabilistic model.

The table lists the assumed TFR of each scenario (`tgf` is the TFR and
`tgf_piso`, its floor): official, constant, central, low, and the
Bayesian median with its 10th and 90th percentiles.

``` r

pob_escenarios()
#>                  escenario tgf_piso tgf_2025 tgf_2030 tgf_2035 tgf_2040
#> 1                  oficial       NA     1.65     1.60     1.59     1.60
#> 2     fecundidad_constante     1.41     1.41     1.41     1.41     1.41
#> 3       fecundidad_central     1.20     1.41     1.31     1.25     1.23
#> 4          fecundidad_baja     1.00     1.41     1.21     1.10     1.05
#> 5     fecundidad_bayesiana       NA     1.41     1.35     1.33     1.31
#> 6 fecundidad_bayesiana_p10       NA     1.41     1.08     0.96     0.91
#> 7 fecundidad_bayesiana_p90       NA     1.41     1.53     1.57     1.59
#>   tgf_2050
#> 1     1.62
#> 2     1.41
#> 3     1.21
#> 4     1.01
#> 5     1.29
#> 6     0.84
#> 7     1.62
```

## 3. Comparison with bayesTFR

**bayesTFR** is the Bayesian hierarchical model that the United Nations
(UN) Population Division uses to project the TFR of every country in
*World Population Prospects* (WPP). It learns from the fertility history
of some 200 countries, combines it with each country’s own series and
produces thousands of possible trajectories instead of a single value.

### Input data

- **All countries:** annual TFR from WPP 2024, 1950–2023.
- **Ecuador:** WPP 2024 up to 2019 and, from 2022, the relative change
  in the registered TFR applied to the WPP level of 2019 (splice). WPP
  2024 does not capture the recent decline (1.82 in 2023, against 1.63
  from registration). 2020–2021 are interpolated.
- By default, bayesTFR silently drops the years that are not in WPP
  (2024 and 2025, precisely those of the decline); a complete file with
  `use.wpp.data = FALSE` is therefore used.

### Model

Annual version with autocorrelated errors (Liu and Raftery 2020):

- **Phase II, the decline:** the annual change in the TFR follows a
  country-specific double logistic curve whose parameters are drawn from
  world distributions.
- **Phase III, post-transition:** the TFR fluctuates around a long-term
  level,
  $`f_{c,t+1} - \mu_c = \rho_c(f_{c,t} - \mu_c) + \varepsilon_{c,t}`$,
  estimated from the countries that have completed the decline. Ecuador
  is not yet in this phase, so its distant trajectory depends on the
  experience of those countries.

The trajectories are multiplied by 0.9695 (the registration/WPP ratio in
2019) to bring them to the scale of registered births, and each one goes
through the same births and cohort calculation as in section 2. That
calculation exactly reproduces the three deterministic variants.

### Simulation and convergence

Markov chain Monte Carlo (MCMC) with the UN configuration: 8 chains of
62,000 iterations in phase II and of 200,000 in phase III, and 2,000
trajectories up to 2050. An automatic rule discards any chain whose mean
for some parameter is more than 10 standard deviations away from the
others: chain 7 got stuck and was excluded. With the other seven, **none
of the 112 identified parameters exceeds 1.1** in the Gelman-Rubin
diagnostic, which compares the variation between chains with the
variation within them.

![Gelman-Rubin diagnostic of the 112 identified
parameters](figuras/en/README-bayestfr-convergencia.png)

Gelman-Rubin diagnostic of the 112 identified parameters

**Replication.** The whole run was repeated (10–11 December 2026). The
rule excluded chain 7 again, and Ecuador’s median TFR changed by 0.013
children per woman or less between 2030 and 2050; the 10th and 90th
percentiles, by 0.015 or less. This is Monte Carlo variation.

### Results

![Ecuador’s TFR, registered and projected by bayesTFR with 50%, 80% and
95% intervals, against the INEC projection and pobecu’s
variants](figuras/en/README-bayestfr-abanico.png)

Ecuador’s TFR, registered and projected by bayesTFR with 50%, 80% and
95% intervals, against the INEC projection and pobecu’s variants

| TFR (children per woman)          | 2030      | 2035      | 2040      | 2050      |
|-----------------------------------|-----------|-----------|-----------|-----------|
| bayesTFR: median                  | 1.35      | 1.33      | 1.31      | 1.29      |
| bayesTFR: calibrated 80% interval | 1.08–1.53 | 0.96–1.57 | 0.91–1.59 | 0.84–1.62 |
| INEC official projection          | 1.60      | 1.59      | 1.60      | 1.62      |
| WPP 2024 (UN)                     | 1.69      | 1.67      | 1.65      | 1.63      |
| pobecu: central                   | 1.31      | 1.25      | 1.23      | 1.21      |

- **The official assumption lies at the high end:** percentiles 90 to 97
  of the distribution; the probability that the TFR exceeds it is 3% in
  2030 and 11% in 2050.
- **pobecu’s variants fall inside the 95% interval:** the constant one
  around percentiles 66–68, the central one around 35–40 and the low one
  around 15–19.
- **Population:** with the bayesTFR median, Ecuador would have some
  465,000 fewer inhabitants in 2035 than in the official projection
  (−2.4%); with the central variant, −2.7%.

The 50th, 10th (calibrated) and 90th percentiles make up the scenarios
`"fecundidad_bayesiana"`, `"fecundidad_bayesiana_p10"` and
`"fecundidad_bayesiana_p90"`. bayesTFR is not a dependency of the
package: the precomputed factors are stored in `R/sysdata.rda`.

Children under 5 in 2030 under each scenario:

``` r

scenarios <- c("oficial", "fecundidad_central", "fecundidad_bayesiana_p10",
               "fecundidad_bayesiana", "fecundidad_bayesiana_p90")
under5 <- sapply(scenarios, function(e) {
  x <- poblacion("nacional", anio = 2030, edad = "quinquenal", escenario = e)
  x$poblacion[x$edad == "0-4"]
})
data.frame(
  scenario = scenarios,
  under_5 = format(round(under5), big.mark = ","),
  vs_official = sprintf("%.1f%%", 100 * (under5 / under5[1] - 1)),
  row.names = NULL
)
#>                   scenario   under_5 vs_official
#> 1                  oficial 1,273,862        0.0%
#> 2       fecundidad_central 1,064,178      -16.5%
#> 3 fecundidad_bayesiana_p10   953,026      -25.2%
#> 4     fecundidad_bayesiana 1,077,676      -15.4%
#> 5 fecundidad_bayesiana_p90 1,166,082       -8.5%
```

## 4. Out-of-sample validation

Would bayesTFR have anticipated the decline? It was re-estimated with
**every country truncated at 2019 and at 2022** and compared with the
registered TFR of the held-out years (excluding 2020–2021). Benchmarks
from the same cut-off: a constant TFR, the rule of the central variant
and INEC’s implied TFR.

| Cut-off (years evaluated) | Mean error, bayesTFR | Constant | Central | INEC | Within 80% | Within 95% |
|----|----|----|----|----|----|----|
| 2019 (2022–2025) | 0.32 | 0.42 | 0.06 | 0.13 | 0 of 4 | 2 of 4 |
| 2022 (2023–2025) | 0.15 | 0.21 | 0.09 | 0.17 | 1 of 3 | 3 of 3 |

Mean error: mean absolute error of the TFR, in children per woman.

![Out-of-sample validation with cut-offs in 2019 and
2022](figuras/en/README-bayestfr-validacion.png)

Out-of-sample validation with cut-offs in 2019 and 2022

**bayesTFR underestimated the decline** of 2022–2025: its median is a
high reference. The rule of the central variant had the smallest error
at both cut-offs, although its floor and half-life were chosen knowing
2025, so that comparison is not fully out of sample.

## 5. Calibration of the intervals

The same cut-offs were used to measure the coverage of the 80% interval
in all countries, against the WPP 2024 values for 2020–2023 (Ecuador is
left out and serves as a test). In the 112 countries with a TFR between
1.4 and 2.3 at the cut-off, 13.5% of the values fell below the 10th
percentile instead of the expected 10%, and the problem grows with the
horizon. The calibration factor, the 90th percentile of the downward
deviation, is **1.24**: the `"fecundidad_bayesiana_p10"` scenario widens
the distance between the median and the 10th percentile by that factor.
The 90th percentile is kept.

In Ecuador, the calibrated interval covers 3 of the 7 years evaluated (1
of 7 before). Its decline was faster than that of 93% of the comparable
cases, and the bias of the median is not corrected by widening the
interval.

## 6. Sensitivity to the data decisions

Four decisions about Ecuador’s series are open to debate. To measure
their weight, Ecuador was treated as an “extra” country (it is
projected, but does not influence the world parameters), so the
differences between variants come only from its data.

| Variant | What changes | Median 2030 | Median 2050 |
|----|----|----|----|
| `empalme_2017` | WPP up to 2017 and the registered change from then on | +0.013 | +0.010 |
| `covid_registrado` | 2020–2021 with the registered TFR, not interpolated | +0.002 | −0.007 |
| `sin_2025` | Without the provisional 2025 figure | −0.030 | −0.028 |
| `registro_tardio` | 2025 increased by 0.55% for late registration | +0.014 | +0.014 |

Differences from the base variant, in children per woman.

No decision moves the median by more than 0.032 children per woman; the
width of the 80% interval is more than ten times larger. The decision
that matters most is using the provisional 2025 figure: the scenarios
should be reviewed when INEC publishes the final one.

## 7. Provinces, cantons and parishes

**Provinces.** The TFR of the 24 provinces was projected with bayesTFR’s
Scale-AR(1) method (`tfr.predict.subnat()`): on each national
trajectory, the ratio of the province’s TFR to the country’s follows an
autoregressive process that slowly tends to 1. For children under 5 in
2030, the central scenario falls inside bayesTFR’s 80% interval in all
24 provinces, and the mean difference between the two is 1.6 percentage
points. The fixed 2024–2025 differential is kept; bayesTFR contributes
the intervals.

![Children under 5 in 2030: difference from INEC by province, bayesTFR
and central scenario](figuras/en/bayestfr_provincias_menores5.png)

Children under 5 in 2030: difference from INEC by province, bayesTFR and
central scenario

**Cantons.** They have no differential of their own: INEC publishes
cantonal births by age of the mother only for the latest year.

**Parishes.** In 2025, cantonal seats register 6% more births than the
parish estimate assigns to them, and rural parishes 13% fewer. The gap
already existed in 2023, the year after the census, so it is attributed
mostly to the residence declared by the mother (that of the cantonal
seat, where the hospital or the family is) and not to a faster decline
in rural fertility. Parishes therefore keep the factor of their canton.

## 8. Mortality

Following the cohorts aged 65 and over, among whom migration is small,
the deaths registered in 2022–2024 are 8.07% fewer than the projection
assumes. The `mortalidad = "registrada"` scenario lowers the rates at
ages 65 and over by that deviation, which halves every 5 years (4.0% in
2027, 1.3% in 2035). Its effect on the total population is below 0.1%.
Mortality at ages 15 to 39, which rose by 73% compared with 2015–2019,
is not corrected, because at those ages migration makes it impossible to
measure what the projection assumes. It can be combined with any
fertility scenario:

``` r

pob_mortalidad()
#>   edad_min desvio_inicial semivida desvio_2035 desvio_2050     periodos_medidos
#> 1       65     0.08071533        5  0.01331306 0.001664133 2022-2023, 2023-2024
```

The columns are the minimum age, the initial deviation, its half-life in
years, the deviation left in 2035 and 2050, and the periods measured.

## 9. Which scenario to use

- **Figures comparable with official publications:** `"oficial"`.
- **Planning services for children.** Use `"fecundidad_central"` as a
  planning assumption alongside `"oficial"`. Its floor and half-life
  were chosen using the 2025 data. Prospective evaluation requires later
  records.
- **Sensitivity to future fertility.** `"fecundidad_bayesiana_p10"` and
  `"fecundidad_bayesiana_p90"` follow the TFR percentiles. Each
  trajectory can be summed across territories and gives an approximate
  population bound.
- **Sensitivity of an indicator:** compute it with `"oficial"`,
  `"fecundidad_central"` and `"fecundidad_baja"`.

## 10. Limitations

- The 2025 figures are provisional and may rise with late registrations.
- The floors of the central and low variants are assumptions; bayesTFR
  supports them as plausible, but its own median underestimated the
  recent decline.
- The long-term level of bayesTFR is estimated from the few countries
  that have already gone through very low fertility.
- Migration follows the official projection. Each province or canton
  uses the same single-age factor for both sexes and areas. National
  figures are summed from the provinces by sex and area through 2035.
  Five-year factors are weighted within each sex and area. Parishes use
  their canton factor weighted across both areas.
- The scenarios will be reviewed with each annual release of INEC’s
  vital statistics and validated with the births of 2026.

## 11. Reproducing the results

Everything can be reproduced with the scripts in
[`validacion/estadisticas-vitales/`](https://github.com/f-slg/pobecu/tree/main/validacion/estadisticas-vitales)
(they require bayesTFR and wpp2024, which are not dependencies of the
package). The full simulation takes about 10 hours on 8 cores. The
roadmap is in [issue \#21](https://github.com/f-slg/pobecu/issues/21).

## References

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
