#' Unir la población con una tabla propia
#'
#' Agrega a tu tabla (por ejemplo, casos por cantón y año) una columna con la
#' población correspondiente, usando el código DPA y, si existe, el año.
#' Los códigos se limpian con [formatear_codigo()], así que funcionan aunque
#' vengan de Excel sin ceros a la izquierda.
#'
#' Para evitar repetir denominadores al calcular tasas, agrupa primero los casos
#' por código censal, año y estratos. Si corresponde, usa [homologar_canton()]
#' o [homologar_parroquia()] antes de agrupar. Usa `estricto = TRUE` para
#' comprobar la unicidad de esas claves. Por defecto se admiten varias filas
#' por clave, por ejemplo para distintos eventos de una misma población.
#'
#' @param datos Un `data.frame` con una columna de códigos DPA.
#' @param nivel `"canton"` (por defecto), `"provincia"` o `"parroquia"`.
#' @param codigo Nombre de la columna de `datos` con el código DPA. Por
#'   defecto se usa `dpa_provin`, `dpa_canton` o `dpa_parroq` según el nivel.
#' @param anio Nombre de la columna de `datos` con el año, o un año fijo
#'   (número) para toda la tabla. Por defecto se usa la columna `anio` si
#'   existe. Acepta columnas numéricas, de texto o factor con años enteros.
#'   Un año fijo que difiera de la columna `anio` genera una advertencia.
#' @param escenario Escenario de población, como en [poblacion()]:
#'   `"oficial"` (por defecto) o uno de [pob_escenarios()].
#' @param mortalidad Mortalidad, como en [poblacion()]: `"oficial"` (por
#'   defecto) o `"registrada"` ([pob_mortalidad()]).
#' @param sexo,edad Desagregación de la población, como en [poblacion()]. Si
#'   la usas, `datos` debe tener columnas `sexo` (`"hombre"`/`"mujer"`) y/o
#'   `edad` con los mismos valores que devuelve [poblacion()].
#' @param area Con `TRUE` une por la columna `area` de residencia (`"urbana"`
#'   o `"rural"`). Disponible para provincias y cantones de 2010 a 2035.
#' @param procedencia Con `TRUE` añade `anio_denominador` y la procedencia
#'   por fila de [poblacion()]. Estas columnas quedan en `NA` cuando falta
#'   una coincidencia. Sus nombres deben estar libres en `datos`.
#' @param estricto Con `TRUE` exige una sola fila por combinación de código,
#'   año y estratos solicitados. También convierte en errores las advertencias
#'   por columnas de estrato ignoradas (`sexo`, `edad`, `area`), por año fijo
#'   discordante o por filas sin correspondencia.
#' @return `datos` con una columna adicional `poblacion`. Las filas sin
#'   coincidencia quedan con `NA` y se avisa con una advertencia que indica
#'   cuántas fallan por el código, por el año o por la desagregación.
#' @export
#' @examples
#' casos <- data.frame(dpa_canton = c(1101, 1102, 701), anio = 2024,
#'                     casos = c(120, 8, 40))
#' pob_unir(casos)
#'
#' # Por sexo
#' casos_sexo <- data.frame(dpa_provin = "11", anio = 2025,
#'                          sexo = c("hombre", "mujer"), casos = c(10, 14))
#' pob_unir(casos_sexo, nivel = "provincia", sexo = TRUE)
#'
#' # Dos denominadores distintos para una provincia y un año
#' residencia <- data.frame(dpa_provin = "11", anio = 2025,
#'                          area = c("rural", "urbana"))
#' pob_unir(residencia, "provincia", area = TRUE, procedencia = TRUE,
#'          estricto = TRUE)
pob_unir <- function(datos, nivel = c("canton", "provincia", "parroquia"),
                     codigo = NULL, anio = NULL, sexo = FALSE, edad = NULL,
                     escenario = "oficial", mortalidad = "oficial",
                     area = FALSE, procedencia = FALSE, estricto = FALSE) {
  nivel <- match.arg(nivel)
  escenario <- .validar_escenario(escenario)
  mortalidad <- .validar_mortalidad(mortalidad)
  .validar_logico(sexo, "sexo")
  .validar_logico(area, "area")
  .validar_logico(procedencia, "procedencia")
  .validar_logico(estricto, "estricto")
  if (area && nivel == "parroquia") {
    stop("No hay desagregaci\u00f3n urbana/rural para parroquias.", call. = FALSE)
  }
  if (!is.data.frame(datos)) stop("`datos` debe ser un data.frame.", call. = FALSE)
  if ("poblacion" %in% names(datos)) {
    stop("`datos` ya tiene una columna `poblacion`.", call. = FALSE)
  }
  metadatos <- c("origen_poblacion", "revision_inec", "escenario", "mortalidad",
                 "version_pobecu")
  if (procedencia) {
    conflicto <- intersect(c("anio_denominador", metadatos), names(datos))
    if (length(conflicto)) {
      stop("`datos` ya contiene columnas de procedencia: ",
           paste(conflicto, collapse = ", "), ".", call. = FALSE)
    }
  }
  col_cod <- if (is.null(codigo)) .columnas_nivel(nivel)$codigo else codigo
  if (!col_cod %in% names(datos)) {
    stop("No se encontr\u00f3 la columna de c\u00f3digos '", col_cod, "' en `datos`. ",
         "Ind\u00edcala con el argumento `codigo`.", call. = FALSE)
  }
  cod <- formatear_codigo(datos[[col_cod]], nivel)
  .revisar_codigos(cod, nivel)

  # Ano: columna, numero fijo o columna `anio` por defecto
  if (is.numeric(anio)) {
    if (length(anio) != 1) stop("`anio` fijo debe ser un solo a\u00f1o.", call. = FALSE)
    anios <- rep(.anios_union(anio), nrow(datos))
    if ("anio" %in% names(datos)) {
      original <- datos[["anio"]]
      valor <- suppressWarnings(as.numeric(as.character(original)))
      if (any(!is.na(original) & !valor %in% anio)) {
        .problema_union(estricto, "El a\u00f1o fijo del denominador (", anio,
                        ") difiere de la columna `anio`. Se conserva la columna de entrada.")
      }
    }
  } else {
    col_anio <- if (is.null(anio)) "anio" else anio
    if (!col_anio %in% names(datos)) {
      stop("No se encontr\u00f3 la columna de a\u00f1o '", col_anio, "'. ",
           "Ind\u00edcala con `anio` o usa un a\u00f1o fijo, por ejemplo anio = 2025.",
           call. = FALSE)
    }
    anios <- .anios_union(datos[[col_anio]])
  }
  if (!nrow(datos)) {
    datos$poblacion <- numeric(0)
    if (procedencia) {
      datos$anio_denominador <- integer(0)
      for (nombre in metadatos) datos[[nombre]] <- character(0)
    }
    return(datos)
  }
  solicitados <- c(sexo = sexo, edad = !is.null(edad), area = area)
  ignorados <- intersect(names(solicitados)[!solicitados], names(datos))
  ignorados <- setdiff(ignorados, c(col_cod, if (is.character(anio)) anio))
  if (length(ignorados)) {
    .problema_union(estricto, "Columnas sin usar para el denominador: ",
                    paste(ignorados, collapse = ", "),
                    ". Indica la desagregaci\u00f3n o retira esas columnas.")
  }
  disponibles <- if (area) .pobecu_anios_area else .pobecu_anios[[nivel]]
  anios_validos <- intersect(unique(stats::na.omit(anios)), disponibles)
  if (!length(anios_validos)) {
    stop("Ning\u00fan a\u00f1o de `datos` est\u00e1 disponible para el nivel ", nivel,
         " (", min(disponibles), "-", max(disponibles), ").", call. = FALSE)
  }

  clave_dat <- paste(cod, anios,
                     if (sexo) tolower(trimws(.columna(datos, "sexo"))),
                     if (area) tolower(trimws(.columna(datos, "area"))),
                     if (!is.null(edad)) as.character(.columna(datos, "edad")))
  pob <- poblacion(nivel, anio = anios_validos, sexo = sexo, edad = edad, area = area,
                   escenario = escenario, mortalidad = mortalidad, procedencia = procedencia)
  cols <- .columnas_nivel(nivel)
  clave_pob <- paste(pob[[cols$codigo]], pob$anio,
                     if (sexo) pob$sexo, if (area) pob$area,
                     if (!is.null(edad)) as.character(pob$edad))
  i <- match(clave_dat, clave_pob)
  datos$poblacion <- pob$poblacion[i]
  if (procedencia) {
    datos$anio_denominador <- pob$anio[i]
    for (nombre in metadatos) datos[[nombre]] <- pob[[nombre]][i]
  }

  faltan <- is.na(datos$poblacion)
  if (any(faltan)) {
    sin_codigo <- faltan & (is.na(cod) | !cod %in% .tabla_nivel(nivel)[[cols$codigo]])
    sin_anio <- faltan & !sin_codigo & (is.na(anios) | !anios %in% disponibles)
    otras <- faltan & !sin_codigo & !sin_anio
    desagregacion <- if (area && (sexo || !is.null(edad))) {
      paste0("estratos no reconocidos (", paste(names(solicitados)[solicitados],
                                               collapse = ", "), ")")
    } else if (area) "\u00e1rea no reconocida (usa \"urbana\" o \"rural\")"
      else if (sexo && !is.null(edad)) "sexo o edad no reconocidos"
      else if (sexo) "sexo no reconocido (usa \"hombre\" o \"mujer\")"
      else if (!is.null(edad)) "edad no reconocida (usa las etiquetas de poblacion())"
      else "otra desagregaci\u00f3n"
    motivos <- c(
      if (any(sin_codigo)) paste0(sum(sin_codigo), " por c\u00f3digo no encontrado"),
      if (any(sin_anio)) paste0(sum(sin_anio), " por a\u00f1o no disponible (",
                                min(disponibles), "-", max(disponibles), ")"),
      if (any(otras)) paste0(sum(otras), " por ", desagregacion)
    )
    .problema_union(estricto, sum(faltan), " fila(s) sin poblaci\u00f3n: ",
                    paste(motivos, collapse = "; "), ".")
  }
  if (estricto && anyDuplicated(i)) {
    stop("Claves duplicadas para el mismo denominador. Agrupa por c\u00f3digo, ",
         "a\u00f1o y estratos antes de unir.", call. = FALSE)
  }
  datos
}

