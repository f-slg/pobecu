# Unir la población con una tabla propia

Agrega a tu tabla (por ejemplo, casos por cantón y año) una columna con
la población correspondiente, usando el código DPA y, si existe, el año.
Los códigos se limpian con
[`formatear_codigo()`](https://f-slg.github.io/pobecu/reference/formatear_codigo.md),
así que funcionan aunque vengan de Excel sin ceros a la izquierda.

## Usage

``` r
pob_unir(
  datos,
  nivel = c("canton", "provincia", "parroquia"),
  codigo = NULL,
  anio = NULL,
  sexo = FALSE,
  edad = NULL,
  escenario = "oficial",
  mortalidad = "oficial",
  area = FALSE,
  procedencia = FALSE,
  estricto = FALSE
)
```

## Arguments

- datos:

  Un `data.frame` con una columna de códigos DPA.

- nivel:

  `"canton"` (por defecto), `"provincia"` o `"parroquia"`.

- codigo:

  Nombre de la columna de `datos` con el código DPA. Por defecto se usa
  `dpa_provin`, `dpa_canton` o `dpa_parroq` según el nivel.

- anio:

  Nombre de la columna de `datos` con el año, o un año fijo (número)
  para toda la tabla. Por defecto se usa la columna `anio` si existe.
  Acepta columnas numéricas, de texto o factor con años enteros. Un año
  fijo que difiera de la columna `anio` genera una advertencia.

- sexo, edad:

  Desagregación de la población, como en
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md).
  Si la usas, `datos` debe tener columnas `sexo` (`"hombre"`/`"mujer"`)
  y/o `edad` con los mismos valores que devuelve
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md).

- escenario:

  Escenario de población, como en
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md):
  `"oficial"` (por defecto) o uno de
  [`pob_escenarios()`](https://f-slg.github.io/pobecu/reference/pob_escenarios.md).

- mortalidad:

  Mortalidad, como en
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md):
  `"oficial"` (por defecto) o `"registrada"`
  ([`pob_mortalidad()`](https://f-slg.github.io/pobecu/reference/pob_mortalidad.md)).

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

`datos` con una columna adicional `poblacion`. Las filas sin
coincidencia quedan con `NA` y se avisa con una advertencia que indica
cuántas fallan por el código, por el año o por la desagregación.

## Details

Para evitar repetir denominadores al calcular tasas, agrupa primero los
casos por código censal, año y estratos. Si corresponde, usa
[`homologar_canton()`](https://f-slg.github.io/pobecu/reference/homologar_canton.md)
o
[`homologar_parroquia()`](https://f-slg.github.io/pobecu/reference/homologar_parroquia.md)
antes de agrupar. Usa `estricto = TRUE` para comprobar la unicidad de
esas claves. Por defecto se admiten varias filas por clave, por ejemplo
para distintos eventos de una misma población.

## Examples

``` r
casos <- data.frame(dpa_canton = c(1101, 1102, 701), anio = 2024,
                    casos = c(120, 8, 40))
pob_unir(casos)
#>   dpa_canton anio casos poblacion
#> 1       1101 2024   120    257110
#> 2       1102 2024     8     26544
#> 3        701 2024    40    321196

# Por sexo
casos_sexo <- data.frame(dpa_provin = "11", anio = 2025,
                         sexo = c("hombre", "mujer"), casos = c(10, 14))
pob_unir(casos_sexo, nivel = "provincia", sexo = TRUE)
#>   dpa_provin anio   sexo casos poblacion
#> 1         11 2025 hombre    10    243527
#> 2         11 2025  mujer    14    254930

# Dos denominadores distintos para una provincia y un año
residencia <- data.frame(dpa_provin = "11", anio = 2025,
                         area = c("rural", "urbana"))
pob_unir(residencia, "provincia", area = TRUE, procedencia = TRUE,
         estricto = TRUE)
#>   dpa_provin anio   area poblacion anio_denominador origen_poblacion
#> 1         11 2025  rural    194948             2025  proyeccion_inec
#> 2         11 2025 urbana    303509             2025  proyeccion_inec
#>                                   revision_inec escenario mortalidad
#> 1 Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
#> 2 Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
#>   version_pobecu
#> 1          0.5.0
#> 2          0.5.0
```
