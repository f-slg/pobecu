# ==============================================================================
# pobecu · Comparar los escenarios de fecundidad en un territorio
# ==============================================================================
# Para una provincia o un cantón, compara la proyección oficial del INEC con los
# escenarios de pobecu en la población total y en los menores de 5 años, y
# guarda la tabla y el gráfico.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "03_escenarios_territorio.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

nivel     <- "provincia"         # "provincia" o "canton"
territorio <- "Azuay"            # nombre o código DPA
anios     <- 2022:2035
escenarios <- c("oficial", "fecundidad_constante", "fecundidad_central", "fecundidad_baja")
prefijo   <- "escenarios"

consulta <- function(esc, edad = NULL) {
  args <- list(nivel = nivel, anio = anios, edad = edad, escenario = esc)
  args[[nivel]] <- territorio
  d <- do.call(poblacion, args)
  if (!is.null(edad)) d <- d[d$edad == "0-4", ]
  data.frame(anio = d$anio, escenario = esc, poblacion = d$poblacion)
}

total   <- do.call(rbind, lapply(escenarios, consulta))
menores <- do.call(rbind, lapply(escenarios, consulta, edad = c(0, 5)))
total$grupo <- "Población total"; menores$grupo <- "Menores de 5 años"
tabla <- rbind(total, menores)

# Diferencia con la proyección oficial
ref <- tabla[tabla$escenario == "oficial", ]
k <- match(paste(tabla$grupo, tabla$anio), paste(ref$grupo, ref$anio))
tabla$dif_oficial     <- tabla$poblacion - ref$poblacion[k]
tabla$dif_oficial_pct <- round(100 * (tabla$poblacion / ref$poblacion[k] - 1), 1)

ancho <- reshape(tabla[tabla$anio %in% c(2025, 2030, 2035), c("grupo", "anio", "escenario", "poblacion")],
                 idvar = c("grupo", "anio"), timevar = "escenario", direction = "wide")
names(ancho) <- sub("^poblacion\\.", "", names(ancho))
print(ancho, row.names = FALSE)

utils::write.csv(tabla, paste0(prefijo, "_", gsub("[^A-Za-z0-9]", "_", territorio), ".csv"), row.names = FALSE)

if (requireNamespace("ggplot2", quietly = TRUE)) {
  library(ggplot2)
  tabla$escenario <- factor(tabla$escenario, levels = escenarios,
                            labels = c("Oficial INEC", "Fecundidad constante", "Fecundidad central", "Fecundidad baja"))
  g <- ggplot(tabla, aes(anio, poblacion, color = escenario, linetype = escenario)) +
    geom_vline(xintercept = 2022.5, linetype = "dashed", color = "grey60") +
    geom_line(linewidth = 1) +
    facet_wrap(~ grupo, scales = "free_y") +
    scale_color_manual(values = c("#153F57", "#5B8C5A", "#BA6518", "#8E2C2C")) +
    scale_linetype_manual(values = c("solid", "longdash", "solid", "longdash")) +
    scale_y_continuous(labels = function(x) format(x, big.mark = " ", scientific = FALSE)) +
    labs(title = paste(territorio, ": proyección oficial y escenarios de pobecu"),
         x = NULL, y = "Habitantes", color = NULL, linetype = NULL,
         caption = "Escenarios: estimación pobecu con los nacimientos registrados (no oficiales). Ver ?pob_escenarios.") +
    theme_minimal(base_size = 12) + theme(legend.position = "bottom")
  print(g)
  ggsave(paste0(prefijo, "_", gsub("[^A-Za-z0-9]", "_", territorio), ".png"), g, width = 10, height = 5, dpi = 150, bg = "white")
}
