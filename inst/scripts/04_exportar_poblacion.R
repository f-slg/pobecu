# ==============================================================================
# pobecu · Exportar tablas de población para usar fuera de R
# ==============================================================================
# Genera archivos CSV (y Excel si está instalado 'writexl') con la población por
# territorio, sexo y grupos de edad para los años elegidos: listos para Excel,
# Power BI, Looker Studio, QGIS o Stata.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "04_exportar_poblacion.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

anios      <- 2025:2030
cortes     <- c(0, 1, 5, 10, 15, 20, 30, 40, 50, 65)  # grupos: 0, 1-4, 5-9, ..., 65+
provincia  <- NULL                # p. ej. "Loja" para limitar cantones y parroquias
escenario  <- "oficial"           # o "fecundidad_central", etc. (ver pob_escenarios())
carpeta    <- "poblacion_exportada"

dir.create(carpeta, showWarnings = FALSE)
tablas <- list(
  nacional  = poblacion("nacional",  anio = anios, sexo = TRUE, edad = cortes, escenario = escenario),
  provincia = poblacion("provincia", anio = anios, sexo = TRUE, edad = cortes, provincia = provincia, escenario = escenario),
  canton    = poblacion("canton",    anio = anios, sexo = TRUE, edad = cortes, provincia = provincia, escenario = escenario),
  # Las parroquias tienen grupos quinquenales: se usan cortes múltiplos de 5
  parroquia = poblacion("parroquia", anio = anios, sexo = TRUE, edad = c(0, 5, 10, 15, 20, 30, 40, 50, 65),
                        provincia = provincia, escenario = escenario)
)

for (n in names(tablas)) {
  archivo <- file.path(carpeta, sprintf("poblacion_%s_%s.csv", n, escenario))
  # UTF-8 con BOM para que Excel muestre bien las tildes
  con <- file(archivo, open = "wb"); writeBin(as.raw(c(0xef, 0xbb, 0xbf)), con); close(con)
  utils::write.table(tablas[[n]], archivo, sep = ",", qmethod = "double", row.names = FALSE,
                     append = TRUE, fileEncoding = "UTF-8", col.names = TRUE) |> suppressWarnings()
  message(sprintf("%-10s %7d filas -> %s", n, nrow(tablas[[n]]), archivo))
}

if (requireNamespace("writexl", quietly = TRUE)) {
  archivo <- file.path(carpeta, sprintf("poblacion_%s.xlsx", escenario))
  writexl::write_xlsx(c(tablas, list(fuentes = data.frame(
    fuente = c("INEC, Estimaciones y Proyecciones de Población, Revisión 2024 (con áreas, 2025)",
               "INEC, Censo de Población y Vivienda 2022",
               sprintf("pobecu %s; escenario: %s", utils::packageVersion("pobecu"), escenario),
               "Las cifras parroquiales y los escenarios de fecundidad son estimaciones de pobecu, no oficiales")))),
    archivo)
  message("Excel: ", archivo)
}

# Control de coherencia: las parroquias suman su cantón
p <- stats::aggregate(poblacion ~ dpa_canton + anio + sexo, tablas$parroquia, sum)
c0 <- stats::aggregate(poblacion ~ dpa_canton + anio + sexo, tablas$canton, sum)
k <- match(paste(p$dpa_canton, p$anio, p$sexo), paste(c0$dpa_canton, c0$anio, c0$sexo))
stopifnot(all(p$poblacion == c0$poblacion[k]))
message("Coherencia verificada: las parroquias suman exactamente su cantón.")
