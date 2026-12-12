# Figuras en inglés del artículo del sitio
# vignettes/articles/registered-fertility.Rmd.
#
# Usa el mismo código que las figuras en español, para que los cálculos no se
# dupliquen: lee 08_bayestfr_figuras.R y el bloque de la figura de
# 10_bayestfr_provincias_poblacion.R, sustituye los textos y los ejecuta. Si un
# texto en español cambió y ya no se encuentra, el script se detiene.
#
# Se ejecuta desde la raíz del repositorio:
#   Rscript data-raw/13_figuras_articulo_en.R

dir_val <- file.path("validacion", "estadisticas-vitales")
dir_en <- file.path("vignettes", "articles", "figuras", "en")
dir.create(dir_en, showWarnings = FALSE, recursive = TRUE)

traducir <- function(codigo, tabla) {
  for (i in seq_along(tabla)) {
    es <- names(tabla)[i]
    if (!grepl(es, codigo, fixed = TRUE)) stop("Texto no encontrado: ", es)
    codigo <- gsub(es, tabla[[i]], codigo, fixed = TRUE)
  }
  codigo
}

# 1. Abanico, validación y convergencia (08) ------------------------------

codigo <- paste(readLines(file.path(dir_val, "08_bayestfr_figuras.R"),
                          encoding = "UTF-8"), collapse = "\n")
codigo <- traducir(codigo, c(
  'dir_fig <- file.path("man", "figures")' = 'dir_fig <- dir_en',
  'decimal.mark = ","' = 'decimal.mark = "."',
  'INEC (oficial)' = 'INEC (official)',
  '"Constante"' = '"Constant"',
  '"Baja"' = '"Low"',
  'TGF registrada\\n(INEC)' = 'Registered TFR\\n(INEC)',
  'bayesTFR: mediana e intervalos\\ndel 50, 80 y 95 %' =
    'bayesTFR: median and 50%,\\n80% and 95% intervals',
  'Ecuador: la fecundidad seguirá por debajo de lo que supone el INEC' =
    'Ecuador: fertility is projected to stay below the INEC assumption',
  'Tasa global de fecundidad (hijos por mujer), registrada hasta %d ' =
    'Total fertility rate (children per woman), registered up to %d ',
  'y proyectada con bayesTFR (62 000 iteraciones, 7 cadenas)' =
    'and projected with bayesTFR (62,000 iterations, 7 chains)',
  'Hijos por mujer' = 'Children per woman',
  '2020-2021 (COVID-19) sin dato: se excluyen del ajuste. ' =
    '2020-2021 (COVID-19): no data, excluded from the fit. ',
  'Escala de registro (TGF de WPP 2024 × 0,9695)' =
    'Registration scale (WPP 2024 TFR × 0.9695)',
  'Fuente: INEC, Estadísticas Vitales; ONU, WPP 2024; ' =
    'Source: INEC, Vital Statistics; UN, WPP 2024; ',
  'cálculos propios con bayesTFR (Ševčíková, Alkema y Raftery)' =
    'own calculations with bayesTFR (Ševčíková, Alkema and Raftery)',
  'Datos hasta %d · error medio: bayesTFR' = 'Data up to %d · mean error: bayesTFR',
  'Registrada, usada en el ajuste' = 'Registered, used in the fit',
  'Registrada, retenida (a predecir)' = 'Registered, held out (to predict)',
  '2020-2021, excluida' = '2020-2021, excluded',
  'Validación fuera de muestra: la TGF cayó más rápido de lo que esperaba bayesTFR' =
    'Out-of-sample validation: the TFR fell faster than bayesTFR expected',
  'Banda: intervalo del 80 % de bayesTFR; línea azul: mediana.' =
    'Band: bayesTFR 80% interval; blue line: median.',
  'Error medio: error absoluto medio en hijos por mujer en los años retenidos' =
    'Mean error: mean absolute error in children per woman over the held-out years',
  'Cada corte vuelve a estimar el modelo con todos los países truncados en ese año ' =
    'Each cut-off re-estimates the model with every country truncated at that year ',
  '(10 000 iteraciones, 8 cadenas). Escala de registro.' =
    '(10,000 iterations, 8 chains). Registration scale.',
  'Central: desde la TGF del corte, semivida de 5 años hacia un piso de 1,20; piso y semivida se fijaron ' =
    'Central: from the TFR at the cut-off, 5-year half-life towards a floor of 1.20; both were set ',
  'conociendo 2025,\\nasí que su ventaja no es del todo fuera de muestra (tampoco la del INEC, ' =
    'knowing 2025,\\nso its advantage is not fully out of sample (nor is that of INEC, ',
  'Revisión 2024, en el corte 2019)' = 'Revision 2024, for the 2019 cut-off)',
  'Fase II (parámetros mundiales)' = 'Phase II (world parameters)',
  'Fase III (fecundidad baja, por país)' = 'Phase III (low fertility, by country)',
  'umbral 1,1' = 'threshold 1.1',
  'Convergencia: %d de %d parámetros superan el umbral de Gelman-Rubin' =
    'Convergence: %d of %d parameters exceed the Gelman-Rubin threshold',
  'R-hat por parámetro identificado; 1 indica que las cadenas exploran la misma distribución' =
    'R-hat by identified parameter; 1 means the chains explore the same distribution',
  'R-hat (diagnóstico de Gelman-Rubin)' = 'R-hat (Gelman-Rubin diagnostic)',
  'Fase II: 62 000 iteraciones × 8 cadenas (cadena 7 excluida por quedar atascada, ' =
    'Phase II: 62,000 iterations × 8 chains (chain 7 excluded because it got stuck, ',
  'z = 66,8). Fase III: 200 000 iteraciones × 8 cadenas.' =
    'z = 66.8). Phase III: 200,000 iterations × 8 chains.',
  'Se omiten los parámetros no identificados (alpha, gamma de Ecuador), ' =
    'Non-identified parameters (alpha, gamma for Ecuador) are omitted, ',
  'que bayesTFR no usa para juzgar la convergencia.' =
    'as bayesTFR does not use them to judge convergence.'
))
eval(parse(text = codigo, encoding = "UTF-8"))

