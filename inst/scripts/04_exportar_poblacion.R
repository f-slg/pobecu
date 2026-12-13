# ==============================================================================
# pobecu · Exportar tablas de población para usar fuera de R
# ==============================================================================
# Genera archivos CSV (y Excel si está instalado 'writexl') con la población por
# territorio, sexo y grupos de edad para los años elegidos. Cada fila incluye
# su procedencia, la revisión del INEC y los ajustes seleccionados.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "04_exportar_poblacion.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

anios      <- 2025:2030
cortes     <- c(0, 1, 5, 10, 15, 20, 30, 40, 50, 65)  # grupos: 0, 1-4, 5-9, ..., 65+
provincia  <- NULL                # p. ej. "Loja" para limitar cantones y parroquias
escenario  <- "oficial"           # o "fecundidad_central", etc. (ver pob_escenarios())
mortalidad <- "oficial"           # o "registrada" (ver pob_mortalidad())
carpeta    <- "poblacion_exportada"

dir.create(carpeta, showWarnings = FALSE)
consultar <- function(nivel, edad = cortes, provincia = NULL) {
  poblacion(nivel, anio = anios, sexo = TRUE, edad = edad, provincia = provincia,
            escenario = escenario, mortalidad = mortalidad, procedencia = TRUE)
}
tablas <- list(
  nacional  = consultar("nacional"),
  provincia = consultar("provincia", provincia = provincia),
  canton    = consultar("canton", provincia = provincia),
  # Las parroquias tienen grupos quinquenales
  parroquia = consultar("parroquia", edad = c(0, 5, 10, 15, 20, 30, 40, 50, 65),
                        provincia = provincia)
)
sufijo <- if (mortalidad == "oficial") escenario else paste(escenario, mortalidad, sep = "_")

for (n in names(tablas)) {
  archivo <- file.path(carpeta, sprintf("poblacion_%s_%s.csv", n, sufijo))
  # UTF-8 con BOM para que Excel muestre bien las tildes
  con <- file(archivo, open = "wb"); writeBin(as.raw(c(0xef, 0xbb, 0xbf)), con); close(con)
  utils::write.table(tablas[[n]], archivo, sep = ",", qmethod = "double", row.names = FALSE,
                     append = TRUE, fileEncoding = "UTF-8", col.names = TRUE) |> suppressWarnings()
  message(sprintf("%-10s %7d filas -> %s", n, nrow(tablas[[n]]), archivo))
}

if (requireNamespace("writexl", quietly = TRUE)) {
  archivo <- file.path(carpeta, sprintf("poblacion_%s.xlsx", sufijo))
  fuentes <- data.frame(fuente = c(pob_fuentes()$fuente[c(1, 4)],
                                   "INEC, Estadísticas de Nacidos Vivos y Defunciones Generales"))
  writexl::write_xlsx(c(tablas, list(fuentes = fuentes)), archivo)
  message("Excel: ", archivo)
}

# Control de coherencia de los totales exportados, por cantón, año y sexo
clave <- c("dpa_canton", "anio", "sexo")
sumar <- function(d) {
  d$filas <- 1L
  stats::aggregate(d[c("poblacion", "filas")], d[clave], sum)
}
control <- merge(sumar(tablas$parroquia), sumar(tablas$canton), by = clave, all = TRUE)
dif <- abs(control$poblacion.x - control$poblacion.y)
# Cada fila ajustada se redondea antes de exportar.
ajustes <- escenario != "oficial" || mortalidad != "oficial"
tolerancia <- if (ajustes) (control$filas.x + control$filas.y) / 2 else 0
stopifnot(!anyNA(dif), all(dif <= tolerancia))
message("Coherencia parroquia–cantón verificada. Diferencia máxima: ", max(dif), ".")
