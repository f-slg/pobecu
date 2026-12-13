#' Escenarios ajustados por la fecundidad registrada
#'
#' Describe los escenarios que acepta el argumento `escenario` de
#' [poblacion()], [pob_unir()], [pob_tasa()] y [pob_mapa()], y devuelve sus
#' supuestos de fecundidad.
#'
#' La proyección oficial del INEC (Revisión 2024) supone una tasa global de
#' fecundidad (TGF, hijos por mujer) cercana a 1,6 entre 2025 y 2050. Los
#' nacimientos registrados por el INEC muestran una caída más rápida: en 2024
#' y 2025 nacieron entre un 12 % y un 14 % menos niños de los que implica la
#' proyección. Los escenarios de pobecu corrigen esa diferencia:
#'
#' 1. Las tasas de fecundidad por edad simple de la madre se calculan con los
#'    nacimientos registrados (Estadísticas de Nacidos Vivos del INEC, mejor
#'    cifra disponible de cada año) y las mujeres de la proyección oficial.
#'    Los años 2020 y 2021 (COVID-19) se excluyen.
#' 2. En 2023-2025 se usan los nacimientos registrados. Desde 2026 la TGF
#'    sigue una de tres variantes: `"fecundidad_constante"` (se mantiene en el
#'    nivel de 2025), `"fecundidad_central"` (converge a 1,20) y
#'    `"fecundidad_baja"` (converge a 1,00); en las dos últimas recorre la
#'    mitad de la distancia al piso cada 5 años. El calendario por edad es el
#'    de 2023-2025.
#'
#'    Los escenarios bayesianos usan la TGF proyectada con bayesTFR, el modelo
#'    con el que la División de Población de las Naciones Unidas proyecta la
#'    fecundidad de todos los países, alimentado con la TGF registrada de
#'    Ecuador (8 cadenas de 62 000 iteraciones, 2000 trayectorias):
#'    `"fecundidad_bayesiana"` sigue la mediana de cada año, y
#'    `"fecundidad_bayesiana_p10"` y `"fecundidad_bayesiana_p90"`, los
#'    percentiles 10 y 90 de la TGF, que delimitan su intervalo del 80 %.
#'    El percentil 10 está calibrado: en una evaluación fuera de muestra en 112 países con
#'    TGF baja (cortes 2019 y 2022), el límite inferior de bayesTFR quedó
#'    corto, así que su distancia a la mediana se multiplica por 1,24 (TGF de
#'    0,96 en 2035 en lugar de 1,03). El percentil 90 no se modifica. Cada uno se
#'    calcula como una trayectoria de TGF más. Por eso sus cifras de
#'    población se pueden sumar entre territorios y sirven como límites
#'    aproximados para la población. En una validación fuera de muestra con
#'    cortes en 2019 y 2022, bayesTFR subestimó la caída de 2022-2025. Su
#'    mediana es una referencia alta para Ecuador. Para planificar, se puede
#'    usar `"fecundidad_central"` como supuesto de trabajo y contrastarlo con
#'    las otras trayectorias. Su piso y semivida se eligieron conociendo 2025.
#' 3. Cada cohorte nacida desde 2023 se escala por el cociente entre los
#'    nacimientos del escenario y los implícitos en la proyección oficial, y
#'    conserva ese factor al envejecer. Las mujeres nacidas desde 2023 ya
#'    reducidas tienen menos hijos (eco de cohortes).
#' 4. Mortalidad y migración son las de la proyección oficial. Las cohortes
#'    nacidas hasta 2022 y todos los años hasta 2022 no cambian.
#'
#' Niveles: el nacional cubre 2023-2050; las provincias usan su propio
#' diferencial de nacimientos (promedio 2024-2025) y se reescalan para sumar
#' el total nacional por edad; los cantones heredan el factor de su provincia
#' para cada edad simple. El nacional por sexo y área de 2023-2035 se
#' obtiene sumando las provincias. Los factores quinquenales se ponderan
#' con las edades simples de cada sexo y área. Las parroquias reciben el
#' factor de su cantón calculado sobre ambas áreas, por sexo y grupo
#' quinquenal. Las sumas territoriales pueden diferir por el redondeo.
#'
#' Estos escenarios **no son cifras oficiales**. Los pisos de TGF son
#' supuestos de pobecu, los escenarios bayesianos dependen del modelo de la
#' ONU y 2025 son cifras provisionales del INEC. Los modelos
#' de [pob_ajustar()] y [pob_estimar()] se entrenan siempre con las cifras
#' oficiales. Los scripts que generan los factores y la verificación de la
#' mortalidad están en `validacion/estadisticas-vitales/` del repositorio.
#'
#' @return Un `data.frame` con una fila por escenario: `escenario`,
#'   `tgf_piso` (nivel al que converge la TGF; `NA` en los escenarios
#'   bayesianos, que no tienen piso) y la TGF de 2025, 2030, 2035,
#'   2040 y 2050. En `"oficial"` es la TGF implícita en la proyección del
#'   INEC; en los demás, la de nacimientos registrados (2025) y la supuesta
#'   después. Las TGF están en la escala de los nacimientos registrados.
#' @seealso [poblacion()]
#' @export
#' @examples
#' pob_escenarios()
#'
#' # Población nacional con y sin ajuste
#' oficial <- poblacion("nacional", anio = c(2030, 2035, 2050))
#' central <- poblacion("nacional", anio = c(2030, 2035, 2050),
#'                      escenario = "fecundidad_central")
#' data.frame(anio = oficial$anio, oficial = oficial$poblacion,
#'            central = central$poblacion)
pob_escenarios <- function() {
  res <- .esc_supuestos
  attr(res, "parametros") <- NULL
  attr(res, "control") <- NULL
  res$tgf_piso <- round(res$tgf_piso, 2)
  res
}

