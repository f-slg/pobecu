#' Escenario de mortalidad registrada
#'
#' Describe el argumento `mortalidad` de [poblacion()], [pob_unir()],
#' [pob_tasa()] y [pob_mapa()] y devuelve su supuesto.
#'
#' Desde los 65 años la migración es pequeña, así que las defunciones que
#' supone la proyección oficial del INEC (Revisión 2024) se pueden obtener
#' siguiendo a cada cohorte de un año al siguiente. Comparadas con las
#' defunciones registradas (Estadísticas de Defunciones Generales del INEC,
#' con el subregistro calibrado en 2015-2019), son mayores: en 2022-2024 las
#' registradas de 65 y más años son alrededor de un 8 % menos.
#'
#' Con `mortalidad = "registrada"`, las tasas de mortalidad de 65 y más años
#' de la proyección se reducen en ese desvío. Como solo hay dos años sin
#' COVID-19 para medirlo, el desvío se reduce a la mitad cada 5 años (4 % en
#' 2027, 1,3 % en 2035). Cada cohorte se multiplica por el cambio acumulado de
#' su supervivencia desde 2022-2023; el factor es el mismo en todos los
#' niveles territoriales y solo cambia las edades de 65 y más años desde 2023.
#' Los factores quinquenales se ponderan con la estructura nacional de
#' edades simples. Aproximan el ajuste de cada territorio y área.
#'
#' Efecto en el país: la población de 80 y más años aumenta un 2,4 % en 2030,
#' un 2,2 % en 2035 y un 0,7 % en 2050; la de 65 y más años, menos de un 1 %;
#' la total, menos de un 0,1 %.
#'
#' Se combina con cualquier `escenario` de fecundidad: la fecundidad cambia
#' las cohortes nacidas desde 2023 y la mortalidad las de 65 y más años, que
#' no se cruzan dentro del horizonte de la proyección.
#'
#' Al igual que los escenarios de fecundidad, no son cifras oficiales. El
#' cálculo está en `validacion/estadisticas-vitales/14_mortalidad_escenario.R`
#' del repositorio de pobecu.
#'
#' @return Un `data.frame` de una fila: edad desde la que se corrige
#'   (`edad_min`), desvío inicial (`desvio_inicial`, proporción de
#'   defunciones de más en la proyección), semivida en años (`semivida`),
#'   desvío en 2035 y 2050 y periodos medidos.
#' @seealso [poblacion()], [pob_escenarios()]
#' @export
#' @examples
#' pob_mortalidad()
#' # Población de 80 y más años en 2030, oficial y con mortalidad registrada
#' poblacion("nacional", anio = 2030, edad = c(0, 80))
#' poblacion("nacional", anio = 2030, edad = c(0, 80), mortalidad = "registrada")
pob_mortalidad <- function() {
  .mort_supuesto
}

.pobecu_mortalidades <- c("oficial", "registrada")

.validar_mortalidad <- function(mortalidad) {
  if (!is.character(mortalidad) || length(mortalidad) != 1L || is.na(mortalidad) ||
      !mortalidad %in% .pobecu_mortalidades) {
    stop("`mortalidad` debe ser \"oficial\" o \"registrada\". Ver ?pob_mortalidad.",
         call. = FALSE)
  }
  mortalidad
}

# Multiplica `poblacion` por el factor de supervivencia del escenario de
# mortalidad. `d` es una tabla interna de poblacion() con anio, sexo y
# edad_inicio. Las claves sin factor (menores de 65 años o antes de 2023) no
# cambian.
.aplicar_mortalidad <- function(d, nivel, mortalidad, fuente) {
  if (mortalidad == "oficial" || !nrow(d)) return(d)
  tipo <- if (fuente == "simple") "simple" else if (nivel == "parroquia") "quinquenal85" else "quinquenal"
  f <- .mort_factores[.mort_factores$tipo == tipo, , drop = FALSE]
  factor <- f$factor[match(paste(d$anio, as.character(d$sexo), d$edad_inicio),
                           paste(f$anio, f$sexo, f$edad_inicio))]
  if (all(is.na(factor))) return(d)
  factor[is.na(factor)] <- 1
  d$poblacion <- as.numeric(d$poblacion) * factor
  .aviso_escenario()
  d
}