#' Calcular tasas con la población de pobecu
#'
#' Une la población con [pob_unir()] y calcula una tasa por cada `por`
#' habitantes (por defecto, por 100 000).
#'
#' @inheritParams pob_unir
#' @param casos Nombre de la columna de `datos` con el numerador (casos,
#'   defunciones, nacimientos, etc.).
#' @param por Base de la tasa: un número finito mayor que cero.
#'   Por defecto 100 000 habitantes.
#' @param ... Otros argumentos para [pob_unir()] (`codigo`, `anio`, `sexo`,
#'   `edad`, `escenario`, `mortalidad`).
#' @return `datos` con las columnas `poblacion` y `tasa`. Si la población
#'   es cero, la tasa es `NA_real_` y se emite una advertencia. Los casos
#'   deben ser numéricos, finitos y no negativos; se permiten valores `NA`
#'   y numeradores fraccionarios (por ejemplo, ponderados).
#' @export
#' @examples
#' casos <- data.frame(dpa_provin = c("01", "11", "17"), anio = 2024,
#'                     casos = c(35, 52, 210))
#' pob_tasa(casos, "casos", nivel = "provincia")
#'
#' rural <- data.frame(dpa_provin = "11", anio = 2025, area = "rural", casos = 3)
#' pob_tasa(rural, "casos", nivel = "provincia", area = TRUE,
#'          procedencia = TRUE, estricto = TRUE)
pob_tasa <- function(datos, casos, nivel = c("canton", "provincia", "parroquia"),
                     por = 1e5, ..., area = FALSE, procedencia = FALSE,
                     estricto = FALSE) {
  nivel <- match.arg(nivel)
  if (!is.data.frame(datos)) stop("`datos` debe ser un data.frame.", call. = FALSE)
  if (!is.character(casos) || length(casos) != 1L || is.na(casos) ||
      !casos %in% names(datos)) {
    stop("No se encontr\u00f3 la columna '", casos, "' en `datos`.", call. = FALSE)
  }
  if (!is.numeric(por) || length(por) != 1L || !is.finite(por) || por <= 0) {
    stop("`por` debe ser un n\u00famero finito mayor que cero.", call. = FALSE)
  }
  n <- datos[[casos]]
  if (!is.numeric(n) || any(!is.na(n) & (!is.finite(n) | n < 0))) {
    stop("Los casos deben ser num\u00e9ricos, finitos y no negativos (o NA).",
         call. = FALSE)
  }
  datos <- pob_unir(datos, nivel = nivel, ..., area = area,
                    procedencia = procedencia, estricto = estricto)
  cero <- !is.na(datos$poblacion) & datos$poblacion == 0
  denominador <- as.numeric(datos$poblacion)
  denominador[cero] <- NA_real_
  datos$tasa <- n / denominador * por
  if (any(cero)) {
    warning(sum(cero), " fila(s) con poblaci\u00f3n cero: la tasa se devuelve como NA.",
            call. = FALSE)
  }
  datos
}