.pobecu_escenarios <- c("oficial", "fecundidad_constante", "fecundidad_central",
                        "fecundidad_baja", "fecundidad_bayesiana",
                        "fecundidad_bayesiana_p10", "fecundidad_bayesiana_p90")

.validar_escenario <- function(escenario) {
  if (!is.character(escenario) || length(escenario) != 1L || is.na(escenario) ||
      !escenario %in% .pobecu_escenarios) {
    stop("`escenario` debe ser uno de: ",
         paste0("\"", .pobecu_escenarios, "\"", collapse = ", "),
         ". Ver ?pob_escenarios.", call. = FALSE)
  }
  escenario
}

# Multiplica `poblacion` por el factor del escenario. `d` es una tabla interna
# de poblacion() (codigo, anio, sexo, area y edad_inicio, que en edades simples es la
# edad). Las claves sin factor son cohortes no corregidas (factor 1); una unidad
# del periodo ajustado sin ningun factor indica tablas desactualizadas.
.aplicar_escenario <- function(d, nivel, escenario, fuente) {
  if (escenario == "oficial" || !nrow(d)) return(d)
  simple <- fuente == "simple"
  tabla <- if (simple) .esc_simple else .esc_quinquenal
  nivel_f <- if (nivel == "parroquia") "canton" else nivel
  f <- tabla[tabla$escenario == escenario & tabla$nivel == nivel_f, , drop = FALSE]
  codigo <- if (nivel == "parroquia") substr(d$codigo, 1, 4) else as.character(d$codigo)

  en_periodo <- d$anio %in% f$anio
  faltan <- setdiff(unique(codigo[en_periodo]), f$codigo)
  if (length(faltan)) {
    stop("No hay factores del escenario \"", escenario, "\" para ",
         length(faltan), " unidad(es) del nivel ", nivel_f, ": ",
         paste(utils::head(faltan, 5), collapse = ", "),
         if (length(faltan) > 5) ", ...", ". Las tablas de escenarios no ",
         "corresponden a los datos de poblaci\u00f3n.", call. = FALSE)
  }

  edad_f <- if (simple) f$edad else f$edad_inicio
  clave_f <- paste(f$codigo, f$anio, f$sexo, f$area, edad_f)
  area <- if (simple && nivel != "nacional") "total" else d$area
  clave_d <- paste(codigo, d$anio, d$sexo, area, d$edad_inicio)
  factor <- f$factor[match(clave_d, clave_f)]
  if (all(is.na(factor))) return(d)
  factor[is.na(factor)] <- 1
  d$poblacion <- as.numeric(d$poblacion) * factor
  .aviso_escenario()
  d
}

.aviso_escenario <- function() {
  if (isTRUE(.pobecu_env$aviso_escenario)) return(invisible())
  .pobecu_env$aviso_escenario <- TRUE
  message("Nota: los escenarios de fecundidad y mortalidad son una estimaci\u00f3n de ",
          "pobecu con los nacimientos y las defunciones registrados por el INEC; ",
          "no son cifras oficiales. Ver ?pob_escenarios y ?pob_mortalidad. ",
          "(Este aviso se muestra una vez por sesi\u00f3n.)")
}
