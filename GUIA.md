
# pobecu

<img src="man/figures/logo.png" align="right" height="139" alt="Logo de pobecu" />

[Inicio rápido](README.md) · **Guía en español** ·
[English](https://github.com/f-slg/pobecu/blob/main/README.en.md)

<!-- badges: start -->

[![CRAN](https://www.r-pkg.org/badges/version/pobecu)](https://cran.r-project.org/package=pobecu)
[![DOI](https://img.shields.io/badge/DOI-10.32614%2FCRAN.package.pobecu-0F2233.svg)](https://doi.org/10.32614/CRAN.package.pobecu)
[![Descargas de
CRAN](https://cranlogs.r-pkg.org/badges/grand-total/pobecu)](https://cran.r-project.org/package=pobecu)
[![R-CMD-check](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml)
[![Sitio
web](https://img.shields.io/badge/documentaci%C3%B3n-f--slg.github.io%2Fpobecu-0F2233.svg)](https://f-slg.github.io/pobecu/)
[![Licencia:
MIT](https://img.shields.io/badge/licencia-MIT-blue.svg)](https://github.com/f-slg/pobecu/blob/main/LICENSE.md)
[![Datos:
INEC](https://img.shields.io/badge/datos-INEC%20%C2%B7%20Revisi%C3%B3n%202024-F2B705.svg)](https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/)
<!-- badges: end -->

**Población del Ecuador por provincia, cantón y parroquia, lista para
analizar en R.** Consulta denominadores por año, sexo, edad y área de
residencia; calcula tasas y construye mapas con códigos de la División
Político-Administrativa (DPA).

Este es un paquete independiente. Las cifras nacionales, provinciales y
cantonales proceden del **Instituto Nacional de Estadística y Censos
(INEC), Revisión 2024, actualización con áreas de 2025**. Las cifras
parroquiales son **estimaciones propias de pobecu**, no proyecciones
oficiales del INEC.

## Novedades

**Candidata 0.5.0-rc1 · GitHub.**

- **Coherencia por edad, sexo y área.** Los escenarios de fecundidad
  ponderan los grupos quinquenales usando las edades simples de cada
  sexo y área. En el ejemplo de niñas rurales de 0 a 4 años en 2025, la
  diferencia entre consultar el grupo y sumar sus partes bajó de 289
  personas a una por redondeo. [Reproduce el
  ejemplo](#comprobar-la-coherencia-entre-grupos-de-edad).
- **Procedencia en CSV y Excel.** `poblacion(procedencia = TRUE)`
  incluye el origen de cada cifra, la revisión del INEC, las opciones de
  fecundidad y mortalidad, y la versión del paquete. [Consulta y exporta
  con procedencia](#procedencia-de-cada-cifra).
- **Escenarios para planificar.** La versión de desarrollo incluye un
  ajuste con defunciones registradas. La guía muestra cómo comparar
  escenarios para un mismo indicador y explica cómo leer las bandas de
  población derivadas de los percentiles de fecundidad. [Método y
  ejemplos](#14-escenarios-ajustados-por-la-fecundidad-registrada).

**Versión estable 0.4.0 · CRAN.** Incluye tres escenarios ajustados por
los nacimientos registrados en `poblacion()`, `pob_unir()`, `pob_tasa()`
y `pob_mapa()`. La proyección oficial del INEC es la opción por defecto.

[Prueba GitHub](#prueba-la-versión-de-github-antes-de-cran) ·
[Instalación en
R](https://github.com/f-slg/pobecu#instalaci%C3%B3n-y-primera-consulta)
· [Historial de
cambios](https://github.com/f-slg/pobecu/blob/main/NEWS.md)

### Prueba la versión de GitHub antes de CRAN

<img src="man/figures/README-prueba-github.jpg" width="100%" alt="Provincia de Loja en 2030, de 0 a 4 años. Proyección oficial del INEC, 35.513. Escenario central de pobecu, 26.067." />

[Leer la nota técnica de siete láminas
(PDF)](https://github.com/f-slg/pobecu/blob/main/difusion/pobecu-prueba-github.pdf)

La versión de desarrollo está abierta a pruebas. Usa una sesión nueva de
R para instalarla en una biblioteca temporal y verificar una consulta.
Así puedes probar las novedades junto a tu instalación habitual.

``` r
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
biblioteca <- tempfile("pobecu-github-")
dir.create(biblioteca)
remotes::install_github("f-slg/pobecu", ref = "v0.5.0-rc1", lib = biblioteca, upgrade = "never")
library(pobecu, lib.loc = biblioteca)
packageVersion("pobecu", lib.loc = biblioteca)

prueba <- poblacion("nacional", anio = c(2022, 2025), edad = c(0, 5),
                    escenario = "fecundidad_central", procedencia = TRUE)
prueba[c("anio", "edad", "poblacion", "origen_poblacion")]
```

Las filas de 2022 deben aparecer como `estimacion_inec`. El grupo de 0 a
4 años de 2025 debe aparecer como `escenario_pobecu`. La consulta usa
los grupos quinquenales incluidos en el paquete. Si observas una
diferencia, [abre un
reporte](https://github.com/f-slg/pobecu/issues/new/choose) con la
versión, tu sistema operativo y el ejemplo que ejecutaste. Las pruebas
en GitHub cubren [Linux, macOS y
Windows](https://github.com/f-slg/pobecu/actions/workflows/R-CMD-check.yaml).

<details>

<summary>

Ver una serie reproducible de menores de un año
</summary>

<figure>
<img src="man/figures/README-script-05-serie.png"
alt="Población menor de un año en Ecuador de 2020 a 2030. Se muestra la proyección oficial, los escenarios de pobecu, una banda aproximada basada en los percentiles de fecundidad y los nacimientos registrados como puntos." />
<figcaption aria-hidden="true">Población menor de un año en Ecuador de
2020 a 2030. Se muestra la proyección oficial, los escenarios de pobecu,
una banda aproximada basada en los percentiles de fecundidad y los
nacimientos registrados como puntos.</figcaption>
</figure>

[Script completo en
R](https://github.com/f-slg/pobecu/blob/main/inst/scripts/05_menores_un_anio.R)

</details>

Esta guía se genera ejecutando
[GUIA.Rmd](https://github.com/f-slg/pobecu/blob/main/GUIA.Rmd): las
salidas `#>` son resultados reales de R y las figuras se producen con el
código que las precede. Puedes abrir el Rmd en RStudio y elegir **Knit →
Knit to HTML** para ver código, resultados y gráficos en un documento
navegable. También tienes el [guion completo para
R](https://github.com/f-slg/pobecu/blob/main/inst/examples/guia-pobecu.R):
ejecútalo por bloques en RStudio o con
`source("inst/examples/guia-pobecu.R", echo = TRUE)` desde la raíz del
repositorio para imprimir código, resultados y gráficos.

## 1. Instalación y primera consulta

Ejecuta la instalación una sola vez. La compilación de viñetas es
opcional; la consulta de grupos quinquenales no necesita conexión a
Internet.

``` r
# Versión estable, desde CRAN
install.packages("pobecu")

# Versión de desarrollo, desde GitHub
# install.packages("remotes")
# remotes::install_github("f-slg/pobecu", ref = "v0.5.0-rc1")

# Para reproducir los gráficos de esta guía
install.packages(c("ggplot2", "scales"))

# Solo para los mapas (geoecu 0.4.1 o posterior)
install.packages(c("geoecu", "sf"))

# Solo para abrir esta guía como documento HTML desde RStudio
install.packages(c("rmarkdown", "knitr"))
```

``` r
library(pobecu)
library(ggplot2)

poblacion("nacional", anio = c(2022, 2025, 2030))
#>   anio poblacion
#> 1 2022  17715301
#> 2 2025  18103660
#> 3 2030  18815497
```

Cada fila representa una combinación de territorio, año y
desagregaciones. `poblacion` cuenta habitantes; `anio` es el año de
referencia al **30 de junio**. Hasta 2022 se trata de estimaciones
demográficas del pasado; desde 2023, de proyecciones. Las cifras de 2022
no equivalen al conteo del censo.

Para ver la cobertura disponible:

``` r
pob_fuentes()
#> pobecu 0.4.99.1 · datos datos-v0.1.0
#> Estimaciones hasta 2022 y proyecciones desde 2023, al 30 de junio de cada año.
#>
#>      nivel   periodo      area        edad              tipo
#>   nacional 1950-2050 2010-2035      0-100+           oficial
#>  provincia 1990-2035 2010-2035      0-100+           oficial
#>     canton 2010-2035 2010-2035      0-100+           oficial
#>  parroquia 2010-2035        no 0-4 ... 85+ estimación pobecu
#>
#> Fuentes:
#> * INEC, Estimaciones y Proyecciones de Población, Revisión 2024 (actualización con áreas, 2025).
#>   https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/
#> * INEC, VIII Censo de Población y VII de Vivienda 2022.
#>   https://www.censoecuador.gob.ec/resultados-censo/
#> Las cifras parroquiales no son oficiales: ver ?pob_parroquias.
```

| Nivel | Años | Edad | Área urbana/rural | Naturaleza |
|----|----|----|----|----|
| Nacional | 1950–2050 | Simple o quinquenal, hasta 100+ | 2010–2035 | INEC |
| Provincia | 1990–2035 | Simple o quinquenal, hasta 100+ | 2010–2035 | INEC |
| Cantón | 2010–2035 | Simple o quinquenal, hasta 100+ | 2010–2035 | INEC |
| Parroquia | 2010–2035 | Quinquenal, hasta 85+ | No disponible | Estimación pobecu |

## 2. Consultar territorios y años

Los nombres admiten mayúsculas o minúsculas y tildes. Los códigos
numéricos recuperan sus ceros iniciales. Para nombres repetidos, como
Bolívar u Olmedo, indica también la provincia o utiliza el código DPA.

``` r
# Todas las provincias; mostramos las seis primeras filas
provincias_2025 <- poblacion("provincia", anio = 2025)
head(provincias_2025)
#>   dpa_provin  provincia anio poblacion
#> 1         01      Azuay 2025    834958
#> 2         02    Bolívar 2025    204351
#> 3         03      Cañar 2025    237460
#> 4         04     Carchi 2025    177020
#> 5         05   Cotopaxi 2025    493382
#> 6         06 Chimborazo 2025    487355

# Un cantón, dos años y desagregación por sexo
poblacion("canton", anio = 2025:2026, canton = "loja", sexo = TRUE)
#>   dpa_canton canton dpa_provin provincia anio   sexo poblacion
#> 1       1101   Loja         11      Loja 2025 hombre    124296
#> 2       1101   Loja         11      Loja 2025  mujer    134218
#> 3       1101   Loja         11      Loja 2026 hombre    125024
#> 4       1101   Loja         11      Loja 2026  mujer    134953

# Buscar un territorio antes de consultar
buscar_pob("olmedo", nivel = "canton")
#>   dpa_canton canton dpa_provin provincia
#> 1       1116 Olmedo         11      Loja
#> 2       1318 Olmedo         13    Manabí

# Resolver la ambigüedad con la provincia
poblacion("canton", anio = 2025, provincia = "Loja", canton = "Olmedo")
#>   dpa_canton canton dpa_provin provincia anio poblacion
#> 1       1116 Olmedo         11      Loja 2025      4134
```

`sexo = FALSE` suma hombres y mujeres. `edad = NULL` suma todas las
edades. `anio = NULL` devuelve todos los años disponibles para ese
nivel; conviene especificarlo si solo necesitas un corte anual.

## 3. Evolución nacional: estimaciones y proyecciones

El gráfico distingue los periodos para evitar interpretar el futuro como
un dato observado. El eje vertical se expresa en millones de habitantes.

``` r
nacional <- poblacion("nacional")
nacional$periodo <- ifelse(nacional$anio <= 2022, "Estimación", "Proyección")

tema_pob <- theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold"),
        plot.caption = element_text(hjust = 0, color = "grey35", size = 9),
        plot.margin = margin(10, 20, 10, 10),
        legend.position = "bottom")

grafico_serie <- ggplot(nacional, aes(anio, poblacion / 1e6)) +
  geom_line(color = "#153F57", linewidth = 0.9) +
  geom_line(data = subset(nacional, anio >= 2023),
            color = "#BA6518", linewidth = 1) +
  geom_vline(xintercept = 2022.5, linetype = "dashed", color = "grey45") +
  annotate("text", x = 1992, y = 21, label = "Estimaciones", color = "#153F57") +
  annotate("text", x = 2036, y = 16, label = "Proyecciones", color = "#BA6518") +
  labs(title = "Población del Ecuador, 1950–2050",
       subtitle = "La línea discontinua marca el comienzo del periodo proyectado",
       x = "Año", y = "Millones de habitantes",
       caption = "Fuente: INEC, Revisión 2024. Población al 30 de junio de cada año.") + tema_pob
grafico_serie
```

<div class="figure">

<img src="man/figures/README-serie-1.png" alt="Población del Ecuador: estimaciones hasta 2022 y proyecciones desde 2023. Fuente: INEC, Revisión 2024." width="100%" />
<p class="caption">

Población del Ecuador: estimaciones hasta 2022 y proyecciones desde
2023. Fuente: INEC, Revisión 2024.
</p>

</div>

``` r

subset(nacional, anio %in% c(1950, 2010, 2022, 2025, 2030, 2050))
#>     anio poblacion    periodo
#> 1   1950   3536810 Estimación
#> 61  2010  14883661 Estimación
#> 73  2022  17715301 Estimación
#> 76  2025  18103660 Proyección
#> 81  2030  18815497 Proyección
#> 101 2050  21141923 Proyección
```

La curva resume el volumen total de población. Una curva creciente no
significa que todos los territorios o grupos de edad crezcan al mismo
ritmo.

## 4. Comparar provincias

Ordenar las barras facilita reconocer la concentración de población. Se
muestran las diez provincias más pobladas, sin confundir este ranking
con densidad.

``` r
top10 <- head(provincias_2025[order(-provincias_2025$poblacion), ], 10)
top10
#>    dpa_provin                      provincia anio poblacion
#> 9          09                         Guayas 2025   4788157
#> 17         17                      Pichincha 2025   3294478
#> 13         13                         Manabí 2025   1715057
#> 12         12                       Los Ríos 2025    978487
#> 1          01                          Azuay 2025    834958
#> 7          07                         El Oro 2025    753036
#> 8          08                     Esmeraldas 2025    605377
#> 18         18                     Tungurahua 2025    581842
#> 23         23 Santo Domingo De Los Tsáchilas 2025    528509
#> 11         11                           Loja 2025    498457

ggplot(top10, aes(poblacion / 1e6, reorder(provincia, poblacion))) +
  geom_col(fill = "#227C89", width = 0.7) +
  geom_text(aes(label = scales::number(poblacion, accuracy = 1, big.mark = " ")),
            hjust = -0.1, size = 3.3) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.25))) +
  labs(title = "Provincias con mayor población, 2025",
       subtitle = "Diez primeras provincias; las etiquetas muestran habitantes",
       x = "Millones de habitantes", y = NULL,
       caption = "Fuente: INEC, Revisión 2024. Proyección al 30 de junio de 2025.") + tema_pob
```

<div class="figure">

<img src="man/figures/README-provincias-1.png" alt="Diez provincias más pobladas en 2025. Fuente: INEC." width="100%" />
<p class="caption">

Diez provincias más pobladas en 2025. Fuente: INEC.
</p>

</div>

## 5. Edades simples, grupos y pirámides

| `edad`            | Qué devuelve                            | Datos necesarios |
|-------------------|-----------------------------------------|------------------|
| `NULL`            | Todas las edades sumadas                | Incluidos        |
| `"quinquenal"`    | 0–4, 5–9, …, 100+; parroquias hasta 85+ | Incluidos        |
| `"simple"`        | 0, 1, 2, …, 100 (100 significa 100+)    | Descarga inicial |
| `"etapas"`        | 0–11, 12–17, 18–29, 30–64, 65+          | Descarga inicial |
| `c(0, 5, 15, 65)` | 0–4, 5–14, 15–64, 65+                   | Incluidos        |
| `c(0, 1, 5)`      | 0, 1–4, 5+                              | Descarga inicial |

Los cortes son los **inicios** de cada grupo; el último es abierto. Para
parroquias solo se admiten cortes múltiplos de cinco hasta 85. El
archivo de edades simples se descarga una vez y queda guardado en caché.

``` r
poblacion("canton", anio = 2026, canton = "Loja", edad = c(0, 1, 5))
#>   dpa_canton canton dpa_provin provincia anio edad poblacion
#> 1       1101   Loja         11      Loja 2026    0      3427
#> 2       1101   Loja         11      Loja 2026  1-4     15224
#> 3       1101   Loja         11      Loja 2026   5+    241326
poblacion("provincia", anio = 2030, provincia = "Pichincha", edad = "etapas")
#>   dpa_provin provincia anio  edad poblacion
#> 1         17 Pichincha 2030  0-11    447539
#> 2         17 Pichincha 2030 12-17    296136
#> 3         17 Pichincha 2030 18-29    620040
#> 4         17 Pichincha 2030 30-64   1665096
#> 5         17 Pichincha 2030   65+    371097
```

La pirámide usa porcentajes del **total de ambos sexos de cada año**.
Los valores negativos solo colocan a los hombres a la izquierda; la
población no es negativa.

``` r
pir <- poblacion("nacional", anio = c(2025, 2050),
                 sexo = TRUE, edad = "quinquenal")
pir$porcentaje <- 100 * pir$poblacion / ave(pir$poblacion, pir$anio, FUN = sum)
pir$posicion <- ifelse(pir$sexo == "hombre", -pir$porcentaje, pir$porcentaje)

ggplot(pir, aes(posicion, edad, fill = sexo)) +
  geom_col(width = 0.85) +
  facet_wrap(~anio) +
  scale_fill_manual(values = c(hombre = "#227C89", mujer = "#CB7436")) +
  scale_x_continuous(labels = function(x) paste0(abs(x), "%")) +
  labs(title = "Pirámides de población del Ecuador",
       subtitle = "Grupos de cinco años; 100+ reúne a las personas de 100 años y más",
       x = "Porcentaje de la población total de cada año", y = "Edad", fill = "Sexo",
       caption = "Fuente: INEC, Revisión 2024. Ambos años son proyecciones.\nEl porcentaje usa como denominador el total de ambos sexos de cada año.") +
  tema_pob
```

<div class="figure">

<img src="man/figures/README-piramide-1.png" alt="Estructura de la población nacional por sexo y edad en 2025 y 2050. Fuente: INEC." width="100%" />
<p class="caption">

Estructura de la población nacional por sexo y edad en 2025 y 2050.
Fuente: INEC.
</p>

</div>

Un mayor peso de los grupos de edad avanzada señala envejecimiento de la
estructura poblacional. La comparación de 2050 corresponde a la
proyección del INEC, no a un resultado observado ni a un intervalo de
confianza.

## 6. Población urbana y rural

`area = TRUE` separa residencia urbana y rural. Este argumento exige
años entre 2010 y 2035; por eso se especifica `anio` incluso al
consultar el nivel nacional.

``` r
areas <- poblacion("provincia", anio = 2025,
                   provincia = c("Guayas", "Pichincha", "Manabí"), area = TRUE)
areas
#>   dpa_provin provincia anio   area poblacion
#> 1         09    Guayas 2025 urbana   4087913
#> 2         09    Guayas 2025  rural    700244
#> 3         13    Manabí 2025 urbana    997508
#> 4         13    Manabí 2025  rural    717549
#> 5         17 Pichincha 2025 urbana   2070248
#> 6         17 Pichincha 2025  rural   1224230
areas$porcentaje <- 100 * areas$poblacion /
  ave(areas$poblacion, areas$provincia, FUN = sum)

ggplot(areas, aes(provincia, poblacion, fill = area)) +
  geom_col(position = "fill", width = 0.65) +
  geom_text(aes(label = paste0(format(round(porcentaje, 1), nsmall = 1), "%"),
                color = area),
            position = position_fill(vjust = 0.5), fontface = "bold") +
  scale_color_manual(values = c(rural = "#153F57", urbana = "white"), guide = "none") +
  scale_y_continuous(labels = scales::label_percent()) +
  scale_fill_manual(values = c(rural = "#D6A547", urbana = "#227C89")) +
  labs(title = "Población urbana y rural por provincia, 2025",
       subtitle = "Guayas, Manabí y Pichincha; cada barra suma 100%",
       x = NULL, y = "Porcentaje de habitantes", fill = "Área",
       caption = "Fuente: INEC, Revisión 2024. Área de residencia; no clasificación administrativa.") + tema_pob
```

<div class="figure">

<img src="man/figures/README-areas-1.png" alt="Composición urbana y rural de tres provincias en 2025. Fuente: INEC." width="100%" />
<p class="caption">

Composición urbana y rural de tres provincias en 2025. Fuente: INEC.
</p>

</div>

Las barras muestran proporciones: dos provincias pueden tener una
composición similar y cantidades de habitantes muy diferentes. El área
de residencia no equivale a la clasificación administrativa de una
parroquia.

## 7. Unir denominadores y calcular tasas

Los siguientes numeradores son **ficticios** y sirven únicamente para
aprender el procedimiento. La población utilizada como denominador sí
procede del INEC. Numerador y denominador deben corresponder al mismo
territorio, periodo, sexo y grupo de edad.

``` r
casos <- data.frame(
  dpa_canton = c(1101, 1102, 701),
  anio = 2025,
  casos = c(120, 8, 40)
)
tasas <- pob_tasa(casos, "casos", por = 100000)
tasas
#>   dpa_canton anio casos poblacion     tasa
#> 1       1101 2025   120    258514 46.41915
#> 2       1102 2025     8     26374 30.33290
#> 3        701 2025    40    324062 12.34332

# Comprobación de la fórmula: casos / habitantes × base
stopifnot(all.equal(tasas$tasa, tasas$casos / tasas$poblacion * 100000))
```

`pob_unir(casos)` agrega solo `poblacion`. `pob_tasa()` agrega además
`tasa`. Las funciones conservan el orden y los códigos originales de la
tabla. Una fila sin correspondencia deja `NA` y genera una advertencia
que indica cuántas fallan por el código, por el año o por el sexo o la
edad.

En **GitHub 0.5.0-rc1**, para calcular tasas de residencia urbana o
rural en provincias y cantones entre 2010 y 2035, usa `area = TRUE`. El
modo estricto comprueba la unicidad del denominador por clave. Si la
población se reutiliza para eventos distintos, separa los análisis por
evento.

``` r
rural <- data.frame(dpa_provin = "11", anio = 2025, area = "rural", casos = 3)
resultado <- pob_tasa(rural, "casos", nivel = "provincia", area = TRUE,
                      procedencia = TRUE, estricto = TRUE)
resultado[c("area", "anio_denominador", "poblacion", "tasa", "origen_poblacion")]
#>    area anio_denominador poblacion     tasa origen_poblacion
#> 1 rural             2025    194948 1.538872  proyeccion_inec
```

Para tasas específicas, pide explícitamente las desagregaciones: tener
una columna `sexo` o `edad` no activa automáticamente su uso.

``` r
casos_sexo <- data.frame(dpa_provin = "11", anio = factor("2025"),
                         sexo = c("hombre", "mujer"), casos = c(10, 14))
pob_tasa(casos_sexo, "casos", nivel = "provincia", sexo = TRUE)
#>   dpa_provin anio   sexo casos poblacion     tasa
#> 1         11 2025 hombre    10    243527 4.106321
#> 2         11 2025  mujer    14    254930 5.491704

# Numeradores ficticios de menores de un año
vacunas <- data.frame(dpa_provin = c("01", "11"), anio = 2025,
                      edad = "0", vacunados = c(11800, 6900))
cobertura <- pob_unir(vacunas, nivel = "provincia", edad = "simple")
cobertura$cobertura_pct <- 100 * cobertura$vacunados / cobertura$poblacion
cobertura
#>   dpa_provin anio edad vacunados poblacion cobertura_pct
#> 1         01 2025    0     11800     12589      93.73262
#> 2         11 2025    0      6900      7316      94.31383
```

No sumes ni promedies tasas para obtener una tasa conjunta: suma primero
los casos y sus denominadores compatibles y calcula después el cociente.
Una cobertura superior a 100% requiere revisar numeradores, residencia,
duplicados y población objetivo; no debe recortarse automáticamente.

### Población cero y entradas inválidas

Una tasa con denominador cero es indefinida, incluso si hay cero casos.
Desde esta versión se devuelve `NA` con advertencia, en lugar de `Inf` o
`NaN`.

``` r
ejemplo_cero <- data.frame(dpa_parroq = "060256", anio = 2025,
                           sexo = "hombre", edad = "70-74", casos = 1)
pob_tasa(ejemplo_cero, "casos", nivel = "parroquia",
         sexo = TRUE, edad = "quinquenal")
#> Nota: las cifras parroquiales son una estimación de pobecu a partir de las proyecciones cantonales del INEC; no son cifras oficiales. Ver ?pob_parroquias. (Este aviso se muestra una vez por sesión.)
#> Warning: 1 fila(s) con población cero: la tasa se devuelve como NA.
#>   dpa_parroq anio   sexo  edad casos poblacion tasa
#> 1     060256 2025 hombre 70-74     1         0   NA
```

Los años decimales se rechazan; los factores se interpretan por su
etiqueta. La base `por` debe ser positiva y finita. Los casos deben ser
numéricos y no negativos; `NA` permanece desconocido y los casos
ponderados pueden ser fraccionarios. Un código que no puede pertenecer
al nivel indicado (por ejemplo, `"01"` como cantón) se devuelve como
`NA` con advertencia, en lugar de completarse con ceros.

## 8. Parroquias: estimación y coherencia

El paquete representa **1042 unidades del Censo 2022**: 221 cabeceras
cantonales y 821 parroquias rurales. Las parroquias urbanas de un cantón
se agrupan en la cabecera con sufijo `50`. Las estimaciones se
construyen repartiendo la proyección cantonal según las participaciones
censales y ajustando la estructura por sexo y edad.

``` r
parroquias <- poblacion("parroquia", anio = c(2025, 2035), canton = "Puyango")
parroquias
#>    dpa_parroq  parroquia dpa_canton  canton dpa_provin provincia anio poblacion
#> 1      111050     Alamor       1110 Puyango         11      Loja 2025      9205
#> 2      111050     Alamor       1110 Puyango         11      Loja 2035      9550
#> 3      111051      Ciano       1110 Puyango         11      Loja 2025      1327
#> 4      111051      Ciano       1110 Puyango         11      Loja 2035      1232
#> 5      111052  El Arenal       1110 Puyango         11      Loja 2025      1213
#> 6      111052  El Arenal       1110 Puyango         11      Loja 2035      1374
#> 7      111053    El Limo       1110 Puyango         11      Loja 2025      2457
#> 8      111053    El Limo       1110 Puyango         11      Loja 2035      2446
#> 9      111054 Mercadillo       1110 Puyango         11      Loja 2025      1344
#> 10     111054 Mercadillo       1110 Puyango         11      Loja 2035      1415
#> 11     111055  Vicentino       1110 Puyango         11      Loja 2025      1013
#> 12     111055  Vicentino       1110 Puyango         11      Loja 2035       845

ggplot(parroquias, aes(reorder(parroquia, poblacion), poblacion, fill = factor(anio))) +
  geom_col(position = "dodge", width = 0.7) +
  geom_text(aes(label = scales::number(poblacion, accuracy = 1, big.mark = " ")),
            position = position_dodge(width = 0.7), hjust = -0.1, size = 3) +
  coord_flip() +
  scale_y_continuous(labels = scales::label_number(big.mark = " ", decimal.mark = ","),
                     expand = expansion(mult = c(0, 0.17))) +
  scale_fill_manual(values = c("2025" = "#227C89", "2035" = "#CB7436")) +
  labs(title = "Parroquias de Puyango, 2025 y 2035",
       subtitle = "Estimación pobecu a partir del INEC y los censos",
       x = NULL, y = "Habitantes", fill = "Año",
       caption = "Fuente: estimación pobecu basada en proyecciones INEC y censos 2010/2022.\nNo son cifras oficiales parroquiales ni se muestran intervalos de incertidumbre.") + tema_pob
```

<div class="figure">

<img src="man/figures/README-parroquias-1.png" alt="Estimaciones propias de pobecu para las parroquias de Puyango. No son cifras oficiales del INEC." width="100%" />
<p class="caption">

Estimaciones propias de pobecu para las parroquias de Puyango. No son
cifras oficiales del INEC.
</p>

</div>

``` r

control <- aggregate(poblacion ~ anio, parroquias, sum)
oficial <- poblacion("canton", anio = c(2025, 2035), canton = "Puyango")
control$diferencia <- control$poblacion - oficial$poblacion[match(control$anio, oficial$anio)]
control
#>   anio poblacion diferencia
#> 1 2025     16559          0
#> 2 2035     16862          0
stopifnot(all(control$diferencia == 0))
```

La suma exacta de la serie base comprueba la coherencia contable. La
precisión de cada estimación requiere evidencia independiente. En los
escenarios ajustados pueden quedar pequeñas diferencias al redondear las
filas. El modelo prolonga tendencias censales 2010–2022, no ofrece
intervalos de incertidumbre y puede no captar cambios locales recientes.
En la serie base el redondeo preserva el total cantonal de cada sexo y
grupo de edad; los totales parroquiales pueden diferir ligeramente del
objetivo previo al redondeo.

## 9. Códigos territoriales y mapas con geoecu

`geoecu` desde 0.4.0 usa la DPA del CONALI 2026. `pobecu` usa unidades
del Censo 2022. Antes de unir casos con población, convierte y
**agrega** los códigos:

``` r
homologar_parroquia(c("010101", "010115", "010151", "131251"))
#> [1] "010150" "010150" "010151" "131250"
homologar_canton(c("0809", "1413"))
#> [1] "0802" "1401"

# Casos ficticios: Borbón y Eloy Alfaro deben formar una sola unidad censal
casos_nuevos <- data.frame(dpa_canton = c("0802", "0809"), anio = 2025,
                           casos = c(7, 5))
casos_nuevos$dpa_canton <- homologar_canton(casos_nuevos$dpa_canton)
stopifnot(!anyNA(casos_nuevos[c("dpa_canton", "anio")]))
casos_censo <- aggregate(casos ~ dpa_canton + anio, casos_nuevos, sum, na.action = na.pass)
pob_tasa(casos_censo, "casos")
#>   dpa_canton anio casos poblacion     tasa
#> 1       0802 2025    12     52040 23.05919
```

La conversión de códigos no siempre reconstruye exactamente los límites
antiguos. Por ejemplo, La Magdalena proviene de varias parroquias y se
asigna a Shushufindi, su origen mayoritario. Esa equivalencia es una
aproximación territorial: consúltala en `?homologar_parroquia` antes de
analizar esos territorios.

### Mapa de densidad

La primera consulta cartográfica descarga las capas de `geoecu`. Instala
`geoecu` 0.4.1 o posterior: cada capa aporta `area_km2`, superficie
calculada sobre el elipsoide WGS84 a partir de la geometría de
resolución alta. `pob_mapa()` agrupa las unidades CONALI que pertenecen
a una unidad del Censo 2022, suma las áreas de los polígonos y calcula
`densidad = poblacion / area_km2`. Así, población y superficie
corresponden a la misma división territorial.

``` r
mapa <- pob_mapa("canton", anio = 2025, provincia = "Loja")
detalle_mapa <- sf::st_drop_geometry(mapa)[,
  c("dpa_canton", "canton", "poblacion", "area_km2", "densidad")]
detalle_mapa$area_km2 <- round(detalle_mapa$area_km2, 2)
detalle_mapa$densidad <- round(detalle_mapa$densidad, 2)
detalle_mapa[order(-detalle_mapa$densidad), ]
#>    dpa_canton       canton poblacion area_km2 densidad
#> 1        1101         Loja    258514  1890.99   136.71
#> 3        1103     Catamayo     36428   651.85    55.88
#> 14       1114       Pindal     10987   202.12    54.36
#> 16       1116       Olmedo      4134   113.80    36.33
#> 8        1108       Macará     18520   573.28    32.31
#> 2        1102       Calvas     26374   851.17    30.99
#> 4        1104       Celica     14676   521.86    28.12
#> 6        1106    Espíndola     14277   516.26    27.65
#> 11       1111     Saraguro     29588  1084.80    27.28
#> 10       1110      Puyango     16559   637.33    25.98
#> 5        1105 Chaguarpamba      6875   313.31    21.94
#> 9        1109       Paltas     22929  1156.54    19.83
#> 7        1107    Gonzanamá     12421   681.95    18.21
#> 15       1115     Quilanga      3925   236.52    16.59
#> 12       1112    Sozoranga      6917   422.02    16.39
#> 13       1113    Zapotillo     15333  1212.38    12.65

grafico_mapa <- ggplot(mapa) +
  geom_sf(aes(fill = densidad), color = "white", linewidth = 0.3) +
  scale_fill_viridis_c(trans = "sqrt", name = "Hab./km²") +
  labs(title = "Densidad de población de los cantones de Loja",
       subtitle = "2025 · Escala de color con transformación de raíz cuadrada",
       caption = "Población: INEC, Revisión 2024. Límites: geoecu, agrupados a unidades censales.\nDensidad = habitantes / superficie total en km²; promedio de cada cantón.") +
  tema_pob
grafico_mapa
```

<div class="figure">

<img src="man/figures/README-mapa-1.png" alt="Densidad por cantón de Loja en 2025. Población: INEC; geometrías: geoecu, agrupadas a unidades censales." width="100%" />
<p class="caption">

Densidad por cantón de Loja en 2025. Población: INEC; geometrías:
geoecu, agrupadas a unidades censales.
</p>

</div>

La densidad es el promedio de habitantes por km² en toda la unidad; no
muestra su distribución interna. Si pides sexo, edad o residencia
urbana/rural, el área sigue siendo la superficie completa del
territorio. No equivale a densidad de superficie habitada. Las zonas en
estudio conservan población `NA`.

Comprueba los insumos y reproduce el cociente con la tabla del mapa:

``` r
stopifnot(all.equal(mapa$densidad, mapa$poblacion / mapa$area_km2))
head(detalle_mapa[c("canton", "poblacion", "area_km2", "densidad")])
#>         canton poblacion area_km2 densidad
#> 1         Loja    258514  1890.99   136.71
#> 2       Calvas     26374   851.17    30.99
#> 3     Catamayo     36428   651.85    55.88
#> 4       Celica     14676   521.86    28.12
#> 5 Chaguarpamba      6875   313.31    21.94
#> 6    Espíndola     14277   516.26    27.65
```

## 10. Guardar resultados y trabajar sin conexión

### Procedencia de cada cifra

En la versión de desarrollo, `poblacion(procedencia = TRUE)` añade cinco
columnas que se conservan al exportar. Si omites el argumento, recibes
las columnas habituales de la consulta.

| Columna | Qué registra |
|----|----|
| `origen_poblacion` | `estimacion_inec` para las estimaciones oficiales hasta 2022 y `proyeccion_inec` para las proyecciones oficiales desde 2023. `estimacion_parroquial_pobecu` identifica las cifras parroquiales del paquete. `escenario_pobecu` indica que el cálculo de la fila incorpora un ajuste de fecundidad o mortalidad. `archivo_personalizado` identifica un archivo de edades simples distinto del publicado por pobecu. |
| `revision_inec` | Revisión del INEC que sirve de base. Para un archivo personalizado se devuelve `NA`. |
| `escenario` | La opción de fecundidad que solicitaste, incluso en las filas que mantienen su cifra base. |
| `mortalidad` | La opción de mortalidad que solicitaste, `"oficial"` o `"registrada"`. |
| `version_pobecu` | Versión del paquete con la que se generó la tabla. |

En el ejemplo siguiente, todas las filas llevan los mismos parámetros de
consulta. El origen distingue las estimaciones oficiales de 2022, la
proyección para las edades de 5 a 64 años en 2025 y las filas que
incorporan un ajuste.

``` r
serie <- poblacion("nacional", anio = c(2022, 2025), edad = c(0, 5, 65),
                   escenario = "fecundidad_central", mortalidad = "registrada",
                   procedencia = TRUE)
serie[c("anio", "edad", "poblacion", "origen_poblacion")]
#>   anio edad poblacion origen_poblacion
#> 1 2022  0-4   1433411  estimacion_inec
#> 2 2022 5-64  14908292  estimacion_inec
#> 3 2022  65+   1373598  estimacion_inec
#> 4 2025  0-4   1274174 escenario_pobecu
#> 5 2025 5-64  15230365  proyeccion_inec
#> 6 2025  65+   1548976 escenario_pobecu
```

``` r
# En la carpeta de trabajo de tu sesión de R
write.csv(serie, "poblacion_nacional.csv", row.names = FALSE, fileEncoding = "UTF-8")
write.csv(tasas, "tasas_cantonales.csv", row.names = FALSE, fileEncoding = "UTF-8")
ggsave("poblacion_nacional.png", grafico_serie, width = 9, height = 5, dpi = 300)
ggsave("densidad_loja.png", grafico_mapa, width = 8, height = 6, dpi = 300)
```

Para exportar los cuatro niveles a CSV y Excel, usa el script
[`04_exportar_poblacion.R`](#ejemplos-de-los-scripts). El script incluye
la procedencia en todas las tablas.

### Datos disponibles sin conexión

Las tablas quinquenales y los factores de los escenarios vienen con el
paquete, de modo que puedes consultar `edad = "quinquenal"` o cortes
múltiplos de 5 sin descargar datos. Las edades simples y los cortes que
dividen un quinquenio requieren el archivo de edades simples.

``` r
# Preparar las edades simples mientras hay Internet
poblacion("nacional", anio = 2025, edad = "simple")
pobecu_cache_dir()
pobecu_datos_disponibles()

# En otro equipo: copiar pobecu_edad_simple.rds a una carpeta existente
pobecu_usar_carpeta("ruta/a/mis_datos")
# También se puede definir POBECU_CARPETA en .Renviron
```

`pobecu_usar_carpeta(NULL)` restablece la búsqueda predeterminada
(incluida `POBECU_CARPETA`, si está definida). `pobecu_limpiar_cache()`
elimina los archivos descargados de pobecu; úsalo solo si quieres
descargarlos otra vez. Desde **pobecu 0.3.1**, la huella del archivo se
comprueba al descargarlo y la primera vez que se usa en cada sesión: si
quedó incompleto, se descarga de nuevo. En **0.3.0 y anteriores**, usa
`pobecu_limpiar_cache()` para eliminar un archivo dañado de la caché
antes de descargarlo otra vez. Los mapas tienen una caché independiente,
gestionada por `geoecu`.

## 11. Contraste con los archivos originales

La auditoría está en
[validacion/README.md](https://github.com/f-slg/pobecu/blob/main/validacion/README.md),
con fuentes, huellas de los archivos, alcance y resultados. El script
[07_validar_fuentes.R](https://github.com/f-slg/pobecu/blob/main/data-raw/07_validar_fuentes.R)
lee directamente los Excel con un lector independiente del usado para
construir el paquete y comprueba:

- Cada celda de edad simple y cada grupo quinquenal de los tres niveles
  oficiales.
- Hombre + mujer = total y urbano + rural = total en los tabulados
  originales.
- Los conteos censales 2010 y 2022 de las 1042 parroquias por sus
  nombres territoriales.
- Las estimaciones parroquiales sumadas a su cantón, en todos los años,
  sexos y edades.

La validación de cifras no constituye una validación predictiva del
modelo parroquial. Los Excel son la referencia de contraste; una cifra
aislada en la página resumen del INEC puede contener errores de
transcripción.

| comprobacion             |  celdas | diferencias | faltantes | extras | max_diferencia |
|:-------------------------|--------:|------------:|----------:|-------:|---------------:|
| nacional-total-sexos     |   10201 |           0 |         0 |      0 |              0 |
| nacional-area-sexos      |    5252 |           0 |         0 |      0 |              0 |
| nacional-urbano-rural    |    5252 |           0 |         0 |      0 |              0 |
| nacional-edades-simples  |   25654 |           0 |         0 |      0 |              0 |
| nacional-quinquenales    |    5334 |           0 |         0 |      0 |              0 |
| provincia-total-sexos    |  111504 |           0 |         0 |      0 |              0 |
| provincia-area-sexos     |  126048 |           0 |         0 |      0 |              0 |
| provincia-urbano-rural   |  126048 |           0 |         0 |      0 |              0 |
| provincia-edades-simples |  349056 |           0 |         0 |      0 |              0 |
| provincia-quinquenales   |   72576 |           0 |         0 |      0 |              0 |
| canton-total-sexos       |  580346 |           0 |         0 |      0 |              0 |
| canton-area-sexos        | 1160692 |           0 |         0 |      0 |              0 |
| canton-urbano-rural      | 1160692 |           0 |         0 |      0 |              0 |
| canton-edades-simples    | 2321384 |           0 |         0 |      0 |              0 |
| canton-quinquenales      |  482664 |           0 |         0 |      0 |              0 |
| censo_2010               |    1042 |           0 |         0 |      0 |              0 |
| censo_2022               |    1042 |           0 |         0 |      0 |              0 |
| parroquias-suman-canton  |  206856 |           0 |         0 |      0 |              0 |
| provincia-suma-nacional  |    1932 |           0 |         0 |      0 |              0 |
| canton-suma-provincia    |   26208 |           0 |         0 |      0 |              0 |

Resultados de la auditoría reproducible.

### Reproducir esta guía desde el repositorio

``` r
install.packages(c("pkgload", "readxl", "rmarkdown", "knitr", "roxygen2", "testthat"))
# Directorio de trabajo: la raíz de tu copia de pobecu
source("data-raw/08_generar_guia.R")
```

El script genera `GUIA.md`, las figuras, `guia-pobecu.html` y el guion
`inst/examples/guia-pobecu.R`. La versión HTML conserva los gráficos
dentro del archivo y se puede abrir sin conexión. La guía usa años fijos
para reproducir los mismos ejemplos; no cambia sus resultados al cambiar
el año del sistema.

## 12. Metodología, referencias y contribuciones

Las cifras oficiales se reorganizan en formato largo y se agregan por
edad sin cambiar sus valores. Para parroquias, el procedimiento es:

1.  Calcular la participación parroquial en su cantón en los censos 2010
    y 2022.
2.  Interpolar y extrapolar las participaciones en escala logit y
    normalizarlas dentro de cada cantón. Si faltan antecedentes de 2010,
    mantener la participación de 2022.
3.  Repartir la población cantonal oficial y ajustar sexo y edad
    mediante ajuste proporcional iterativo (IPF), partiendo de la
    estructura censal de 2022.
4.  Redondear por mayor residuo preservando cada total cantonal por sexo
    y edad.

Las fuentes, fórmulas y limitaciones se desarrollan en la [viñeta
metodológica](https://f-slg.github.io/pobecu/articles/metodologia.html).
La [viñeta de
mapas](https://f-slg.github.io/pobecu/articles/pobecu-geoecu.html)
amplía los ejemplos cartográficos.

``` r
citation("pobecu")
#> To cite package 'pobecu' in publications use:
#>
#>   Salas Guerrero, R. F. (2026). pobecu: Population of Ecuador by Province, Canton
#>   and Parish (Población del Ecuador por Provincia, Cantón y Parroquia). R package
#>   version 0.4.99.1. https://doi.org/10.32614/CRAN.package.pobecu
#>
#>   INEC (2024). Estimaciones y Proyecciones de Población del Ecuador, Revisión
#>   2024. Quito: Instituto Nacional de Estadística y Censos.
#>   https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/
#>
#> To see these entries in BibTeX format, use 'print(<citation>, bibtex=TRUE)',
#> 'toBibtex(.)', or set 'options(citation.bibtex.max=999)'.
```

Fuentes primarias:

- [INEC: Estimaciones y Proyecciones de
  Población](https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/).
- [Tabulados oficiales de proyecciones, actualización con
  áreas](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Poblacion_y_Demografia/Proyecciones_Poblacionales/censo_2022/revision_2024_areas/Tabulados_Estimacion_Proyeccion_v2.xlsx).
- [INEC: estructura poblacional del Censo
  2022](https://www.censoecuador.gob.ec/wp-content/uploads/2024/04/01_2022_CPV_Estructura_poblacional.xlsx).

En BibTeX:

``` bibtex
@Manual{pobecu,
  title  = {pobecu: Population of Ecuador by Province, Canton and Parish
            (Población del Ecuador por Provincia, Cantón y Parroquia)},
  author = {Ronald Fabricio {Salas Guerrero}},
  year   = {2026},
  note   = {R package version 0.4.0},
  doi    = {10.32614/CRAN.package.pobecu},
  url    = {https://CRAN.R-project.org/package=pobecu},
}
```

El DOI apunta siempre a la versión vigente en CRAN; indica la versión
que usaste (`packageVersion("pobecu")`). En GitHub, el botón **Cite this
repository** ofrece la misma referencia.

Si usas datos parroquiales, declara que son estimaciones de pobecu y
cita también la fuente censal y las proyecciones cantonales del INEC.

Los errores y propuestas se reciben en
[Issues](https://github.com/f-slg/pobecu/issues). Consulta la [guía de
contribución](https://github.com/f-slg/pobecu/blob/main/.github/CONTRIBUTING.md)
y el [código de
conducta](https://github.com/f-slg/pobecu/blob/main/.github/CODE_OF_CONDUCT.md).
Código bajo licencia
[MIT](https://github.com/f-slg/pobecu/blob/main/LICENSE.md); datos
procedentes de las publicaciones del INEC.

## 13. Reconstrucción y escenarios de población 1900–2100

`pob_ajustar()` y `pob_estimar()` permiten obtener **totales anuales**
para el país, sus **24 provincias, 221 cantones y 1042 unidades
parroquiales de referencia**. Son 1288 series y 258888 filas si se
solicita toda la jerarquía para 1900–2100. Los modelos extienden las
trayectorias disponibles y mantienen exactamente los valores de
referencia. `poblacion()` sigue consultando las tablas originales.

**Interpretación histórica:** el resultado de 1900 representa una
reconstrucción sobre las unidades de referencia del Censo 2022. No
afirma que una provincia, cantón o parroquia existiera en 1900 ni
reconstruye cambios de límites. Las cabeceras cantonales conservan la
agregación censal utilizada en el paquete. No se dispone aquí de
observaciones locales de 1900 para validar esa reconstrucción. El
extremo de 2100 es un escenario condicionado a supuestos, no una
proyección oficial del INEC ni una predicción demográfica validada a 75
años.

### Uso completo en R

Ajusta una vez y reutiliza el objeto. El cálculo para todo el país puede
tardar varios minutos, según el equipo y el número de simulaciones. Se
usan únicamente `stats` y las tablas incluidas; no se descargan datos
adicionales.

``` r
modelo_territorial <- pob_ajustar(
  ventana = 20,       # Hasta 20 años de cada extremo
  phi_total = 0.98,   # Amortiguación anual del total nacional
  phi_partes = 0.95   # Amortiguación de las participaciones territoriales
)
#> Warning: 12 ajustes usan respaldo lineal; consulte $diagnosticos.
table(modelo_territorial$diagnosticos$metodo)
#>
#>           constante_degenerada                respaldo_lineal
#>                             82                             12
#> StructTS_sin_ruido_observacion       StructTS_tendencia_local
#>                            145                           2337

escenarios <- pob_estimar(
  nivel = "todos", anio = 1900:2100,
  modelo = modelo_territorial, simulaciones = 200,
  semilla = 2026, nivel_intervalo = 0.95
)
with(escenarios, table(nivel, direccion))
#>            direccion
#> nivel       prospectiva referencia retrospectiva
#>   canton          14365       5746         24310
#>   nacional           50        101            50
#>   parroquia       67730      27092        114620
#>   provincia        1560       1104          2160
```

Para trabajos finales conviene aumentar `simulaciones` a 1000 o más y
comprobar la estabilidad de los cuantiles entre semillas. Más
simulaciones reducen el error Monte Carlo; **no corrigen los supuestos
ni aumentan la información histórica**. El generador restaura el estado
aleatorio de la sesión. Filtrar territorios o solicitar menos años
mantiene los mismos resultados con idéntica configuración.

``` r
# Como ya calculamos toda la jerarquía, filtramos sin volver a simular.
loja_parroquias <- subset(escenarios, nivel == "parroquia" & dpa_canton == "1101")
seleccion <- subset(loja_parroquias, anio %in% c(1900, 2022, 2050, 2100))
head(seleccion[c("nombre", "anio", "poblacion", "origen", "horizonte")], 12)
#>               nombre anio poblacion                       origen horizonte
#> 121204          Loja 1900     26865                modelo_pobecu       110
#> 121326          Loja 2022    217989 referencia_parroquial_pobecu         0
#> 121354          Loja 2050    261121                modelo_pobecu        15
#> 121404          Loja 2100    295253                modelo_pobecu        65
#> 121405      Chantaco 1900       327                modelo_pobecu       110
#> 121527      Chantaco 2022      1054 referencia_parroquial_pobecu         0
#> 121555      Chantaco 2050       640                modelo_pobecu        15
#> 121605      Chantaco 2100       570                modelo_pobecu        65
#> 121606 Chuquiribamba 1900       624                modelo_pobecu       110
#> 121728 Chuquiribamba 2022      2171 referencia_parroquial_pobecu         0
#> 121756 Chuquiribamba 2050      1363                modelo_pobecu        15
#> 121806 Chuquiribamba 2100      1222                modelo_pobecu        65

# También existe consulta directa, reutilizando el ajuste:
# pob_estimar("parroquia", 1900:2100, modelo_territorial, canton = "Loja")
# write.csv(escenarios, "poblacion_1900_2100.csv", row.names = FALSE)
# saveRDS(modelo_territorial, "modelo_poblacion.rds")
```

Las columnas `origen`, `direccion`, `horizonte`, `referencia_desde` y
`referencia_hasta` permiten auditar cada cifra.
`extrapolacion_extrema = TRUE` identifica distancias mayores de 30 años
al extremo de referencia; es una regla informativa, no un umbral
estadísticamente validado. El atributo `attr(escenarios, "metodologia")`
conserva la configuración y procedencia. Esta extensión modela **totales
territoriales**, sin extender sexo, edades ni residencia urbana/rural.
Las consultas publicadas por esas dimensiones continúan disponibles en
sus periodos originales.

### Modelo estadístico: estructura, estimación y restricciones

**1. Anclajes y escala.** El total nacional disponible abarca 1950–2050;
las provincias, 1990–2035; cantones y parroquias, 2010–2035. El ajuste
predeterminado incluye las proyecciones publicadas. Las series
parroquiales de entrada ya son estimaciones del método logístico/IPF
descrito en la sección 12. No se tratan estas entradas como nuevos
censos independientes. Los años de referencia se conservan exactamente y
no reciben intervalos artificiales.

Para el país se modela $z_t=\log(N_t)$. Para cada conjunto de $K$
territorios hermanos con conteos $N_{j,t}$ se emplea la transformación
log-ratio centrada:

$$z_{j,t}=\log(N_{j,t}+0.5)-\frac{1}{K}\sum_{k=1}^{K}\log(N_{k,t}+0.5).$$

El pseudoconteo 0.5 permite trabajar con ceros; solo afecta la
transformación para extrapolar. Los ceros publicados permanecen
intactos. Las coordenadas CLR suman cero; se ajustan por separado y se
normalizan conjuntamente al volver a conteos. No se estima una matriz
multivariante completa de covarianzas entre territorios. Un territorio
con participación constante puede producir un modelo degenerado sin
innovaciones; esto no demuestra ausencia real de incertidumbre
demográfica.

**2. Estado local y máxima verosimilitud.** En cada extremo se usan
hasta 20 años consecutivos, con un mínimo de ocho. Para cada coordenada
se ajusta:

$$z_t=\mu_t+\epsilon_t,\qquad
\mu_{t+1}=\mu_t+b_t+\eta_t,\qquad
b_{t+1}=b_t+\zeta_t.$$

Las innovaciones gaussianas tienen varianzas $\sigma_\epsilon^2$,
$\sigma_\eta^2$ y $\sigma_\zeta^2$. `stats::StructTS(type = "trend")`
estima esas varianzas por máxima verosimilitud y obtiene estados
mediante filtro de Kalman. Las coordenadas se centran y escalan para
mejorar la optimización y los parámetros se devuelven a su escala
original. Se permiten varianzas cero.

La retrospectiva ajusta el mismo modelo a los primeros años **en orden
inverso**. La pendiente retrospectiva describe ese tiempo invertido: no
debe interpretarse como una tasa anual hacia adelante. Este
procedimiento es una extrapolación inversa; no equivale a un suavizado
histórico condicionado a censos antiguos.

Se comprueba la convergencia numérica. Si falla el ajuste libre, se
intenta el modelo estructural con $\sigma_\epsilon^2=0$. Si tampoco
converge, se utiliza un respaldo declarado: pendiente OLS y varianza de
innovación del nivel igual a la media de los cuadrados de las
diferencias de residuos OLS; las otras varianzas son cero. El paquete
emite una advertencia y registra el método, código de convergencia y
mensajes en `modelo_territorial$diagnosticos`. La complejidad nominal no
oculta fallos de optimización ni convierte esos respaldos en ajustes
estructurales exitosos.

**3. Extrapolación amortiguada.** El ajuste histórico anterior no estima
la amortiguación. Al extenderlo se fija $\phi_N=0.98$ para el país y
$\phi_p=0.95$ para las participaciones, aplicando:

$$\mu_{h+1}=\mu_h+\phi b_h+\eta_h,\qquad
b_{h+1}=\phi b_h+\zeta_h.$$

El nivel inicial es el último valor transformado de referencia, para
anclar la continuidad; la pendiente inicial es el estado filtrado. Sin
innovaciones, el incremento acumulado en $h$ años es
$b_0\phi(1-\phi^h)/(1-\phi)$, o $hb_0$ si $\phi=1$. Con $\phi<1$ la
tendencia central se atenúa a largo plazo. Estos valores son **supuestos
de escenario**, no hiperparámetros seleccionados por validación ni
estimaciones de equilibrio poblacional. Se debe estudiar su
sensibilidad.

**4. Coherencia territorial.** Se vuelve de CLR a participaciones con
softmax:

$$p_{j,t}=\frac{\exp(z_{j,t})}{\sum_k\exp(z_{k,t})},\qquad
N_{j,t}=N_{\mathrm{padre},t} p_{j,t}.$$

La implementación resta el máximo antes de exponenciar para evitar
desbordamientos. La distribución se repite de país a provincias,
cantones y parroquias. Se redondea por mayor residuo en cada padre; los
empates siguen el código territorial. Así, los conteos centrales enteros
suman exactamente en todos los niveles y años. Es una distribución
jerárquica descendente con participaciones dinámicas; no se implementa
reconciliación MinT, ajuste bayesiano ni componentes por cohortes. El
resultado central es la trayectoria sin innovaciones, no la media de las
simulaciones ni necesariamente la mediana marginal después de
normalizar.

**5. Bandas condicionales.** Se simulan trayectorias completas de
innovaciones con las varianzas ajustadas. Cada simulación de un hijo
utiliza la misma simulación de su padre, y las participaciones se
normalizan por familia y año. Las trayectorias simuladas continuas suman
a su padre; los intervalos publicados son cuantiles marginales. **Los
límites inferior y superior no deben sumarse**.

Los estados iniciales y parámetros se mantienen fijos. Las bandas
excluyen incertidumbre de parámetros, de las fuentes, de cambios
territoriales y de supuestos futuros. Las innovaciones entre coordenadas
y entre los dos sentidos temporales se suponen independientes antes de
normalizar; la normalización y los padres comunes inducen dependencia
entre los conteos finales. El 95% es nominal y condicional: no garantiza
cobertura del 95% para la población real en 1900 o 2100. Las bandas
pueden ser muy anchas o degeneradas con series suavizadas. El modelo
tampoco introduce guerras, epidemias, cambios migratorios o políticas
futuras sin información externa.

### Gráfico nacional: referencias y extensión del modelo

``` r
nacional_ext <- subset(escenarios, nivel == "nacional")
ggplot(nacional_ext, aes(anio, poblacion / 1e6)) +
  geom_ribbon(data = subset(nacional_ext, origen == "modelo_pobecu"),
              aes(ymin = limite_inferior / 1e6, ymax = limite_superior / 1e6,
                  group = direccion), fill = "#D98A32", alpha = 0.22) +
  geom_line(color = "#D98A32", linewidth = 0.8) +
  geom_line(data = subset(nacional_ext, origen == "referencia_INEC"),
            color = "#146C78", linewidth = 1.1) +
  geom_vline(xintercept = c(1950, 2050), linetype = "dashed", color = "grey45") +
  scale_x_continuous(breaks = seq(1900, 2100, 25)) +
  scale_y_continuous(labels = scales::label_number(big.mark = ".", decimal.mark = ",")) +
  labs(title = "Ecuador: reconstrucción y escenario territorial, 1900–2100",
       subtitle = "Verde: trayectoria INEC 1950–2050 · Naranja: extensión estructural amortiguada",
       x = "Año", y = "Población (millones de habitantes)",
       caption = "Banda: cuantiles 2,5%–97,5% de 200 simulaciones condicionales. Semilla 2026.\nNo incluye incertidumbre de las fuentes ni de parámetros; los extremos no son cifras oficiales.") + tema_pob
```

<img src="man/figures/README-modelo-nacional-1.png" alt="Evolución de la población nacional y bandas del modelo para los años reconstruidos y proyectados." width="100%" />

Las líneas verticales delimitan el soporte nacional publicado. Dentro de
ese periodo, la ausencia de banda significa que no se ha cuantificado la
incertidumbre de la fuente; no significa que la población se conozca sin
error.

### Provincias, cantones y parroquias: escalas y procedencia

``` r
# Dos ejemplos por nivel; escalas libres para no ocultar territorios pequeños.
ejemplos <- subset(escenarios, codigo %in% c("11", "17", "1101", "1701", "110150", "110154"))
ejemplos$territorio <- paste(ejemplos$nivel, ejemplos$nombre, paste0("[", ejemplos$codigo, "]"))
limites <- unique(ejemplos[c("territorio", "referencia_desde", "referencia_hasta")])
ggplot(ejemplos, aes(anio, poblacion)) +
  geom_ribbon(data = subset(ejemplos, origen == "modelo_pobecu"),
              aes(ymin = limite_inferior, ymax = limite_superior, group = direccion),
              fill = "#D98A32", alpha = 0.2) +
  geom_line(color = "#D98A32", linewidth = 0.65) +
  geom_line(data = subset(ejemplos, origen != "modelo_pobecu"),
            aes(color = origen), linewidth = 1) +
  geom_vline(data = limites, aes(xintercept = referencia_desde), linetype = "dotted") +
  geom_vline(data = limites, aes(xintercept = referencia_hasta), linetype = "dotted") +
  facet_wrap(~territorio, scales = "free_y", ncol = 2) +
  scale_color_manual(values = c(referencia_INEC = "#146C78", referencia_parroquial_pobecu = "#7854A8"),
                     labels = c("Referencia INEC", "Referencia parroquial pobecu")) +
  scale_x_continuous(breaks = seq(1900,2100,50)) +
  scale_y_continuous(labels = scales::label_number(scale_cut = scales::cut_short_scale(),
                                                  decimal.mark = ",")) +
  labs(title = "Escenarios territoriales con referencias explícitas",
       subtitle = "Líneas punteadas: periodo de referencia · Cada panel tiene su propia escala vertical",
       x = "Año", y = "Habitantes", color = "Datos conservados",
       caption = "Extensión naranja y bandas condicionales del 95%. Unidades de referencia del Censo 2022.\nLas cifras parroquiales de 2010–2035 ya son estimaciones de pobecu; no son proyecciones oficiales.") +
  tema_pob + theme(legend.position = "bottom")
```

<img src="man/figures/README-modelo-territorios-1.png" alt="Población nacional y territorial con escenarios de reconstrucción y proyección." width="100%" />

Los paneles permiten comparar tendencias, no tamaños visuales entre
escalas diferentes. Antes del primer año de referencia local, la
asignación territorial se apoya exclusivamente en el modelo de
participaciones y en el total padre. Para análisis sobre límites
históricos hacen falta insumos territoriales adicionales.

### Sensibilidad a la amortiguación

El siguiente cálculo mantiene el ajuste nacional y cambia únicamente el
supuesto sobre cuánto persiste su pendiente. No es una comparación de
modelos reestimados.

``` r
# Reproduce analíticamente la trayectoria central nacional, sin simulaciones.
sensibilidad <- do.call(rbind, lapply(c(0.90, 0.95, 0.98, 1), function(phi) {
  n <- nacional_ext
  for (sentido in c("retro", "pro")) {
    f <- modelo_territorial$raiz[[sentido]]
    borde <- if(sentido == "retro") min(modelo_territorial$raiz$anios) else max(modelo_territorial$raiz$anios)
    ids <- if(sentido == "retro") n$anio < borde else n$anio > borde
    h <- abs(n$anio[ids] - borde)
    incremento <- if(phi == 1) h else phi * (1 - phi^h) / (1-phi)
    ancla <- nacional_ext$poblacion[nacional_ext$anio == borde]
    n$poblacion[ids] <- round(ancla * exp(f$pendiente * incremento))
  }
  n$phi <- factor(phi); n
}))
ggplot(sensibilidad, aes(anio, poblacion / 1e6, color = phi)) +
  geom_line(linewidth = 0.8) +
  geom_vline(xintercept = c(1950,2050), linetype = "dashed", color = "grey60") +
  scale_color_brewer(palette = "Dark2") +
  labs(title = "El horizonte lejano depende del supuesto de persistencia",
       subtitle = "Sensibilidad nacional: mismos datos y estados, cuatro amortiguaciones",
       x = "Año", y = "Población (millones de habitantes)", color = expression(phi[N]),
       caption = "Trayectorias centrales, sin bandas. φ = 1 mantiene la pendiente; φ < 1 la atenúa.\nEstas diferencias no constituyen probabilidades de escenarios ni validación de 1900 o 2100.") + tema_pob
```

<img src="man/figures/README-modelo-sensibilidad-1.png" alt="Sensibilidad de las estimaciones nacionales a cuatro supuestos de amortiguación." width="100%" />

Para estudiar la asignación territorial también debe variarse
`phi_partes`, por ejemplo con
`pob_ajustar(phi_total = 0.98, phi_partes = 0.90)`, y comparar las
mismas unidades y años. Ninguna amortiguación queda certificada como
óptima por la configuración predeterminada.

### Validación temporal y comprobación contable

El script `data-raw/09_validar_modelos.R` realiza dos pruebas
temporales:

- **Prospectiva:** retira 2026–2035 de todos los niveles, ajusta hasta
  2025 y compara los años retenidos, con horizontes de 1 a 10 años.
- **Retrospectiva:** retira los años anteriores a 2015 de todos los
  niveles y reconstruye 2010–2014, con horizontes de 1 a 5 años.

Retirar también los años del padre evita que el modelo conozca
anticipadamente el total retenido. La ventana y amortiguaciones se fijan
antes de estas pruebas. Se compara con un referente sencillo que
mantiene la población del año extremo. Se informa MAE, RMSE, WAPE y
cobertura condicional por nivel y horizonte:

$$\mathrm{WAPE}=100\frac{\sum_i |\widehat N_i-N_i|}{\sum_i N_i}.$$

Se evalúa la **reproducción de las trayectorias del paquete**,
incluyendo años proyectados, no poblaciones futuras observadas. La
validación temporal del método parroquial no es independiente del modelo
logístico/IPF que generó sus referencias. Son dos cortes de evaluación;
no equivalen a una validación de origen móvil exhaustiva ni prueban
precisión en 1900–2100.

|  | sentido | nivel | metodo | horizonte | WAPE | cobertura_condicional |
|:---|:---|:---|:---|---:|---:|---:|
| 5 | prospectiva | nacional | estructural_CLR | 5 | 0.278 | 1.000 |
| 15 | prospectiva | nacional | constante | 5 | 3.783 | NA |
| 25 | prospectiva | provincia | estructural_CLR | 5 | 0.303 | 1.000 |
| 35 | prospectiva | provincia | constante | 5 | 3.831 | NA |
| 45 | prospectiva | canton | estructural_CLR | 5 | 0.407 | 1.000 |
| 55 | prospectiva | canton | constante | 5 | 3.964 | NA |
| 65 | prospectiva | parroquia | estructural_CLR | 5 | 0.658 | 0.999 |
| 75 | prospectiva | parroquia | constante | 5 | 5.048 | NA |
| 85 | retrospectiva | nacional | estructural_CLR | 5 | 1.358 | 1.000 |
| 90 | retrospectiva | nacional | constante | 5 | 9.309 | NA |
| 95 | retrospectiva | provincia | estructural_CLR | 5 | 1.460 | 0.833 |
| 100 | retrospectiva | provincia | constante | 5 | 9.309 | NA |
| 105 | retrospectiva | canton | estructural_CLR | 5 | 1.477 | 0.919 |
| 110 | retrospectiva | canton | constante | 5 | 9.540 | NA |
| 115 | retrospectiva | parroquia | estructural_CLR | 5 | 1.544 | 0.926 |
| 120 | retrospectiva | parroquia | constante | 5 | 9.986 | NA |

Evaluación a cinco años: WAPE (%) y cobertura de bandas condicionales
nominales del 95%.

La comparación debe revisarse por nivel y dirección: un modelo más
complejo no garantiza menor error que el referente constante. Una
cobertura baja indica que las bandas condicionales subestiman la
variabilidad de los valores retenidos; no deben promoverse como
intervalos demográficos calibrados. Los resultados completos, los
diagnósticos individuales y la auditoría de conservación están en
[`validacion/modelos-poblacion`](https://github.com/f-slg/pobecu/tree/main/validacion/modelos-poblacion).

``` r
# Prueba verificable: todas las parroquias suman a su cantón en cada año.
sumas_parroquiales <- aggregate(poblacion ~ padre + anio,
                                subset(escenarios, nivel == "parroquia"), sum)
cantones_ext <- subset(escenarios, nivel == "canton")
i <- match(paste(sumas_parroquiales$padre, sumas_parroquiales$anio),
           paste(cantones_ext$codigo, cantones_ext$anio))
max(abs(sumas_parroquiales$poblacion - cantones_ext$poblacion[i]))
#> [1] 0
stopifnot(all(sumas_parroquiales$poblacion == cantones_ext$poblacion[i]))
```

**Declaración sugerida para un análisis:** “Se construyeron escenarios
territoriales con pobecu mediante tendencias locales estructurales
estimadas por máxima verosimilitud, logaritmo del total nacional,
participaciones CLR y distribución jerárquica descendente. Se usaron
ventanas de 20 años, amortiguaciones 0.98 y 0.95, y bandas condicionales
por simulación de innovaciones. Se conservaron las referencias del
paquete y sus unidades censales de 2022. Las cifras fuera de cobertura
son reconstrucciones o escenarios propios; no son cifras oficiales ni
estimaciones validadas de jurisdicciones históricas.” Añade la versión
del paquete, años de entrenamiento, semilla y número de simulaciones
realmente usados.

Referencias del método:

- [R: `StructTS`, modelo estructural, máxima verosimilitud y
  estados](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/StructTS.html).
- [Hyndman y Athanasopoulos: series jerárquicas y coherencia de
  pronósticos](https://otexts.com/fpp3/hierarchical-forecasting.html).
- [Hyndman y Athanasopoulos: tendencias
  amortiguadas](https://otexts.com/fpp3/exponential-smoothing.html#sec-holt).
- [INEC: metodología y cobertura de sus
  proyecciones](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Poblacion_y_Demografia/Proyecciones_Poblacionales/censo_2022/revision_2024_areas/Boletin_tecnico_proy_rev2025_vfinal.pdf).

## 14. Escenarios ajustados por la fecundidad registrada

La proyección oficial del INEC (Revisión 2024) se construyó con el Censo
2022 por el método de componentes: fecundidad, mortalidad y migración.
Para los años posteriores al censo supone una **tasa global de
fecundidad (TGF) cercana a 1,6 hijos por mujer**. Las Estadísticas de
Nacidos Vivos del propio INEC muestran que la fecundidad cayó más
rápido: la TGF calculada con los nacimientos registrados pasó de 1,97 en
2019 a 1,71 en 2022 y a **1,41 en 2025**. En 2024 y 2025 se registraron
entre un 12 % y un 14 % menos nacimientos de los que implica la
proyección, una diferencia que supera el ruido del método (±5 % en
2015–2019).

pobecu ofrece tres escenarios que corrigen esa diferencia. **No
reemplazan a las cifras oficiales**, que siguen siendo el valor por
defecto: sirven para planificar con denominadores más cercanos a los
nacimientos observados y para medir la sensibilidad de un indicador al
supuesto de fecundidad.

El método y la validación están resumidos en un artículo del sitio web,
en
[español](https://f-slg.github.io/pobecu/articles/fecundidad-registrada.html)
y en
[inglés](https://f-slg.github.io/pobecu/articles/registered-fertility.html).

**En resumen:**

- Los escenarios corrigen solo a las personas nacidas desde 2023. Los
  años hasta 2022, también en las parroquias, y las personas nacidas
  antes de 2023 no cambian.
- En el escenario central, Ecuador tendría en 2035 unos 524 000
  habitantes menos que en la proyección oficial (−2,7 %). El efecto se
  concentra en la niñez: en 2030 habría un 16,5 % menos de menores de 5
  años, desde −4 % en Zamora Chinchipe hasta −34 % en Azuay.
- bayesTFR, el modelo con el que la División de Población de las
  Naciones Unidas (ONU) proyecta la fecundidad de todos los países,
  alimentado con la TGF registrada (62 000 iteraciones, convergido),
  ubica la variante central algo por debajo de su mediana y el supuesto
  oficial en su extremo alto. En la validación fuera de muestra,
  bayesTFR subestimó la caída de 2022–2025: su mediana es una referencia
  alta.
- Para cifras comparables con las publicaciones oficiales, usa
  `"oficial"`; para planificar servicios para la niñez, compáralo con
  `"fecundidad_central"`.

**Qué se hizo, cómo y con qué resultado:**

| Qué se hizo | Cómo | Resultado |
|----|----|----|
| Medir la brecha de nacimientos | Nacimientos registrados frente a los que implica la población de 0 años de la proyección, calibrada en 2015–2019 | −12,2 % en 2024 y −14,4 % en 2025 |
| Calcular la TGF registrada | Suma de las tasas por edad simple de la madre, 12 a 49 años | 1,97 (2019), 1,71 (2022), 1,41 (2025) |
| Construir las variantes | TGF constante, o convergente a 1,20 o 1,00 con semivida de 5 años; ajuste de las cohortes nacidas desde 2023 | −2,7 % de población en 2035 (central) |
| Contrastar con el modelo de la ONU | bayesTFR, 8 cadenas de 62 000 iteraciones y 2000 trayectorias | Mediana de 1,33 en 2035; el supuesto oficial, en el percentil 92 |
| Validar fuera de muestra | Reestimar con datos hasta 2019 y hasta 2022 | Error medio de bayesTFR: 0,32 y 0,15 hijos por mujer; subestimó la caída |
| Calibrar el intervalo | Cobertura en 112 países con TGF de 1,4 a 2,3 | Límite inferior ampliado con el factor 1,24 |
| Medir la sensibilidad | Cuatro variantes de los datos de Ecuador | La mediana cambia 0,032 o menos |
| Revisar la mortalidad | Seguimiento de las cohortes de 65 y más años | Las defunciones registradas son un 8,07 % menos que las supuestas |

Los [ejercicios
resueltos](#ejercicios-resueltos-rehacer-el-cálculo-paso-a-paso) rehacen
estas cifras con código.

<figure>
<img src="man/figures/README-escenarios-nacimientos.png"
alt="Nacimientos registrados por el INEC, nacimientos implícitos en la proyección oficial y nacimientos de cada escenario de pobecu, 2013-2050" />
<figcaption aria-hidden="true">Nacimientos registrados por el INEC,
nacimientos implícitos en la proyección oficial y nacimientos de cada
escenario de pobecu, 2013-2050</figcaption>
</figure>

### Nacimientos registrados frente a la proyección oficial

El INEC no publica los nacimientos anuales de su proyección; pobecu los
aproxima con la población de 0 años, calibrada con 2015–2019 (paso 2 del
método, más abajo). Los nacimientos registrados son los de las
Estadísticas de Nacidos Vivos, llevados a la cifra más completa de cada
año:

| Año | Nacimientos registrados | Implícitos en la proyección | Diferencia | TGF registrada |
|----|---:|---:|---:|---:|
| 2015 | 290 264 | 301 600 | −3,7 % | 2,12 |
| 2016 | 281 814 | 295 700 | −4,7 % | 2,03 |
| 2017 | 292 059 | 289 400 | +0,9 % | 2,07 |
| 2018 | 294 518 | 282 900 | +4,1 % | 2,05 |
| 2019 | 287 092 | 276 100 | +4,0 % | 1,97 |
| 2020 ¹ | 268 120 | 268 600 | −0,2 % | — |
| 2021 ¹ | 252 726 | 261 100 | −3,2 % | — |
| 2022 | 251 475 | 254 700 | −1,3 % | 1,71 |
| 2023 | 240 077 | 249 900 | −3,9 % | 1,63 |
| 2024 | 216 360 | 246 500 | **−12,2 %** | 1,47 |
| 2025 ² | 208 985 | 244 100 | **−14,4 %** | 1,41 |

¹ Pandemia de COVID-19: se excluyen de todos los cálculos. ² Cifra
provisional, que puede subir con las inscripciones tardías. Los
nacimientos implícitos se redondean a la centena porque son una
aproximación.

Entre 2015 y 2019 la diferencia osciló entre −4,7 % y +4,1 %, sin una
dirección fija: es el margen del método. Desde 2024 supera el 12 % y
sigue creciendo: en la proyección los nacimientos bajan alrededor de un
1 % al año, y los registrados bajaron un 10 % solo en 2024.

### Escenarios disponibles

``` r
pob_escenarios()
#>                  escenario tgf_piso tgf_2025 tgf_2030 tgf_2035 tgf_2040 tgf_2050
#> 1                  oficial       NA     1.65     1.60     1.59     1.60     1.62
#> 2     fecundidad_constante     1.41     1.41     1.41     1.41     1.41     1.41
#> 3       fecundidad_central     1.20     1.41     1.31     1.25     1.23     1.21
#> 4          fecundidad_baja     1.00     1.41     1.21     1.10     1.05     1.01
#> 5     fecundidad_bayesiana       NA     1.41     1.35     1.33     1.31     1.29
#> 6 fecundidad_bayesiana_p10       NA     1.41     1.08     0.96     0.91     0.84
#> 7 fecundidad_bayesiana_p90       NA     1.41     1.53     1.57     1.59     1.62
```

| Escenario | Supuesto de fecundidad desde 2026 |
|----|----|
| `"oficial"` (por defecto) | Proyección del INEC sin cambios (TGF implícita ≈ 1,6). |
| `"fecundidad_constante"` | La TGF se mantiene en el nivel registrado de 2025 (1,41). |
| `"fecundidad_central"` | La TGF converge a 1,20; recorre la mitad de la distancia cada 5 años. |
| `"fecundidad_baja"` | La TGF converge a 1,00 con la misma velocidad. |
| `"fecundidad_bayesiana"` | La TGF sigue la mediana de bayesTFR, el modelo de fecundidad de la ONU, alimentado con la TGF registrada (1,33 en 2035). |
| `"fecundidad_bayesiana_p10"`, `"fecundidad_bayesiana_p90"` | Trayectorias de los percentiles 10 y 90 de la TGF de bayesTFR (0,96 y 1,57 en 2035). El límite inferior de la TGF se calibró con la validación fuera de muestra. |

Las TGF de la tabla están en la escala de los **nacimientos
registrados**, que es la misma con la que se comparan los escenarios con
la proyección oficial; no son exactamente la TGF publicada por el INEC.

Las variantes central y baja se acercan a su piso de forma exponencial:
$F_t = F_\infty + (1{,}41 - F_\infty) 2^{-(t-2025)/5}$, donde $F_t$ es
la TGF del año $t$ y $F_\infty$ su piso, 1,20 o 1,00. Cada 5 años
recorren la mitad de la distancia que les falta: la central pasa por
1,31 en 2030, 1,25 en 2035 y 1,21 en 2050.

<figure>
<img src="man/figures/README-escenarios-tgf.png"
alt="Tasa global de fecundidad registrada, implícita en la proyección oficial y supuesta en cada escenario" />
<figcaption aria-hidden="true">Tasa global de fecundidad registrada,
implícita en la proyección oficial y supuesta en cada
escenario</figcaption>
</figure>

### Cohortes y territorios del ajuste

Los escenarios solo modifican a las personas nacidas desde 2023, el
primer año que el Censo 2022 no observó. En cada año $t$ cambian las
edades de 0 a $t - 2023$; el resto de la pirámide es el de la proyección
oficial:

``` r
# Cociente entre el escenario central y la proyección oficial por edad simple
cociente <- do.call(rbind, lapply(c(2025, 2030, 2035), function(a) {
  of <- poblacion("nacional", anio = a, edad = "simple")
  ce <- poblacion("nacional", anio = a, edad = "simple",
                  escenario = "fecundidad_central")
  data.frame(anio = a, edad = of$edad, cociente = ce$poblacion / of$poblacion)
}))

# Edades que cambian cada año: solo las nacidas desde 2023
cambian <- subset(cociente, abs(cociente - 1) > 1e-9)
aggregate(edad ~ anio, data = cambian, FUN = function(x) paste(min(x), "a", max(x)))
#>   anio   edad
#> 1 2025  0 a 2
#> 2 2030  0 a 7
#> 3 2035 0 a 12

# En 2030 cambian las edades de 0 a 7 años; desde los 8 la población es la oficial
round(xtabs(cociente ~ anio + edad, data = subset(cociente, anio == 2030 & edad <= 9)), 3)
#>       edad
#> anio       0     1     2     3     4     5     6     7     8     9
#>   2030 0.819 0.827 0.835 0.844 0.852 0.867 0.919 0.980 1.000 1.000
```

En 2030, la población de 7 años apenas cambia (−2 %), porque los
nacimientos de 2023 aún eran cercanos a la proyección; los menores de 5
años son entre un 15 % y un 18 % menos. Cada cohorte conserva su ajuste
al envejecer.

- **Hasta 2022.** Las consultas devuelven las estimaciones históricas
  del INEC o las estimaciones parroquiales de pobecu.
- **Por edad simple.** Cada cantón hereda el factor de su provincia para
  una edad dada y lo aplica a ambos sexos y áreas. Entre 2023 y 2035, el
  resultado nacional por edad, sexo y área se obtiene sumando las
  provincias.
- **Por grupo quinquenal.** Se ponderan los factores usando la población
  de cada edad simple dentro del mismo sexo y área. La composición por
  edades puede diferir entre áreas, por lo que sus factores quinquenales
  también pueden diferir.
- **En parroquias.** El factor se calcula para el conjunto del cantón,
  por sexo y grupo quinquenal. Cada parroquia recibe ese factor y las
  sumas se comparan con el total cantonal de ambas áreas.

El nivel nacional se ajusta de 2023 a 2050 y los demás niveles de 2023 a
2035, los años que cubre la proyección del INEC en cada nivel. Desde
2035, las primeras mujeres nacidas en 2023 cumplen 12 años y el
escenario reduce también, poco a poco, los nacimientos que tendrán (eco
de cohortes).

#### Comprobar la coherencia entre grupos de edad

Compara dos formas de obtener la población de niñas de 0 a 4 años en el
área rural del país en 2025. Con `edad = c(0, 5)`, el grupo sale de la
tabla quinquenal. Con `edad = c(0, 1, 5)`, la consulta usa las edades
simples y permite sumar los grupos de 0 y de 1 a 4 años.

``` r
consultar_ninas <- function(edad) {
  x <- poblacion("nacional", anio = 2025, sexo = TRUE, area = TRUE,
                 edad = edad, escenario = "fecundidad_central")
  subset(x, sexo == "mujer" & area == "rural")
}
quinquenal <- consultar_ninas(c(0, 5))
desagregada <- consultar_ninas(c(0, 1, 5))
grupo_0_4 <- quinquenal$poblacion[quinquenal$edad == "0-4"]
suma_0_1_4 <- sum(desagregada$poblacion[desagregada$edad %in% c("0", "1-4")])
data.frame(grupo_0_4, suma_0_1_4, diferencia = grupo_0_4 - suma_0_1_4)
#>   grupo_0_4 suma_0_1_4 diferencia
#> 1    247977     247976          1
```

En este caso queda una persona de diferencia porque cada fila se
redondea después de agregarla. En la versión 0.4.0, las dos consultas
diferían en 289 personas porque el factor quinquenal se ponderaba con
las áreas agrupadas.

### Proyección oficial frente a pobecu

``` r
escenarios <- c("oficial", "fecundidad_constante", "fecundidad_central",
                "fecundidad_baja")
comparacion <- do.call(rbind, lapply(escenarios, function(e) {
  d <- poblacion("nacional", anio = 2015:2050, escenario = e)
  d$escenario <- e
  d
}))
comparacion$escenario <- factor(
  comparacion$escenario, levels = escenarios,
  labels = c("Oficial INEC", "pobecu: fecundidad constante",
             "pobecu: fecundidad central", "pobecu: fecundidad baja"))
# Banda de población aproximada derivada de la fecundidad p10 y p90
banda <- data.frame(
  anio = 2023:2050,
  p10 = poblacion("nacional", anio = 2023:2050,
                  escenario = "fecundidad_bayesiana_p10")$poblacion,
  p90 = poblacion("nacional", anio = 2023:2050,
                  escenario = "fecundidad_bayesiana_p90")$poblacion)

ggplot(comparacion, aes(anio, poblacion / 1e6, color = escenario,
                        linetype = escenario)) +
  geom_ribbon(data = banda, aes(anio, ymin = p10 / 1e6, ymax = p90 / 1e6),
              inherit.aes = FALSE, fill = "#A8CBF2", alpha = 0.55) +
  geom_vline(xintercept = 2022.5, linetype = "dashed", color = "grey60") +
  geom_line(linewidth = 1) +
  scale_color_manual(values = c("#153F57", "#5B8C5A", "#BA6518", "#8E2C2C")) +
  scale_linetype_manual(values = c("solid", "longdash", "solid", "longdash")) +
  annotate("text", x = 2022, y = 20.8, hjust = 1, size = 3.4, color = "grey35",
           label = "Censo 2022:\nlas cohortes nacidas\ndesde 2023 se ajustan") +
  labs(title = "Ecuador: proyección oficial frente a los escenarios de pobecu",
       subtitle = paste0("Población total al 30 de junio. Mortalidad y migración: las del INEC.\n",
                         "Banda aproximada a partir de la fecundidad p10–p90 de bayesTFR"),
       x = "Año", y = "Millones de habitantes", color = NULL, linetype = NULL,
       caption = paste("Fuente: INEC, Revisión 2024 y Estadísticas de Nacidos Vivos",
                       "1990-2025; escenarios de pobecu (no oficiales).")) +
  guides(color = guide_legend(nrow = 2), linetype = guide_legend(nrow = 2)) +
  tema_pob
```

<div class="figure">

<img src="man/figures/README-escenarios-nacional-1.png" alt="Población del Ecuador según la proyección oficial del INEC y los escenarios de pobecu ajustados por la fecundidad registrada." width="100%" />
<p class="caption">

Población del Ecuador según la proyección oficial del INEC y los
escenarios de pobecu ajustados por la fecundidad registrada.
</p>

</div>

``` r
tabla <- reshape(
  subset(comparacion, anio %in% c(2025, 2030, 2035, 2040, 2050)),
  idvar = "anio", timevar = "escenario", direction = "wide")
names(tabla) <- c("anio", "oficial", "constante", "central", "baja")
tabla$dif_central_pct <- round((tabla$central / tabla$oficial - 1) * 100, 1)
tabla
#>    anio  oficial constante  central     baja dif_central_pct
#> 11 2025 18103660  18042744 18042744 18042744            -0.3
#> 16 2030 18815497  18591872 18545159 18501373            -1.4
#> 21 2035 19515303  19146395 18991338 18845999            -2.7
#> 26 2040 20159630  19645113 19352658 19078536            -4.0
#> 36 2050 21141923  20278235 19690050 19141954            -6.9
```

En el escenario central, Ecuador tendría en 2035 unos **524 000
habitantes menos** que en la proyección oficial (-2,7 %), y en 2050 unos
1 452 000 menos (-6,9 %). Incluso si la fecundidad dejara de bajar hoy
(escenario constante), la diferencia en 2035 sería de 369 000 personas.
El total cambia poco porque solo se corrigen las cohortes nacidas desde
2023; el efecto se concentra en la **población infantil**, que es la que
se usa como denominador de coberturas de vacunación, control de niño
sano, matrícula escolar o tasas de mortalidad en la niñez.

### Población infantil por provincia

``` r
menores_oficial <- poblacion("provincia", anio = 2030, edad = c(0, 5))
menores_central <- poblacion("provincia", anio = 2030, edad = c(0, 5),
                             escenario = "fecundidad_central")
menores <- subset(menores_oficial, edad == "0-4",
                  select = c(dpa_provin, provincia, poblacion))
menores$central <- menores_central$poblacion[
  match(paste(menores$dpa_provin, "0-4"),
        paste(menores_central$dpa_provin, menores_central$edad))]
menores$dif_pct <- (menores$central / menores$poblacion - 1) * 100

ggplot(menores, aes(dif_pct, reorder(provincia, dif_pct))) +
  geom_col(fill = "#BA6518", width = 0.7) +
  geom_vline(xintercept = 0, color = "grey30") +
  geom_text(aes(label = sprintf("%.0f %%", dif_pct)), hjust = 1.15, size = 3.1,
            color = "grey20") +
  scale_x_continuous(expand = expansion(mult = c(0.12, 0.02))) +
  labs(title = "Menores de 5 años en 2030: pobecu (central) frente al INEC",
       subtitle = "Diferencia porcentual respecto a la proyección oficial",
       x = "Diferencia (%)", y = NULL,
       caption = "Las provincias usan su propio diferencial de nacimientos 2024-2025.") +
  tema_pob
```

<div class="figure">

<img src="man/figures/README-escenarios-provincias-1.png" alt="Diferencia de la población menor de 5 años en 2030 entre el escenario central de pobecu y la proyección oficial, por provincia." width="100%" />
<p class="caption">

Diferencia de la población menor de 5 años en 2030 entre el escenario
central de pobecu y la proyección oficial, por provincia.
</p>

</div>

``` r

nacional_menores <- c(oficial = sum(menores$poblacion), central = sum(menores$central))
nacional_menores
#> oficial central
#> 1273862 1064181
```

La caída de nacimientos es mayor en la Sierra: en Azuay, Cañar y Loja la
diferencia supera el 25 %. En la Amazonía y Galápagos los nacimientos
registrados son cercanos a los de la proyección y la corrección es
pequeña.

### Uso en tus análisis

El argumento `escenario` funciona igual en todas las funciones que
consultan población. Los cantones heredan el factor de su provincia y
las parroquias el de su cantón, de modo que todos los niveles siguen
sumando entre sí, también por sexo (salvo diferencias de redondeo).

``` r
# Denominador de una cobertura de vacunación en menores de 1 año (cantón Loja)
poblacion("canton", anio = 2030, canton = "1101", edad = c(0, 1),
          escenario = "fecundidad_central")
#>   dpa_canton canton dpa_provin provincia anio edad poblacion
#> 1       1101   Loja         11      Loja 2030    0      2447
#> 2       1101   Loja         11      Loja 2030   1+    257244

# Coberturas con numeradores ficticios: el mismo numerador da coberturas
# distintas según el denominador
vacunados <- data.frame(dpa_provin = c("01", "17"), anio = 2030, edad = "0",
                        dosis = c(5200, 21000))
oficial <- pob_tasa(vacunados, "dosis", nivel = "provincia", por = 100,
                    edad = c(0, 1))
central <- pob_tasa(vacunados, "dosis", nivel = "provincia", por = 100,
                    edad = c(0, 1), escenario = "fecundidad_central")
data.frame(dpa_provin = oficial$dpa_provin,
           cobertura_oficial = round(oficial$tasa, 1),
           cobertura_central = round(central$tasa, 1))
#>   dpa_provin cobertura_oficial cobertura_central
#> 1         01              43.1              66.3
#> 2         17              62.5              79.9
```

Con un denominador menor, la misma cantidad de dosis da una cobertura
mayor. Compara siempre con el escenario `"oficial"` y reporta ambos
cuando la diferencia cambie las conclusiones.

Para un análisis de sensibilidad, calcula el mismo denominador con los
cuatro escenarios deterministas:

``` r
# Menores de 1 año del cantón Loja en 2030 según cada escenario
sapply(escenarios, function(e) {
  d <- poblacion("canton", anio = 2030, canton = "1101", edad = c(0, 1),
                 escenario = e)
  d$poblacion[d$edad == "0"]
})
#>              oficial fecundidad_constante   fecundidad_central      fecundidad_baja
#>                 3389                 2631                 2447                 2275
```

Las trayectorias bayesianas dan una referencia central y dos límites
aproximados para el mismo denominador. El intervalo del 80 % corresponde
a la tasa global de fecundidad (TGF). Cada trayectoria de población se
puede sumar entre territorios.

``` r
# Menores de 1 año del cantón Loja en 2030 según tres trayectorias de TGF
bayes <- c(p10 = "fecundidad_bayesiana_p10", mediana = "fecundidad_bayesiana",
           p90 = "fecundidad_bayesiana_p90")
round(sapply(bayes, function(e) {
  d <- poblacion("canton", anio = 2030, canton = "1101", edad = c(0, 1),
                 escenario = e)
  d$poblacion[d$edad == "0"]
}))
#>     p10 mediana     p90
#>    2052    2514    2828
```

En las parroquias, el escenario se aplica con el factor de su cantón.
Los nacimientos registrados por parroquia no se usan para repartirlo,
porque reflejan en parte la residencia declarada por la madre (ver el
paso 6 de la hoja de ruta):

``` r
# Menores de 5 años en las parroquias más pobladas del cantón Loja, 2030
parr_oficial <- poblacion("parroquia", anio = 2030, canton = "1101",
                          edad = c(0, 5))
parr_central <- poblacion("parroquia", anio = 2030, canton = "1101",
                          edad = c(0, 5), escenario = "fecundidad_central")
parr <- subset(parr_oficial, edad == "0-4",
               select = c(dpa_parroq, parroquia, poblacion))
parr$central <- parr_central$poblacion[
  match(paste(parr$dpa_parroq, "0-4"),
        paste(parr_central$dpa_parroq, parr_central$edad))]
head(parr[order(-parr$poblacion), ], 5)
#>    dpa_parroq  parroquia poblacion central
#> 1      110150       Loja     15503   11383
#> 13     110156  Malacatos       618     454
#> 15     110157  San Lucas       413     303
#> 23     110161 Vilcabamba       355     261
#> 21     110160     Taquil       313     230
```

### Mortalidad registrada (65 años y más)

La mortalidad es la de la proyección oficial, salvo que se pida
`mortalidad = "registrada"`. Desde los 65 años la migración es pequeña,
así que las defunciones que supone la proyección se obtienen siguiendo a
cada cohorte de un año al siguiente. En 2022–2024, las defunciones
registradas de 65 y más años (con el subregistro calibrado en 2015–2019)
son un 8,1 % menos que las que supone la proyección. El escenario reduce
las tasas de mortalidad de esas edades en ese desvío, que se reduce a la
mitad cada 5 años porque solo hay dos años sin COVID-19 para medirlo. Se
combina con cualquier escenario de fecundidad:

``` r
# Población de 80 y más años: oficial y con la mortalidad registrada
m80 <- do.call(rbind, lapply(c("oficial", "registrada"), function(m) {
  d <- poblacion("nacional", anio = c(2025, 2030, 2035, 2050), edad = c(0, 80),
                 mortalidad = m)
  d <- d[d$edad == "80+", c("anio", "poblacion")]
  d$mortalidad <- m
  d
}))
m80 <- reshape(m80, idvar = "anio", timevar = "mortalidad", direction = "wide")
names(m80) <- c("anio", "oficial", "registrada")
m80$dif_pct <- round((m80$registrada / m80$oficial - 1) * 100, 1)
rownames(m80) <- NULL
m80
#>   anio oficial registrada dif_pct
#> 1 2025  336627     342342     1.7
#> 2 2030  433690     444272     2.4
#> 3 2035  568624     581368     2.2
#> 4 2050 1120751    1128514     0.7
```

El efecto se concentra en los mayores de 80 años, entre 2025 y 2040, y
en la población total es menor de 0,1 %. Los factores quinquenales de
mortalidad se ponderan con la estructura de edades simples del país. Su
aplicación por territorio y área es una aproximación. El cálculo está en
`validacion/estadisticas-vitales/14_mortalidad_escenario.R`. La ayuda de
`pob_mortalidad()` describe los supuestos.

### ¿Qué escenario usar?

| Si necesitas… | Usa | Por qué |
|----|----|----|
| Cifras comparables con las publicaciones del INEC y del Ministerio de Salud Pública, o series históricas | `"oficial"` | Es la proyección oficial vigente y el valor por defecto. |
| Planificar servicios para la niñez: vacunas, control de niño sano, cupos escolares, insumos | `"fecundidad_central"`, junto con `"oficial"` | Supuesto de planificación basado en los registros recientes. Su piso y semivida se eligieron conociendo el dato de 2025 y su desempeño prospectivo queda por evaluar. |
| Un límite superior plausible si la fecundidad deja de bajar | `"fecundidad_constante"` | Mantiene la TGF de 2025; dos de cada tres trayectorias de bayesTFR quedan por debajo. |
| Explorar cómo la incertidumbre de la fecundidad se refleja en la población | `"fecundidad_bayesiana"`, con `"fecundidad_bayesiana_p10"` y `"fecundidad_bayesiana_p90"` | La mediana y los percentiles de la TGF producen una referencia central y límites aproximados de población. La mediana de bayesTFR subestimó la caída reciente. |
| Una prueba de estrés con una caída intensa y sostenida | `"fecundidad_baja"` | Escenario de cola: solo entre el 15 % y el 19 % de las trayectorias de bayesTFR quedan por debajo. |
| Denominadores de personas mayores, sobre todo de 80 y más años (cuidados, enfermedades crónicas, pensiones) | `mortalidad = "registrada"`, junto con la oficial | Corrige el desvío de la proyección frente a las defunciones registradas de 65 y más años; se combina con cualquier escenario de fecundidad. |

Entre `"fecundidad_baja"` y `"fecundidad_constante"` queda alrededor de
la mitad de las trayectorias de bayesTFR; el supuesto oficial queda por
encima del 90 % de ellas (ver el contraste, más abajo). Cuando el
escenario cambie una conclusión, reporta ambas cifras e incluye la
declaración sugerida al final de esta sección.

### Método

1.  **Fecundidad observada.** Tasas específicas por edad simple de la
    madre (12 a 49 años): nacimientos registrados por el INEC (serie
    1.2.1, llevada a la cifra más completa de cada año) divididos para
    las mujeres de la proyección oficial. Se excluyen 2020 y 2021 por la
    pandemia de COVID-19.
2.  **Nacimientos implícitos en la proyección oficial.** El INEC no
    publica los nacimientos anuales de su proyección; se aproximan con
    la población de 0 años,
    $B_t \approx \tfrac{1}{2} [P_0(t) + P_0(t+1)] / k$, donde $k$ se
    calibra con 2015–2019 y recoge sobrevivencia y corrección de
    subregistro.
3.  **Nacimientos del escenario.** En 2023–2025 son los registrados.
    Desde 2026, $B_t = F_t \sum_a s_a W_{a,t}$, donde $F_t$ es la TGF,
    con el calendario $s_a$ de 2023–2025 y las mujeres $W_{a,t}$ de la
    proyección; las nacidas desde 2023 ya están reducidas por el propio
    escenario (eco de cohortes).
4.  **Ajuste de cohortes.** Cada cohorte nacida desde 2023 se multiplica
    por $r_t = B^{\text{escenario}}_t / B^{\text{INEC}}_t$ y conserva
    ese factor al envejecer. La migración sigue la proyección oficial.
    Para variar la mortalidad, se puede solicitar por separado
    `mortalidad = "registrada"`.
5.  **Coherencia territorial.** Cada provincia aplica su diferencial de
    nacimientos de 2024–2025 y se reescala para sumar el total nacional
    por edad. Los cantones heredan el factor por edad simple de su
    provincia. Entre 2023 y 2035, la población nacional por sexo y área
    suma las provincias. Los factores quinquenales se ponderan dentro de
    cada sexo y área. Para las parroquias se usa el factor cantonal
    ponderado sobre ambas áreas.

**Mortalidad.** El escenario opcional usa el desvío medido en las
cohortes de 65 y más años. La proyección del INEC es la referencia de
mortalidad cuando se elige solo un escenario de fecundidad.

**Limitaciones.** Los pisos de TGF (1,20 y 1,00) son supuestos de
escenario; las cifras de 2025 son provisionales y pueden subir con las
inscripciones tardías. Cada factor por edad simple se aplica por igual
en los sexos y áreas de una provincia o cantón. Las parroquias heredan
el ajuste de su cantón, y los cantones el de su provincia. La migración
sigue la proyección oficial. `pob_ajustar()` y `pob_estimar()` se
entrenan siempre con las cifras oficiales. El contraste con bayesTFR
permite explorar la incertidumbre de la fecundidad futura.

### Contraste con el modelo de fecundidad de la ONU (bayesTFR)

Los pisos de las variantes central y baja (1,20 y 1,00) son supuestos de
pobecu. Para contrastarlos se proyectó la tasa global de fecundidad
(TGF) de Ecuador con **bayesTFR**, el modelo bayesiano jerárquico con el
que la División de Población de la ONU proyecta la fecundidad de todos
los países en *World Population Prospects* (WPP). El modelo aprende de
la evolución de la fecundidad de unos 200 países y la combina con la
serie de cada uno. En lugar de un valor produce miles de trayectorias
posibles, de las que salen la mediana y los intervalos de probabilidad.
La corrida usa la configuración de la ONU (62 000 iteraciones por
cadena) y convergió. Sus percentiles 10, 50 y 90 forman los escenarios
`"fecundidad_bayesiana_p10"`, `"fecundidad_bayesiana"` y
`"fecundidad_bayesiana_p90"` (versión de desarrollo, hacia la 0.5.0).

#### Flujo de cálculo

``` mermaid
flowchart LR
  A["WPP 2024<br/>TGF anual de unos 200 países<br/>1950-2023"] --> C
  B["INEC: nacidos vivos<br/>TGF registrada 2013-2025<br/>sin 2020-2021"] --> E["Empalme de Ecuador<br/>WPP hasta 2019 y variación<br/>registrada desde 2022"]
  E --> C["bayesTFR<br/>fase II: 8 cadenas x 62 000<br/>fase III: 8 cadenas x 200 000"]
  C --> D{"Diagnóstico<br/>cadenas atascadas: z mayor que 10<br/>Gelman-Rubin menor que 1,1"}
  D --> F["2000 trayectorias<br/>de la TGF, 2026-2050"]
  F --> G["Escala de registro<br/>x 0,9695"]
  G --> H["Nacimientos por cohorte<br/>calendario 2023-2025 y<br/>mujeres del INEC"]
  H --> I["Población nacional<br/>mortalidad y migración<br/>del INEC"]
  F -.-> V["Validación fuera de muestra<br/>cortes 2019 y 2022"]
```

#### Especificación del modelo

bayesTFR (Alkema y otros 2011; versión anual de Liu y Raftery 2020)
divide la historia de la fecundidad de cada país $c$ en tres fases y
modela las dos últimas:

- **Fase II, el descenso.** El cambio anual de la TGF $f_{c,t}$ sigue
  una curva doble logística propia de cada país:

  $$f_{c,t+1} = f_{c,t} - g(f_{c,t}\mid \boldsymbol\theta_c) + \varepsilon_{c,t},$$

  $$g(f\mid\boldsymbol\theta_c) = \frac{-d_c}{1+\exp\left[-\frac{2\ln 9}{\Delta_{c1}}\left(f-\sum_{i=1}^{3}\Delta_{ci}+0{,}5 \Delta_{c1}\right)\right]} + \frac{d_c}{1+\exp\left[-\frac{2\ln 9}{\Delta_{c3}}\left(f-\Delta_{c4}-0{,}5 \Delta_{c3}\right)\right]}.$$

  $d_c$ es el ritmo máximo de descenso; $\Delta_{c1},\dots,\Delta_{c4}$
  son los tramos de TGF en que el descenso se acelera, se mantiene y se
  frena, y $U_c=\sum_i\Delta_{ci}$ es la TGF al inicio de la transición.
  Los parámetros de cada país se extraen de distribuciones mundiales
  (jerárquicas) cuyos hiperparámetros son los de la figura de
  convergencia: medias $\alpha_i$ y $\delta_i$ (`alpha`, `delta`),
  dispersión $\psi$, $\chi$ y $\Delta_4$ (`Triangle4`, `delta4`). La
  varianza del error depende del nivel de la TGF (`a_sd`, `b_sd`,
  `const_sd`, `S_sd`, `sigma0`) y, en la versión anual, los errores
  están autocorrelacionados.

- **Fase III, la postransición.** Cuando la TGF ya bajó y empezó a
  subir, oscila alrededor de un nivel de largo plazo:

  $$f_{c,t+1} - \mu_c = \rho_c (f_{c,t}-\mu_c) + \varepsilon_{c,t},\qquad \mu_c\sim N(\bar\mu,\sigma_\mu^2),\quad \rho_c\sim N(\bar\rho,\sigma_\rho^2).$$

  $\bar\mu$ y $\bar\rho$ se estiman con los países que ya completaron el
  descenso; Ecuador aún no está en esa fase, así que su trayectoria
  termina gobernada por la experiencia de esos países.

- **Ecuador en el modelo.** TGF anual de WPP 2024 hasta 2019; desde
  2022, la variación porcentual de la TGF registrada aplicada al nivel
  de WPP (empalme); 2020 y 2021 se interpolan y no informan el ajuste.
  WPP 2024 no recoge la caída reciente (estima 1,82 hijos por mujer en
  2023, frente a 1,63 de registro), por eso Ecuador entra con
  `use.wpp.data = FALSE` y su propia serie. Al final, las trayectorias
  se multiplican por 0,9695, el cociente entre la TGF registrada y la de
  WPP en el periodo común, para hablar en la escala de los nacimientos
  registrados.

- **Simulación.** Cadenas de Markov Monte Carlo (MCMC): 8 cadenas de 62
  000 iteraciones en la fase II (585 minutos con 8 núcleos) y de 200 000
  en la fase III; 2000 trayectorias hasta 2050. Una regla automática
  descarta una cadena si la media de algún hiperparámetro se aleja más
  de 10 desviaciones típicas de la mediana de las cadenas.

- **Propagación.** Cada trayectoria pasa por el mismo cálculo de
  nacimientos y cohortes de los escenarios, con la mortalidad y la
  migración del INEC. Ese cálculo reproduce exactamente las tres
  variantes deterministas.

#### Convergencia

<figure>
<img src="man/figures/README-bayestfr-convergencia.png"
alt="Diagnóstico de Gelman-Rubin de los 112 parámetros identificados: todos por debajo de 1,1" />
<figcaption aria-hidden="true">Diagnóstico de Gelman-Rubin de los 112
parámetros identificados: todos por debajo de 1,1</figcaption>
</figure>

La cadena 7 quedó atascada (su media de `a_sd` se alejó 66,8
desviaciones típicas de las demás) y se excluyó; con las otras 7,
**ninguno de los 112 parámetros identificados supera 1,1** en el
diagnóstico de Gelman-Rubin, que compara la variación entre cadenas con
la variación dentro de ellas. El mayor es `delta_2` (1,013); el nivel de
largo plazo `mu`, 1,003. Volver a correr la cadena 7 no cambiaría nada:
con la misma semilla se atascaría igual, y la ONU publica WPP con 3
cadenas. En la corrida exploratoria de 10 000 iteraciones, 2 parámetros
superaban el umbral; con la corrida larga las medianas de la TGF
cambiaron 0,01 hijos por mujer o menos, y los límites del 80 %, 0,03 o
menos.

#### Resultados

<figure>
<img src="man/figures/README-bayestfr-abanico.png"
alt="TGF de Ecuador registrada y proyectada por bayesTFR, con intervalos de 50, 80 y 95 %, frente a la proyección del INEC y las variantes de pobecu, 2013-2050" />
<figcaption aria-hidden="true">TGF de Ecuador registrada y proyectada
por bayesTFR, con intervalos de 50, 80 y 95 %, frente a la proyección
del INEC y las variantes de pobecu, 2013-2050</figcaption>
</figure>

**TGF de Ecuador** (hijos por mujer, escala de nacimientos registrados):

|  | 2030 | 2035 | 2040 | 2050 |
|----|----|----|----|----|
| bayesTFR: mediana | **1,35** | **1,33** | **1,31** | **1,29** |
| bayesTFR: intervalo del 80 % | 1,13–1,53 | 1,03–1,57 | 0,99–1,59 | 0,93–1,62 |
| bayesTFR: intervalo del 80 % calibrado | 1,08–1,53 | 0,96–1,57 | 0,91–1,59 | 0,84–1,62 |
| bayesTFR: intervalo del 95 % | 1,01–1,62 | 0,86–1,71 | 0,80–1,75 | 0,71–1,83 |
| Proyección oficial del INEC | 1,60 | 1,59 | 1,60 | 1,62 |
| WPP 2024 (ONU) | 1,69 | 1,67 | 1,65 | 1,63 |
| pobecu: constante | 1,41 | 1,41 | 1,41 | 1,41 |
| pobecu: central | 1,31 | 1,25 | 1,23 | 1,21 |
| pobecu: baja | 1,21 | 1,10 | 1,05 | 1,01 |

**Ubicación de cada supuesto** en la distribución de bayesTFR. El
percentil es el porcentaje de trayectorias con una TGF menor que la del
supuesto:

|  | 2030 | 2035 | 2040 | 2050 |
|----|----|----|----|----|
| Percentil de pobecu: constante | 67 | 66 | 67 | 68 |
| Percentil de pobecu: central | 40 | 35 | 35 | 37 |
| Percentil de pobecu: baja | 19 | 15 | 15 | 16 |
| Percentil de la proyección oficial del INEC | 97 | 92 | 91 | 90 |
| Probabilidad de que la TGF baje de 1,20 | 18 % | 27 % | 31 % | 36 % |
| Probabilidad de que la TGF quede por debajo de la de 2025 (1,41) | 67 % | 66 % | 67 % | 68 % |
| Probabilidad de que la TGF supere el supuesto del INEC | 3 % | 8 % | 9 % | 11 % |

**Nacimientos y población nacional** (mediana e intervalo del 80 %;
población en millones):

|  | 2030 | 2035 | 2040 | 2050 |
|----|----|----|----|----|
| Nacimientos, bayesTFR | 202 300 (170 500–229 400) | 200 000 (155 300–236 700) | 192 300 (145 300–233 400) | 160 800 (112 800–206 100) |
| Nacimientos, proyección oficial | 240 800 | 240 500 | 236 100 | 216 000 |
| Nacimientos, pobecu central | 196 400 | 189 100 | 180 000 | 148 700 |
| Población, bayesTFR | 18,56 (18,47–18,64) | 19,05 (18,78–19,29) | 19,47 (18,98–19,89) | 19,95 (19,00–20,76) |
| Población, proyección oficial | 18,82 | 19,52 | 20,16 | 21,14 |
| Población, pobecu central | 18,55 | 18,99 | 19,35 | 19,69 |
| Diferencia con la oficial: mediana de bayesTFR | −1,4 % | −2,4 % | −3,4 % | −5,6 % |
| Diferencia con la oficial: pobecu central | −1,4 % | −2,7 % | −4,0 % | −6,9 % |

**Lectura de los resultados.**

- **El supuesto oficial queda en el extremo alto.** Según el modelo, la
  probabilidad de que la TGF lo supere es del 3 % en 2030 y del 11 %
  en 2050. La población oficial de 2030 y 2035 queda por encima de las
  2000 trayectorias, porque los nacimientos de 2023–2025 ya registrados
  fueron menores que los proyectados.
- **El modelo espera que la caída se frene, no que se revierta.** La
  mediana pasa de 1,41 (2025) a 1,33 (2035) y 1,29 (2050), y dos de cada
  tres trayectorias quedan por debajo del nivel de 2025.
- **Las tres variantes de pobecu son plausibles.** Caen dentro del
  intervalo del 95 %: la central, algo por debajo de la mediana; la
  constante, algo por encima; la baja, en la cola inferior.
- **Efecto en la población.** Con la mediana, Ecuador tendría unos 465
  000 habitantes menos que en la proyección oficial en 2035 (−2,4 %) y
  1,2 millones menos en 2050 (−5,6 %), un efecto algo menor que el del
  escenario central (−2,7 % y −6,9 %).

#### Validación fuera de muestra

¿Habría anticipado bayesTFR la caída de 2022–2025? Para saberlo se
volvió a estimar el modelo **dos veces, con todos los países truncados
en 2019 y en 2022**, y se comparó lo que proyectaba con la TGF que
después registró el INEC. Los referentes deterministas parten del mismo
corte: TGF constante, la regla de la variante central (semivida de 5
años hacia 1,20) y la TGF implícita en la proyección del INEC.

<figure>
<img src="man/figures/README-bayestfr-validacion.png"
alt="Validación fuera de muestra: proyecciones de bayesTFR, INEC, central y constante desde 2019 y 2022 frente a la TGF registrada" />
<figcaption aria-hidden="true">Validación fuera de muestra: proyecciones
de bayesTFR, INEC, central y constante desde 2019 y 2022 frente a la TGF
registrada</figcaption>
</figure>

| Corte (años evaluados) | Error medio bayesTFR | Constante | Central | INEC | Dentro del 80 % | Dentro del 95 % |
|----|----|----|----|----|----|----|
| 2019 (2022–2025) | 0,32 | 0,42 | **0,06** | 0,13 | 0 de 4 | 2 de 4 |
| 2022 (2023–2025) | 0,15 | 0,21 | **0,09** | 0,17 | 1 de 3 | 3 de 3 |

Error medio: error absoluto medio de la TGF, en hijos por mujer.

- **bayesTFR subestimó la caída.** Desde 2019 proyectaba 1,86 hijos por
  mujer para 2025 y se registraron 1,41; desde 2022, 1,63. La TGF
  registrada quedó en el percentil 1–4 de sus trayectorias en 2024
  y 2025. El modelo frena el descenso porque lo aprende de la
  experiencia mundial, y el descenso de Ecuador desde 2019 (unas 0,09
  hijos por mujer al año) es más rápido que casi todos los observados a
  ese nivel de fecundidad.
- **Le gana a la TGF constante** en ambos cortes, y al INEC en el corte
  2022.
- **La regla central acierta más, con una salvedad.** Su piso y su
  semivida se eligieron conociendo la caída hasta 2025, así que su
  ventaja no es del todo fuera de muestra; tampoco lo es la del INEC en
  el corte 2019, porque su Revisión 2024 usa datos posteriores. Además,
  WPP 2024 incorpora información de los demás países posterior a cada
  corte.
- **Convergencia de las corridas de validación.** Se hicieron con 10 000
  iteraciones para que cada corte tarde unas dos horas. El corte 2019
  tiene 4 de 110 parámetros sobre 1,1 y el corte 2022, 38 de 106 (máximo
  1,18), así que sus intervalos son aproximados; la conclusión es la
  misma en ambos.

**Qué implica.** La mediana de bayesTFR es una referencia **alta** para
Ecuador: si el descenso sigue a este ritmo, la TGF real tenderá a quedar
por debajo de ella, más cerca de la variante central. Para planificar,
la variante central sirve como supuesto de trabajo. Su desempeño
prospectivo se podrá evaluar con registros posteriores a 2025. Más abajo
se documenta la calibración del límite inferior de la TGF.

**Calibración de los intervalos.** Las corridas fuera de muestra
predicen la TGF de todos los países, no solo de Ecuador, así que
permiten medir la cobertura real del intervalo del 80 % frente a las
estimaciones de WPP 2024 de 2020–2023 (`11_bayestfr_calibracion.R`). En
los 112 países con TGF entre 1,4 y 2,3 en el corte (520 casos), el 13,5
% de lo observado cayó **debajo** del percentil 10 (debería ser 10 %, y
llega al 18 % a cuatro años) y solo el 2,5 % **encima** del percentil
90. El límite inferior se aleja entonces de la mediana con el factor que
da una cobertura del 90 % en ese grupo:

$$\text{p10}_{\text{cal}} = \text{mediana} - 1{,}24 \times (\text{mediana} - \text{p10})$$

(intervalo del 90 % del factor, remuestreando países: 0,98–1,50). El
límite superior **no se estrecha**, aunque los datos lo sugieren (factor
0,39): WPP son estimaciones suavizadas, que varían menos que los
registros, y el horizonte evaluado es de solo cuatro años. En Ecuador,
que no entró en la estimación, el intervalo calibrado cubre 3 de los 7
años evaluados (antes 1 de 7): la caída ecuatoriana fue más rápida que
la del 93 % de los casos comparables, así que el sesgo de la mediana
persiste.

**Otros límites.** El empalme hereda la escala de WPP, la cifra de 2025
es provisional, el nivel de largo plazo se estima con pocos países, la
mortalidad y la migración son las del INEC y el análisis es solo
nacional. Método completo, diagnósticos y tablas en la [validación de
bayesTFR](https://github.com/f-slg/pobecu/blob/main/validacion/estadisticas-vitales/README.md).

#### Sensibilidad a los datos y repetición de la corrida

Cuatro decisiones sobre la serie de Ecuador son discutibles. Para medir
su peso se hizo una corrida propia (10 000 iteraciones, 8 cadenas) en la
que Ecuador es un país “extra”: se proyecta, pero no influye en los
parámetros mundiales. Entre variantes solo cambian los datos de Ecuador.

| Variante | Qué cambia | Mediana 2030 | Mediana 2050 | p10 calibrado 2030 |
|----|----|---:|---:|---:|
| `base` | Empalme en 2019, 2020–2021 interpolados, 2025 provisional | 1,344 | 1,305 | 1,092 |
| `empalme_2017` | Empalme en 2017 | +0,013 | +0,010 | −0,005 |
| `covid_registrado` | 2020–2021 con la TGF registrada | +0,002 | −0,007 | −0,022 |
| `sin_2025` | Sin la cifra provisional de 2025 | **−0,030** | **−0,028** | **−0,072** |
| `registro_tardio` | 2025 aumentado un 0,55 % por inscripción tardía | +0,014 | +0,014 | +0,001 |

La primera fila son valores; las demás, diferencias con ella, en hijos
por mujer. La mediana se mueve 0,032 o menos, frente a un intervalo del
80 % de unos 0,4 a 0,7: los datos discutibles pesan mucho menos que la
incertidumbre del futuro. La cifra de 2025 es la que más pesa, así que
conviene repetir el cálculo cuando el INEC publique la definitiva.

La corrida principal de 62 000 iteraciones se repitió completa con la
misma semilla. Volvió a excluirse la cadena 7, y la mediana de la TGF
cambió 0,013 o menos entre 2030 y 2050 y los percentiles 10 y 90, 0,015
o menos: es variación de Monte Carlo.

### Ejercicios resueltos: rehacer el cálculo paso a paso

Estos nueve ejercicios rehacen las cifras principales de esta sección
con código corto. Cada uno indica la pregunta, el cálculo, el resultado
y su lectura, y termina con una variante para practicar, con la
respuesta oculta. Las salidas son las que produce R al generar este
documento.

| Ejercicio | Qué se comprueba | Cifra publicada |
|----|----|----|
| 1 | Nacimientos que supone la proyección | −14,4 % en 2025 |
| 2 | TGF a partir de las tasas por edad | 1,41 en 2025 |
| 3 | Trayectorias de las variantes central y baja | 1,31 y 1,21 en 2030 |
| 4 | Factor de una cohorte, de los nacimientos a la población | −14,8 % en los nacidos en 2025–2026 |
| 5 | Coherencia entre niveles territoriales | Las provincias suman al país |
| 6 | Factor de calibración del percentil 10 | 1,24 |
| 7 | Error y cobertura fuera de muestra | 0,32 y 0,15 hijos por mujer |
| 8 | Desvío de la mortalidad de 65 y más años | 8,07 % |
| 9 | Uso en una cobertura de vacunación | — |

Los datos intermedios están en el repositorio, no en el paquete. El
código los lee de la copia local o, si no existe, de GitHub:

``` r
dir_res <- "validacion/estadisticas-vitales/resultados"
if (!dir.exists(dir_res)) {
  dir_res <- paste0("https://raw.githubusercontent.com/f-slg/pobecu/main/", dir_res)
}
leer <- function(archivo) read.csv(paste0(dir_res, "/", archivo))
```

#### Ejercicio 1. ¿Cuántos nacimientos supone la proyección oficial?

**Pregunta.** El INEC publica la población proyectada, pero no los
nacimientos de cada año. ¿Cuántos supone, y cuánto se apartan de los
registrados?

**Cómo se hace.** Los niños de 0 años a mitad de los años $t$ y $t+1$
nacieron sobre todo en el año $t$. Su promedio, dividido para una
constante $k$, estima los nacimientos:
$B_t \approx \tfrac12[P_0(t)+P_0(t+1)]/k$. La constante se calibra en
2015–2019, antes de la pandemia.

``` r
registrados <- c("2015" = 290264, "2016" = 281814, "2017" = 292059,
                 "2018" = 294518, "2019" = 287092, "2022" = 251475,
                 "2023" = 240077, "2024" = 216360, "2025" = 208985)

# Población de 0 años de cada año y promedio de dos años seguidos
simple <- poblacion("nacional", anio = 2015:2027, edad = "simple")
p0 <- with(subset(simple, edad == 0), setNames(poblacion, anio))
p0_medio <- (head(p0, -1) + tail(p0, -1)) / 2

# k: cociente entre esa población y los nacimientos registrados, 2015-2019
calib <- as.character(2015:2019)
k <- sum(p0_medio[calib]) / sum(registrados[calib])
round(k, 4)
#> [1] 1.0574

implicitos <- p0_medio / k
anios <- names(registrados)
data.frame(anio = anios, registrados = unname(registrados),
           implicitos = round(unname(implicitos[anios])),
           dif_pct = round(100 * unname(registrados / implicitos[anios] - 1), 1))
#>   anio registrados implicitos dif_pct
#> 1 2015      290264     301571    -3.7
#> 2 2016      281814     295729    -4.7
#> 3 2017      292059     289366     0.9
#> 4 2018      294518     282945     4.1
#> 5 2019      287092     276136     4.0
#> 6 2022      251475     254737    -1.3
#> 7 2023      240077     249947    -3.9
#> 8 2024      216360     246525   -12.2
#> 9 2025      208985     244124   -14.4
```

**Lectura.** En los años de calibración la diferencia cambia de signo y
no pasa del 5 %: ese es el margen del método. En 2024 y 2025 es más del
doble y siempre negativa. Que $k$ sea mayor que 1 indica que la
proyección cuenta más niños que los registros, por la corrección del
subregistro.

**Para practicar.** Calibra $k$ solo con 2017–2019. ¿Cambia la
conclusión de 2025?

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
k2 <- sum(p0_medio[c("2017", "2018", "2019")]) / sum(registrados[c("2017", "2018", "2019")])
round(100 * (registrados[["2025"]] / (p0_medio[["2025"]] / k2) - 1), 1)
#> [1] -16.9
```

La brecha es algo mayor. La conclusión no depende de los años de
calibración.

</details>

#### Ejercicio 2. ¿Cómo se obtiene la TGF de 1,41?

**Pregunta.** ¿Qué tasa global de fecundidad dan los nacimientos
registrados, y en qué edades cayó más?

**Cómo se hace.** Para cada edad simple $a$ de la madre, la tasa es
$f_a = B_a / W_a$: nacimientos entre mujeres de esa edad. La TGF es la
suma de las tasas de 12 a 49 años.

``` r
tasas <- leer("fecundidad_tef_observadas.csv")  # b: nacimientos; tef: tasa

# Una tasa, a mano: madres de 25 años en 2025
subset(tasas, anio == 2025 & edad == 25)
#>     anio edad        b mujeres        tef
#> 508 2025   25 11814.15  149426 0.07906354

# La TGF es la suma de las tasas por edad
tgf <- tapply(tasas$tef, tasas$anio, sum)
round(tgf[c("2019", "2022", "2023", "2024", "2025")], 2)
#> 2019 2022 2023 2024 2025
#> 1.97 1.71 1.63 1.47 1.41

# Aporte de cada grupo de edad a la caída de 2019 a 2025
tasas$grupo <- cut(tasas$edad, c(11, 19, 24, 29, 34, 49),
                   labels = c("12-19", "20-24", "25-29", "30-34", "35-49"))
g <- tapply(tasas$tef, list(tasas$grupo, tasas$anio), sum)[, c("2019", "2025")]
data.frame(grupo = rownames(g), hijos_2019 = round(g[, 1], 3),
           hijos_2025 = round(g[, 2], 3),
           cambio_pct = round(100 * (g[, 2] / g[, 1] - 1), 1),
           aporte_pct = round(100 * (g[, 2] - g[, 1]) / sum(g[, 2] - g[, 1]), 1),
           row.names = NULL)
#>   grupo hijos_2019 hijos_2025 cambio_pct aporte_pct
#> 1 12-19      0.344      0.197      -42.9       26.4
#> 2 20-24      0.492      0.345      -29.7       26.1
#> 3 25-29      0.465      0.360      -22.6       18.8
#> 4 30-34      0.371      0.288      -22.4       14.9
#> 5 35-49      0.301      0.223      -25.7       13.8
```

**Lectura.** La TGF bajó de 1,97 a 1,41 en seis años. Cayó en todas las
edades, pero sobre todo antes de los 20 años (−43 %). Las mujeres
menores de 25 años explican algo más de la mitad del descenso total.

**Para practicar.** ¿Cuál sería la TGF de 2025 si las menores de 20 años
hubieran mantenido las tasas de 2019?

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
round(sum(g[-1, "2025"]) + g["12-19", "2019"], 2)
#> [1] 1.56
```

Seguiría por debajo del 1,65 que implica la proyección oficial para
2025: la fecundidad adolescente no explica por sí sola la brecha.

</details>

#### Ejercicio 3. ¿De dónde salen las variantes central y baja?

**Pregunta.** ¿Qué TGF supone cada variante en 2030, 2035 y 2050?

**Cómo se hace.** Desde la TGF de 2025, la distancia al piso se reduce a
la mitad cada 5 años:
$F_t = F_\infty + (F_{2025}-F_\infty) 2^{-(t-2025)/5}$, donde $F_t$ es
la TGF.

``` r
variante <- function(anio, piso, semivida = 5) {
  piso + (tgf[["2025"]] - piso) * 2^(-(anio - 2025) / semivida)
}
t <- c(2030, 2035, 2050)
rbind(central = round(variante(t, piso = 1.20), 2),
      baja    = round(variante(t, piso = 1.00), 2))
#>         [,1] [,2] [,3]
#> central 1.31 1.25 1.21
#> baja    1.21 1.10 1.01

# Lo que declara el paquete
subset(pob_escenarios(), escenario %in% c("fecundidad_central", "fecundidad_baja"),
       select = c(escenario, tgf_2030, tgf_2035, tgf_2050))
#>            escenario tgf_2030 tgf_2035 tgf_2050
#> 3 fecundidad_central     1.31     1.25     1.21
#> 4    fecundidad_baja     1.21     1.10     1.01
```

**Lectura.** La fórmula y el paquete coinciden. La mayor parte del
descenso ocurre en los primeros diez años; después la TGF casi se
estabiliza. El piso y la semivida son supuestos, no estimaciones.

**Para practicar.** ¿Qué TGF daría la variante central en 2030 con una
semivida de 10 años?

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
round(variante(2030, piso = 1.20, semivida = 10), 2)
#> [1] 1.35
```

La diferencia con la semivida de 5 años es pequeña en 2030, porque la
distancia inicial al piso es de solo 0,21 hijos por mujer.

</details>

#### Ejercicio 4. De la TGF a la población: el factor de una cohorte

**Pregunta.** ¿Cómo se convierte la TGF de 2026 en la población de 0
años del escenario central?

**Cómo se hace.** En cuatro pasos:

1.  Calendario $s_a$: reparto de la fecundidad por edad, promedio de
    2023–2025.
2.  Nacimientos: $B_{2026} = F_{2026} \sum_a s_a W_{a,2026}$.
3.  Cociente con los nacimientos de la proyección:
    $r_t = B_t / B_t^{\text{INEC}}$.
4.  Los niños de 0 años al 30 de junio de 2026 nacieron entre julio de
    2025 y junio de 2026, así que su factor es el promedio de $r_{2025}$
    y $r_{2026}$.

``` r
# 1. Calendario por edad, promedio de 2023-2025
cal <- subset(tasas, anio %in% 2023:2025)
cal$s <- cal$tef / ave(cal$tef, cal$anio, FUN = sum)
s <- tapply(cal$s, cal$edad, mean)

# 2. Nacimientos de 2026 con las mujeres de la proyección
mujeres <- subset(poblacion("nacional", anio = 2026, edad = "simple", sexo = TRUE),
                  sexo == "mujer" & edad %in% 12:49)
b_2026 <- variante(2026, piso = 1.20) * sum(s * mujeres$poblacion)

# 3 y 4. Cocientes r y factor de la cohorte
r_2025 <- registrados[["2025"]] / implicitos[["2025"]]
r_2026 <- b_2026 / implicitos[["2026"]]
factor_mano <- (r_2025 + r_2026) / 2

# Comparación con el paquete
ninos <- function(e) subset(poblacion("nacional", anio = 2026, edad = "simple",
                                      escenario = e), edad == 0)$poblacion
c(nacimientos_2026 = round(b_2026), r_2025 = round(r_2025, 4),
  r_2026 = round(r_2026, 4))
#> nacimientos_2026           r_2025           r_2026
#>      205605.0000           0.8561           0.8478
c(a_mano = round(factor_mano, 4),
  paquete = round(ninos("fecundidad_central") / ninos("oficial"), 4))
#>  a_mano paquete
#>  0.8519  0.8519
```

**Lectura.** El factor calculado a mano coincide con el del paquete. La
población de 0 años de 2026 se reduce un 14,8 %, y esa cohorte conserva
el mismo factor al envejecer: en 2031 se aplicará a los niños de 5 años.

**Para practicar.** Comprueba que el factor se conserva en 2031, a los 5
años.

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
cinco <- function(e) subset(poblacion("nacional", anio = 2031, edad = "simple",
                                      escenario = e), edad == 5)$poblacion
round(cinco("fecundidad_central") / cinco("oficial"), 4)
#> [1] 0.8519
```

</details>

#### Ejercicio 5. ¿Suman los niveles territoriales?

**Pregunta.** Cada provincia tiene su propio descenso de nacimientos.
¿Siguen sumando al total del país, y qué recibe un cantón?

**Cómo se hace.** Se comparan los menores de 5 años de 2030 sumados por
provincia con el total nacional, y el factor de los cantones de Loja con
el de su provincia.

``` r
men5 <- function(nivel, e, ...) {
  subset(poblacion(nivel, anio = 2030, edad = c(0, 5), escenario = e, ...),
         edad == "0-4")
}
c(pais = men5("nacional", "fecundidad_central")$poblacion,
  suma_provincias = sum(men5("provincia", "fecundidad_central")$poblacion),
  suma_cantones = sum(men5("canton", "fecundidad_central")$poblacion))
#>            pais suma_provincias   suma_cantones
#>         1064178         1064181         1064178

# Factor de la provincia de Loja y rango del factor de sus cantones
f_prov <- men5("provincia", "fecundidad_central", provincia = "11")$poblacion /
  men5("provincia", "oficial", provincia = "11")$poblacion
f_cant <- men5("canton", "fecundidad_central", provincia = "11")$poblacion /
  men5("canton", "oficial", provincia = "11")$poblacion
round(c(provincia = f_prov, canton_min = min(f_cant), canton_max = max(f_cant)), 3)
#>  provincia canton_min canton_max
#>      0.734      0.733      0.735
```

**Lectura.** Los tres niveles coinciden, salvo el redondeo a personas
enteras. Los cantones reciben casi el mismo factor que su provincia; las
pequeñas diferencias se deben al redondeo y a la distribución por edad
simple. Por eso el escenario **no** informa sobre diferencias de
fecundidad entre cantones de una misma provincia.

**Para practicar.** ¿En qué tres provincias es mayor la reducción?

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
o <- men5("provincia", "oficial")
ce <- men5("provincia", "fecundidad_central")
o$dif_pct <- round(100 * (ce$poblacion[match(o$dpa_provin, ce$dpa_provin)] /
                            o$poblacion - 1), 1)
head(o[order(o$dif_pct), c("provincia", "dif_pct")], 3)
#>    provincia dif_pct
#> 1      Azuay   -33.8
#> 5      Cañar   -32.2
#> 21      Loja   -26.6
```

</details>

#### Ejercicio 6. ¿Por qué se amplió el intervalo de bayesTFR?

**Pregunta.** Un intervalo del 80 % debería dejar un 10 % de los casos
por debajo. ¿Lo cumple bayesTFR en países parecidos a Ecuador?

**Cómo se hace.** Con las corridas truncadas en 2019 y 2022 se toman los
países con TGF entre 1,4 y 2,3. Para cada caso se calcula
$s = (\text{mediana}-\text{observada})/(\text{mediana}-\text{p10})$; si
$s>1$, el valor cayó bajo el percentil 10. El percentil 90 de $s$ es el
factor que deja fuera justo el 10 %.

``` r
casos <- subset(leer("bayestfr_calibracion_casos.csv"),
                tgf_corte >= 1.4 & tgf_corte <= 2.3)
c(paises = length(unique(casos$country_code)), casos = nrow(casos),
  bajo_p10_pct = round(100 * mean(casos$observada < casos$p10), 1))
#>       paises        casos bajo_p10_pct
#>        112.0        520.0         13.5

factor_cal <- unname(quantile(casos$s, 0.9))
round(factor_cal, 2)
#> [1] 1.24

# Percentil 10 de Ecuador antes y después de calibrar
bt <- subset(leer("bayestfr_comparacion_tgf.csv"), anio %in% c(2030, 2035, 2050))
data.frame(anio = bt$anio, mediana = round(bt$bayes_p50, 2),
           p10 = round(bt$bayes_p10, 2),
           p10_calibrado = round(bt$bayes_p50 -
                                   factor_cal * (bt$bayes_p50 - bt$bayes_p10), 2))
#>   anio mediana  p10 p10_calibrado
#> 1 2030    1.35 1.13          1.08
#> 2 2035    1.33 1.03          0.96
#> 3 2050    1.29 0.93          0.84
```

**Lectura.** Cayó por debajo el 13,5 % y no el 10 %: el modelo se quedó
corto hacia abajo. Al alejar el percentil 10 de la mediana en un 24 % se
obtienen los valores de `"fecundidad_bayesiana_p10"`.

**Para practicar.** ¿Empeora el problema al proyectar más lejos? Calcula
el porcentaje bajo el percentil 10 según el horizonte.

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
round(100 * tapply(casos$observada < casos$p10, casos$horizonte, mean), 1)
#>    1    2    3    4
#> 11.5 10.6 15.4 18.3
```

A cuatro años es claramente mayor que a uno. El factor se estimó con
horizontes de hasta cuatro años; más allá es una extrapolación.

</details>

#### Ejercicio 7. ¿Qué método predijo mejor la caída?

**Pregunta.** Con datos solo hasta 2019 o hasta 2022, ¿cuánto se
equivoca cada método en los años siguientes?

**Cómo se hace.** Se calcula el error absoluto medio,
$\frac1n\sum|\text{proyectada}-\text{observada}|$, y cuántos valores
cayeron dentro de los intervalos.

``` r
ev <- leer("bayestfr_validacion_evaluacion.csv")
metodos <- c(bayesTFR = "bayes_mediana", constante = "constante",
             central = "central", inec = "inec")
mae <- sapply(metodos, function(m) tapply(abs(ev[[m]] - ev$observada), ev$corte, mean))
round(mae, 2)
#>      bayesTFR constante central inec
#> 2019     0.32      0.42    0.06 0.13
#> 2022     0.15      0.21    0.09 0.17

# Años evaluados y cuántos cayeron en los intervalos del 80 y del 95 %
aggregate(cbind(anios = 1, en_80, en_95) ~ corte, data = ev, FUN = sum)
#>   corte anios en_80 en_95
#> 1  2019     4     0     2
#> 2  2022     3     1     3
```

**Lectura.** La regla central tuvo el menor error en ambos cortes, y
bayesTFR superó a la TGF constante. Son solo 7 comparaciones de un país,
y el piso y la semivida de la regla central se eligieron conociendo
2025: es un indicio a su favor, no una prueba.

**Para practicar.** ¿bayesTFR se equivocó siempre en el mismo sentido?
Calcula el error con signo.

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
data.frame(corte = ev$corte, anio = ev$anio,
           error = round(ev$bayes_mediana - ev$observada, 2))
#>   corte anio error
#> 1  2019 2022  0.18
#> 2  2019 2023  0.25
#> 3  2019 2024  0.40
#> 4  2019 2025  0.45
#> 5  2022 2023  0.04
#> 6  2022 2024  0.18
#> 7  2022 2025  0.22
```

Todos los errores son positivos y crecen con el horizonte: es un sesgo,
no ruido. Por eso su mediana se considera una referencia alta.

</details>

#### Ejercicio 8. ¿Cuánto se desvía la mortalidad de 65 y más años?

**Pregunta.** ¿Mueren tantas personas mayores como supone la proyección?

**Cómo se hace.** Las personas de 65 y más años en $t$ que no están
entre las de 66 y más en $t+1$ son las defunciones que supone la
proyección (la migración es pequeña a esas edades). Se comparan con las
registradas, multiplicadas por una constante calibrada en 2015–2019.

``` r
mort <- subset(leer("mortalidad_cohortes.csv"), edad_desde == 65 & anio >= 2015)
data.frame(periodo = mort$periodo, proyeccion = mort$d_inec,
           registradas = round(mort$d_reg_aj), dif_pct = round(mort$dif_pct, 1),
           covid = mort$covid)
#>     periodo proyeccion registradas dif_pct covid
#> 1 2015-2016      39675       40023     0.9 FALSE
#> 2 2016-2017      40904       41860     2.3 FALSE
#> 3 2017-2018      39146       43313    10.6 FALSE
#> 4 2018-2019      41078       44618     8.6 FALSE
#> 5 2019-2020      69016       60005   -13.1  TRUE
#> 6 2020-2021      84360       69615   -17.5  TRUE
#> 7 2021-2022      67067       59937   -10.6  TRUE
#> 8 2022-2023      57429       52912    -7.9 FALSE
#> 9 2023-2024      56224       51570    -8.3 FALSE

# Desvío medio de los dos periodos posteriores a la pandemia
desvio <- -mean(mort$dif_pct[mort$anio >= 2022])
round(c(desvio_pct = desvio, paquete_pct = 100 * pob_mortalidad()$desvio_inicial), 2)
#>  desvio_pct paquete_pct
#>        8.07        8.07

# Desvío que queda cada año: se reduce a la mitad cada 5 años
anio <- c(2022, 2027, 2035, 2050)
setNames(round(desvio * 2^(-(anio - 2022) / 5), 1), anio)
#> 2022 2027 2035 2050
#>  8.1  4.0  1.3  0.2
```

**Lectura.** Las defunciones registradas en 2022–2024 son un 8,07 %
menos que las de la proyección. En 2017–2019 el desvío era del signo
contrario y de tamaño parecido, así que dos periodos no bastan para
suponerlo permanente: por eso el escenario lo desvanece.

**Para practicar.** Expresa el mismo desvío al revés: ¿cuántas
defunciones más supone la proyección que las registradas?

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
post <- mort[mort$anio >= 2022, ]
round(100 * (mean(post$d_inec / post$d_reg_aj) - 1), 1)
#> [1] 8.8
```

Cambia la base del porcentaje, de ahí que no sea 8,07 %. Al reportarlo
hay que indicar siempre el denominador.

</details>

#### Ejercicio 9. ¿Cambia una cobertura de vacunación?

**Pregunta.** Un programa registra 190 000 niños menores de 1 año
vacunados en 2026 (**cifra ficticia**). ¿Qué cobertura tiene y con
cuánta incertidumbre?

**Cómo se hace.** El mismo numerador se divide para el denominador de
cada escenario.

``` r
dosis <- 190000
esc <- c("oficial", "fecundidad_constante", "fecundidad_central", "fecundidad_baja",
         "fecundidad_bayesiana_p90", "fecundidad_bayesiana",
         "fecundidad_bayesiana_p10")
denominador <- sapply(esc, ninos)
data.frame(escenario = esc, menores_1 = unname(denominador),
           cobertura_pct = round(100 * dosis / unname(denominador), 1))
#>                  escenario menores_1 cobertura_pct
#> 1                  oficial    257108          73.9
#> 2     fecundidad_constante    221207          85.9
#> 3       fecundidad_central    219034          86.7
#> 4          fecundidad_baja    216998          87.6
#> 5 fecundidad_bayesiana_p90    224597          84.6
#> 6     fecundidad_bayesiana    219036          86.7
#> 7 fecundidad_bayesiana_p10    212320          89.5
```

**Lectura.** Con el denominador oficial la cobertura queda por debajo
del 75 %; con los escenarios ajustados está entre el 85 % y el 90 %. La
mayor parte de la diferencia viene de corregir los nacimientos ya
registrados; la variante elegida pesa mucho menos, porque en 2026 todas
parten del mismo punto. Conviene reportar la cobertura oficial y la del
escenario central.

**Para practicar.** ¿Cuántos niños faltan por vacunar para llegar al 95
% según la proyección oficial y según el escenario central?

<details>

<summary>

<b>Ver la respuesta</b>
</summary>

``` r
round(0.95 * denominador[c("oficial", "fecundidad_central")] - dosis)
#>            oficial fecundidad_central
#>              54253              18082
```

La brecha operativa es muy distinta: con el denominador oficial se
buscarían niños que, según los registros, no nacieron.

</details>

### Validación y reproducibilidad

Todo el proceso se reproduce con los scripts de
[`validacion/estadisticas-vitales/`](https://github.com/f-slg/pobecu/tree/main/validacion/estadisticas-vitales),
que se ejecutan desde la raíz del repositorio y descargan los datos del
INEC:

| Script | Qué hace |
|----|----|
| `01_registros_vs_proyeccion.R` | Compara los nacimientos y las defunciones registrados con los de la proyección oficial, nacional y por provincia. |
| `02_escenario_nacimientos.R` | Primer escenario exploratorio (brecha de nacimientos constante); no se usa en el paquete. |
| `03_fecundidad.R` | Tasas de fecundidad por edad de la madre, TGF registrada e implícita en la proyección, las tres variantes y los factores por cohorte de todos los niveles. |
| `04_mortalidad.R` | Verifica la mortalidad: seguimiento de cohortes de 65 y más años, tasas por edad y esperanza de vida de registro. |
| `05_bayestfr_simulacion.R` | Simulación de bayesTFR. Con la configuración de la ONU (62 000 iteraciones, 8 cadenas) tarda unas 10 horas con 8 núcleos; con 10 000, entre una y dos. |
| `06_bayestfr_comparacion.R` | Compara las trayectorias de bayesTFR con las variantes, la proyección oficial y WPP 2024. |
| `07_bayestfr_validacion.R` | Validación fuera de muestra: vuelve a estimar bayesTFR con los datos truncados en 2019 y en 2022 (unas dos horas por corte). |
| `08_bayestfr_figuras.R` | Figuras de bayesTFR de esta sección: abanico, validación y convergencia. |
| `data-raw/10_escenarios_fecundidad.R` | Ejecuta 01 y 03 y guarda en `R/sysdata.rda` los factores que usa el paquete. |

Las pruebas automáticas del paquete (`tests/testthat/test-escenarios.R`)
comprueban en cada cambio que el escenario `"oficial"` no altera nada,
que los años hasta 2022 y las cohortes anteriores a 2023 quedan
intactos, que los totales coinciden con la validación que generó los
factores, que provincias, cantones y parroquias suman al nivel superior
(también por sexo) y que una unidad sin factores produce un error en
lugar de cifras mezcladas.

### Hoja de ruta hacia pobecu 0.5.0

El [issue \#21](https://github.com/f-slg/pobecu/issues/21) reúne los
pasos para convertir el contraste con bayesTFR en un escenario del
paquete:

1.  ~~**Convergencia estándar**~~ (hecho): cadenas de 62 000
    iteraciones, como la ONU; ningún parámetro supera 1,1 en el
    diagnóstico de Gelman-Rubin.
2.  ~~**Validación fuera de muestra**~~ (hecho): con datos hasta 2019 y
    hasta 2022, bayesTFR subestimó la caída de 2022–2025.
3.  ~~**Sensibilidad**~~ (hecho): al empalme, al tratamiento de
    2020–2021, a la cifra provisional de 2025 y a la inscripción tardía.
    La mediana de 2030 y 2050 se mueve 0,03 hijos por mujer o menos;
    quitar 2025 es lo que más pesa. Una segunda corrida completa de
    62 000 iteraciones reprodujo la primera (diferencias de 0,015 o
    menos).
4.  ~~**Provincias**~~ (hecho): TGF registrada por provincia y
    proyección con `tfr.predict.subnat()` de bayesTFR. El escenario
    central cae dentro del intervalo del 80 % en las 24 provincias
    (menores de 5 años, 2030 y 2035), así que el diferencial fijo de
    2024–2025 se mantiene; bayesTFR aporta los intervalos.
5.  ~~**Escenario `"fecundidad_bayesiana"`**~~ (hecho, versión de
    desarrollo): trayectorias basadas en la mediana y los percentiles 10
    y 90 de la TGF. La población de cada trayectoria se puede sumar
    entre territorios. ~~Calibración~~ (hecho): el límite inferior se
    ensancha con el factor 1,24 estimado en 112 países con TGF baja.
6.  ~~**Parroquias**~~ (diagnóstico hecho): en 2025 las cabeceras
    registran un 6 % más de nacimientos de los que estima pobecu y las
    parroquias rurales un 13 % menos. La brecha ya existía en 2023, así
    que se atribuye sobre todo a la residencia declarada por la madre.
    Por eso las parroquias conservan el factor de su cantón (ver
    `12_parroquias_nacimientos.R`).
7.  ~~**Artículo en el sitio web**~~ (hecho), en español y en inglés,
    con el método, la validación y las referencias.
8.  **Actualización anual** con cada publicación de estadísticas vitales
    del INEC y **validación prospectiva** con los nacimientos de 2026.

Estos cambios se publicarán primero en GitHub, como versión de
desarrollo; la siguiente versión en CRAN no se enviará antes de junio de
2027.

### Cómo citar y fuentes

**Declaración sugerida:** “Como análisis de sensibilidad se usaron los
escenarios de fecundidad de pobecu, que corrigen las cohortes nacidas
desde 2023 con los nacimientos registrados por el INEC (TGF registrada
de 1,41 en 2025, convergente a 1,20 en el escenario central) y mantienen
la mortalidad y la migración de la proyección oficial del INEC (Revisión
2024). No son cifras oficiales.”

Fuentes:

- [INEC: Estadísticas de Nacidos Vivos y Defunciones Fetales,
  2025](https://www.ecuadorencifras.gob.ec/nacidos-vivos-y-defunciones-fetales/).
- [INEC: Estadísticas de Defunciones Generales,
  2024](https://www.ecuadorencifras.gob.ec/defunciones-generales/).
- [INEC: Estimaciones y Proyecciones de Población, Revisión
  2024](https://www.ecuadorencifras.gob.ec/proyecciones-poblacionales/).
- [Naciones Unidas, División de Población: World Population Prospects
  2024](https://population.un.org/wpp/).

Referencias del contraste con bayesTFR:

- Alkema, L., Raftery, A. E., Gerland, P., Clark, S. J., Pelletier, F.,
  Buettner, T. y Heilig, G. K. (2011). Probabilistic projections of the
  total fertility rate for all countries. *Demography*, 48(3), 815–839.
  <https://doi.org/10.1007/s13524-011-0040-5>
- Raftery, A. E., Alkema, L. y Gerland, P. (2014). Bayesian population
  projections for the United Nations. *Statistical Science*, 29(1),
  58–68. <https://doi.org/10.1214/13-STS419>
- Liu, P. y Raftery, A. E. (2020). Accounting for uncertainty about past
  values in probabilistic projections of the total fertility rate for
  most countries. *The Annals of Applied Statistics*, 14(2), 685–705.
  <https://doi.org/10.1214/19-AOAS1294>
- Ševčíková, H., Alkema, L. y Raftery, A. E. (2011). bayesTFR: An R
  package for probabilistic projections of the total fertility rate.
  *Journal of Statistical Software*, 43(1), 1–29.
  <https://doi.org/10.18637/jss.v043.i01>
- Ševčíková, H., Raftery, A. E. y Gerland, P. (2018). Probabilistic
  projection of subnational total fertility rates. *Demographic
  Research*, 38(60), 1843–1884.
  <https://doi.org/10.4054/DemRes.2018.38.60>

## 15. Scripts listos para usar

La versión de GitHub instala seis scripts comentados que resuelven
tareas frecuentes de salud pública. Cada uno funciona sin cambios con
datos de ejemplo; basta con cambiar las variables del inicio y
reemplazar los datos ficticios por los propios.

``` r
# Dónde están
dir(system.file("scripts", package = "pobecu"))

# Copiar uno a la carpeta de trabajo y abrirlo (no edites la copia instalada)
file.copy(system.file("scripts", "02_tasas_parroquiales.R", package = "pobecu"), ".")
file.edit("02_tasas_parroquiales.R")

# O copiarlos todos
file.copy(dir(system.file("scripts", package = "pobecu"), full.names = TRUE), ".")
```

| Script | Para qué sirve | Entradas | Salidas |
|----|----|----|----|
| `01_coberturas_vacunacion.R` | Cobertura de vacunación en menores de 1 año por provincia, con el denominador oficial y con el escenario central | Dosis aplicadas por provincia | CSV con ambas coberturas, aviso de coberturas mayores al 100 % y gráfico de pesas |
| `02_tasas_parroquiales.R` | Agrupa los casos por código homologado y año, calcula intervalos de Poisson y comprueba la cobertura antes de usar el denominador cantonal | CSV de casos con código parroquial de 6 dígitos (acepta códigos urbanos y del CONALI) | CSV de tasas y resumen cantonal |
| `03_escenarios_territorio.R` | Escenarios de una provincia o cantón, con una banda aproximada para población total y menores de 5 años | Nombre del territorio y años | Tabla, gráfico y PNG |
| `04_exportar_poblacion.R` | Exporta los cuatro niveles territoriales por sexo y grupos de edad, con procedencia por fila y control de coherencia parroquia–cantón | Años, escenario y mortalidad | CSV en UTF-8 legible en Excel y, si está `writexl`, un .xlsx; listos para Power BI, Looker Studio o QGIS |
| `05_menores_un_anio.R` | Menores de 1 año: proyección oficial frente a los escenarios, con una banda aproximada, los nacimientos registrados y la diferencia por provincia o cantón | País o provincia, años (2020–2030) y años de corte | CSV de la serie y del detalle territorial, y dos gráficos PNG |
| `06_tasa_ajustada_edad.R` | Ajuste directo por edad en Cuenca y Loja | Casos ficticios por grupo quinquenal y población estándar de Ecuador en 2025 | Tabla con tasas crudas y ajustadas por 100.000 |

En el ejemplo ficticio de Azuay, la cobertura pasa del 63 % al 91 % con
el mismo numerador. El escenario central estima un 31 % menos de menores
de un año en 2025. La comparación mide la sensibilidad al denominador
elegido. La cobertura real requiere verificar tanto los registros como
la población objetivo.

### Ejemplos de los scripts

Lo que produce cada script con su configuración de inicio. Toca **Ver el
script** para desplegar el código completo, listo para copiar. Las
figuras y las salidas se regeneran con `data-raw/12_ejemplos_scripts.R`.

#### Menores de 1 año: proyección oficial frente a los escenarios (`05_menores_un_anio.R`)

La proyección oficial frente a los escenarios de pobecu, con una banda
aproximada de población y los nacimientos registrados como puntos. Para
una provincia, cambia `territorio <- "Azuay"` y el detalle pasa a ser
por cantón.

<figure>
<img src="man/figures/README-script-05-serie.png"
alt="Serie nacional de menores de un año con proyección oficial, escenarios de pobecu y nacimientos registrados." />
<figcaption aria-hidden="true">Serie nacional de menores de un año con
proyección oficial, escenarios de pobecu y nacimientos
registrados.</figcaption>
</figure>

<figure>
<img src="man/figures/README-script-05-por_provincia.png"
alt="Diferencia porcentual entre el escenario central y la proyección oficial de menores de un año, por provincia." />
<figcaption aria-hidden="true">Diferencia porcentual entre el escenario
central y la proyección oficial de menores de un año, por
provincia.</figcaption>
</figure>


    Menores de 1 año, Ecuador (población al 30 de junio)
     anio oficial fecundidad_constante fecundidad_central fecundidad_baja fecundidad_bayesiana    p10    p90
     2020  288175               288175             288175          288175               288175 288175 288175
     2021  279868               279868             279868          279868               279868 279868 279868
     2022  272315               272315             272315          272315               272315 272315 272315
     2023  266407               261147             261147          261147               261147 261147 261147
     2024  262185               240968             240968          240968               240968 240968 240968
     2025  259171               224662             224662          224662               224662 224662 224662
     2026  257108               221207             219034          216998               219036 212320 224597
     2027  255786               221994             215760          209917               216633 198387 230701
     2028  255023               222771             212973          203789               215639 188823 234757
     2029  254658               223528             210602          198487               214922 181177 237964
     2030  254555               224230             208561          193874               214217 174852 241008

    Población de 0 años / nacimientos registrados del año:
     anio nacimientos oficial cociente_oficial fecundidad_central cociente_central
     2020      268120  288175            1.075             288175            1.075
     2021      252726  279868            1.107             279868            1.107
     2022      251475  272315            1.083             272315            1.083
     2023      240077  266407            1.110             261147            1.088
     2024      216360  262185            1.212             240968            1.114
     2025      208985  259171            1.240             224662            1.075

    # ... (52 líneas más)

<details>

<summary>

<b>Ver el script</b> <code>05_menores_un_anio.R</code>
</summary>

``` r
# ==============================================================================
# pobecu · Menores de 1 año: proyección oficial del INEC frente a pobecu
# ==============================================================================
# Revisa la población de 0 años (menores de 1 año) en un rango de años:
#   1. Serie por escenario: proyección oficial del INEC y escenarios de pobecu
#      ajustados por la fecundidad registrada, con una banda de población
#      aproximada derivada de los percentiles de fecundidad de bayesTFR.
#   2. Diferencia de cada escenario con la proyección oficial (personas y %).
#   3. En el país: nacimientos registrados por el INEC y cociente entre la
#      población de 0 años al 30 de junio y los nacimientos del año (cuánto se
#      aparta la proyección de los registros).
#   4. En el país o en una provincia: diferencia por provincia o por cantón en
#      dos años de corte.
# Guarda las tablas (CSV) y los gráficos (PNG) en la carpeta `salida`.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "05_menores_un_anio.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

# Configuración ----------------------------------------------------------------
territorio <- NULL               # NULL = país; o una provincia ("Azuay", "01")
nivel      <- "provincia"        # nivel de `territorio`: "provincia" o "canton"
anios      <- 2020:2030
cortes     <- c(2025, 2030)      # años de la comparación por provincia o cantón
escenarios <- c("oficial", "fecundidad_constante", "fecundidad_central",
                "fecundidad_baja", "fecundidad_bayesiana")
banda      <- c("fecundidad_bayesiana_p10", "fecundidad_bayesiana_p90")
mortalidad <- "oficial"          # "registrada" no cambia a los menores de 1 año
salida     <- "menores_1_anio"

# Nacimientos registrados (Estadísticas de Nacidos Vivos del INEC, serie 1.1.1:
# nacidos en el año e inscritos hasta la última fecha publicada; 2025 es
# provisional). Actualizar cuando el INEC publique un año nuevo.
nacimientos <- c(`2019` = 287092, `2020` = 268120, `2021` = 252726, `2022` = 251475,
                 `2023` = 240077, `2024` = 216360, `2025` = 208985)

dir.create(salida, showWarnings = FALSE)
nombre <- if (is.null(territorio)) "Ecuador" else as.character(territorio)
archivo <- function(x, ext) file.path(salida, paste0(x, "_", gsub("[^A-Za-z0-9]", "_", nombre), ".", ext))

# Población de 0 años de un escenario
menores_1 <- function(esc, anio = anios, nivel_c = NULL, filtro = territorio) {
  niv <- if (!is.null(nivel_c)) nivel_c else if (is.null(filtro)) "nacional" else nivel
  args <- list(nivel = niv, anio = anio, edad = c(0, 1), escenario = esc, mortalidad = mortalidad)
  if (!is.null(filtro)) args[[if (niv == "canton" && nivel == "provincia") "provincia" else nivel]] <- filtro
  d <- suppressMessages(do.call(poblacion, args))
  d <- d[d$edad == "0", ]
  d$escenario <- esc
  d
}

# 1. Serie por escenario ---------------------------------------------------------
serie <- do.call(rbind, lapply(escenarios, function(e) {
  d <- menores_1(e)
  d <- stats::aggregate(poblacion ~ anio + escenario, data = d, FUN = sum)
  d
}))
lim <- lapply(banda, function(e) stats::aggregate(poblacion ~ anio, data = menores_1(e), FUN = sum))
intervalo <- data.frame(anio = lim[[1]]$anio, p10 = lim[[1]]$poblacion, p90 = lim[[2]]$poblacion)

# 2. Diferencia con la proyección oficial -----------------------------------------
ref <- serie[serie$escenario == "oficial", ]
k <- match(serie$anio, ref$anio)
serie$dif_oficial     <- round(serie$poblacion - ref$poblacion[k])
serie$dif_oficial_pct <- round(100 * (serie$poblacion / ref$poblacion[k] - 1), 1)
serie$poblacion       <- round(serie$poblacion)

ancho <- reshape(serie[, c("anio", "escenario", "poblacion")], idvar = "anio",
                 timevar = "escenario", direction = "wide")
names(ancho) <- sub("^poblacion\\.", "", names(ancho))
ancho <- merge(ancho, transform(intervalo, p10 = round(p10), p90 = round(p90)), by = "anio", all.x = TRUE)
cat("\nMenores de 1 año,", nombre, "(población al 30 de junio)\n")
print(ancho, row.names = FALSE)

# 3. Nacimientos registrados (solo el país) ----------------------------------------
if (is.null(territorio)) {
  nac <- data.frame(anio = as.integer(names(nacimientos)), nacimientos = unname(nacimientos))
  ancho <- merge(ancho, nac, by = "anio", all.x = TRUE)
  # Población de 0 años al 30 de junio frente a los nacimientos del año: en un
  # año estable es cercano a 1 (nacidos de julio del año anterior a junio,
  # menos las defunciones). Si la proyección se aleja de los registros, el
  # cociente oficial crece y el de los escenarios se mantiene.
  ancho$cociente_oficial <- round(ancho$oficial / ancho$nacimientos, 3)
  ancho$cociente_central <- round(ancho$fecundidad_central / ancho$nacimientos, 3)
  cat("\nPoblación de 0 años / nacimientos registrados del año:\n")
  print(ancho[!is.na(ancho$nacimientos), c("anio", "nacimientos", "oficial", "cociente_oficial",
                                            "fecundidad_central", "cociente_central")],
        row.names = FALSE)
}
utils::write.csv(ancho, archivo("serie", "csv"), row.names = FALSE)

# 4. Por provincia o por cantón ----------------------------------------------------
nivel_det <- if (is.null(territorio)) "provincia" else "canton"
det <- do.call(rbind, lapply(c("oficial", "fecundidad_central"), function(e) {
  menores_1(e, anio = cortes, nivel_c = nivel_det,
            filtro = if (is.null(territorio)) NULL else territorio)
}))
nom <- if (nivel_det == "provincia") "provincia" else "canton"
det <- reshape(det[, c(nom, "anio", "escenario", "poblacion")], idvar = c(nom, "anio"),
               timevar = "escenario", direction = "wide")
names(det) <- sub("^poblacion\\.", "", names(det))
det$dif <- round(det$fecundidad_central - det$oficial)
det$dif_pct <- round(100 * (det$fecundidad_central / det$oficial - 1), 1)
det$oficial <- round(det$oficial); det$fecundidad_central <- round(det$fecundidad_central)
det <- det[order(det$anio, det$dif_pct), ]
cat("\nMenores de 1 año por ", nom, ": escenario central frente a la proyección oficial\n", sep = "")
print(det, row.names = FALSE)
utils::write.csv(det, archivo(paste0("por_", nom), "csv"), row.names = FALSE)

# Gráficos ------------------------------------------------------------------------
if (requireNamespace("ggplot2", quietly = TRUE)) {
  library(ggplot2)
  etiquetas <- c(oficial = "Oficial INEC", fecundidad_constante = "Fecundidad constante",
                 fecundidad_central = "Fecundidad central", fecundidad_baja = "Fecundidad baja",
                 fecundidad_bayesiana = "Bayesiana (mediana)")
  serie$escenario <- factor(serie$escenario, levels = escenarios, labels = etiquetas[escenarios])
  g <- ggplot(serie, aes(anio, poblacion / 1000)) +
    geom_ribbon(data = intervalo, aes(anio, ymin = p10 / 1000, ymax = p90 / 1000),
                inherit.aes = FALSE, fill = "#A8CBF2", alpha = 0.6) +
    geom_vline(xintercept = 2022.5, linetype = "dashed", color = "grey60") +
    geom_line(aes(color = escenario, linetype = escenario), linewidth = 1) +
    scale_color_manual(values = c("#153F57", "#5B8C5A", "#BA6518", "#8E2C2C", "#1C64B8")) +
    scale_linetype_manual(values = c("solid", "longdash", "solid", "longdash", "dotted")) +
    scale_x_continuous(breaks = anios) +
    labs(title = paste0(nombre, ": menores de 1 año"),
         subtitle = "Población de 0 años al 30 de junio",
         x = NULL, y = "Miles", color = NULL, linetype = NULL,
         caption = "Banda aproximada a partir de la fecundidad p10–p90 de bayesTFR.\nFuente: INEC, Revisión 2024 y Nacidos Vivos. Escenarios de pobecu.") +
    theme_minimal(base_size = 12) + theme(legend.position = "bottom")
  if (is.null(territorio)) {
    g <- g + geom_point(data = nac[nac$anio %in% anios, ], aes(anio, nacimientos / 1000),
                        inherit.aes = FALSE, shape = 21, fill = "white", size = 2.5) +
      labs(subtitle = "Población de 0 años al 30 de junio. Puntos: nacimientos registrados")
  }
  ggsave(archivo("serie", "png"), g, width = 10, height = 6, dpi = 150, bg = "white")

  d2 <- det[det$anio == max(cortes), ]
  d2[[nom]] <- factor(d2[[nom]], levels = d2[[nom]][order(d2$dif_pct)])
  g2 <- ggplot(d2, aes(dif_pct, .data[[nom]])) +
    geom_col(fill = "#BA6518", width = 0.7) +
    geom_text(aes(label = format(dif_pct, decimal.mark = ",")), hjust = 1.15, size = 3, color = "grey20") +
    scale_x_continuous(expand = expansion(mult = c(0.12, 0.02))) +
    labs(title = paste0("Menores de 1 año en ", max(cortes), ": escenario central frente a la proyección oficial"),
         subtitle = nombre, x = "Diferencia (%)", y = NULL) +
    theme_minimal(base_size = 11)
  ggsave(archivo(paste0("por_", nom), "png"), g2, width = 9, height = max(4, 0.28 * nrow(d2) + 1.5),
         dpi = 150, bg = "white")
}
cat("\nArchivos en", normalizePath(salida), "\n")
```

</details>

#### Coberturas de vacunación con dos denominadores (`01_coberturas_vacunacion.R`)

El mismo numerador dividido por la población oficial y por la del
escenario central (los vacunados son de ejemplo).

<figure>
<img src="man/figures/README-script-01.png"
alt="Coberturas de vacunación de ejemplo con el mismo numerador y dos denominadores, oficial y central." />
<figcaption aria-hidden="true">Coberturas de vacunación de ejemplo con
el mismo numerador y dos denominadores, oficial y central.</figcaption>
</figure>

     dpa_provin provincia anio vacunados pob_oficial pob_central cobertura_oficial cobertura_central diferencia_pp
             01     Azuay 2025      7900       12589        8672              62.8              91.1          28.3
             09    Guayas 2025     54000       70249       61720              76.9              87.5          10.6
             11      Loja 2025      4900        7316        5597              67.0              87.5          20.5
             17 Pichincha 2025     26800       35773       29653              74.9              90.4          15.5

<details>

<summary>

<b>Ver el script</b> <code>01_coberturas_vacunacion.R</code>
</summary>

``` r
# ==============================================================================
# pobecu · Coberturas de vacunación con denominador oficial y escenario central
# ==============================================================================
# Calcula la cobertura en menores de 1 año por provincia con dos denominadores:
#   - "oficial": proyección del INEC (Revisión 2024), el valor por defecto.
#   - "fecundidad_central": escenario de pobecu ajustado por los nacimientos
#     registrados (análisis de sensibilidad; no es una cifra oficial).
# Reemplaza la tabla `vacunados` por tus datos: una fila por provincia con el
# código DPA de 2 dígitos y el número de vacunados del año.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "01_coberturas_vacunacion.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

anio_analisis <- 2025
edad_objetivo <- "0"              # menores de 1 año (edad simple 0)
archivo_salida <- "coberturas_provincia.csv"

# ---- 1. Numeradores (FICTICIOS: reemplázalos por los registros reales) -------
vacunados <- data.frame(
  dpa_provin = c("01", "09", "11", "17"),
  anio       = anio_analisis,
  edad       = edad_objetivo,
  vacunados  = c(7900, 54000, 4900, 26800)
)

# ---- 2. Denominadores con ambos escenarios -----------------------------------
oficial <- pob_unir(vacunados, nivel = "provincia", edad = "simple")
central <- pob_unir(vacunados, nivel = "provincia", edad = "simple",
                    escenario = "fecundidad_central")

coberturas <- data.frame(
  dpa_provin         = oficial$dpa_provin,
  anio               = oficial$anio,
  vacunados          = oficial$vacunados,
  pob_oficial        = oficial$poblacion,
  pob_central        = central$poblacion,
  cobertura_oficial  = round(100 * oficial$vacunados / oficial$poblacion, 1),
  cobertura_central  = round(100 * central$vacunados / central$poblacion, 1)
)
coberturas$diferencia_pp <- coberturas$cobertura_central - coberturas$cobertura_oficial

# Nombres de provincia para el informe
prov <- poblacion("provincia", anio = anio_analisis)
coberturas$provincia <- prov$provincia[match(coberturas$dpa_provin, prov$dpa_provin)]
coberturas <- coberturas[, c("dpa_provin", "provincia", setdiff(names(coberturas), c("dpa_provin", "provincia")))]
print(coberturas, row.names = FALSE)

# Si con el escenario central la cobertura supera el 100 %, los nacimientos
# registrados no alcanzan para explicar el numerador: revisa residencia,
# duplicados e inscripción tardía antes de concluir.
# Coberturas > 100 % indican revisar numeradores (residencia, duplicados) o el
# denominador; no se recortan automáticamente.
if (any(coberturas$cobertura_oficial > 100 | coberturas$cobertura_central > 100)) {
  warning("Hay coberturas mayores que 100 %: revisa numeradores y población objetivo.")
}

utils::write.csv(coberturas, archivo_salida, row.names = FALSE)
message("Guardado: ", normalizePath(archivo_salida))

# ---- 3. Gráfico (opcional, requiere ggplot2) -----------------------------------
if (requireNamespace("ggplot2", quietly = TRUE)) {
  library(ggplot2)
  largo <- rbind(
    data.frame(provincia = coberturas$provincia, denominador = "Oficial INEC",
               cobertura = coberturas$cobertura_oficial),
    data.frame(provincia = coberturas$provincia, denominador = "pobecu: fecundidad central",
               cobertura = coberturas$cobertura_central)
  )
  g <- ggplot(largo, aes(cobertura, reorder(provincia, cobertura))) +
    geom_line(aes(group = provincia), color = "grey70", linewidth = 1.2) +
    geom_point(aes(color = denominador), size = 3.5) +
    geom_vline(xintercept = 100, linetype = "dashed", color = "grey50") +
    scale_color_manual(values = c("Oficial INEC" = "#153F57", "pobecu: fecundidad central" = "#BA6518")) +
    labs(title = sprintf("Cobertura en menores de 1 año, %d", anio_analisis),
         subtitle = "Mismo numerador con dos denominadores",
         x = "Cobertura (%)", y = NULL, color = NULL,
         caption = "Numeradores de ejemplo. Escenario central: estimación pobecu, no oficial.") +
    theme_minimal(base_size = 12) + theme(legend.position = "top")
  print(g)
}
```

</details>

#### Escenarios de una provincia o cantón (`03_escenarios_territorio.R`)

Población total y menores de 5 años de Azuay en todos los escenarios,
con una banda aproximada derivada de los percentiles de fecundidad.

<figure>
<img src="man/figures/README-script-03.png"
alt="Trayectorias de población total y de menores de cinco años para Azuay según los escenarios de pobecu." />
<figcaption aria-hidden="true">Trayectorias de población total y de
menores de cinco años para Azuay según los escenarios de
pobecu.</figcaption>
</figure>

                 grupo anio oficial fecundidad_constante fecundidad_central fecundidad_baja fecundidad_bayesiana
       Población total 2025  834958               826312             826312          826312               826312
       Población total 2030  858961               831558             829789          828131               830299
       Población total 2035  883986               839085             833311          827898               835522
     Menores de 5 años 2025   64724                56078              56078           56078                56078
     Menores de 5 años 2030   60963                42138              40370           38712                40880
     Menores de 5 años 2035   59330                41667              37650           33885                39354

<details>

<summary>

<b>Ver el script</b> <code>03_escenarios_territorio.R</code>
</summary>

``` r
# ==============================================================================
# pobecu · Comparar los escenarios de fecundidad en un territorio
# ==============================================================================
# Para una provincia o un cantón, compara la proyección oficial del INEC con los
# escenarios de pobecu en la población total y en los menores de 5 años,
# con una banda de población aproximada derivada de los percentiles de
# fecundidad de bayesTFR. Guarda la tabla y el gráfico.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "03_escenarios_territorio.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

nivel     <- "provincia"         # "provincia" o "canton"
territorio <- "Azuay"            # nombre o código DPA
anios     <- 2022:2035
escenarios <- c("oficial", "fecundidad_constante", "fecundidad_central", "fecundidad_baja",
                "fecundidad_bayesiana")
banda     <- c("fecundidad_bayesiana_p10", "fecundidad_bayesiana_p90")   # percentiles de fecundidad
prefijo   <- "escenarios"

consulta <- function(esc, edad = NULL) {
  args <- list(nivel = nivel, anio = anios, edad = edad, escenario = esc)
  args[[nivel]] <- territorio
  d <- do.call(poblacion, args)
  if (!is.null(edad)) d <- d[d$edad == "0-4", ]
  data.frame(anio = d$anio, escenario = esc, poblacion = d$poblacion)
}

total   <- do.call(rbind, lapply(escenarios, consulta))
menores <- do.call(rbind, lapply(escenarios, consulta, edad = c(0, 5)))
total$grupo <- "Población total"; menores$grupo <- "Menores de 5 años"
tabla <- rbind(total, menores)

# Población de las trayectorias de fecundidad p10 y p90
lim <- lapply(banda, function(e) {
  rbind(transform(consulta(e), grupo = "Población total"),
        transform(consulta(e, edad = c(0, 5)), grupo = "Menores de 5 años"))
})
intervalo <- data.frame(grupo = lim[[1]]$grupo, anio = lim[[1]]$anio,
                        p10 = lim[[1]]$poblacion, p90 = lim[[2]]$poblacion)

# Diferencia con la proyección oficial
ref <- tabla[tabla$escenario == "oficial", ]
k <- match(paste(tabla$grupo, tabla$anio), paste(ref$grupo, ref$anio))
tabla$dif_oficial     <- tabla$poblacion - ref$poblacion[k]
tabla$dif_oficial_pct <- round(100 * (tabla$poblacion / ref$poblacion[k] - 1), 1)

ancho <- reshape(tabla[tabla$anio %in% c(2025, 2030, 2035), c("grupo", "anio", "escenario", "poblacion")],
                 idvar = c("grupo", "anio"), timevar = "escenario", direction = "wide")
names(ancho) <- sub("^poblacion\\.", "", names(ancho))
print(ancho, row.names = FALSE)

tabla <- merge(tabla, intervalo, by = c("grupo", "anio"), all.x = TRUE)
tabla$p10[tabla$escenario != "fecundidad_bayesiana"] <- NA
tabla$p90[tabla$escenario != "fecundidad_bayesiana"] <- NA
utils::write.csv(tabla, paste0(prefijo, "_", gsub("[^A-Za-z0-9]", "_", territorio), ".csv"), row.names = FALSE)

if (requireNamespace("ggplot2", quietly = TRUE)) {
  library(ggplot2)
  tabla$escenario <- factor(tabla$escenario, levels = escenarios,
                            labels = c("Oficial INEC", "Fecundidad constante", "Fecundidad central",
                                       "Fecundidad baja", "Bayesiana (mediana)"))
  g <- ggplot(tabla, aes(anio, poblacion, color = escenario, linetype = escenario)) +
    geom_ribbon(data = intervalo, aes(anio, ymin = p10, ymax = p90), inherit.aes = FALSE,
                fill = "#A8CBF2", alpha = 0.6) +
    geom_vline(xintercept = 2022.5, linetype = "dashed", color = "grey60") +
    geom_line(linewidth = 1) +
    facet_wrap(~ grupo, scales = "free_y") +
    scale_color_manual(values = c("#153F57", "#5B8C5A", "#BA6518", "#8E2C2C", "#1C64B8")) +
    scale_linetype_manual(values = c("solid", "longdash", "solid", "longdash", "dotted")) +
    scale_y_continuous(labels = function(x) format(x, big.mark = " ", scientific = FALSE)) +
    labs(title = paste(territorio, ": proyección oficial y escenarios de pobecu"),
         x = NULL, y = "Habitantes", color = NULL, linetype = NULL,
         caption = "Banda de población aproximada a partir de la fecundidad p10–p90 de bayesTFR.\nEscenarios de pobecu con los nacimientos registrados.") +
    theme_minimal(base_size = 12) + theme(legend.position = "bottom")
  print(g)
  ggsave(paste0(prefijo, "_", gsub("[^A-Za-z0-9]", "_", territorio), ".png"), g, width = 10, height = 5, dpi = 150, bg = "white")
}
```

</details>

#### Tasas por parroquia con intervalos de confianza (`02_tasas_parroquiales.R`)

Tasas por 100 000 habitantes de las parroquias de un cantón y la tasa
cantonal con la población oficial del cantón. Si faltan reportes, la
tasa cantonal queda en `NA`. El control verifica unidades censales.
Comprueba que los códigos de origen cubran la cabecera y no se solapen.

     dpa_parroq  parroquia  canton anio casos poblacion  tasa
         111053    El Limo Puyango 2025     6      2457 244.2
         111051      Ciano Puyango 2025     3      1327 226.1
         111050     Alamor Puyango 2025    14      9205 152.1
         111054 Mercadillo Puyango 2025     2      1344 148.8
         111052  El Arenal Puyango 2025     1      1213  82.4
         111055  Vicentino Puyango 2025     0      1013   0.0
     dpa_canton  canton anio casos reportadas esperadas poblacion tasa
           1110 Puyango 2025    26          6         6     16559  157

<details>

<summary>

<b>Ver el script</b> <code>02_tasas_parroquiales.R</code>
</summary>

``` r
# pobecu · Tasas parroquiales y cantonales por 100 000 habitantes
#
# El CSV debe tener un recuento anual de toda la población por código de
# origen. Escribe 0 para un reporte sin casos y NA para un dato desconocido.
# Usa unidades disjuntas y comprueba que los códigos urbanos cubran toda la
# cabecera. El control automático solo verifica las unidades del Censo 2022.
#
# Para abrir una copia editable en RStudio:
# file.copy(system.file("scripts", "02_tasas_parroquiales.R", package = "pobecu"), ".")

library(pobecu)

archivo_casos  <- NULL  # Sustituye NULL por la ruta a tu CSV.
por            <- 1e5
archivo_salida <- "tasas_parroquia.csv"

calcular_tasas_parroquiales <- function(casos, por = 1e5) {
  # 1. Verificar las claves antes de agregar para conservar los faltantes.
  claves <- c("dpa_parroq", "anio")
  if (!nrow(casos) || !all(c(claves, "casos") %in% names(casos))) {
    stop("Se requiere una tabla con dpa_parroq, anio y casos.")
  }
  if (any(c("sexo", "edad", "area") %in% names(casos))) {
    stop("Usa recuentos de toda la población, sin desagregar por sexo, edad o área.")
  }
  if (!is.numeric(casos$anio) || !all(casos$anio %in% 2010:2035)) {
    stop("Cada anio debe ser un entero de 2010 a 2035.")
  }
  # read.csv() puede interpretar una columna llena de NA como lógica.
  if (is.logical(casos$casos) && all(is.na(casos$casos))) casos$casos <- NA_real_
  n <- casos$casos
  if (!is.numeric(n) || any(is.nan(n)) ||
      any(!is.na(n) & (!is.finite(n) | n < 0 | n != trunc(n)))) {
    stop("Los casos deben ser recuentos enteros no negativos o NA.")
  }
  casos$dpa_parroq <- pobecu::formatear_codigo(casos$dpa_parroq, "parroquia")
  if (anyDuplicated(casos[claves])) stop("Revisa los códigos de origen repetidos por año.")

  # 2. Varios códigos de origen pueden corresponder a una sola cabecera.
  # Sumar los casos primero permite asignar su población una sola vez.
  casos$dpa_parroq <- homologar_parroquia(casos$dpa_parroq)
  if (any(!casos$dpa_parroq %in% dpa_pob$dpa_parroq)) {
    stop("Hay códigos sin unidad parroquial de referencia. Revisa los DPA.")
  }
  grupos <- aggregate(casos ~ dpa_parroq + anio, casos, sum, na.action = na.pass)
  tasas <- pob_tasa(grupos, "casos", nivel = "parroquia", por = por)
  i <- match(tasas$dpa_parroq, dpa_pob$dpa_parroq)
  tasas$parroquia  <- dpa_pob$parroquia[i]
  tasas$dpa_canton <- dpa_pob$dpa_canton[i]
  tasas$canton     <- dpa_pob$canton[i]

  # 3. Intervalos exactos de Poisson del 95 % con la población como referencia fija.
  # Para cero casos, el límite inferior es cero y el superior es positivo.
  base <- tasas$poblacion
  base[base == 0] <- NA_real_
  tasas$li95 <- stats::qchisq(0.025, 2 * tasas$casos) / (2 * base) * por
  tasas$ls95 <- stats::qchisq(0.975, 2 * (tasas$casos + 1)) / (2 * base) * por

  # 4. Contrastar los reportes con el catálogo completo para cada cantón y año.
  tasas$reportadas <- as.integer(!is.na(tasas$casos))
  canton <- aggregate(cbind(casos, reportadas) ~ dpa_canton + canton + anio,
                      tasas, sum, na.action = na.pass)
  tasas$reportadas <- NULL
  esperadas <- table(dpa_pob$dpa_canton)
  canton$esperadas <- as.integer(esperadas[canton$dpa_canton])
  incompleto <- canton$reportadas < canton$esperadas
  if (any(incompleto)) {
    canton$casos[incompleto] <- NA_real_
    warning("Cobertura incompleta. Los casos y la tasa cantonal quedan en NA donde faltan reportes.")
  }
  # El denominador es la población oficial del cantón completo en ese año.
  canton <- pob_tasa(canton, "casos", nivel = "canton", por = por)
  list(parroquia = tasas, canton = canton)
}

if (is.null(archivo_casos)) {
  # Casos ficticios de Puyango (Loja).
  casos <- data.frame(dpa_parroq = c("111050", "111051", "111052", "111053", "111054", "111055"),
                      anio = 2025, casos = c(14, 3, 1, 6, 2, 0))
} else {
  casos <- utils::read.csv(archivo_casos, colClasses = c(dpa_parroq = "character"),
                           na.strings = c("", "NA"))
}

resultado <- calcular_tasas_parroquiales(casos, por)
tasas <- resultado$parroquia
canton <- resultado$canton
# Redondear solo al presentar los resultados. El CSV conserva la precisión.
columnas <- c("dpa_parroq", "parroquia", "canton", "anio", "casos", "poblacion", "tasa")
print(transform(tasas[order(-tasas$tasa), columnas], tasa = round(tasa, 1)), row.names = FALSE)
print(transform(canton, tasa = round(tasa, 1)), row.names = FALSE)
utils::write.csv(tasas, archivo_salida, row.names = FALSE)
message("Tasas parroquiales guardadas en ", normalizePath(archivo_salida),
        "\nLas cifras parroquiales son estimaciones de pobecu.")
```

</details>

#### Ajuste directo por edad en dos cantones (`06_tasa_ajustada_edad.R`)

Con casos ficticios de Cuenca y Loja, el script multiplica cada tasa
específica por la proporción del mismo grupo en la población nacional de
2025. La suma de los aportes es la tasa ajustada por 100.000.

    Casos ficticios. Tasas por 100 000 habitantes. Estándar nacional de 2025.
     dpa_canton canton anio casos poblacion tasa_cruda tasa_ajustada
           0101 Cuenca 2025   535    624053      85.73         84.76
           1101   Loja 2025   252    258514      97.48         98.87

<details>

<summary>

<b>Ver el script</b> <code>06_tasa_ajustada_edad.R</code>
</summary>

``` r
# pobecu · Ajuste directo por edad para comparar dos cantones
#
# Los casos de Cuenca y Loja son ficticios. La población estándar elegida es
# la proyección del INEC para Ecuador al 30 de junio de 2025, ambos sexos.
# La tasa ajustada compara los cantones con una distribución de edad común.
# Para describir la frecuencia en cada población se utiliza la tasa cruda.
# Método: https://www.cdc.gov/nchs/hus/sources-definitions/age-adjustment.htm
#
# Para abrir una copia editable en RStudio:
# file.copy(system.file("scripts", "06_tasa_ajustada_edad.R", package = "pobecu"), ".")

library(pobecu)

# 1. Cada peso es la fracción de la población nacional en el grupo de edad.
estandar <- poblacion("nacional", anio = 2025, edad = "quinquenal")
estandar$peso <- estandar$poblacion / sum(estandar$poblacion)

# 2. Una fila por cantón, año y edad. Los 21 grupos van de 0-4 a 100+.
# Al usar datos reales, indica los ceros registrados y conserva los faltantes.
casos <- data.frame(
  dpa_canton = rep(c("0101", "1101"), each = nrow(estandar)),
  anio = 2025,
  edad = rep(estandar$edad, 2),
  casos = c(
    12, 8, 9, 10, 15, 19, 21, 25, 31, 36, 40, 43, 47, 51, 49, 43, 36, 21, 12, 5, 2,
     5, 4, 3,  5,  6,  8, 10, 12, 16, 18, 20, 21, 22, 24, 23, 20, 16, 10,  6, 2, 1
  )
)

# 3. Calcular tasas específicas y multiplicarlas por los pesos de la misma edad.
# Evitar un ajuste parcial si falta un grupo o un denominador es cero.
por <- 100000
casos$dpa_canton <- pobecu::formatear_codigo(casos$dpa_canton, "canton")
grupo <- interaction(casos$dpa_canton, casos$anio, drop = TRUE)
if (anyNA(casos) || anyDuplicated(casos[c("dpa_canton", "anio", "edad")]) ||
    any(!casos$edad %in% estandar$edad) || any(table(grupo) != nrow(estandar))) {
  stop("Cada cantón y año requiere un recuento por cada grupo de edad del estándar.")
}
tasas_edad <- pob_tasa(casos, "casos", nivel = "canton", edad = "quinquenal", por = por)
if (any(!is.finite(tasas_edad$tasa))) stop("Revisa las tasas específicas y sus denominadores.")
tasas_edad$peso <- estandar$peso[match(tasas_edad$edad, estandar$edad)]
tasas_edad$aporte <- tasas_edad$tasa * tasas_edad$peso

# 4. Sumar los aportes sin redondear. La tasa cruda usa los totales locales.
resumen <- aggregate(cbind(casos, poblacion, peso, aporte) ~ dpa_canton + anio,
                     data = tasas_edad, FUN = sum)
stopifnot(all(abs(resumen$peso - 1) < 1e-10))
resumen$canton <- dpa_pob$canton[match(resumen$dpa_canton, dpa_pob$dpa_canton)]
resumen$tasa_cruda <- resumen$casos / resumen$poblacion * por
resumen$tasa_ajustada <- resumen$aporte
resumen <- resumen[c("dpa_canton", "canton", "anio", "casos", "poblacion",
                     "tasa_cruda", "tasa_ajustada")]

cat("Casos ficticios. Tasas por 100 000 habitantes. Estándar nacional de 2025.\n")
print(transform(resumen, tasa_cruda = round(tasa_cruda, 2),
                tasa_ajustada = round(tasa_ajustada, 2)), row.names = FALSE)
```

</details>

#### Exportar la población a Excel, Power BI o QGIS (`04_exportar_poblacion.R`)

Los cuatro niveles territoriales por sexo y grupos de edad, en CSV y
.xlsx.

    nacional       120 filas
    provincia     2880 filas
    canton       26520 filas
    parroquia   112536 filas

    Primeras filas de la tabla provincial:
     dpa_provin provincia anio   sexo  edad poblacion origen_poblacion
             01     Azuay 2025 hombre     0      6441  proyeccion_inec
             01     Azuay 2025 hombre   1-4     26784  proyeccion_inec
             01     Azuay 2025 hombre   5-9     35794  proyeccion_inec
             01     Azuay 2025 hombre 10-14     37268  proyeccion_inec
             01     Azuay 2025 hombre 15-19     35733  proyeccion_inec
             01     Azuay 2025 hombre 20-29     66913  proyeccion_inec
                                     revision_inec escenario mortalidad
     Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
     Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
     Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
     Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
     Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
     Revisión 2024 (actualización con áreas, 2025)   oficial    oficial
     version_pobecu
         0.4.99.1
         0.4.99.1
         0.4.99.1
         0.4.99.1
         0.4.99.1
         0.4.99.1

<details>

<summary>

<b>Ver el script</b> <code>04_exportar_poblacion.R</code>
</summary>

``` r
# ==============================================================================
# pobecu · Exportar tablas de población para usar fuera de R
# ==============================================================================
# Genera archivos CSV (y Excel si está instalado 'writexl') con la población por
# territorio, sexo y grupos de edad para los años elegidos. Cada fila incluye
# su procedencia, la revisión del INEC y los ajustes seleccionados.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "04_exportar_poblacion.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

anios      <- 2025:2030
cortes     <- c(0, 1, 5, 10, 15, 20, 30, 40, 50, 65)  # grupos: 0, 1-4, 5-9, ..., 65+
provincia  <- NULL                # p. ej. "Loja" para limitar cantones y parroquias
escenario  <- "oficial"           # o "fecundidad_central", etc. (ver pob_escenarios())
mortalidad <- "oficial"           # o "registrada" (ver pob_mortalidad())
carpeta    <- "poblacion_exportada"

dir.create(carpeta, showWarnings = FALSE)
consultar <- function(nivel, edad = cortes, provincia = NULL) {
  poblacion(nivel, anio = anios, sexo = TRUE, edad = edad, provincia = provincia,
            escenario = escenario, mortalidad = mortalidad, procedencia = TRUE)
}
tablas <- list(
  nacional  = consultar("nacional"),
  provincia = consultar("provincia", provincia = provincia),
  canton    = consultar("canton", provincia = provincia),
  # Las parroquias tienen grupos quinquenales
  parroquia = consultar("parroquia", edad = c(0, 5, 10, 15, 20, 30, 40, 50, 65),
                        provincia = provincia)
)
sufijo <- if (mortalidad == "oficial") escenario else paste(escenario, mortalidad, sep = "_")

for (n in names(tablas)) {
  archivo <- file.path(carpeta, sprintf("poblacion_%s_%s.csv", n, sufijo))
  # UTF-8 con BOM para que Excel muestre bien las tildes
  con <- file(archivo, open = "wb"); writeBin(as.raw(c(0xef, 0xbb, 0xbf)), con); close(con)
  utils::write.table(tablas[[n]], archivo, sep = ",", qmethod = "double", row.names = FALSE,
                     append = TRUE, fileEncoding = "UTF-8", col.names = TRUE) |> suppressWarnings()
  message(sprintf("%-10s %7d filas -> %s", n, nrow(tablas[[n]]), archivo))
}

if (requireNamespace("writexl", quietly = TRUE)) {
  archivo <- file.path(carpeta, sprintf("poblacion_%s.xlsx", sufijo))
  fuentes <- data.frame(fuente = c(pob_fuentes()$fuente[c(1, 4)],
                                   "INEC, Estadísticas de Nacidos Vivos y Defunciones Generales"))
  writexl::write_xlsx(c(tablas, list(fuentes = fuentes)), archivo)
  message("Excel: ", archivo)
}

# Control de coherencia de los totales exportados, por cantón, año y sexo
clave <- c("dpa_canton", "anio", "sexo")
sumar <- function(d) {
  d$filas <- 1L
  stats::aggregate(d[c("poblacion", "filas")], d[clave], sum)
}
control <- merge(sumar(tablas$parroquia), sumar(tablas$canton), by = clave, all = TRUE)
dif <- abs(control$poblacion.x - control$poblacion.y)
# Cada fila ajustada se redondea antes de exportar.
ajustes <- escenario != "oficial" || mortalidad != "oficial"
tolerancia <- if (ajustes) (control$filas.x + control$filas.y) / 2 else 0
stopifnot(!anyNA(dif), all(dif <= tolerancia))
message("Coherencia parroquia–cantón verificada. Diferencia máxima: ", max(dif), ".")
```

</details>

Para reproducir los análisis del repositorio (no se instalan con el
paquete):

| Carpeta | Contenido |
|----|----|
| [`validacion/estadisticas-vitales/`](https://github.com/f-slg/pobecu/tree/main/validacion/estadisticas-vitales) | Registros vitales, escenarios de fecundidad, bayesTFR (simulación, comparación, validación fuera de muestra y figuras) |
| [`data-raw/`](https://github.com/f-slg/pobecu/tree/main/data-raw) | Preparación de los datos del INEC, estimación parroquial y generación de esta guía |