# 2. Menores de 5 años por provincia (10) ---------------------------------

lineas <- readLines(file.path(dir_val, "10_bayestfr_provincias_poblacion.R"),
                    encoding = "UTF-8")
ini <- grep("^# Figura: diferencia de menores de 5", lineas)
fin <- grep("^ggsave\\(.*bayestfr_provincias_menores5\\.png", lineas)
stopifnot(length(ini) == 1, length(fin) == 1, fin > ini)
codigo <- traducir(paste(lineas[ini:fin], collapse = "\n"), c(
  'file.path(dir_res, "bayestfr_provincias_menores5.png")' =
    'file.path(dir_en, "bayestfr_provincias_menores5.png")',
  'decimal.mark = ","), " %"' = 'decimal.mark = "."), "%"',
  'bayesTFR (mediana e intervalo del 80 %)' = 'bayesTFR (median and 80% interval)',
  'Escenario central de pobecu' = 'pobecu central scenario',
  'Menores de 5 años en 2030: diferencia frente a la proyección del INEC' =
    'Children under 5 in 2030: difference from the INEC projection',
  'bayesTFR por provincia (Scale-AR(1)) frente al diferencial fijo de 2024-2025 del escenario central' =
    'bayesTFR by province (Scale-AR(1)) versus the fixed 2024-2025 differential of the central scenario',
  'Fuente: INEC, Estadísticas Vitales y proyección de población (Revisión 2024); cálculos propios con bayesTFR.' =
    'Source: INEC, Vital Statistics and population projection (Revision 2024); own calculations with bayesTFR.'
))
suppressPackageStartupMessages(library(dplyr))
comp <- read.csv(file.path(dir_val, "resultados", "bayestfr_provincias_menores5.csv"))
eval(parse(text = codigo, encoding = "UTF-8"))
message("Guardada ", file.path(dir_en, "bayestfr_provincias_menores5.png"))
