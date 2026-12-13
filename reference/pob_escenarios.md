# Escenarios ajustados por la fecundidad registrada

Describe los escenarios que acepta el argumento `escenario` de
[`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
[`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
[`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) y
[`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md), y
devuelve sus supuestos de fecundidad.

## Usage

``` r
pob_escenarios()
```

## Value

Un `data.frame` con una fila por escenario: `escenario`, `tgf_piso`
(nivel al que converge la TGF; `NA` en los escenarios bayesianos, que no
tienen piso) y la TGF de 2025, 2030, 2035, 2040 y 2050. En `"oficial"`
es la TGF implícita en la proyección del INEC; en los demás, la de
nacimientos registrados (2025) y la supuesta después. Las TGF están en
la escala de los nacimientos registrados.

## Details

La proyección oficial del INEC (Revisión 2024) supone una tasa global de
fecundidad (TGF, hijos por mujer) cercana a 1,6 entre 2025 y 2050. Los
nacimientos registrados por el INEC muestran una caída más rápida: en
2024 y 2025 nacieron entre un 12 % y un 14 % menos niños de los que
implica la proyección. Los escenarios de pobecu corrigen esa diferencia:

1.  Las tasas de fecundidad por edad simple de la madre se calculan con
    los nacimientos registrados (Estadísticas de Nacidos Vivos del INEC,
    mejor cifra disponible de cada año) y las mujeres de la proyección
    oficial. Los años 2020 y 2021 (COVID-19) se excluyen.

2.  En 2023-2025 se usan los nacimientos registrados. Desde 2026 la TGF
    sigue una de tres variantes: `"fecundidad_constante"` (se mantiene
    en el nivel de 2025), `"fecundidad_central"` (converge a 1,20) y
    `"fecundidad_baja"` (converge a 1,00); en las dos últimas recorre la
    mitad de la distancia al piso cada 5 años. El calendario por edad es
    el de 2023-2025.

    Los escenarios bayesianos usan la TGF proyectada con bayesTFR, el
    modelo con el que la División de Población de las Naciones Unidas
    proyecta la fecundidad de todos los países, alimentado con la TGF
    registrada de Ecuador (8 cadenas de 62 000 iteraciones, 2000
    trayectorias): `"fecundidad_bayesiana"` sigue la mediana de cada
    año, y `"fecundidad_bayesiana_p10"` y `"fecundidad_bayesiana_p90"`,
    los percentiles 10 y 90 de la TGF, que delimitan su intervalo del 80
    %. El percentil 10 está calibrado: en una evaluación fuera de
    muestra en 112 países con TGF baja (cortes 2019 y 2022), el límite
    inferior de bayesTFR quedó corto, así que su distancia a la mediana
    se multiplica por 1,24 (TGF de 0,96 en 2035 en lugar de 1,03). El
    percentil 90 no se modifica. Cada uno se calcula como una
    trayectoria de TGF más. Por eso sus cifras de población se pueden
    sumar entre territorios y sirven como límites aproximados para la
    población. En una validación fuera de muestra con cortes en 2019 y
    2022, bayesTFR subestimó la caída de 2022-2025. Su mediana es una
    referencia alta para Ecuador. Para planificar, se puede usar
    `"fecundidad_central"` como supuesto de trabajo y contrastarlo con
    las otras trayectorias. Su piso y semivida se eligieron conociendo
    2025.

3.  Cada cohorte nacida desde 2023 se escala por el cociente entre los
    nacimientos del escenario y los implícitos en la proyección oficial,
    y conserva ese factor al envejecer. Las mujeres nacidas desde 2023
    ya reducidas tienen menos hijos (eco de cohortes).

4.  Mortalidad y migración son las de la proyección oficial. Las
    cohortes nacidas hasta 2022 y todos los años hasta 2022 no cambian.

Niveles: el nacional cubre 2023-2050; las provincias usan su propio
diferencial de nacimientos (promedio 2024-2025) y se reescalan para
sumar el total nacional por edad; los cantones heredan el factor de su
provincia para cada edad simple. El nacional por sexo y área de
2023-2035 se obtiene sumando las provincias. Los factores quinquenales
se ponderan con las edades simples de cada sexo y área. Las parroquias
reciben el factor de su cantón calculado sobre ambas áreas, por sexo y
grupo quinquenal. Las sumas territoriales pueden diferir por el
redondeo.

Estos escenarios **no son cifras oficiales**. Los pisos de TGF son
supuestos de pobecu, los escenarios bayesianos dependen del modelo de la
ONU y 2025 son cifras provisionales del INEC. Los modelos de
[`pob_ajustar()`](https://f-slg.github.io/pobecu/reference/pob_ajustar.md)
y
[`pob_estimar()`](https://f-slg.github.io/pobecu/reference/pob_estimar.md)
se entrenan siempre con las cifras oficiales. Los scripts que generan
los factores y la verificación de la mortalidad están en
`validacion/estadisticas-vitales/` del repositorio.

## See also

[`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md)

## Examples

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

# Población nacional con y sin ajuste
oficial <- poblacion("nacional", anio = c(2030, 2035, 2050))
central <- poblacion("nacional", anio = c(2030, 2035, 2050),
                     escenario = "fecundidad_central")
#> Nota: los escenarios de fecundidad y mortalidad son una estimación de pobecu con los nacimientos y las defunciones registrados por el INEC; no son cifras oficiales. Ver ?pob_escenarios y ?pob_mortalidad. (Este aviso se muestra una vez por sesión.)
data.frame(anio = oficial$anio, oficial = oficial$poblacion,
           central = central$poblacion)
#>   anio  oficial  central
#> 1 2030 18815497 18545159
#> 2 2035 19515303 18991338
#> 3 2050 21141923 19690050
```
