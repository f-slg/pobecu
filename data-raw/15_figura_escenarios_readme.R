# Desde la raíz de pobecu, con pobecu >= 0.4.0 y ggplot2.
# Rscript data-raw/15_figura_escenarios_readme.R
library(ggplot2)

provincias <- c("Azuay", "Cañar", "Loja", "Manabí", "Zamora Chinchipe", "Galápagos")
consultar <- function(escenario) {
  x <- pobecu::poblacion("provincia", provincia = provincias, anio = 2030,
                          edad = c(0, 5), escenario = escenario)
  x[x$edad == "0-4", c("dpa_provin", "provincia", "poblacion")]
}
comparacion <- merge(consultar("oficial"), consultar("fecundidad_central"),
                      by = c("dpa_provin", "provincia"), suffixes = c("_oficial", "_central"))
comparacion$cambio <- 100 * (comparacion$poblacion_central / comparacion$poblacion_oficial - 1)
comparacion$provincia <- reorder(comparacion$provincia, -comparacion$cambio)
stopifnot(nrow(comparacion) == length(provincias),
          all(is.finite(comparacion$cambio)), all(comparacion$poblacion_oficial > 0))

for (idioma in c("es", "en")) {
  esp <- idioma == "es"
  decimal <- if (esp) "," else "."
  cambio_redondeado <- round(comparacion$cambio, 1)
  cambio_redondeado[cambio_redondeado == 0] <- 0
  valor <- formatC(cambio_redondeado, format = "f", digits = 1,
                   decimal.mark = decimal)
  comparacion$etiqueta <- paste0(valor, if (esp) " %" else "%")
  comparacion$texto <- comparacion$cambio - 0.65

  figura <- ggplot(comparacion, aes(cambio, provincia)) +
    geom_vline(xintercept = 0, colour = "#364E62", linewidth = 0.5) +
    geom_col(fill = "#087E84", width = 0.54) +
    geom_text(aes(x = texto, label = etiqueta), hjust = 1, colour = "#142C41", size = 4.2) +
    scale_x_continuous(breaks = seq(-40, 0, 10),
                       limits = c(min(-40, min(comparacion$cambio) - 6), 1),
                       labels = function(x) paste0(x, if (esp) " %" else "%"),
                       expand = expansion(mult = 0)) +
    labs(title = if (esp) "Menores de cinco años en 2030" else "Children under five in 2030",
         subtitle = if (esp) "Diferencia del escenario central frente a la proyección oficial · seis provincias"
                    else "Central scenario compared with the official projection · six provinces",
         x = if (esp) "Diferencia respecto al INEC" else "Difference relative to INEC",
         y = NULL,
         caption = if (esp) paste("INEC, Revisión 2024 · Escenario central de pobecu ajustado por nacimientos registrados.",
                                  "Escenario de planificación. Población al 30 de junio.", sep = "\n")
                   else paste("INEC, 2024 Revision · pobecu central scenario adjusted using registered births.",
                              "Planning scenario. Population as of 30 June.", sep = "\n")) +
    theme_minimal(base_size = 12) +
    theme(plot.background = element_rect(fill = "white", colour = NA),
          plot.title = element_text(size = 22, face = "bold", colour = "#142C41"),
          plot.subtitle = element_text(size = 13, colour = "#364E62", margin = margin(t = 4, b = 15)),
          panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
          axis.text = element_text(colour = "#142C41"),
          axis.text.y = element_text(size = 12),
          axis.title.x = element_text(colour = "#364E62", margin = margin(t = 8)),
          plot.caption = element_text(size = 10, colour = "#364E62", hjust = 0,
                                      margin = margin(t = 13)),
          plot.margin = margin(18, 25, 16, 22))
  sufijo <- if (esp) "" else "-en"
  ggsave(file.path("man", "figures", paste0("README-menores-2030", sufijo, ".png")),
         figura, width = 10, height = 5.7, dpi = 160, bg = "white")
}
