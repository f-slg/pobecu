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
| `funciones_escenario.R` | Funciones comunes de 02 y 03. |

`data-raw/10_escenarios_fecundidad.R` ejecuta 01 y 03 y guarda en
`R/sysdata.rda` los factores que usa el paquete.

Los años 2020 y 2021 (COVID-19) se excluyen de todo ajuste. Los insumos del
INEC (`insumos/`) y los archivos pesados de `resultados/` (`*.rds`, `*.gz`) no
se versionan; se regeneran al ejecutar los scripts. Requieren `dplyr`, `tidyr`,
`readxl`, `ggplot2` y `scales`, y el archivo de edades simples del INEC en
`data-raw/build/` (ver `data-raw/01_preparar_datos.R`).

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
