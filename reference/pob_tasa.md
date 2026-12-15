# Calcular tasas con la población de pobecu

Une la población con
[`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md) y
calcula una tasa por cada `por` habitantes (por defecto, por 100 000).

## Usage

``` r
pob_tasa(
  datos,
  casos,
  nivel = c("canton", "provincia", "parroquia"),
  por = 1e+05,
  ...,
  area = FALSE,
  procedencia = FALSE,
  estricto = FALSE
)
```

## Arguments

- datos:

  Un `data.frame` con una columna de códigos DPA.

- casos:

  Nombre de la columna de `datos` con el numerador (casos, defunciones,
  nacimientos, etc.).

- nivel:

  `"canton"` (por defecto), `"provincia"` o `"parroquia"`.

- por:

  Base de la tasa: un número finito mayor que cero. Por defecto 100 000
  habitantes.

- ...:

  Otros argumentos para
  [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md)
  (`codigo`, `anio`, `sexo`, `edad`, `escenario`, `mortalidad`).

- area:

  Con `TRUE` une por la columna `area` de residencia (`"urbana"` o
  `"rural"`). Disponible para provincias y cantones de 2010 a 2035.

- procedencia:

  Con `TRUE` añade `anio_denominador` y la procedencia por fila de
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md).
  Estas columnas quedan en `NA` cuando falta una coincidencia. Sus
  nombres deben estar libres en `datos`.

- estricto:

  Con `TRUE` exige una sola fila por combinación de código, año y
  estratos solicitados. También convierte en errores las advertencias
  por columnas de estrato ignoradas (`sexo`, `edad`, `area`), por año
  fijo discordante o por filas sin correspondencia.

## Value

`datos` con las columnas `poblacion` y `tasa`. Si la población es cero,
la tasa es `NA_real_` y se emite una advertencia. Los casos deben ser
numéricos, finitos y no negativos; se permiten valores `NA` y
numeradores fraccionarios (por ejemplo, ponderados).

## Examples

``` r
casos <- data.frame(dpa_provin = c("01", "11", "17"), anio = 2024,
                    casos = c(35, 52, 210))
pob_tasa(casos, "casos", nivel = "provincia")
#>   dpa_provin anio casos poblacion      tasa
#> 1         01 2024    35    831220  4.210678
#> 2         11 2024    52    497438 10.453564
#> 3         17 2024   210   3272265  6.417573

rural <- data.frame(dpa_provin = "11", anio = 2025, area = "rural", casos = 3)
pob_tasa(rural, "casos", nivel = "provincia", area = TRUE,
         procedencia = TRUE, estricto = TRUE)
#>   dpa_provin anio  area casos poblacion anio_denominador origen_poblacion
#> 1         11 2025 rural     3    194948             2025  proyeccion_inec
#>                                   revision_inec escenario mortalidad
#> 1 Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
#>   version_pobecu     tasa
#> 1     0.4.0.9001 1.538872
```
