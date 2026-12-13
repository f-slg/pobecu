# Escenarios ajustados por la fecundidad registrada: método y validación

**Español** ·
[English](https://f-slg.github.io/pobecu/articles/registered-fertility.md)

Este artículo reúne el método y la validación de los escenarios de
fecundidad de pobecu (argumento `escenario` de
[`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
[`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
[`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) y
[`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)).
Está escrito para quien necesita decidir si usar estos escenarios,
citarlos o revisarlos. Los detalles de cada cálculo y los scripts están
en
[`validacion/estadisticas-vitales/`](https://github.com/f-slg/pobecu/tree/main/validacion/estadisticas-vitales)
del repositorio; el uso práctico, en la sección 14 del
[README](https://github.com/f-slg/pobecu#14-escenarios-ajustados-por-la-fecundidad-registrada).

**Los escenarios no son cifras oficiales.** La proyección del INEC
(`escenario = "oficial"`) sigue siendo el valor por defecto.

## 1. El problema

La proyección oficial del Instituto Nacional de Estadística y Censos
(INEC), Revisión 2024, se construyó con el Censo 2022 por el método de
componentes y supone una tasa global de fecundidad (TGF, el número medio
de hijos que tendría una mujer con las tasas por edad de un año) cercana
a **1,6 hijos por mujer** hasta 2050. Las Estadísticas de Nacidos Vivos
del propio INEC muestran otra cosa: la TGF calculada con los nacimientos
registrados pasó de 1,97 en 2019 a 1,71 en 2022 y a **1,41 en 2025**
(cifra provisional).

| Año  | Nacimientos registrados | Implícitos en la proyección |  Diferencia |
|------|------------------------:|----------------------------:|------------:|
| 2019 |                 287 092 |                     276 100 |      +4,0 % |
| 2022 |                 251 475 |                     254 700 |      −1,3 % |
| 2023 |                 240 077 |                     249 900 |      −3,9 % |
| 2024 |                 216 360 |                     246 500 | **−12,2 %** |
| 2025 |                 208 985 |                     244 100 | **−14,4 %** |

Entre 2015 y 2019 la diferencia osciló entre −4,7 % y +4,1 % sin una
dirección fija; desde 2024 supera el 12 %. Para los indicadores de la
niñez (coberturas de vacunación, tasas de mortalidad infantil,
planificación de cupos escolares) el denominador oficial de los próximos
años está, por tanto, sobrestimado.

## 2. Escenarios deterministas

pobecu ajusta solo a las personas **nacidas desde 2023**, el primer año
que el Censo 2022 no observó:

1.  **Fecundidad observada.** Tasas por edad simple de la madre (12 a 49
    años): nacimientos registrados llevados a la cifra más completa de
    cada año, divididos para las mujeres de la proyección oficial. 2020
    y 2021 (COVID-19) se excluyen de todo ajuste.
2.  **Nacimientos implícitos en la proyección.** El INEC no los publica;
    se aproximan con la población de 0 años,
    $`B_t \approx \tfrac{1}{2}[P_0(t) + P_0(t+1)]/k`$, con $`k`$
    calibrado en 2015–2019.
3.  **Nacimientos del escenario.** Registrados en 2023–2025; desde 2026,
    $`B_t = \mathrm{TGF}_t \sum_a s_a W_{a,t}`$, con el calendario
    $`s_a`$ de 2023–2025 y las mujeres $`W_{a,t}`$ de la proyección (las
    nacidas desde 2023 ya reducidas: eco de cohortes).
4.  **Ajuste de cohortes.** Cada cohorte se multiplica por
    $`r_t = B^{\text{escenario}}_t / B^{\text{INEC}}_t`$ y conserva el
    factor al envejecer. Mortalidad y migración son las del INEC.
5.  **Coherencia territorial.** Cada provincia aplica su diferencial de
    nacimientos de 2024–2025 y se reescala al total nacional; cantones y
    parroquias heredan el factor de su provincia o cantón.

Las variantes central y baja se acercan a un piso de forma exponencial,
$`\mathrm{TGF}_t = \mathrm{TGF}_\infty + (1{,}41 - \mathrm{TGF}_\infty)\,2^{-(t-2025)/5}`$,
con $`\mathrm{TGF}_\infty`$ igual a 1,20 o 1,00. Esos pisos son
supuestos de pobecu, y por eso se contrastaron con un modelo
probabilístico.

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

## 3. Contraste con bayesTFR

**bayesTFR** es el modelo bayesiano jerárquico con el que la División de
Población de las Naciones Unidas (ONU) proyecta la TGF de todos los
países en *World Population Prospects* (WPP). Aprende de la evolución de
la fecundidad de unos 200 países, la combina con la serie de cada uno y
produce miles de trayectorias posibles en lugar de un único valor.

### Datos de entrada

- **Todos los países:** TGF anual de WPP 2024, 1950–2023.
- **Ecuador:** WPP 2024 hasta 2019 y, desde 2022, la variación relativa
  de la TGF registrada aplicada al nivel de WPP en 2019 (empalme). WPP
  2024 no recoge la caída reciente (1,82 en 2023, frente a 1,63 de
  registro). 2020–2021 se interpolan.
- Con su opción por defecto, bayesTFR descarta sin aviso los años que no
  están en WPP (2024 y 2025, justo los de la caída); por eso se usa un
  archivo completo con `use.wpp.data = FALSE`.

### Modelo

Versión anual con errores autocorrelacionados (Liu y Raftery 2020):

- **Fase II, el descenso:** el cambio anual de la TGF sigue una curva
  doble logística propia de cada país, cuyos parámetros salen de
  distribuciones mundiales.
- **Fase III, la postransición:** la TGF oscila alrededor de un nivel de
  largo plazo,
  $`f_{c,t+1} - \mu_c = \rho_c(f_{c,t} - \mu_c) + \varepsilon_{c,t}`$,
  estimado con los países que ya completaron el descenso. Ecuador aún no
  está en esa fase, así que su trayectoria lejana depende de la
  experiencia de esos países.

Las trayectorias se multiplican por 0,9695 (cociente registro/WPP en
2019) para quedar en la escala de los nacimientos registrados, y cada
una pasa por el mismo cálculo de nacimientos y cohortes de la sección 2.
Ese cálculo reproduce exactamente las tres variantes deterministas.

### Simulación y convergencia

Cadenas de Markov Monte Carlo (MCMC) con la configuración de la ONU: 8
cadenas de 62 000 iteraciones en la fase II y de 200 000 en la fase III,
y 2000 trayectorias hasta 2050. Una regla automática descarta la cadena
cuya media de algún parámetro se aleje más de 10 desviaciones típicas de
las demás: la cadena 7 quedó atascada y se excluyó. Con las otras siete,
**ninguno de los 112 parámetros identificados supera 1,1** en el
diagnóstico de Gelman-Rubin, que compara la variación entre cadenas con
la variación dentro de ellas.

![Diagnóstico de Gelman-Rubin de los 112 parámetros
identificados](figuras/README-bayestfr-convergencia.png)

Diagnóstico de Gelman-Rubin de los 112 parámetros identificados

**Reproducción.** La corrida se repitió completa (10–11 de diciembre de
2026). La regla excluyó otra vez la cadena 7, y la mediana de la TGF de
Ecuador cambió 0,013 hijos por mujer o menos entre 2030 y 2050; los
percentiles 10 y 90, 0,015 o menos. Es variación de Monte Carlo.

### Resultados

![TGF de Ecuador registrada y proyectada por bayesTFR, con intervalos de
50, 80 y 95 %, frente a la proyección del INEC y las variantes de
pobecu](figuras/README-bayestfr-abanico.png)

TGF de Ecuador registrada y proyectada por bayesTFR, con intervalos de
50, 80 y 95 %, frente a la proyección del INEC y las variantes de pobecu

| TGF (hijos por mujer) | 2030 | 2035 | 2040 | 2050 |
|----|----|----|----|----|
| bayesTFR: mediana | 1,35 | 1,33 | 1,31 | 1,29 |
| bayesTFR: intervalo del 80 % calibrado | 1,08–1,53 | 0,96–1,57 | 0,91–1,59 | 0,84–1,62 |
| Proyección oficial del INEC | 1,60 | 1,59 | 1,60 | 1,62 |
| WPP 2024 (ONU) | 1,69 | 1,67 | 1,65 | 1,63 |
| pobecu: central | 1,31 | 1,25 | 1,23 | 1,21 |

- **El supuesto oficial queda en el extremo alto:** percentiles 90 a 97
  de la distribución; la probabilidad de que la TGF lo supere es del 3 %
  en 2030 y del 11 % en 2050.
- **Las variantes de pobecu caen dentro del intervalo del 95 %:** la
  constante hacia el percentil 66–68, la central hacia el 35–40 y la
  baja hacia el 15–19.
- **Población:** con la mediana de bayesTFR, Ecuador tendría en 2035
  unos 465 000 habitantes menos que en la proyección oficial (−2,4 %);
  con la variante central, −2,7 %.

Los percentiles 50, 10 (calibrado) y 90 forman los escenarios
`"fecundidad_bayesiana"`, `"fecundidad_bayesiana_p10"` y
`"fecundidad_bayesiana_p90"`. bayesTFR no es una dependencia del
paquete: los factores ya calculados están en `R/sysdata.rda`.

``` r

escenarios <- c("oficial", "fecundidad_central", "fecundidad_bayesiana_p10",
                "fecundidad_bayesiana", "fecundidad_bayesiana_p90")
menores5 <- sapply(escenarios, function(e) {
  x <- poblacion("nacional", anio = 2030, edad = "quinquenal", escenario = e)
  x$poblacion[x$edad == "0-4"]
})
data.frame(
  escenario = escenarios,
  menores_5 = fmt(menores5),
  frente_oficial = paste0(fmt(100 * (menores5 / menores5[1] - 1), 1), " %"),
  row.names = NULL
)
#>                  escenario menores_5 frente_oficial
#> 1                  oficial 1 273 862          0,0 %
#> 2       fecundidad_central 1 064 178        -16,5 %
#> 3 fecundidad_bayesiana_p10   953 026        -25,2 %
#> 4     fecundidad_bayesiana 1 077 676        -15,4 %
#> 5 fecundidad_bayesiana_p90 1 166 082         -8,5 %
```

## 4. Validación fuera de muestra

¿Habría anticipado bayesTFR la caída? Se volvió a estimar con **todos
los países truncados en 2019 y en 2022** y se comparó con la TGF
registrada de los años retenidos (sin 2020–2021). Referentes desde el
mismo corte: TGF constante, la regla de la variante central y la TGF
implícita del INEC.

| Corte (años evaluados) | Error medio bayesTFR | Constante | Central | INEC | Dentro del 80 % | Dentro del 95 % |
|----|----|----|----|----|----|----|
| 2019 (2022–2025) | 0,32 | 0,42 | 0,06 | 0,13 | 0 de 4 | 2 de 4 |
| 2022 (2023–2025) | 0,15 | 0,21 | 0,09 | 0,17 | 1 de 3 | 3 de 3 |

Error medio: error absoluto medio de la TGF, en hijos por mujer.

![Validación fuera de muestra con cortes en 2019 y
2022](figuras/README-bayestfr-validacion.png)

Validación fuera de muestra con cortes en 2019 y 2022

**bayesTFR subestimó la caída** de 2022–2025: su mediana es una
referencia alta. La regla de la variante central tuvo el menor error en
ambos cortes, aunque su piso y su semivida se eligieron conociendo 2025,
así que esa comparación no es del todo fuera de muestra.

## 5. Calibración de los intervalos

Con los mismos cortes se midió la cobertura del intervalo del 80 % en
todos los países, frente a WPP 2024 de 2020–2023 (Ecuador queda fuera y
sirve de prueba). En los 112 países con TGF entre 1,4 y 2,3 en el corte,
el 13,5 % de los valores cayó bajo el percentil 10, en lugar del 10 %
esperado, y el problema crece con el horizonte. El factor de
calibración, percentil 90 de la desviación hacia abajo, es **1,24**: el
escenario `"fecundidad_bayesiana_p10"` ensancha en esa proporción la
distancia entre la mediana y el percentil 10. El percentil 90 se
mantiene.

En Ecuador, el intervalo calibrado cubre 3 de 7 años evaluados (antes 1
de 7). Su caída fue más rápida que la del 93 % de los casos comparables,
y el sesgo de la mediana no se corrige ensanchando el intervalo.

## 6. Sensibilidad a las decisiones sobre los datos

Cuatro decisiones sobre la serie de Ecuador son discutibles. Para medir
su peso, Ecuador se trató como país “extra” (se proyecta, pero no
influye en los parámetros mundiales), de modo que las diferencias entre
variantes se deben solo a sus datos.

| Variante | Qué cambia | Mediana 2030 | Mediana 2050 |
|----|----|----|----|
| `empalme_2017` | WPP hasta 2017 y desde ahí la variación registrada | +0,013 | +0,010 |
| `covid_registrado` | 2020–2021 con la TGF registrada, no interpolada | +0,002 | −0,007 |
| `sin_2025` | Sin la cifra provisional de 2025 | −0,030 | −0,028 |
| `registro_tardio` | 2025 aumentado un 0,55 % por inscripción tardía | +0,014 | +0,014 |

Diferencias con la variante base, en hijos por mujer.

Ninguna decisión mueve la mediana más de 0,032 hijos por mujer; el ancho
del intervalo del 80 % es más de diez veces mayor. La que más pesa es
usar la cifra provisional de 2025: conviene revisar los escenarios
cuando el INEC publique la definitiva.

## 7. Provincias, cantones y parroquias

**Provincias.** Se proyectó la TGF de las 24 provincias con el método
Scale-AR(1) de bayesTFR (`tfr.predict.subnat()`): sobre cada trayectoria
nacional, el cociente entre la TGF de la provincia y la del país sigue
un proceso autorregresivo que tiende lentamente a 1. En los menores de 5
años de 2030, el escenario central cae dentro del intervalo del 80 % de
bayesTFR en las 24 provincias, y la diferencia media entre ambos es de
1,6 puntos porcentuales. El diferencial fijo de 2024–2025 se mantiene;
bayesTFR aporta los intervalos.

![Menores de 5 años en 2030: diferencia frente al INEC por provincia,
bayesTFR y escenario central](figuras/bayestfr_provincias_menores5.png)

Menores de 5 años en 2030: diferencia frente al INEC por provincia,
bayesTFR y escenario central

**Cantones.** No tienen un diferencial propio: el INEC solo publica los
nacimientos cantonales por edad de la madre para el último año.

**Parroquias.** En 2025 las cabeceras cantonales registran un 6 % más de
nacimientos de los que asigna la estimación parroquial y las parroquias
rurales un 13 % menos. La brecha ya existía en 2023, el año siguiente al
censo, así que se atribuye sobre todo a la residencia que declara la
madre (la de la cabecera, donde están el hospital o la familia), no a
una caída más rápida de la fecundidad rural. Por eso las parroquias
conservan el factor de su cantón.

## 8. Mortalidad

Siguiendo a las cohortes de 65 y más años, donde la migración es
pequeña, las defunciones registradas en 2022–2024 son un 8,07 % menos
que las que supone la proyección. El escenario
`mortalidad = "registrada"` reduce las tasas de 65 y más años en ese
desvío, que se reduce a la mitad cada 5 años (4,0 % en 2027, 1,3 % en
2035). Su efecto sobre la población total es menor de 0,1 %, y no se
corrige la mortalidad de 15 a 39 años, que subió un 73 % respecto a
2015–2019, porque a esas edades la migración impide medir qué supone la
proyección. Se combina con cualquier escenario de fecundidad:

``` r

pob_mortalidad()
#>   edad_min desvio_inicial semivida desvio_2035 desvio_2050     periodos_medidos
#> 1       65     0.08071533        5  0.01331306 0.001664133 2022-2023, 2023-2024
```

## 9. Qué escenario usar

- **Cifras comparables con publicaciones oficiales:** `"oficial"`.
- **Planificación de servicios para la niñez.** Usa
  `"fecundidad_central"` como supuesto de trabajo y compáralo con
  `"oficial"`. Su piso y semivida se eligieron conociendo el dato
  de 2025. La evaluación prospectiva requiere registros posteriores.
- **Sensibilidad a la fecundidad futura.** `"fecundidad_bayesiana_p10"`
  y `"fecundidad_bayesiana_p90"` siguen los percentiles de la TGF. Cada
  trayectoria se puede sumar entre territorios y da un límite aproximado
  para la población.
- **Sensibilidad de un indicador:** calcularlo con `"oficial"`,
  `"fecundidad_central"` y `"fecundidad_baja"`.

## 10. Limitaciones

- Las cifras de 2025 son provisionales y pueden subir con las
  inscripciones tardías.
- Los pisos de las variantes central y baja son supuestos; bayesTFR los
  respalda como plausibles, pero su propia mediana subestimó la caída
  reciente.
- El nivel de largo plazo de bayesTFR se estima con pocos países que ya
  pasaron por fecundidad muy baja.
- La migración sigue la proyección oficial. El factor por edad simple de
  cada provincia o cantón se aplica por igual a ambos sexos y áreas. El
  nacional se obtiene sumando las provincias por sexo y área hasta 2035.
  Para los grupos quinquenales se pondera por sexo y área. Las
  parroquias usan el factor de su cantón ponderado sobre ambas áreas.
- Los escenarios se revisarán con cada publicación anual de estadísticas
  vitales del INEC y se validarán con los nacimientos de 2026.

## 11. Reproducir

Todo se reproduce con los scripts de
[`validacion/estadisticas-vitales/`](https://github.com/f-slg/pobecu/tree/main/validacion/estadisticas-vitales)
(requieren bayesTFR y wpp2024, que no son dependencias del paquete). La
simulación completa tarda unas 10 horas con 8 núcleos. La hoja de ruta
está en el [issue \#21](https://github.com/f-slg/pobecu/issues/21).

## Referencias

- Alkema, L., Raftery, A. E., Gerland, P., Clark, S. J., Pelletier, F.,
  Buettner, T. y Heilig, G. K. (2011). Probabilistic projections of the
  total fertility rate for all countries. *Demography*, 48(3), 815–839.
- Gelman, A. y Rubin, D. B. (1992). Inference from iterative simulation
  using multiple sequences. *Statistical Science*, 7(4), 457–472.
- Instituto Nacional de Estadística y Censos (2024). *Proyecciones
  poblacionales, Revisión 2024*. Quito: INEC.
- Instituto Nacional de Estadística y Censos (2026). *Estadísticas de
  Nacidos Vivos y Defunciones Fetales, 2025*. Quito: INEC.
  <https://www.ecuadorencifras.gob.ec/nacidos-vivos-y-defunciones-fetales/>
- Liu, P. y Raftery, A. E. (2020). Accounting for uncertainty about past
  values in probabilistic projections of the total fertility rate for
  most countries. *The Annals of Applied Statistics*, 14(2), 685–705.
- Raftery, A. E., Alkema, L. y Gerland, P. (2014). Bayesian population
  projections for the United Nations. *Statistical Science*, 29(1),
  58–68.
- Ševčíková, H., Alkema, L. y Raftery, A. E. (2011). bayesTFR: An R
  package for probabilistic projections of the total fertility rate.
  *Journal of Statistical Software*, 43(1), 1–29.
- Ševčíková, H., Raftery, A. E. y Gerland, P. (2018). Probabilistic
  projection of subnational total fertility rates. *Demographic
  Research*, 38(60), 1843–1884.
- United Nations, Department of Economic and Social Affairs, Population
  Division (2024). *World Population Prospects 2024*. Nueva York:
  Naciones Unidas.
