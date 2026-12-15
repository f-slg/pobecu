# Changelog

## pobecu 0.4.99.1

Primera candidata a 0.5.0, etiqueta `v0.5.0-rc1`. La versión estable de
CRAN sigue siendo 0.4.0. Los gráficos exclusivos de la web y de las
guías externas se conservan en GitHub y se excluyen del archivo fuente
para R.

- [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md) y
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md)
  admiten `area = TRUE` para denominadores urbanos y rurales de
  provincias y cantones de 2010 a 2035. Advierten cuando la tabla
  contiene estratos sin usar o el año fijo difiere de la columna `anio`.
  Con `estricto = TRUE` se rechazan también las claves duplicadas y las
  filas sin correspondencia.

- `procedencia = TRUE` permite rastrear el origen de cada denominador en
  [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) y
  [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md).
  Las uniones y tasas incluyen `anio_denominador`. Las filas sin
  población asignada conservan `NA` en los campos de procedencia.

- El ejemplo de tasas parroquiales agrupa casos tras homologar códigos y
  verifica las unidades censales reportadas antes de calcular la tasa
  cantonal. Un sexto script y la viñeta de metodología ilustran el
  ajuste directo por edad con casos ficticios y el estándar nacional de
  2025.

- Los escenarios de fecundidad ponderan cada factor quinquenal por sexo
  y área. Las edades simples y los grupos quinquenales coinciden salvo
  por el redondeo. Entre 2023 y 2035, el total nacional por sexo, área y
  edad se obtiene sumando las provincias. Las parroquias usan el factor
  de su cantón ponderado sobre ambas áreas.

- `poblacion(procedencia = TRUE)` incluye el origen de cada cifra, la
  revisión del INEC, las opciones de fecundidad y mortalidad y la
  versión de pobecu. El script de exportación incluye esas columnas en
  CSV y Excel.

- La documentación presenta `"fecundidad_central"` como un supuesto de
  planificación. Las trayectorias `p10` y `p90` siguen los percentiles
  de la TGF y dan límites aproximados para la población.

- README en español y en inglés: nueva sección de ejercicios resueltos
  que rehacen paso a paso las cifras de los escenarios (nacimientos
  implícitos, TGF, variantes, factor de una cohorte, coherencia
  territorial, calibración, validación, mortalidad y una cobertura), con
  un resumen de qué se hizo, cómo y con qué resultado, y la
  sensibilidad. El README en inglés incluye ahora el método completo de
  los escenarios (`data-raw/14_ejercicios_en.R` ejecuta sus ejercicios).

- Documentación: se corrige la descripción del desvío de mortalidad de
  65 y más años (las defunciones registradas son un 8 % menos que las
  supuestas; antes decía que las supuestas eran un 8 % más) y el límite
  inferior sin calibrar de bayesTFR en 2030 (1,13, no 1,14). Los
  cálculos y los datos no cambian.

- Nuevo artículo del sitio web, «Escenarios ajustados por la fecundidad
  registrada: método y validación»: el problema, los escenarios
  deterministas, el contraste con bayesTFR (convergencia y
  reproducción), la validación fuera de muestra, la calibración, la
  sensibilidad, las provincias y parroquias, la mortalidad, qué
  escenario usar, limitaciones y referencias. En español y en inglés
  («Scenarios adjusted to registered fertility: method and validation»).
  Solo está en el sitio; no se instala con el paquete.

- README: nueva sección «Ejemplos de los scripts» con la figura o la
  salida de cada script de `inst/scripts` y su código en un bloque
  desplegable (`data-raw/12_ejemplos_scripts.R` la regenera).

- Nuevo script de uso `inst/scripts/05_menores_un_anio.R`. Compara los
  menores de 1 año de la proyección oficial con los de los escenarios,
  con el intervalo del 80 %, los nacimientos registrados y la diferencia
  por provincia o cantón.

