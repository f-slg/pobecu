# pobecu

![Logotipo de pobecu](reference/figures/logo.png)

**Población del Ecuador para calcular tasas, coberturas y mapas en R.**
Consulta denominadores por año, territorio, sexo, edad y área de
residencia. Las cifras nacionales, provinciales y cantonales proceden
del **INEC, Revisión 2024 con áreas de 2025**. Las cifras parroquiales
son estimaciones de pobecu a partir de los censos de 2010 y 2022 y de la
proyección cantonal.

[![CRAN](https://www.r-pkg.org/badges/version/pobecu)](https://cran.r-project.org/package=pobecu)
[![R-CMD-check](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml)
[DOI](https://doi.org/10.32614/CRAN.package.pobecu) ·
[Documentación](https://f-slg.github.io/pobecu/) · [Guía
completa](https://github.com/f-slg/pobecu/blob/main/GUIA.md) ·
[English](https://github.com/f-slg/pobecu/blob/main/README.en.md)

[Instalación](#instalaci%C3%B3n-y-primera-consulta) ·
[Cobertura](#consultar-territorios-y-a%C3%B1os) ·
[Tasas](#unir-denominadores-y-calcular-tasas) · [Mapas y códigos
DPA](#c%C3%B3digos-territoriales-y-mapas-con-geoecu) ·
[Escenarios](#escenarios-ajustados-por-la-fecundidad-registrada) ·
[Galería](#galer%C3%ADa-demogr%C3%A1fica) ·
[Scripts](#scripts-listos-para-usar)

![Estructura por edad y sexo en Ecuador en 2025 y 2050. En 2050 aumenta
la proporción de población en los grupos de mayor
edad.](reference/figures/README-piramide-portada.png)

Estructura por edad y sexo en Ecuador en 2025 y 2050. En 2050 aumenta la
proporción de población en los grupos de mayor edad.

## Novedades

**La candidata 0.5.0-rc1** está disponible para pruebas en GitHub. R
muestra `0.4.99.1` para que la versión final `0.5.0` se reconozca como
una actualización. La versión estable en CRAN es `0.4.0`.

| Versión | Qué incluye |
|----|----|
| **CRAN 0.4.0** | Estimaciones y proyecciones oficiales, estimación parroquial, tasas, homologación DPA, mapas, escenarios territoriales 1900–2100 y tres ajustes deterministas por fecundidad registrada. |
| **GitHub 0.5.0-rc1** | Añade tasas por área de residencia, validación estricta, procedencia en tablas y mapas, escenarios basados en bayesTFR, ajuste opcional de mortalidad registrada y ponderaciones de fecundidad por edad, sexo y área. |

`escenario = "oficial"` es la opción predeterminada. Al consultar
parroquias, usa la estimación parroquial de pobecu con base en la
proyección oficial cantonal. [Historial de
cambios](https://github.com/f-slg/pobecu/blob/main/NEWS.md)

## Instalación y primera consulta

``` r

install.packages("pobecu")
library(pobecu)
```

``` r

poblacion("nacional", anio = c(2022, 2025, 2030))
#>   anio poblacion
#> 1 2022  17715301
#> 2 2025  18103660
#> 3 2030  18815497
```

El año se refiere al **30 de junio**. Hasta 2022 son estimaciones
demográficas del INEC y desde 2023 son proyecciones. El conteo censal de
2022 corresponde a otra medición.

## Consultar territorios y años

| Nivel | Años | Edad | Área urbana/rural | Fuente |
|----|----|----|----|----|
| Nacional | 1950–2050 | Simple y quinquenal, hasta 100+ | 2010–2035 | INEC |
| Provincial | 1990–2035 | Simple y quinquenal, hasta 100+ | 2010–2035 | INEC |
| Cantonal | 2010–2035 | Simple y quinquenal, hasta 100+ | 2010–2035 | INEC |
| Parroquial | 2010–2035 | Quinquenal, hasta 85+ | — | Estimación de pobecu |

``` r

poblacion("canton", provincia = "Loja", canton = "Loja",
          anio = 2025, sexo = TRUE, edad = c(0, 5, 65))
#>   dpa_canton canton dpa_provin provincia anio   sexo edad poblacion
#> 1       1101   Loja         11      Loja 2025 hombre  0-4      9611
#> 2       1101   Loja         11      Loja 2025 hombre 5-64    105536
#> 3       1101   Loja         11      Loja 2025 hombre  65+      9149
#> 4       1101   Loja         11      Loja 2025  mujer  0-4      9356
#> 5       1101   Loja         11      Loja 2025  mujer 5-64    111985
#> 6       1101   Loja         11      Loja 2025  mujer  65+     12877
```

Los nombres pueden repetirse entre provincias. Usa el DPA como texto
para conservar los ceros iniciales. Los cortes de edad indican el inicio
del grupo. `c(0, 5, 65)` devuelve 0–4, 5–64 y 65 o más. Los grupos
quinquenales vienen incluidos. La edad simple y cortes como `c(0, 1, 5)`
requieren una descarga inicial. [Edades, pirámides y
áreas](https://github.com/f-slg/pobecu/blob/main/GUIA.md#5-edades-simples-grupos-y-pir%C3%A1mides)

## Unir denominadores y calcular tasas

``` r

casos <- data.frame(dpa_canton = c("1101", "1102"), anio = 2025,
                    casos = c(120, 8))  # Numeradores ficticios
pob_tasa(casos, "casos", por = 100000)
#>   dpa_canton anio casos poblacion     tasa
#> 1       1101 2025   120    258514 46.41915
#> 2       1102 2025     8     26374 30.33290
```

Alinea territorio, año y población de referencia antes de dividir. Si la
tasa es por sexo o edad, pide esa desagregación explícitamente. Para una
tasa conjunta, suma casos y habitantes y calcula el cociente sobre esos
totales. Una fila sin correspondencia o con denominador cero devuelve
`NA` y una advertencia. [Tasas específicas y
coberturas](https://github.com/f-slg/pobecu/blob/main/GUIA.md#7-unir-denominadores-y-calcular-tasas)

### Una tasa rural en Loja

**GitHub 0.5.0-rc1**. En una sesión nueva, [instala la versión de
desarrollo](#prueba-la-versi%C3%B3n-de-github-antes-de-cran). Los tres
casos son ficticios.

``` r

rural <- data.frame(dpa_provin = "11", anio = 2025, area = "rural", casos = 3)
resultado <- pob_tasa(rural, "casos", nivel = "provincia", area = TRUE,
                      procedencia = TRUE, estricto = TRUE)
resultado[c("area", "anio_denominador", "poblacion", "tasa", "origen_poblacion")]
#>    area anio_denominador poblacion     tasa origen_poblacion
#> 1 rural             2025    194948 1.538872  proyeccion_inec
```

La población rural de Loja en 2025 es **194.948** y la tasa es **1,54
por 100.000**. En CRAN 0.4.0 consulta
`poblacion("provincia", anio = 2025, area = TRUE)` y une por DPA, año y
área. En esa versión
[`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) usa
el total provincial aunque la tabla contenga una columna `area`.

La versión de desarrollo avisa si hay estratos sin usar o si el año fijo
difiere del año registrado. `estricto = TRUE` detiene el cálculo en esos
casos y ante claves duplicadas o sin correspondencia. Para tasas por
sexo o edad solicita también los estratos que correspondan.

## Estimación parroquial y coherencia

Las 1.042 unidades del Censo 2022 consisten en 221 cabeceras cantonales
y 821 parroquias rurales. El método reparte la proyección oficial del
cantón usando participaciones censales y ajusta la estructura por edad y
sexo. En la serie base, la suma coincide con el cantón de referencia. En
los escenarios ajustados puede haber diferencias de redondeo. En 2030,
con `fecundidad_central`, 80 de los 221 cantones difieren en una o dos
personas. La precisión parroquial requiere evidencia adicional y el
paquete no ofrece intervalos de incertidumbre para esta estimación.
[Método y
comprobación](https://f-slg.github.io/pobecu/articles/metodologia.html)

## Códigos territoriales y mapas con geoecu

La cartografía de `geoecu` usa **CONALI 2026** y los denominadores usan
**unidades del Censo 2022**. Si tus registros vienen en la DPA 2026,
homologa antes de agregar. Por ejemplo, Borbón (`0809`) se agrega a Eloy
Alfaro (`0802`) para usar el denominador censal correspondiente.

El ejemplo usa un conteo ficticio por cantón de origen y año.

``` r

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
#>   dpa_canton anio casos poblacion     tasa
#> 1       0802 2025    25     52040 48.03997
```

Los 25 casos corresponden a 52.040 habitantes, **48,04 por 100.000**.
Comprueba que todas las unidades hayan reportado. `na.pass` mantiene un
conteo desconocido como `NA`. Para detectar una fila ausente compara con
el listado de unidades esperadas. Reserva el cero para un reporte sin
casos.

Para mapas de población instala `geoecu` y `sf`.
[`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)
agrupa primero los polígonos. En 2026, los 52.520 habitantes de Eloy
Alfaro con Borbón se distribuyen sobre 4.477,30 km², con 11,73 hab./km².
La unión directa al polígono actual de Eloy Alfaro daría 112,94. Sevilla
Don Bosco (`1413`) se agrupa con Morona (`1401`) por el mismo motivo.

``` r

install.packages(c("geoecu", "sf"))
loja <- pob_mapa("canton", provincia = "Loja", anio = 2025)
plot(loja["densidad"], main = "Loja | Habitantes por km², 2025")
```

La densidad divide la población por la superficie total del territorio.
[Mapas con
geoecu](https://f-slg.github.io/pobecu/articles/pobecu-geoecu.html) ·
[Equivalencias y aproximaciones
parroquiales](https://github.com/f-slg/pobecu/blob/main/GUIA.md#9-c%C3%B3digos-territoriales-y-mapas-con-geoecu)

## Guardar resultados y trabajar sin conexión

Las edades quinquenales y los factores de los escenarios se incluyen en
el paquete. Para consultar edades simples sin conexión, prepara
`pobecu_edad_simple.rds` antes del trabajo de campo y configura su
carpeta con
[`pobecu_usar_carpeta()`](https://f-slg.github.io/pobecu/reference/pobecu_usar_carpeta.md).
Los mapas usan una caché separada de `geoecu`. [Preparar archivos
locales](https://github.com/f-slg/pobecu/blob/main/GUIA.md#10-guardar-resultados-y-trabajar-sin-conexi%C3%B3n)

### Procedencia de cada cifra

**GitHub 0.5.0-rc1.** Usa `procedencia = TRUE` en
[`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
[`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
[`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) y
[`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)
para conservar el origen de cada cifra, la revisión del INEC, los
escenarios solicitados y la versión del paquete al exportar. La opción
solicitada puede ser la misma para todas las filas y el origen puede
cambiar según el año y la cohorte.

### Prueba la versión de GitHub antes de CRAN

``` r

install.packages("remotes")
biblioteca <- tempfile("pobecu-github-")
dir.create(biblioteca)
remotes::install_github("f-slg/pobecu", ref = "v0.5.0-rc1", lib = biblioteca, upgrade = "never")
library(pobecu, lib.loc = biblioteca)
prueba <- poblacion("nacional", anio = c(2022, 2025), edad = c(0, 5),
                    escenario = "fecundidad_central", procedencia = TRUE)
prueba[c("anio", "edad", "poblacion", "origen_poblacion")]
```

Ejecuta el bloque en una sesión nueva. En 2022 el origen es
`estimacion_inec`; en 2025, el grupo de 0 a 4 años muestra
`escenario_pobecu` y el de 5 años o más, `proyeccion_inec`. [Pruebas y
exportación con
procedencia](https://github.com/f-slg/pobecu/blob/main/GUIA.md#procedencia-de-cada-cifra)

## Reconstrucción y escenarios de población 1900–2100

[`pob_ajustar()`](https://f-slg.github.io/pobecu/reference/pob_ajustar.md)
y
[`pob_estimar()`](https://f-slg.github.io/pobecu/reference/pob_estimar.md)
extienden **totales territoriales** sobre las unidades del Censo 2022.
Los años fuera de los datos de referencia son reconstrucciones o
escenarios condicionados a supuestos. Las bandas describen las
innovaciones simuladas y dejan fuera incertidumbre de parámetros,
cambios de límites y supuestos futuros. [Modelo, sensibilidad y
validación](https://github.com/f-slg/pobecu/blob/main/GUIA.md#13-reconstrucci%C3%B3n-y-escenarios-de-poblaci%C3%B3n-19002100)

## Escenarios ajustados por la fecundidad registrada

Usa la proyección del INEC para comparabilidad oficial y añade un
escenario cuando quieras medir cuánto cambia una decisión con otro
denominador.

| Opción | Interpretación | Disponible en |
|----|----|----|
| `"oficial"` | Base del INEC. | CRAN y GitHub |
| `"fecundidad_constante"`, `"fecundidad_central"`, `"fecundidad_baja"` | Tres supuestos para las cohortes nacidas desde 2023, ajustados con los nacimientos registrados. | CRAN 0.4.0 y GitHub |
| `"fecundidad_bayesiana"`, `"fecundidad_bayesiana_p10"`, `"fecundidad_bayesiana_p90"` | Mediana y dos trayectorias de los percentiles de la tasa global de fecundidad. Los límites derivados para población son aproximados. | GitHub 0.5.0-rc1 |
| `mortalidad = "registrada"` | Ajuste opcional para personas de 65 años o más, combinable con el escenario de fecundidad. | GitHub 0.5.0-rc1 |

![Diferencia porcentual de la población de 0 a 4 años en 2030 respecto
de la proyección oficial, para seis provincias. El escenario central da
una población menor en las
seis.](reference/figures/README-menores-2030.png)

Diferencia porcentual de la población de 0 a 4 años en 2030 respecto de
la proyección oficial, para seis provincias. El escenario central da una
población menor en las seis.

En Ecuador, la proyección oficial da **1.273.862** menores de cinco años
y el escenario central **1.064.178**. La línea discontinua representa la
diferencia nacional de **−16,5 %**, calculada con los dos totales.

Comparar las 24 provincias

![Diferencias en 24 provincias, desde −33,8 % en Azuay hasta −3,8 % en
Zamora Chinchipe.](reference/figures/README-menores-2030-provincias.png)

Diferencias en 24 provincias, desde −33,8 % en Azuay hasta −3,8 % en
Zamora Chinchipe.

Este ejemplo funciona en **CRAN 0.4.0**. El corte `c(0, 5)` permite
consultar los dos grupos con las tablas incluidas.

``` r

menores <- function(escenario) {
  x <- poblacion("provincia", provincia = "Loja", anio = 2030,
                 edad = c(0, 5), escenario = escenario)
  x$poblacion[x$edad == "0-4"]
}
oficial <- menores("oficial")
central <- menores("fecundidad_central")
diferencia_pct <- round(100 * (central / oficial - 1), 1)
data.frame(oficial, central, diferencia_pct)
#>   oficial central diferencia_pct
#> 1   35513   26067          -26.6
```

El escenario central es un supuesto de planificación cuyo desempeño
prospectivo queda por evaluar. Las cifras de nacimientos de 2025 usadas
para el ajuste son provisionales. El intervalo calibrado de fecundidad
de bayesTFR cubrió 3 de 7 observaciones evaluadas de Ecuador. Conviene
leer sus trayectorias como sensibilidad del resultado. [Método y
validación](https://f-slg.github.io/pobecu/articles/fecundidad-registrada.html)
· [Nota
técnica](https://github.com/f-slg/pobecu/blob/main/difusion/pobecu-prueba-github.pdf)
· [Código de la
figura](https://github.com/f-slg/pobecu/blob/main/data-raw/15_figura_escenarios_readme.R)

## Galería demográfica

Abre un grupo para ver las figuras. Las series nacionales, provinciales
y cantonales proceden del INEC. Las estimaciones parroquiales, las
reconstrucciones y los escenarios alternativos son de pobecu.

**Población nacional y comparación provincial**

![Ecuador entre 1950 y 2050, pirámides de 2025 y 2050 y densidad en 221
cantones
censales](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-principal.png)

![Serie nacional del INEC con estimaciones hasta 2022 y proyecciones a
partir de
2023](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-serie-1.png)

![Las diez provincias más pobladas en
2025](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-provincias-1.png)

**Pirámides, envejecimiento y residencia urbana o rural**

![Distribución porcentual por edad y sexo a lo largo del
tiempo](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-piramides.png)

![Población nacional por sexo y edad en 2025 y
2050](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-piramide-1.png)

![Envejecimiento en Ecuador y estructura urbana y rural en
Chimborazo](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-estructura.png)

![Composición urbana y rural de tres provincias en
2025](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-areas-1.png)

**Densidad cantonal y estimaciones parroquiales**

![Densidad de los cantones de Loja en 2025 con límites agrupados a
unidades
censales](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-mapa-1.png)

![Crecimiento parroquial estimado entre 2025 y 2035 y participación de
las parroquias de
Salinas](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-parroquias.png)

![Estimaciones de pobecu para las parroquias de
Puyango](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-parroquias-1.png)

**Reconstrucción histórica y escenarios hasta 2100**

![Serie nacional y bandas de simulación del modelo de
pobecu](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-modelo-nacional-1.png)

![Reconstrucción y escenarios para Ecuador y sus
territorios](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-modelo-territorios-1.png)

![Sensibilidad de las cifras nacionales a cuatro supuestos del
modelo](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-modelo-sensibilidad-1.png)

**Fecundidad y población menor de cinco años**

![Tasa global de fecundidad de bayesTFR, variantes de pobecu y
referencias del INEC y de Naciones
Unidas](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-escenarios-bayestfr.png)

![Proyección nacional del INEC comparada con escenarios ajustados por
fecundidad](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-escenarios-nacional-1.png)

![Diferencia provincial en la población de 0 a 4 años en 2030 entre el
escenario central y la proyección
oficial](https://raw.githubusercontent.com/f-slg/pobecu/5e387596f7c7285e1a301e021469b5bca3bece9e/man/figures/README-escenarios-provincias-1.png)

## Scripts listos para usar

En la **versión de GitHub** puedes abrir
`system.file("scripts", package = "pobecu")` para localizar los ejemplos
de coberturas de vacunación, tasas parroquiales, escenarios por
territorio, exportación, menores de un año y [ajuste directo por
edad](https://github.com/f-slg/pobecu/blob/main/inst/scripts/06_tasa_ajustada_edad.R).
Este último compara Cuenca y Loja con casos ficticios, 21 grupos de edad
y la población nacional de 2025 como estándar. [Ejemplos y
salidas](https://github.com/f-slg/pobecu/blob/main/GUIA.md#15-scripts-listos-para-usar)

## Método, código y cita

- [Guía reproducible en
  español](https://github.com/f-slg/pobecu/blob/main/GUIA.md) ·
  [Detailed English
  guide](https://github.com/f-slg/pobecu/blob/main/GUIDE.en.md)
- [Auditoría de las tablas del
  INEC](https://github.com/f-slg/pobecu/tree/main/validacion) ·
  [Tabulados de
  origen](https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/)
- Cita `citation("pobecu")`, registra `packageVersion("pobecu")` e
  indica el origen del denominador y el escenario elegido. [DOI del
  paquete](https://doi.org/10.32614/CRAN.package.pobecu)
- [Incidencias y contribuciones](https://github.com/f-slg/pobecu/issues)
  · [Licencia MIT](https://github.com/f-slg/pobecu/blob/main/LICENSE.md)
