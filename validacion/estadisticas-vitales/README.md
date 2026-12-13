# Estadísticas vitales frente a la proyección del INEC

Scripts que comparan los nacimientos y defunciones **registrados** por el INEC
con los que implica la proyección oficial (Revisión 2024), y que construyen
los escenarios de `poblacion(escenario = ...)`. Se ejecutan desde la raíz del
repositorio, en este orden:

| Script | Qué hace |
|---|---|
| `01_registros_vs_proyeccion.R` | Descarga los tabulados de Nacidos Vivos (2025) y Defunciones Generales (2024) del INEC; compara nacimientos registrados con los implícitos en la proyección (población de 0 años, factor calibrado con 2015-2019), nacional y por provincia. |
| `02_escenario_nacimientos.R` | Primer escenario exploratorio: brecha de nacimientos constante desde 2026. No se usa en el paquete. |
| `03_fecundidad.R` | Tasas de fecundidad por edad simple de la madre, TGF observada e implícita en el INEC, tres variantes de TGF y escenarios por cohortes para todos los niveles. Si existe `resultados/bayestfr_comparacion_tgf.csv` (06), añade las variantes bayesianas: percentiles 50, 10 y 90 de la TGF de bayesTFR. Guarda `resultados/fecundidad_factores.rds`. |
| `04_mortalidad.R` | Verifica la mortalidad: muertes de 65+ y 80+ supuestas por la proyección (seguimiento de cohortes) frente a las registradas; tasas por edad y esperanza de vida de registro. |
| `05_bayestfr_simulacion.R` | Proyección probabilística de la TGF con bayesTFR, el modelo de la ONU (versión anual): WPP 2024 para todos los países y la serie de Ecuador empalmada con la TGF registrada; fases II y III y 2000 trayectorias hasta 2050. Tarda entre una y dos horas con 8 núcleos, según el equipo. |
| `06_bayestfr_comparacion.R` | Lleva las trayectorias a la escala de registro, calcula los nacimientos y la población nacional de cada una con el método de 03 (validado contra las tres variantes) y las compara con las variantes, el INEC y WPP 2024. |
| `07_bayestfr_validacion.R` | Validación fuera de muestra de bayesTFR: vuelve a estimar el modelo con los datos truncados en 2019 y en 2022 y compara con la TGF registrada después. |
| `08_bayestfr_figuras.R` | Figuras de bayesTFR para el README del paquete. |
| `09_bayestfr_provincias.R` | TGF registrada por provincia (método indirecto) y su proyección probabilística con bayesTFR (Scale-AR(1)). |
| `10_bayestfr_provincias_poblacion.R` | Nacimientos y población por provincia con las trayectorias de 09, y comparación con el escenario central. |
| `12_parroquias_nacimientos.R` | Nacimientos registrados por parroquia de residencia de la madre (2023-2025, tabulado 3.1.25) frente al reparto de la estimación parroquial de pobecu. Descarga los tabulados de 2023 y 2024. |
| `13_bayestfr_sensibilidad.R` | Sensibilidad de la TGF de bayesTFR a cuatro decisiones sobre la serie de Ecuador (empalme, años de COVID-19, dato provisional de 2025 e inscripción tardía), con Ecuador como país extra. |
| `14_mortalidad_escenario.R` | Factores del escenario `mortalidad = "registrada"`: tasas de 65+ que implica la proyección (por cohorte), reducidas en el desvío medido por 04, que se reduce a la mitad cada 5 años. |
| `11_bayestfr_calibracion.R` | Cobertura fuera de muestra del intervalo del 80 % en todos los países (cortes 2019 y 2022) y factores de calibración; prueba en Ecuador. |
| `funciones_escenario.R` | Funciones comunes de 02, 03 y 06. |