- Nuevo argumento `mortalidad` en
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
  [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) y
  [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md):
  `"oficial"` (por defecto) o `"registrada"`, que corrige la mortalidad
  de 65 y más años con las defunciones registradas. En 2022-2024 las
  registradas son un 8 % menos que las que supone la proyección; el
  desvío se reduce a la mitad cada 5 años. La población de 80 y más años
  aumenta un 2,4 % en 2030 y un 2,2 % en 2035; la total, menos de un 0,1
  %. Se combina con cualquier escenario de fecundidad. Nueva función
  [`pob_mortalidad()`](https://f-slg.github.io/pobecu/reference/pob_mortalidad.md)
  con el supuesto.

- Nuevos escenarios probabilísticos `"fecundidad_bayesiana"`,
  `"fecundidad_bayesiana_p10"` y `"fecundidad_bayesiana_p90"` en
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
  [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) y
  [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md):
  la TGF sigue la mediana y los percentiles 10 y 90 de bayesTFR (el
  modelo de fecundidad de la ONU, alimentado con la TGF registrada; 62
  000 iteraciones), que delimitan el intervalo del 80 %. El percentil 10
  está calibrado con una evaluación fuera de muestra en 112 países con
  TGF baja (su distancia a la mediana se multiplica por 1,24). Se
  construyen como los demás escenarios, así que todos los niveles suman
  entre sí.
  [`pob_escenarios()`](https://f-slg.github.io/pobecu/reference/pob_escenarios.md)
  los describe (`tgf_piso` es `NA`). Los escenarios existentes no
  cambian. La validación fuera de muestra indica que la mediana es una
  referencia alta; para planificar se sigue recomendando
  `"fecundidad_central"`.

- Diagnóstico de los nacimientos registrados por parroquia (2023-2025,
  `12_parroquias_nacimientos.R`). Las cabeceras registran más
  nacimientos de los estimados y las parroquias rurales menos, pero la
  brecha ya existía en 2023 y se atribuye a la residencia declarada. Los
  escenarios mantienen en cada parroquia el factor de su cantón.

- bayesTFR por provincia (`09_bayestfr_provincias.R` y
  `10_bayestfr_provincias_poblacion.R`): el escenario central cae dentro
  del intervalo del 80 % en las 24 provincias.

- Scripts listos para usar en `inst/scripts/` (se abren con
  `system.file("scripts", package = "pobecu")`): coberturas de
  vacunación con dos denominadores, tasas parroquiales con intervalos
  exactos y tasa cantonal, comparación de escenarios en un territorio y
  exportación de los cuatro niveles a CSV y Excel. La sección 15 del
  README los describe.

- bayesTFR con la configuración de la ONU: 8 cadenas de 62 000
  iteraciones en la fase II y 200 000 en la fase III; ninguno de los 112
  parámetros identificados supera 1,1 en el diagnóstico de Gelman-Rubin.
  Nuevo `07_bayestfr_validacion.R` (validación fuera de muestra con
  cortes en 2019 y 2022: bayesTFR subestimó la caída de 2022-2025) y
  `08_bayestfr_figuras.R`.

- README: la sección 14 añade el flujo de cálculo, la especificación del
  modelo, la convergencia, la validación fuera de muestra y tres figuras
  nuevas (abanico, validación y convergencia).

- Nueva prueba en `validacion/estadisticas-vitales/`
  (`05_bayestfr_simulacion.R` y `06_bayestfr_comparacion.R`): proyección
  probabilística de la TGF con bayesTFR, el modelo de la ONU, alimentado
  con la TGF registrada de Ecuador. No cambia el paquete; la hoja de
  ruta para incorporarlo está en el issue
  [\#21](https://github.com/f-slg/pobecu/issues/21).

- README: la sección 14 detalla los nacimientos registrados frente a la
  proyección, qué edades y años cambian en cada escenario, cuál usar
  según el análisis, el contraste con bayesTFR (tablas y figura) y la
  hoja de ruta hacia la 0.5.0; el README en inglés lo resume.
  `03_fecundidad.R` y `06_bayestfr_comparacion.R` copian a
  `man/figures/` las figuras que muestra el README.

## pobecu 0.4.0

CRAN release: 2026-12-08

- Nuevos escenarios ajustados por la fecundidad registrada:
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
  [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) y
  [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)
  aceptan `escenario = "fecundidad_constante"`, `"fecundidad_central"` o
  `"fecundidad_baja"` (por defecto, `"oficial"`). Corrigen las cohortes
  nacidas desde 2023 con los nacimientos registrados por el INEC (TGF de
  1,41 en 2025, frente a cerca de 1,6 en la proyección oficial) y, desde
  2026, con tres supuestos de fecundidad. Mortalidad y migración son las
  del INEC. Cubren 2023-2050 en el nivel nacional y 2023-2035 en
  provincias, cantones y parroquias, y todos los niveles suman entre sí.
  No son cifras oficiales; un aviso lo recuerda una vez por sesión.
- Nueva
  [`pob_escenarios()`](https://f-slg.github.io/pobecu/reference/pob_escenarios.md):
  supuestos de fecundidad de cada escenario y documentación del método.
- Nueva carpeta `validacion/estadisticas-vitales/` en el repositorio:
  comparación de nacimientos y defunciones registrados con la proyección
  del INEC, construcción de los escenarios y verificación de la
  mortalidad (excluye 2020-2021 por la pandemia).
- README: nueva sección 14 con la comparación entre la proyección
  oficial y los escenarios de pobecu.

## pobecu 0.3.1

CRAN release: 2026-11-14

- Los datos por edad simple se verifican: la descarga se comprueba con
  una huella MD5, se guarda con un nombre temporal y se renombra al
  terminar, y el archivo en caché se comprueba la primera vez que se usa
  en cada sesión. Un archivo incompleto ya no bloquea el paquete con el
  error “formato de entrada desconocido”: se descarga de nuevo. Los
  archivos de
  [`pobecu_usar_carpeta()`](https://f-slg.github.io/pobecu/reference/pobecu_usar_carpeta.md)
  no se verifican, y si no se pueden leer se explica.
- [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md) y
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md)
  indican en la advertencia cuántas filas quedan sin población por el
  código, por el año o por el sexo o la edad.
- [`formatear_codigo()`](https://f-slg.github.io/pobecu/reference/formatear_codigo.md)
  devuelve `NA`, con advertencia, en lugar de inventar la provincia
  `"00"`: `"01"` como cantón ya no se convierte en `"0001"`. Además, los
  números grandes ya no pasan por notación científica (`100000` se
  mostraba como `1e+05`).
- Los filtros `provincia` y `canton` explican el error cuando reciben
  `NA` o un texto vacío, `sexo` y `area` cuando no son `TRUE` o `FALSE`,
  y `buscar_pob(NA)` devuelve una tabla sin filas.
- [`normalizar_nombre()`](https://f-slg.github.io/pobecu/reference/normalizar_nombre.md)
  conserva la letra base de otras vocales acentuadas y de la cedilla
  (`à`, `ê`, `ã`, `ç`…), que antes se convertían en espacios.
- [`formatear_codigo()`](https://f-slg.github.io/pobecu/reference/formatear_codigo.md)
  y
  [`normalizar_nombre()`](https://f-slg.github.io/pobecu/reference/normalizar_nombre.md)
  se comportan igual que las de geoecu 0.4.2, y una prueba lo comprueba
  cuando geoecu está instalado.
- `citation("pobecu")` incluye el DOI del paquete en CRAN
  (<https://doi.org/10.32614/CRAN.package.pobecu>) y el ORCID del autor,
  que también figura en `DESCRIPTION`. Nuevo `CITATION.cff` en el
  repositorio.

## pobecu 0.3.0

CRAN release: 2026-11-07

- [`pob_ajustar()`](https://f-slg.github.io/pobecu/reference/pob_ajustar.md)
  y
  [`pob_estimar()`](https://f-slg.github.io/pobecu/reference/pob_estimar.md)
  construyen escenarios 1900-2100 para 24 provincias, 221 cantones y
  1042 unidades parroquiales, coherentes con el total nacional. Modelo
  estructural en logaritmos y participaciones CLR, extrapolación
  amortiguada, bandas Monte Carlo condicionales, diagnósticos y
  referencias conservadas. No representan jurisdicciones históricas.

- [`pob_estimar()`](https://f-slg.github.io/pobecu/reference/pob_estimar.md)
  usa una semilla propia para cada grupo territorial, derivada de
  `semilla`, y solo simula las ramas que contienen los territorios
  pedidos: una consulta por provincia o cantón tarda menos de un segundo
  en lugar de unos 30. Las estimaciones puntuales no cambian y las
  bandas de un territorio son las mismas se pida solo o con el resto.

- Metodología técnica, validación temporal en ambos sentidos, análisis
  de sensibilidad y gráficos reproducibles en el README.

- [`homologar_parroquia()`](https://f-slg.github.io/pobecu/reference/homologar_parroquia.md)
  ya no convierte el sufijo `00`, que no existe, en la cabecera cantonal
  (por ejemplo, `110100` daba `110150` y la tasa se calculaba con otro
  denominador sin aviso). Ahora se deja igual y
  [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md)
  lo informa como no encontrado.

- [`normalizar_nombre()`](https://f-slg.github.io/pobecu/reference/normalizar_nombre.md)
  y las búsquedas por nombre reconocen los textos con tildes como
  caracteres combinados (Unicode NFD), habituales al copiar de algunos
  sistemas: “Cañar” ya no se convierte en `CAN AR`.

- [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md)
  interpreta correctamente columnas de años de tipo factor y rechaza
  años decimales o no finitos, sin truncarlos silenciosamente.

- [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md) y
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md)
  conservan las tablas vacías.

- [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md)
  devuelve `NA_real_` con advertencia cuando la población es cero.
  Valida numeradores numéricos no negativos y una base finita positiva;
  conserva `NA` y admite numeradores ponderados fraccionarios.

- Nuevas pruebas de regresión para esos casos.

- Auditoría reproducible contra los Excel originales del INEC, mediante
  un lector independiente del proceso de construcción, y evidencias en
  `validacion/`.

- README generado desde R Markdown con resultados reales, seis gráficos,
  interpretación y ejemplos completos. Incluye un guion R y un generador
  HTML.

- [`pob_fuentes()`](https://f-slg.github.io/pobecu/reference/pob_fuentes.md)
  devuelve un objeto de clase `pob_fuentes`; la información sobre
  versión y fuentes se muestra con su método
  [`print()`](https://rdrr.io/r/base/print.html).

- Requiere geoecu 0.4.1 o posterior (en Suggests), cuya superficie
  `area_km2` se calcula con una proyección de igual área; la `densidad`
  de
  [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)
  usa esas superficies corregidas.

## pobecu 0.2.0

CRAN release: 2026-11-07

### Compatibilidad con geoecu 0.4.0

geoecu 0.4.0 usa la Organización Territorial del Estado del CONALI
(2026), con 223 cantones y sin parroquias urbanas; pobecu sigue usando
las unidades del Censo 2022 (221 cantones y 1042 parroquias), que son
las de las proyecciones del INEC. Para que ambos paquetes encajen:

- [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)
  convierte la capa de geoecu a las unidades del censo antes de unir la
  población. Los cantones Borbón y Sevilla Don Bosco se dibujan dentro
  de Eloy Alfaro y Morona, y las parroquias creadas después del censo
  dentro de la parroquia que las contenía, así que no quedan territorios
  sin población ni densidades infladas. Las zonas en estudio se
  conservan con `poblacion = NA`. Sigue funcionando con geoecu 0.3.0.
- Nueva función
  [`agrupar_unidades()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md),
  para capas de cantones y de parroquias. Reemplaza a
  [`agrupar_cabeceras()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md),
  que se mantiene como alias.
- [`homologar_parroquia()`](https://f-slg.github.io/pobecu/reference/homologar_parroquia.md)
  convierte también los códigos del CONALI que no existen en el censo
  (Borbón, Sevilla Don Bosco, Bella Vista, Sosote, Shuar Pastaza, Juan
  Montalvo, La Magdalena, La Primavera y Miss Ecuador).
- Nueva función
  [`homologar_canton()`](https://f-slg.github.io/pobecu/reference/homologar_canton.md)
  (`0809` -\> `0802`, `1413` -\> `1401`).
- [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md)
  y [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)
  aceptan los cantones Borbón y Sevilla Don Bosco en el filtro `canton`
  y avisan de que se usa el cantón del censo.
- [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md) y
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md)
  rechazan los códigos de cantón o parroquia del CONALI que hay que
  convertir y agregar antes, en lugar de dejar la población en `NA`.
- **Cambio incompatible:** la columna `tipo` de `dpa_pob` usa los mismos
  valores que geoecu: `"cabecera cantonal"` y `"parroquia rural"` (antes
  `"cabecera"` y `"rural"`).
- `data-raw/01_preparar_datos.R` funciona con el catálogo de geoecu
  0.4.0, y el nuevo `data-raw/06_equivalencias_conali.R` comprueba la
  tabla de equivalencias con
  [`geoecu::dpa_equivalencias`](https://f-slg.github.io/geoecu/reference/dpa_equivalencias.html).
- La viñeta “Mapas de población con geoecu” explica las diferencias
  entre ambas divisiones territoriales.

## pobecu 0.1.0

- Primera versión.
- Estimaciones y proyecciones oficiales del INEC, Revisión 2024 (con
  áreas, 2025): nacional 1950-2050, provincial 1990-2035 y cantonal
  2010-2035, por sexo, edad y área urbana/rural.
- Estimación parroquial 2010-2035 (1042 parroquias del Censo 2022)
  coherente con la proyección cantonal oficial.
- Funciones
  [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md),
  [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md),
  [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md),
  [`homologar_parroquia()`](https://f-slg.github.io/pobecu/reference/homologar_parroquia.md),
  [`buscar_pob()`](https://f-slg.github.io/pobecu/reference/buscar_pob.md)
  y
  [`pob_fuentes()`](https://f-slg.github.io/pobecu/reference/pob_fuentes.md).
- Integración con geoecu:
  [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md)
  (capa `sf` con población y densidad) y
  [`agrupar_cabeceras()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md)
  (fusiona parroquias urbanas en su cabecera cantonal).
- Viñetas `metodologia` y `pobecu-geoecu`.
- Logo.
