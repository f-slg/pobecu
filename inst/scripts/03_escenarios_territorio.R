# ==============================================================================
# pobecu · Comparar los escenarios de fecundidad en un territorio
# ==============================================================================
# Para una provincia o un cantón, compara la proyección oficial del INEC con los
# escenarios de pobecu en la población total y en los menores de 5 años,
# con una banda de población aproximada derivada de los percentiles de
# fecundidad de bayesTFR. Guarda la tabla y el gráfico.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "03_escenarios_territorio.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

nivel     <- "provincia"         # "provincia" o "canton"
territorio <- "Azuay"            # nombre o código DPA
anios     <- 2022:2035
escenarios <- c("oficial", "fecundidad_constante", "fecundidad_central", "fecundidad_baja",
                "fecundidad_bayesiana")
banda     <- c("fecundidad_bayesiana_p10", "fecundidad_bayesiana_p90")   # percentiles de fecundidad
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

# Población de las trayectorias de fecundidad p10 y p90
lim <- lapply(banda, function(e) {
  rbind(transform(consulta(e), grupo = "Población total"),
        transform(consulta(e, edad = c(0, 5)), grupo = "Menores de 5 años"))
})
intervalo <- data.frame(grupo = lim[[1]]$grupo, anio = lim[[1]]$anio,
                        p10 = lim[[1]]$poblacion, p90 = lim[[2]]$poblacion)

# Diferencia con la proyección oficial
ref <- tabla[tabla$escenario == "oficial", ]
k <- match(paste(tabla$grupo, tabla$anio), paste(ref$grupo, ref$anio))
tabla$dif_oficial     <- tabla$poblacion - ref$poblacion[k]
tabla$dif_oficial_pct <- round(100 * (tabla$poblacion / ref$poblacion[k] - 1), 1)

ancho <- reshape(tabla[tabla$anio %in% c(2025, 2030, 2035), c("grupo", "anio", "escenario", "poblacion")],
                 idvar = c("grupo", "anio"), timevar = "escenario", direction = "wide")
names(ancho) <- sub("^poblacion\\.", "", names(ancho))
print(ancho, row.names = FALSE)

tabla <- merge(tabla, intervalo, by = c("grupo", "anio"), all.x = TRUE)
tabla$p10[tabla$escenario != "fecundidad_bayesiana"] <- NA
tabla$p90[tabla$escenario != "fecundidad_bayesiana"] <- NA
utils::write.csv(tabla, paste0(prefijo, "_", gsub("[^A-Za-z0-9]", "_", territorio), ".csv"), row.names = FALSE)

if (requireNamespace("ggplot2", quietly = TRUE)) {
  library(ggplot2)
  tabla$escenario <- factor(tabla$escenario, levels = escenarios,
                            labels = c("Oficial INEC", "Fecundidad constante", "Fecundidad central",
                                       "Fecundidad baja", "Bayesiana (mediana)"))
  g <- ggplot(tabla, aes(anio, poblacion, color = escenario, linetype = escenario)) +
    geom_ribbon(data = intervalo, aes(anio, ymin = p10, ymax = p90), inherit.aes = FALSE,
                fill = "#A8CBF2", alpha = 0.6) +
    geom_vline(xintercept = 2022.5, linetype = "dashed", color = "grey60") +
    geom_line(linewidth = 1) +
    facet_wrap(~ grupo, scales = "free_y") +
    scale_color_manual(values = c("#153F57", "#5B8C5A", "#BA6518", "#8E2C2C", "#1C64B8")) +
    scale_linetype_manual(values = c("solid", "longdash", "solid", "longdash", "dotted")) +
    scale_y_continuous(labels = function(x) format(x, big.mark = " ", scientific = FALSE)) +
    labs(title = paste(territorio, ": proyección oficial y escenarios de pobecu"),
         x = NULL, y = "Habitantes", color = NULL, linetype = NULL,
         caption = "Banda de población aproximada a partir de la fecundidad p10–p90 de bayesTFR.\nEscenarios de pobecu con los nacimientos registrados.") +
    theme_minimal(base_size = 12) + theme(legend.position = "bottom")
  print(g)
  ggsave(paste0(prefijo, "_", gsub("[^A-Za-z0-9]", "_", territorio), ".png"), g, width = 10, height = 5, dpi = 150, bg = "white")
}