`data-raw/10_escenarios_fecundidad.R` ejecuta 01 y 03 y guarda en
`R/sysdata.rda` los factores que usa el paquete. 03 y 06 copian además sus
figuras principales a `man/figures/` (`README-escenarios-tgf.png`,
`README-escenarios-nacimientos.png` y `README-escenarios-bayestfr.png`), que
se muestran en la sección 14 del README del paquete. La opción
`--usar-resultados` vuelve a generar los factores de `R/sysdata.rda` con
el RDS y los CSV que ya produjo 03. Los factores quinquenales se ponderan
por sexo y área a partir de las edades simples, y para las parroquias
se usa la ponderación cantonal de ambas áreas.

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
Rscript validacion/estadisticas-vitales/07_bayestfr_validacion.R   # unas 4 horas
Rscript validacion/estadisticas-vitales/08_bayestfr_figuras.R
Rscript validacion/estadisticas-vitales/09_bayestfr_provincias.R
Rscript validacion/estadisticas-vitales/10_bayestfr_provincias_poblacion.R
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
([issue #21](https://github.com/f-slg/pobecu/issues/21)) tarda unas 10 horas con
8 núcleos:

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
- Mortalidad: en 2022-2024 las defunciones registradas de 65 y más años son
  alrededor de un 8 % menos que las que supone la proyección; la mortalidad registrada
  de 15 a 39 años es un 73 % mayor que en 2015-2019. El efecto conjunto sobre
  la población es menor de 0,1 % al año, por lo que los escenarios mantienen
  la mortalidad del INEC.

## Proyección probabilística de la fecundidad con bayesTFR (paso 2)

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
2000 trayectorias en la corrida exploratoria; la definitiva usa la longitud
de la ONU (62 000 iteraciones en la fase II), ver los resultados más abajo.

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

### Resultados de la corrida con la configuración de la ONU (9-10 de diciembre de 2026)

8 cadenas de 62 000 iteraciones en la fase II (585 minutos con 8 núcleos) y de
200 000 en la fase III (6 minutos), 2000 trayectorias:

```sh
BAYESTFR_ITER=62000 BAYESTFR_ITER3=200000 Rscript validacion/estadisticas-vitales/05_bayestfr_simulacion.R
```

**Convergencia.** La cadena 7 de la fase II volvió a quedar atascada, como en
la corrida exploratoria (z = 66,8 en `a_sd`), y la regla la excluye. Con las
otras siete, **ninguno de los 112 parámetros identificados supera 1,1** en el
diagnóstico de Gelman-Rubin; el mayor es `delta_2` (1,013) y `mu`, 1,003
(`resultados/bayestfr_convergencia.csv` y `bayestfr_cadenas.csv`). Frente a la
corrida exploratoria, la mediana de la TGF de Ecuador cambia 0,01 hijos por
mujer o menos y los límites del 80 %, 0,03 o menos.

**TGF de Ecuador** (escala de nacimientos registrados; 1,41 en 2025):

| | 2030 | 2035 | 2040 | 2050 |
|---|---|---|---|---|
| bayesTFR, mediana | 1,35 | 1,33 | 1,31 | 1,29 |
| bayesTFR, intervalo del 80 % | 1,13-1,53 | 1,03-1,57 | 0,99-1,59 | 0,93-1,62 |
| bayesTFR, intervalo del 80 % calibrado (11) | 1,08-1,53 | 0,96-1,57 | 0,91-1,59 | 0,84-1,62 |
| bayesTFR, intervalo del 95 % | 1,01-1,62 | 0,86-1,71 | 0,80-1,75 | 0,71-1,83 |
| Proyección INEC | 1,60 | 1,59 | 1,60 | 1,62 |
| WPP 2024 (ONU) | 1,69 | 1,67 | 1,65 | 1,63 |
| pobecu: constante | 1,41 | 1,41 | 1,41 | 1,41 |
| pobecu: central | 1,31 | 1,25 | 1,23 | 1,21 |
| pobecu: baja | 1,21 | 1,10 | 1,05 | 1,01 |

![TGF de Ecuador: registrada, proyección del INEC, WPP 2024, variantes de pobecu y bayesTFR con intervalos de 80 % y 95 %](resultados/bayestfr_tgf.png)

**Reproducción (10-11 de diciembre de 2026).** La corrida se repitió completa
con la misma configuración y la misma semilla; se interrumpió por un reinicio
del equipo en la iteración 21 000 y se continuó con `continue.tfr.mcmc()`. La
regla volvió a excluir la cadena 7 y a usar las otras siete. Frente a la
primera corrida, la mediana de la TGF de Ecuador cambia 0,013 hijos por mujer
o menos entre 2030 y 2050, el percentil 10 entre −0,011 y −0,015 y el
percentil 90, 0,015 o menos: es variación de Monte Carlo, así que los
resultados publicados se mantienen.

| Año | Mediana (1.ª → 2.ª) | Percentil 10 | Percentil 90 |
|---|---|---|---|
| 2030 | 1,388 → 1,390 | 1,170 → 1,159 | 1,575 → 1,573 |
| 2035 | 1,368 → 1,354 | 1,062 → 1,050 | 1,619 → 1,616 |
| 2040 | 1,352 → 1,341 | 1,021 → 1,007 | 1,641 → 1,638 |
| 2050 | 1,336 → 1,333 | 0,956 → 0,942 | 1,676 → 1,691 |

(Escala de WPP 2024, antes del empalme con la TGF registrada.)

**Nacimientos y población nacional** (mediana e intervalo del 80 %):

| | 2030 | 2035 | 2050 |
|---|---|---|---|
| Nacimientos, bayesTFR | 202 284 (170 521-229 419) | 199 994 (155 270-236 719) | 160 782 (112 759-206 068) |
| Nacimientos, INEC | 240 754 | 240 517 | 215 973 |
| Población, bayesTFR | 18 560 046 (18 467 170-18 639 394) | 19 050 010 (18 775 441-19 287 633) | 19 949 537 (18 998 456-20 757 945) |
| Población, INEC | 18 815 497 | 19 515 303 | 21 141 923 |
| Población, pobecu central | 18 545 159 | 18 991 338 | 19 690 050 |

![Diferencia de población frente a la proyección del INEC: variantes de pobecu y bayesTFR con intervalos de 80 % y 95 %](resultados/bayestfr_poblacion.png)

**Interpretación.**

- El supuesto del INEC queda en el extremo alto de la distribución
  (percentiles 90 a 97 de la TGF entre 2030 y 2050). La probabilidad de que la
  TGF lo supere es del 3 % en 2030, del 8 % en 2035 y del 11 % en 2050.
- El modelo espera que la caída se frene: la mediana pasa de 1,41 (2025) a
  1,33 (2035) y 1,29 (2050).
- Las variantes de pobecu caen dentro del intervalo del 95 %: la constante
  hacia el percentil 66-68, la central hacia el 35-40 y la baja hacia el
  15-19.
- Con la mediana de bayesTFR, Ecuador tendría unos 465 000 habitantes menos
  que en la proyección oficial en 2035 (−2,4 %) y 1,2 millones menos en 2050
  (−5,6 %); con la variante central, −2,7 % y −6,9 %.

La corrida exploratoria de 10 000 iteraciones (8 de diciembre) se conserva en
`resultados/exploratoria-10000/`.

## Validación fuera de muestra (paso 2)

`07_bayestfr_validacion.R` vuelve a estimar bayesTFR con **todos los países
truncados en 2019 y en 2022** (`BAYESTFR_CORTES`; por defecto 10 000
iteraciones y 8 cadenas, unas dos horas por corte) y compara la TGF proyectada
con la registrada en los años retenidos, sin 2020-2021. Referentes desde el
mismo corte: TGF constante, la regla de la variante central (semivida de 5
años hacia 1,20) y la TGF implícita del INEC. Escribe
`resultados/bayestfr_validacion_{evaluacion,proyeccion,convergencia,resumen}.csv`.

```sh
systemd-inhibit --what=sleep:idle:handle-lid-switch --why="bayesTFR" \
  Rscript validacion/estadisticas-vitales/07_bayestfr_validacion.R
```

| Corte (años evaluados) | Error medio bayesTFR | Constante | Central | INEC | Dentro del 80 % | Dentro del 95 % |
|---|---|---|---|---|---|---|
| 2019 (2022-2025) | 0,32 | 0,42 | 0,06 | 0,13 | 0 de 4 | 2 de 4 |
| 2022 (2023-2025) | 0,15 | 0,21 | 0,09 | 0,17 | 1 de 3 | 3 de 3 |

Error medio: error absoluto medio de la TGF en hijos por mujer.

![Validación fuera de muestra](../../man/figures/README-bayestfr-validacion.png)

- **bayesTFR subestimó la caída.** Desde 2019 proyectaba 1,86 para 2025 (se
  registró 1,41); desde 2022, 1,63. En 2024 y 2025 la TGF registrada quedó en
  el percentil 1-4 de sus trayectorias: los intervalos son demasiado estrechos
  para un descenso tan rápido como el de Ecuador (unas 0,09 hijos por mujer al
  año desde 2019).
- Le gana a la TGF constante en ambos cortes y al INEC en el corte 2022.
- La regla central tiene el menor error, pero su piso y su semivida se
  fijaron conociendo 2025; tampoco el INEC es del todo fuera de muestra en el
  corte 2019 (Revisión 2024), y WPP 2024 incluye información posterior de los
  demás países.
- Las corridas de validación son cortas: el corte 2019 tiene 4 de 110
  parámetros con R mayor que 1,1 y el corte 2022, 38 de 106 (máximo 1,18). Los
  intervalos son aproximados; la conclusión es la misma en ambos cortes.

**Consecuencia para la hoja de ruta.** La mediana de bayesTFR es una referencia
alta para Ecuador. Los intervalos del escenario `"fecundidad_bayesiana"` se
calibraron con 11 (siguiente sección).

## Sensibilidad a las decisiones sobre los datos de Ecuador (paso 3)

`13_bayestfr_sensibilidad.R` responde: ¿cuánto cambia la TGF proyectada si la
serie de Ecuador se construye con otras decisiones razonables?

**Método.** `run.tfr.mcmc.extra()` no reestima los países que entraron en la
estimación mundial. Por eso se hace una corrida propia (10 000 iteraciones,
8 cadenas; fase III con 50 000) en la que Ecuador es un país "extra": se
proyecta, pero no influye en los parámetros mundiales (columna
`include_code = 1` en el archivo de datos). Para cada variante se copia esa
corrida, se reestiman solo los parámetros de Ecuador y se predice con
`tfr.predict.extra()`. Así, las diferencias entre variantes se deben solo a
los datos de Ecuador.

| Variante | Qué cambia |
|---|---|
| `base` | Las mismas decisiones que 05 (empalme en 2019, 2020-2021 interpolados, 2025 provisional) |
| `empalme_2017` | WPP 2024 hasta 2017 y desde ahí la variación de la TGF registrada |
| `covid_registrado` | 2020-2021 con la TGF registrada (aproximada con nacimientos y mujeres de 15 a 49 años), no interpolada |
| `sin_2025` | Sin la cifra provisional de 2025 |
| `registro_tardio` | 2025 aumentado un 0,55 % por inscripción tardía |

Diferencia con la variante `base` (hijos por mujer):

| Variante | Mediana 2030 | Mediana 2050 | p10 calibrado 2030 | p90 2030 |
|---|---|---|---|---|
| `base` (valor) | 1,344 | 1,305 | 1,092 | 1,520 |
| `empalme_2017` | +0,013 | +0,010 | −0,005 | +0,014 |
| `covid_registrado` | +0,002 | −0,007 | −0,022 | −0,004 |
| `sin_2025` | −0,030 | −0,028 | −0,072 | +0,008 |
| `registro_tardio` | +0,014 | +0,014 | +0,001 | +0,009 |

**Lectura.**
- Ninguna decisión mueve la mediana más de 0,032 hijos por mujer (2,4 %); el
  ancho del intervalo del 80 % (0,38 a 0,77 hijos por mujer según el año) es
  más de diez veces mayor. Las conclusiones de los escenarios no dependen de
  estas decisiones.
- La decisión que más pesa es usar la cifra provisional de 2025. Sin ella la
  mediana baja 0,03 y el p10 calibrado, 0,07: la caída de 2023-2024 fue más
  fuerte que la de 2024-2025, y sin 2025 el modelo la prolonga. Conviene
  revisar la proyección cuando el INEC publique la cifra definitiva de 2025.
- El empalme y la inscripción tardía suben la mediana en 0,01; tratar los años
  de COVID-19 como registrados no la cambia.
- La corrida propia da una mediana algo menor que la principal (1,344 frente
  a 1,388 en 2030), porque Ecuador no entra en la estimación mundial y la
  corrida es más corta. Por eso las variantes se comparan con `base` y no con
  la corrida principal.

Resultados: `resultados/bayestfr_sensibilidad.csv` (percentiles por variante
y año) y `resultados/bayestfr_sensibilidad_entrada.csv` (serie de entrada de
cada variante).

**Arreglo en bayesTFR 7.4.5.** `run.tfr.mcmc.extra()` pasa a
`get.cov.gammas()` el burnin en iteraciones, pero esa función lo aplica a las
filas guardadas (una cada 10 iteraciones). Con 10 000 iteraciones falla
("Burnin is larger than the data size"). El script corrige la conversión antes
de llamar a la función.

## Calibración de los intervalos (paso 5b)

`11_bayestfr_calibracion.R` usa las predicciones de los cortes 2019 y 2022
para todos los países y las compara con WPP 2024 de 2020-2023 (Ecuador queda
fuera y sirve de prueba). Para cada caso calcula la desviación hacia abajo,
s = (mediana - observada) / (mediana - p10), y hacia arriba,
t = (observada - mediana) / (p90 - mediana); el factor de calibración es su
percentil 90.

| Grupo | Países | Casos | Cobertura 80 % | Bajo p10 | Sobre p90 | Factor inferior | Factor superior |
|---|---|---|---|---|---|---|---|
| Todos | 235 | 1175 | 88,5 % | 8,4 % | 3,1 % | 0,86 | 0,37 |
| América Latina y el Caribe | 49 | 245 | 92,7 % | 5,7 % | 1,6 % | 0,57 | 0,32 |
| TGF 1,4-2,3 en el corte | 112 | 520 | 84,0 % | 13,5 % | 2,5 % | **1,24** | 0,39 |

- En los países con TGF baja, como Ecuador, el límite inferior queda corto y
  empeora con el horizonte (11,5 % bajo el p10 a un año, 18,3 % a cuatro).
  Remuestreando países, el factor inferior va de 0,98 a 1,50 (intervalo del
  90 %); sin 2020-2021 sube a 1,35.
- El paquete aplica el factor 1,24 al p10 (`03_fecundidad.R` lo lee de
  `resultados/bayestfr_calibracion_factores.csv`). El p90 no se estrecha:
  WPP son estimaciones suavizadas y el horizonte evaluado es corto.
- Prueba en Ecuador: el intervalo calibrado cubre 3 de 7 años evaluados
  (antes 1 de 7). Su caída fue más rápida que la del 93 % de los casos
  comparables; el sesgo de la mediana no se corrige con el ancho.
- Población con el p10 calibrado: 18,67 millones en 2035 y 18,62 en 2050
  (antes 18,75 y 18,88).

## TGF por provincia con bayesTFR (paso 4)

`09_bayestfr_provincias.R` proyecta la TGF de las 24 provincias con
`tfr.predict.subnat()`, el método Scale-AR(1) de Ševčíková, Raftery y Gerland
(2018): sobre cada una de las 2000 trayectorias nacionales de 05, el cociente
entre la TGF de la provincia y la del país sigue un proceso autorregresivo
anual que tiende lentamente a 1 (ρ = 0,98445, parámetros por defecto del
paquete). Tarda segundos.

```sh
Rscript validacion/estadisticas-vitales/09_bayestfr_provincias.R
```

**TGF registrada por provincia (método indirecto).** El INEC publica los
nacimientos anuales por provincia de residencia de la madre (serie 1.3.2), pero
la edad simple de la madre por provincia solo para 2025 (cuadro 3.1.25). La
TGF de cada provincia y año se estima como
$\mathrm{TGF}_{p,t} = B_{p,t} / \sum_a s_{p,a,t} W_{p,a,t}$: nacimientos de la
provincia llevados al total nacional de la mejor cifra del año, mujeres de la
proyección del INEC y un calendario por edad que combina el nacional de cada
año con el perfil relativo de la provincia en 2025. Al sumar las provincias se
recupera la TGF nacional de 03 con diferencias de 0,004 hijos por mujer o
menos en 2013-2025. El cociente de partida es el promedio de 2024-2025, igual
que el diferencial provincial de los escenarios deterministas; las
trayectorias se llevan a la escala de registro con el factor nacional
(0,9695).

**Resultados** (mediana e intervalo del 80 %, escala de registro;
`resultados/bayestfr_provincias_resumen.csv` y `bayestfr_provincias_tgf.csv`):

| Provincia | TGF 2025 registrada | 2030 | 2035 |
|---|---|---|---|
| Pichincha (la más baja) | 1,11 | 1,08 (0,90-1,25) | 1,08 (0,83-1,32) |
| Azuay | 1,18 | 1,15 (0,97-1,33) | 1,15 (0,89-1,40) |
| Guayas | 1,47 | 1,38 (1,15-1,58) | 1,35 (1,04-1,62) |
| Esmeraldas | 1,88 | 1,73 (1,45-1,97) | 1,67 (1,29-2,00) |
| Orellana (la más alta) | 2,13 | 1,99 (1,68-2,28) | 1,92 (1,47-2,28) |
| País | 1,41 | 1,35 (1,13-1,53) | 1,33 (1,03-1,57) |

![TGF por provincia: registrada y proyectada con bayesTFR](resultados/bayestfr_provincias.png)

- **Coherencia.** La TGF del país implícita en las medianas provinciales
  (ponderadas por las mujeres de cada provincia) coincide con la mediana
  nacional a dos decimales en 2026-2035
  (`bayestfr_provincias_coherencia.csv`).
- **Tres grupos.** La Sierra centro-norte y sur (Pichincha, Azuay, Tungurahua,
  Imbabura, Loja, Carchi) ya está entre 1,1 y 1,25; la Costa, cerca del
  promedio; Esmeraldas y la Amazonía centro-norte (Napo, Pastaza, Sucumbíos,
  Morona Santiago, Orellana), entre 1,8 y 2,2.
- **El supuesto de convergencia no se observa a corto plazo.** Con el
  cociente de 2019, el AR(1) y un cociente constante predicen 2022-2025 con el
  mismo error (unos 0,07; `bayestfr_provincias_control_cociente.csv`), y en
  16 de las 24 provincias el cociente de 2025 está más lejos de 1 que en 2019:
  las provincias de fecundidad baja bajan más rápido que el país. Como ρ es
  cercano a 1, la convergencia mueve poco las cifras hasta 2035 (el cociente
  conserva el 86 % de su distancia a 1 tras 10 años).

**Límites.** El calendario por edad de cada provincia se fija con un solo año
(2025, provisional); la inscripción tardía se reparte en proporción a los
nacimientos de cada provincia (en 2013-2014 fue del 6 %); el AR(1) usa los
parámetros por defecto de bayesTFR, estimados con otros países; y la
validación nacional (paso 2) indica que el modelo subestima la caída, lo que
se trasladaría a las provincias, sobre todo a las de la Amazonía, donde la
TGF cayó entre medio y un hijo por mujer desde 2019.

### Nacimientos y población por provincia (paso 4b)

`10_bayestfr_provincias_poblacion.R` lleva cada trayectoria provincial a
nacimientos y población con el método de 06: nacimientos = TGF × calendario de
la provincia × mujeres del INEC (con el eco de las cohortes nacidas desde
2023), r = nacimientos / nacimientos implícitos en la proyección provincial
del INEC (P0 medio / k, con k calibrado en 2015-2019 para que las provincias
sumen al país) y población = INEC × factor de cohorte, hasta 2035. Tarda
segundos.

```sh
Rscript validacion/estadisticas-vitales/10_bayestfr_provincias_poblacion.R
```

- **Coherencia.** La suma de los nacimientos provinciales, trayectoria por
  trayectoria, difiere de la mediana nacional de 06 en 0,6 % o menos
  (`bayestfr_provincias_coherencia_nacimientos.csv`).
- **Confirma el patrón territorial del escenario central.** En los menores de
  5 años de 2030, la diferencia frente al INEC según bayesTFR va de −32 % en
  Azuay a 0 % en Zamora Chinchipe; la del escenario central, de −34 % a −4 %.
  En las 24 provincias el escenario central cae dentro del intervalo del 80 %
  de bayesTFR, en 2030 y en 2035, y la diferencia entre ambos es de 1,6 puntos
  porcentuales en promedio en 2030 (4,1 en 2035). Las mayores están en Zamora
  Chinchipe, Galápagos y Pastaza, donde bayesTFR da algo más de niños.
- **País.** Sumando las provincias, los menores de 5 años quedarían un 14,9 %
  por debajo del INEC en 2030 con bayesTFR y un 16,5 % con el escenario
  central (15,9 % y 20,0 % en 2035): la brecha viene del nivel nacional, en
  el que la variante central está algo por debajo de la mediana de bayesTFR.

![Menores de 5 años en 2030: diferencia frente al INEC por provincia, bayesTFR y escenario central](resultados/bayestfr_provincias_menores5.png)

Resultados en `bayestfr_provincias_poblacion.csv` (nacimientos, población
total, menores de 1 y de 5 años por provincia, mediana e intervalo del 80 %) y
`bayestfr_provincias_menores5.csv`.

**Qué implica.** El diferencial fijo de 2024-2025 que usan los escenarios
reproduce bien lo que da un modelo probabilístico por provincia hasta 2035.
El valor añadido de bayesTFR en el nivel provincial está en los intervalos,
no en un cambio de patrón, y eso orienta el escenario
`"fecundidad_bayesiana"`: mediana e intervalos por provincia, reescalados al
país como en los escenarios deterministas.

## Nacimientos por parroquia (paso 6)

Los escenarios aplican a cada parroquia el factor de su cantón: suponen que la
fecundidad cae igual en todas las parroquias del cantón.
`12_parroquias_nacimientos.R` lo contrasta con el tabulado 3.1.25 de Nacidos
Vivos, que da los nacimientos por parroquia de residencia de la madre. Para
cada parroquia compara su parte de los nacimientos del cantón con su parte de
la población de 0 a 4 años que estima pobecu (`pob_parroquias`), mediante el
cociente r = parte registrada / parte estimada. En las parroquias pequeñas, r
se contrae hacia 1 con 20 nacimientos de peso.

**Resultados.** En 2025 se asignaron a una parroquia los 208 919 nacimientos
con residencia en el país. En los cantones con más de una parroquia (1001
parroquias), el cociente ajustado tiene una mediana de 0,94 (percentiles 5 y
95: 0,65 y 1,25). Hay 227 parroquias por debajo de 0,8 y 49 por encima de
1,25; juntas suman el 13 % de los menores de 5 años.

| Cociente registro / estimación | 2023 | 2024 | 2025 |
|---|---|---|---|
| Cabeceras cantonales | 1,047 | 1,052 | 1,059 |
| Parroquias rurales | 0,895 | 0,884 | 0,870 |

- **La brecha ya existe en 2023**, el año siguiente al Censo 2022 en el que
  se apoya la estimación parroquial, y desde ahí crece poco (1 punto en las
  cabeceras y 2,5 en las rurales). Por eso se atribuye sobre todo a la
  residencia que declara la madre, no a una caída más rápida de la
  fecundidad rural. Las madres rurales suelen declarar la dirección de la
  cabecera, donde están el hospital o la familia. El censo, en cambio, cuenta
  a los niños donde viven.
- **Los casos extremos lo confirman.** Tarqui (Pastaza) tiene 41 nacimientos
  frente a 308 esperados, mientras que Puyo, la cabecera vecina, tiene 1158
  frente a 561. Lo mismo ocurre en parroquias periurbanas, como Baños
  (Cuenca), con 501 frente a 274.
- **El patrón de cada parroquia es estable.** La correlación del cociente
  entre años va de 0,73 a 0,89 en las 481 parroquias con al menos 50
  nacimientos esperados.
- **Problemas de los tabulados de 2023 y 2024.** Listan por separado las
  parroquias urbanas y escriben con variantes algunos nombres rurales, como
  "Checa (Chilpa)" o "Gral. Pedro J. Montero (Boliche)". Además, algunas
  parroquias tienen cifras incoherentes con las de 2025: Eloy Alfaro (Chone)
  tiene 775 nacimientos en 2023 y 47 en 2025, y San Carlos (Quevedo), 971 y
  180. Por eso solo se usan para la tendencia agregada.

**Decisión.** Las parroquias conservan el factor de su cantón. Repartir los
menores de 5 años según los nacimientos registrados trasladaría niños de las
parroquias rurales a las cabeceras por un posible sesgo de registro, que
afectaría precisamente a los denominadores rurales. Se puede revisar con dos
fuentes: los nacimientos del Censo 2022 por parroquia (menores de 1 año), que
permiten medir directamente el sesgo de residencia, o una serie más larga de
tabulados con la tendencia por parroquia.

## Escenario de mortalidad registrada

`04_mortalidad.R` mide, siguiendo a las cohortes de 65 y más años, que en
2022-2023 y 2023-2024 las defunciones registradas (con el subregistro
calibrado en 2015-2019) son un 8,07 % menos que las que supone la proyección. Antes de la
pandemia el desvío iba en sentido contrario: en 2017-2019, las defunciones
registradas superaban en un 9 % a 11 % a las supuestas.
`14_mortalidad_escenario.R` construye el escenario
`mortalidad = "registrada"`:

1. Calcula la tasa que implica la proyección por sexo y edad simple (65 a 99
   años) siguiendo a la cohorte: m = -log(P(x+1, t+1) / P(x, t)).
2. La reduce en el desvío g(t) = 0,0807 x 2^(-(t - 2022) / 5): 4,0 % en 2027,
   1,3 % en 2035 y 0,2 % en 2050.
3. El factor de cada cohorte es el producto de exp(g x m) a lo largo de los
   periodos que vivió con 65 o más años desde 2022-2023. Los factores
   quinquenales se ponderan con la población nacional.
4. `data-raw/11_escenario_mortalidad.R` los guarda en `R/sysdata.rda`.

| Población nacional | 2030 | 2035 | 2040 | 2050 |
|---|---|---|---|---|
| 65 y más años | +0,9 % | +0,8 % | +0,6 % | +0,2 % |
| 80 y más años | +2,4 % | +2,2 % | +1,7 % | +0,7 % |
| Total | +0,09 % | +0,09 % | +0,08 % | +0,04 % |

**Límites.**
- Solo hay dos periodos sin COVID-19 para medir el desvío, y el seguimiento
  de cohortes fluctuó entre 1 % y 11 % antes de la pandemia.
- El mismo factor por edad y sexo se aplica en todo el país.
- No se corrige la mortalidad de 15 a 39 años (73 % mayor que en 2015-2019 por
  la violencia): a esas edades la migración impide medir con cohortes qué
  supone la proyección.
- Conviene repetir la medición con las defunciones de 2025.

## Figuras del README

`08_bayestfr_figuras.R` dibuja las tres figuras de bayesTFR de la sección 14
del README del paquete (abanico, validación y convergencia) a partir de las
tablas de 05, 06 y 07, y las guarda en `man/figures/`.

**Límites.** El empalme hereda la escala de WPP; 2025 es una cifra
provisional del INEC; el modelo supone que la fecundidad muy baja tiende a
estabilizarse, con un nivel de largo plazo estimado con pocos países; la
mortalidad y la migración son las del INEC, y el análisis es solo nacional.
Los pasos para llevar estos resultados al paquete están en la hoja de ruta
([issue #21](https://github.com/f-slg/pobecu/issues/21)).
