# Mapa con población: capas de geoecu unidas a pobecu

Devuelve la capa geográfica del nivel indicado (del paquete
[geoecu](https://github.com/f-slg/geoecu)) con la población de pobecu ya
unida, lista para mapear. Ambos paquetes usan los códigos DPA, así que
no hace falta preparar nada.

## Usage

``` r
pob_mapa(
  nivel = c("canton", "provincia", "parroquia"),
  anio = NULL,
  provincia = NULL,
  canton = NULL,
  sexo = FALSE,
  area = FALSE,
  edad = NULL,
  resolucion = c("baja", "alta"),
  crs = 4326,
  escenario = "oficial",
  mortalidad = "oficial",
  procedencia = FALSE
)
```

## Arguments

- nivel:

  `"canton"` (por defecto), `"provincia"` o `"parroquia"`.

- anio:

  Año o años. Por defecto, el año en curso si está disponible; si no, el
  último año disponible.

- provincia:

  Provincias a incluir, por nombre (sin importar tildes ni mayúsculas) o
  código: `"Loja"`, `"11"` o `11`. `NULL` incluye todo el país.

- canton:

  Cantones a incluir (niveles `"canton"` y `"parroquia"`), por nombre o
  código. Si un nombre se repite en varias provincias (por ejemplo,
  Bolívar u Olmedo), usa el código o indica también `provincia`.

- sexo:

  Si es `TRUE`, desagrega por sexo al nacer (`"hombre"`, `"mujer"`).

- area:

  Si es `TRUE`, desagrega por área de residencia (`"urbana"`,
  `"rural"`). Solo para los niveles nacional, provincial y cantonal, y
  para los años 2010-2035.

- edad:

  Desagregación por edad:

  - `NULL` (por defecto): sin desagregar.

  - `"quinquenal"`: grupos de 5 años (`"0-4"`, ..., `"100+"`; en el
    nivel parroquial el último grupo es `"85+"`).

  - `"simple"`: años cumplidos, de 0 a 100 (100 = 100 y más).

  - `"etapas"`: etapas de vida del INEC (0-11, 12-17, 18-29, 30-64,
    65+).

  - Un vector numérico con las edades de inicio de cada grupo, por
    ejemplo `c(0, 1, 5, 15, 65)` para 0, 1-4, 5-14, 15-64 y 65+.

  Los grupos quinquenales (y los cortes múltiplos de 5) vienen dentro
  del paquete. Las edades simples, las etapas y los demás cortes usan
  datos que se descargan la primera vez (ver
  [`pobecu_datos_disponibles()`](https://f-slg.github.io/pobecu/reference/pobecu_datos_disponibles.md))
  y no están disponibles para parroquias.

- resolucion, crs:

  Resolución y sistema de coordenadas de la capa, como en
  [`geoecu::read_cantones()`](https://f-slg.github.io/geoecu/reference/read_dpa.html).

- escenario:

  `"oficial"` (por defecto) para las cifras del INEC, o un escenario de
  pobecu ajustado por la fecundidad registrada:
  `"fecundidad_constante"`, `"fecundidad_central"`, `"fecundidad_baja"`,
  o los escenarios `"fecundidad_bayesiana"` (mediana de la TGF de
  bayesTFR), `"fecundidad_bayesiana_p10"` y `"fecundidad_bayesiana_p90"`
  (trayectorias de los percentiles 10 y 90 de la TGF que dan límites
  aproximados para la población). Solo cambian las cohortes nacidas
  desde 2023 (años 2023-2050 en el nivel nacional y 2023-2035 en los
  demás). Son escenarios de pobecu. Ver
  [`pob_escenarios()`](https://f-slg.github.io/pobecu/reference/pob_escenarios.md).

- mortalidad:

  `"oficial"` (por defecto) para la mortalidad de la proyección del
  INEC, o `"registrada"` para corregir la mortalidad de 65 y más años
  con las defunciones registradas (desde 2023). Se combina con cualquier
  `escenario`. No son cifras oficiales; ver
  [`pob_mortalidad()`](https://f-slg.github.io/pobecu/reference/pob_mortalidad.md).

- procedencia:

  Si es `TRUE`, agrega a cada fila la procedencia de la cifra y los
  parámetros de la consulta, como columnas que se conservan al exportar
  a CSV o Excel.

## Value

Un objeto `sf` con las columnas de
[`agrupar_unidades()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md),
las de
[`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md)
(`anio`, `poblacion` y las desagregaciones pedidas) y `densidad`
(habitantes por km²). Con varios años o desagregaciones, cada polígono
se repite una vez por combinación (útil para
[`facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)).
Con `procedencia = TRUE` se incluyen las columnas de procedencia de
[`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md).
En zonas sin población asignada quedan en `NA`. Para cualquier estrato,
la densidad usa el área total de la unidad censal.

## Details

Las cifras de población usan las unidades del Censo 2022, y geoecu
(desde la versión 0.4.0) la Organización Territorial del Estado del
CONALI (2026). Para que cada cifra se dibuje sobre el territorio al que
corresponde, la capa se convierte primero a las unidades del censo con
[`agrupar_unidades()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md):
por ejemplo, el cantón Borbón se dibuja dentro de Eloy Alfaro y la
parroquia Sosote dentro de Rocafuerte. Con geoecu 0.3.0 y anteriores,
las parroquias urbanas se fusionan en su cabecera cantonal.

Las zonas en estudio de geoecu (territorios con límites aún no
resueltos) se conservan para que el mapa no tenga huecos, con población
`NA` en cada año y desagregación.

## See also

[`agrupar_unidades()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md),
[`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md).

## Examples

``` r
m <- pob_mapa("canton", anio = 2025, provincia = "Loja")
plot(m["densidad"], logz = TRUE)


# Parroquias de Cuenca
pob_mapa("parroquia", anio = 2030, canton = "Cuenca")
#> Simple feature collection with 22 features and 11 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -79.67032 ymin: -3.17256 xmax: -78.84732 ymax: -2.5169
#> Geodetic CRS:  WGS 84
#> First 10 features:
#>    dpa_parroq                parroquia              tipo dpa_canton canton
#> 1      010150                   Cuenca cabecera cantonal       0101 Cuenca
#> 2      010151                    Baños   parroquia rural       0101 Cuenca
#> 3      010152                    Cumbe   parroquia rural       0101 Cuenca
#> 4      010153                  Chaucha   parroquia rural       0101 Cuenca
#> 5      010154                    Checa   parroquia rural       0101 Cuenca
#> 6      010155               Chiquintad   parroquia rural       0101 Cuenca
#> 7      010156                   Llacao   parroquia rural       0101 Cuenca
#> 8      010157                Molleturo   parroquia rural       0101 Cuenca
#> 9      010158                    Nulti   parroquia rural       0101 Cuenca
#> 10     010159 Octavio Cordero Palacios   parroquia rural       0101 Cuenca
#>    dpa_provin provincia area_km2 anio poblacion                       geometry
#> 1          01     Azuay   71.642 2030    368885 MULTIPOLYGON (((-78.98188 -...
#> 2          01     Azuay  251.397 2030     24962 MULTIPOLYGON (((-79.04957 -...
#> 3          01     Azuay   75.102 2030      6978 MULTIPOLYGON (((-78.97793 -...
#> 4          01     Azuay  379.996 2030      2010 MULTIPOLYGON (((-79.29187 -...
#> 5          01     Azuay  110.817 2030      3464 MULTIPOLYGON (((-78.98794 -...
#> 6          01     Azuay   93.409 2030      6283 MULTIPOLYGON (((-78.98658 -...
#> 7          01     Azuay   15.952 2030      9021 MULTIPOLYGON (((-78.89031 -...
#> 8          01     Azuay  983.787 2030      6594 MULTIPOLYGON (((-79.2892 -2...
#> 9          01     Azuay   27.023 2030      8633 MULTIPOLYGON (((-78.93991 -...
#> 10         01     Azuay   20.868 2030      2640 MULTIPOLYGON (((-78.97988 -...
#>       densidad
#> 1  5149.004774
#> 2    99.293150
#> 3    92.913637
#> 4     5.289529
#> 5    31.258742
#> 6    67.263326
#> 7   565.509027
#> 8     6.702670
#> 9   319.468601
#> 10  126.509488
```