# --- internas ----------------------------------------------------------------

.problema_union <- function(estricto, ...) {
  if (estricto) stop(..., call. = FALSE)
  warning(..., call. = FALSE)
}

.anios_union <- function(x) {
  if (is.factor(x)) x <- as.character(x)
  if (!is.numeric(x) && !is.character(x)) {
    stop("Los a\u00f1os deben ser enteros, texto o factor con a\u00f1os enteros.",
         call. = FALSE)
  }
  n <- suppressWarnings(as.numeric(x))
  malos <- !is.na(x) & (is.na(n) | !is.finite(n) | n != trunc(n) |
                         abs(n) > .Machine$integer.max)
  if (any(malos)) {
    stop("Los a\u00f1os deben ser enteros finitos (o NA); revisa: ",
         paste(utils::head(unique(x[malos]), 5), collapse = ", "), ".",
         call. = FALSE)
  }
  as.integer(n)
}

.columna <- function(datos, nombre) {
  if (!nombre %in% names(datos)) {
    stop("Para unir por ", nombre, ", `datos` debe tener una columna `", nombre, "`.",
         call. = FALSE)
  }
  datos[[nombre]]
}

# Rechaza codigos que no son unidades del censo pero se pueden convertir:
# unirlos sin agregar repetiria la poblacion en varias filas
.revisar_codigos <- function(cod, nivel) {
  if (nivel == "provincia") return(invisible())
  cod <- unique(cod[!is.na(cod)])
  if (nivel == "parroquia") {
    otros <- cod[!cod %in% pobecu::dpa_pob$dpa_parroq & homologar_parroquia(cod) != cod]
    funcion <- "homologar_parroquia()"
    detalle <- paste0("de parroquias urbanas o posteriores al Censo 2022 ",
                      "(por ejemplo, de geoecu >= 0.4.0)")
  } else {
    otros <- cod[homologar_canton(cod) != cod]
    funcion <- "homologar_canton()"
    detalle <- "de cantones creados despu\u00e9s del Censo 2022 (Borb\u00f3n, Sevilla Don Bosco)"
  }
  if (length(otros)) {
    stop("Hay c\u00f3digos ", detalle, ": ", paste(utils::head(otros, 5), collapse = ", "),
         if (length(otros) > 5) ", ...", ". La poblaci\u00f3n usa las unidades del ",
         "Censo 2022: convierte los c\u00f3digos con ", funcion,
         " y agrega tus datos antes de unir.", call. = FALSE)
  }
}
