# ==============================================================================
# pobecu · Coberturas de vacunación con denominador oficial y escenario central
# ==============================================================================
# Calcula la cobertura en menores de 1 año por provincia con dos denominadores:
#   - "oficial": proyección del INEC (Revisión 2024), el valor por defecto.
#   - "fecundidad_central": escenario de pobecu ajustado por los nacimientos
#     registrados (análisis de sensibilidad; no es una cifra oficial).
# Reemplaza la tabla `vacunados` por tus datos: una fila por provincia con el
# código DPA de 2 dígitos y el número de vacunados del año.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "01_coberturas_vacunacion.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

anio_analisis <- 2025
edad_objetivo <- "0"              # menores de 1 año (edad simple 0)
archivo_salida <- "coberturas_provincia.csv"

# ---- 1. Numeradores (FICTICIOS: reemplázalos por los registros reales) -------
vacunados <- data.frame(
  dpa_provin = c("01", "09", "11", "17"),
  anio       = anio_analisis,
  edad       = edad_objetivo,
  vacunados  = c(7900, 54000, 4900, 26800)
)

# ---- 2. Denominadores con ambos escenarios -----------------------------------
oficial <- pob_unir(vacunados, nivel = "provincia", edad = "simple")
central <- pob_unir(vacunados, nivel = "provincia", edad = "simple",
                    escenario = "fecundidad_central")

coberturas <- data.frame(
  dpa_provin         = oficial$dpa_provin,
  anio               = oficial$anio,
  vacunados          = oficial$vacunados,
  pob_oficial        = oficial$poblacion,
  pob_central        = central$poblacion,
  cobertura_oficial  = round(100 * oficial$vacunados / oficial$poblacion, 1),
  cobertura_central  = round(100 * central$vacunados / central$poblacion, 1)
)
coberturas$diferencia_pp <- coberturas$cobertura_central - coberturas$cobertura_oficial

# Nombres de provincia para el informe
prov <- poblacion("provincia", anio = anio_analisis)
coberturas$provincia <- prov$provincia[match(coberturas$dpa_provin, prov$dpa_provin)]
coberturas <- coberturas[, c("dpa_provin", "provincia", setdiff(names(coberturas), c("dpa_provin", "provincia")))]
print(coberturas, row.names = FALSE)

# Si con el escenario central la cobertura supera el 100 %, los nacimientos
# registrados no alcanzan para explicar el numerador: revisa residencia,
# duplicados e inscripción tardía antes de concluir.
# Coberturas > 100 % indican revisar numeradores (residencia, duplicados) o el
# denominador; no se recortan automáticamente.
if (any(coberturas$cobertura_oficial > 100 | coberturas$cobertura_central > 100)) {
  warning("Hay coberturas mayores que 100 %: revisa numeradores y población objetivo.")
}

utils::write.csv(coberturas, archivo_salida, row.names = FALSE)
message("Guardado: ", normalizePath(archivo_salida))

# ---- 3. Gráfico (opcional, requiere ggplot2) -----------------------------------
if (requireNamespace("ggplot2", quietly = TRUE)) {
  library(ggplot2)
  largo <- rbind(
    data.frame(provincia = coberturas$provincia, denominador = "Oficial INEC",
               cobertura = coberturas$cobertura_oficial),
    data.frame(provincia = coberturas$provincia, denominador = "pobecu: fecundidad central",
               cobertura = coberturas$cobertura_central)
  )
  g <- ggplot(largo, aes(cobertura, reorder(provincia, cobertura))) +
    geom_line(aes(group = provincia), color = "grey70", linewidth = 1.2) +
    geom_point(aes(color = denominador), size = 3.5) +
    geom_vline(xintercept = 100, linetype = "dashed", color = "grey50") +
    scale_color_manual(values = c("Oficial INEC" = "#153F57", "pobecu: fecundidad central" = "#BA6518")) +
    labs(title = sprintf("Cobertura en menores de 1 año, %d", anio_analisis),
         subtitle = "Mismo numerador con dos denominadores",
         x = "Cobertura (%)", y = NULL, color = NULL,
         caption = "Numeradores de ejemplo. Escenario central: estimación pobecu, no oficial.") +
    theme_minimal(base_size = 12) + theme(legend.position = "top")
  print(g)
}
