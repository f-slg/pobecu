# Estadísticas vitales frente a la proyección del INEC

Scripts que comparan los nacimientos y defunciones **registrados** por el INEC
con los que implica la proyección oficial (Revisión 2024), y que construyen
los escenarios de `poblacion(escenario = ...)`. Se ejecutan desde la raíz del
repositorio, en este orden:

| Script | Qué hace |
|---|---|
| `01_registros_vs_proyeccion.R` | Descarga los tabulados de Nacidos Vivos (2025) y Defunciones Generales (2024) del INEC; compara nacimientos registrados con los implícitos en la proyección (población de 0 años, factor calibrado con 2015-2019), nacional y por provincia. |
| `02_escenario_nacimientos.R` | Primer escenario exploratorio: brecha de nacimientos constante desde 2026. No se usa en el paquete. |
| `03_fecundidad.R` | Tasas de fecundidad por edad simple de la madre, TGF observada e implícita en el INEC, tres variantes de TGF y escenarios por cohortes para todos los niveles. Guarda `resultados/fecundidad_factores.rds`. |
| `04_mortalidad.R` | Verifica la mortalidad: muertes de 65+ y 80+ supuestas por la proyección (seguimiento de cohortes) frente a las registradas; tasas por edad y esperanza de vida de registro. |
| `05_bayestfr_simulacion.R` | Proyección probabilística de la TGF con bayesTFR, el modelo de la ONU (versión anual): WPP 2024 para todos los países y la serie de Ecuador empalmada con la TGF registrada; fases II y III y 2000 trayectorias hasta 2050. Tarda entre una y dos horas con 8 núcleos, según el equipo. |
| `06_bayestfr_comparacion.R` | Lleva las trayectorias a la escala de registro, calcula los nacimientos y la población nacional de cada una con el método de 03 (validado contra las tres variantes) y las compara con las variantes, el INEC y WPP 2024. |
| `funciones_escenario.R` | Funciones comunes de 02, 03 y 06. |

`data-raw/10_escenarios_fecundidad.R` ejecuta 01 y 03 y guarda en
`R/sysdata.rda` los factores que usa el paquete. 03 y 06 copian además sus
figuras principales a `man/figures/` (`README-escenarios-tgf.png`,
`README-escenarios-nacimientos.png` y `README-escenarios-bayestfr.png`), que
se muestran en la sección 14 del README del paquete.

Los años 2020 y 2021 (COVID-19) se excluyen de todo ajuste. Los insumos del
INEC (`insumos/`) y los archivos pesados de `resultados/` (`*.rds`, `*.gz`) no
se versionan; se regeneran al ejecutar los scripts. Requieren `dplyr`, `tidyr`,
`readxl`, `ggplot2` y `scales`, y el archivo de edades simples del INEC en
`data-raw/build/` (ver `data-raw/01_preparar_datos.R`). 05 y 06 requieren
además `bayesTFR` y `snowFT` (CRAN) y `wpp2024`
(`remotes::install_github("PPgp/wpp2024")`); la simulación se guarda en
`simulaciones/`, que tampoco se versiona.

## Cómo ejecutar

Desde la raíz del repositorio:

```sh
# Estadísticas vitales frente a la proyección, variantes y mortalidad
Rscript validacion/estadisticas-vitales/01_registros_vs_proyeccion.R
Rscript validacion/estadisticas-vitales/03_fecundidad.R
Rscript validacion/estadisticas-vitales/04_mortalidad.R

# Factores que usa el paquete (ejecuta 01 y 03 y escribe R/sysdata.rda)
Rscript data-raw/10_escenarios_fecundidad.R

# bayesTFR: simulación y comparación (requieren 03)
Rscript validacion/estadisticas-vitales/05_bayestfr_simulacion.R
Rscript validacion/estadisticas-vitales/06_bayestfr_comparacion.R
```

Opciones de 05, como variables de entorno:

| Variable | Valor por defecto | Uso |
|---|---|---|
| `BAYESTFR_ITER` | 10000 | Iteraciones por cadena en la fase II. La ONU usa 62000. |
| `BAYESTFR_CADENAS` | 8 | Número de cadenas; cada una ocupa un núcleo. |
| `BAYESTFR_ITER3` | 50000 | Iteraciones por cadena en la fase III. |
| `BAYESTFR_REUSAR` | (vacía) | Con `1`, reutiliza la simulación guardada en `simulaciones/` y solo rehace el diagnóstico, la exclusión de cadenas y la predicción (unos 10 minutos). |

`BAYESTFR_BURNIN`, `BAYESTFR_BURNIN3`, `BAYESTFR_THIN`, `BAYESTFR_TRAJ` y
`BAYESTFR_DIR` existen solo para pruebas rápidas. La corrida con la longitud
de la ONU que propone la hoja de ruta
([issue #21](https://github.com/f-slg/pobecu/issues/21)) tarda unas 8 horas o
más:

```sh
BAYESTFR_ITER=62000 Rscript validacion/estadisticas-vitales/05_bayestfr_simulacion.R
```

La simulación ocupa todos los núcleos durante horas. En una laptop, conecta el
cargador, deja la tapa abierta y evita la suspensión: si el equipo se suspende,
las cadenas se detienen hasta que vuelve a activarse. En Linux, `systemd-inhibit`
impide la suspensión mientras dura la corrida:

```sh
systemd-inhibit --what=sleep:idle:handle-lid-switch --why="bayesTFR" \
  Rscript validacion/estadisticas-vitales/05_bayestfr_simulacion.R
```

## Resultados principales (8 de diciembre de 2026)

- Nacimientos registrados frente a los implícitos en la proyección: −1,3 %
  en 2022, −3,9 % en 2023, **−12,2 % en 2024** y **−14,4 % en 2025**
  (provisional). En 2015-2019 la diferencia osciló entre −5 % y +4 %.
- TGF de registro: 1,97 (2019), 1,71 (2022), 1,41 (2025); la proyección
  supone alrededor de 1,6 entre 2025 y 2050.
- Población 2035, escenario central (TGF hacia 1,20): −2,7 % frente a la
  proyección oficial; menores de 5 años en 2030: entre −4 % (Amazonía,
  Galápagos) y −34 % (Azuay).
- Mortalidad: en 2022-2024 la proyección supone alrededor de un 8 % más
  defunciones de 65 y más años que las registradas; la mortalidad registrada
  de 15 a 39 años es un 73 % mayor que en 2015-2019. El efecto conjunto sobre
  la población es menor de 0,1 % al año, por lo que los escenarios mantienen
  la mortalidad del INEC.

## Proyección probabilística de la fecundidad con bayesTFR (paso 2, exploratorio)

**Por qué.** Las variantes central y baja dependen de pisos de TGF elegidos
por pobecu (1,20 y 1,00). bayesTFR es el modelo bayesiano jerárquico con el
que la División de Población de la ONU proyecta la TGF de todos los países en
*World Population Prospects* (WPP): aprende de la evolución de la fecundidad
de unos 200 países, la combina con los datos de cada uno y, en lugar de un
valor, da una distribución de trayectorias. Sirve para contrastar las
variantes de pobecu y, si los resultados son sólidos, para sustituir los
pisos por un supuesto con respaldo metodológico e intervalos de probabilidad.

**Datos.**

- Todos los países: estimaciones anuales de la TGF de WPP 2024, 1950-2023.
- Ecuador: WPP 2024 hasta 2019 y, desde 2022, la variación relativa de la
  TGF registrada (03) aplicada al nivel de WPP en 2019. WPP estima una TGF
  entre un 3 % y un 6 % mayor que la de registro en 2013-2019 y no recoge la
  caída posterior (1,82 en 2023, frente a 1,63 de registro); empalmar evita
  un salto artificial en la serie. 2020-2021 (COVID-19) se interpolan
  linealmente entre 2019 y 2022.
- Con su opción por defecto (`use.wpp.data = TRUE`), bayesTFR descarta sin
  aviso los años del archivo propio que no existen en WPP: 2024 y 2025, justo
  los de la caída. Por eso 05 usa un archivo completo con
  `use.wpp.data = FALSE` y el último año observado de cada país
  (`last.observed`); el modelo imputa 2024-2025 a los demás países.

**Modelo y simulación.** Versión anual con autocorrelación en la fase II
(Liu y Raftery 2020): fase II (descenso de la fecundidad, función doble
logística por país), fase III (postransición, proceso autorregresivo
jerárquico) y predicción hasta 2050. Cadenas de Markov Monte Carlo (MCMC):
8 cadenas de 10 000 iteraciones en la fase II (calentamiento de 2000) y de
50 000 en la fase III (calentamiento de 10 000), guardando una de cada 10;
2000 trayectorias. La ONU usa 3 cadenas de 62 000 iteraciones en la fase II,
así que esta corrida es exploratoria.

**Escala y propagación.** Las trayectorias se multiplican por el cociente
registro / WPP de 2019 (0,9695), de modo que 2025 coincide con la TGF
registrada (1,41). Cada trayectoria pasa por el cálculo de 03 (calendario por
edad de 2023-2025, mujeres del INEC y eco de las cohortes nacidas desde 2023);
06 comprueba que ese cálculo reproduce exactamente las tres variantes.
Mortalidad y migración son las del INEC, y el análisis es solo nacional.

**Referencias.**

- Alkema, L., Raftery, A. E., Gerland, P., Clark, S. J., Pelletier, F.,
  Buettner, T. y Heilig, G. K. (2011). Probabilistic projections of the total
  fertility rate for all countries. *Demography*, 48(3), 815-839.
- Raftery, A. E., Alkema, L. y Gerland, P. (2014). Bayesian population
  projections for the United Nations. *Statistical Science*, 29(1), 58-68.
- Liu, P. y Raftery, A. E. (2020). Accounting for uncertainty about past
  values in probabilistic projections of the total fertility rate for most
  countries. *The Annals of Applied Statistics*, 14(2), 685-705.
- Ševčíková, H., Alkema, L. y Raftery, A. E. (2011). bayesTFR: An R package
  for probabilistic projections of the total fertility rate. *Journal of
  Statistical Software*, 43(1), 1-29.
- Ševčíková, H., Raftery, A. E. y Gerland, P. (2018). Probabilistic
  projection of subnational total fertility rates. *Demographic Research*,
  38(60), 1843-1884.

### Resultados de la corrida exploratoria (8 de diciembre de 2026)

**Convergencia.** La cadena 7 de la fase II quedó atrapada en una moda con
varios hiperparámetros de la varianza en el borde de su rango a priori
(`a_sd` = 0,19 frente a 0,013 en las otras siete) y se excluye con la regla
de 05: una cadena se descarta si algún hiperparámetro se aleja más de 10
desviaciones típicas de la mediana de las cadenas (la 7 se alejó 71; las
demás, 0,7 como máximo; ver `resultados/bayestfr_cadenas.csv`). Con las siete
restantes, 2 de 112 parámetros identificados tienen R de Gelman-Rubin mayor
que 1,1: `delta_2` (fase II, 1,15) y `mu` (fase III, 1,16, porque una cadena
explora valores bajos). Los parámetros de Ecuador convergen. Con las 8
cadenas, o quitando además la cadena 6 de la fase III, la mediana y el
intervalo del 80 % de la TGF de Ecuador cambian 0,02 hijos por mujer o menos
(se repitió la predicción de 05 con esos conjuntos de cadenas, mediante
`get.tfr.mcmc(chain.ids = ...)` y `get.tfr3.mcmc(chain.ids = ...)`).

**TGF de Ecuador** (escala de nacimientos registrados; 1,41 en 2025):

| | 2030 | 2035 | 2040 | 2050 |
|---|---|---|---|---|
| bayesTFR, mediana | 1,35 | 1,33 | 1,32 | 1,30 |
| bayesTFR, intervalo del 80 % | 1,14-1,52 | 1,04-1,56 | 1,00-1,59 | 0,93-1,63 |
| bayesTFR, intervalo del 95 % | 1,03-1,60 | 0,89-1,68 | 0,84-1,75 | 0,74-1,81 |
| Proyección INEC | 1,60 | 1,59 | 1,60 | 1,62 |
| WPP 2024 (ONU) | 1,69 | 1,67 | 1,65 | 1,63 |
| pobecu: constante | 1,41 | 1,41 | 1,41 | 1,41 |
| pobecu: central | 1,31 | 1,25 | 1,23 | 1,21 |
| pobecu: baja | 1,21 | 1,10 | 1,05 | 1,01 |

![TGF de Ecuador: registrada, proyección del INEC, WPP 2024, variantes de pobecu y bayesTFR con intervalos de 80 % y 95 %](resultados/bayestfr_tgf.png)

**Nacimientos y población nacional** (mediana e intervalo del 80 %):

| | 2030 | 2035 | 2050 |
|---|---|---|---|
| Nacimientos, bayesTFR | 202 806 (170 817-228 290) | 199 909 (157 572-235 593) | 161 447 (113 025-206 714) |
| Nacimientos, INEC | 240 754 | 240 517 | 215 973 |
| Población, bayesTFR | 18 558 242 (18 467 218-18 636 231) | 19 051 885 (18 773 757-19 272 524) | 19 939 679 (19 009 703-20 740 628) |
| Población, INEC | 18 815 497 | 19 515 303 | 21 141 923 |
| Población, pobecu central | 18 545 159 | 18 991 338 | 19 690 050 |

![Diferencia de población frente a la proyección del INEC: variantes de pobecu y bayesTFR con intervalos de 80 % y 95 %](resultados/bayestfr_poblacion.png)

**Interpretación.**

- El supuesto del INEC queda en el extremo alto de la distribución
  (percentiles 89 a 98 de la TGF entre 2030 y 2050). Según el modelo, la
  probabilidad de que la TGF supere ese supuesto es del 2 % en 2030, del 7 %
  en 2035 y del 11 % en 2050. La población oficial de 2030 está por encima
  de las 2000 trayectorias, porque los nacimientos de 2023-2025 ya
  registrados fueron menores.
- El modelo espera que la caída se frene: la mediana pasa de 1,41 (2025) a
  1,33 (2035) y 1,30 (2050). El nivel de largo plazo de la fase III, estimado
  con los 41 países que ya terminaron la transición, ronda 1,3-1,4 (mediana
  1,36; intervalo del 80 %: 0,78-1,59).
- Las variantes de pobecu caen dentro del intervalo del 95 %: la constante
  hacia el percentil 66-68, la central hacia el 35-39 y la baja hacia el
  14-21. La central es plausible y algo más baja que la mediana; la baja es
  un escenario de cola.
- Con la mediana de bayesTFR, Ecuador tendría unos 463 000 habitantes menos
  que en la proyección oficial en 2035 (−2,4 %) y 1,2 millones menos en 2050
  (−5,7 %); con la variante central, −2,7 % y −6,9 %.

**Límites.** Es una corrida exploratoria: la ONU usa cadenas más largas
(62 000 iteraciones). El empalme hereda la escala de WPP; 2025 es una cifra
provisional del INEC; el modelo supone que la fecundidad muy baja tiende a
estabilizarse, con un nivel de largo plazo estimado con pocos países; la
mortalidad y la migración son las del INEC, y el análisis es solo nacional.
Los pasos para llevar estos resultados al paquete están en la hoja de ruta
([issue #21](https://github.com/f-slg/pobecu/issues/21)).
