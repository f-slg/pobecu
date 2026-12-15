# Desde la raíz de pobecu, con pobecu >= 0.4.0 y ggplot2.
# Rscript data-raw/15_figura_escenarios_readme.R
library(ggplot2)

consultar <- function(nivel, escenario) {
  x <- pobecu::poblacion(nivel, anio = 2030, edad = c(0, 5), escenario = escenario)
  x[x$edad == "0-4", ]
}
total <- function(escenario) consultar("nacional", escenario)$poblacion
cambio_pais <- 100 * (total("fecundidad_central") / total("oficial") - 1)
comparacion <- merge(consultar("provincia", "oficial"),
                      consultar("provincia", "fecundidad_central"),
                      by = c("dpa_provin", "provincia"), suffixes = c("_oficial", "_central"))
comparacion$cambio <- 100 * (comparacion$poblacion_central / comparacion$poblacion_oficial - 1)
comparacion$provincia <- sub(" De Los ", " de los ", comparacion$provincia, fixed = TRUE)
stopifnot(nrow(comparacion) == 24L, !anyDuplicated(comparacion$dpa_provin),
          all(is.finite(comparacion$cambio)), all(comparacion$poblacion_oficial > 0),
          is.finite(cambio_pais))
# Pirámides en la misma escala, con porcentajes del total de ambos sexos.
pir <- pobecu::poblacion("nacional", anio = c(2025, 2050),
                         sexo = TRUE, edad = "quinquenal")
pir$pct <- 100 * pir$poblacion / ave(pir$poblacion, pir$anio, FUN = sum)
pir$pos <- ifelse(pir$sexo == "hombre", -pir$pct, pir$pct)
stopifnot(all(abs(tapply(pir$pct, pir$anio, sum) - 100) < 1e-8))
limite <- ceiling(max(pir$pct))
tinta <- "#153346"
verde <- "#087C80"
tema <- theme_minimal(base_size = 12) +
  theme(plot.background = element_rect(fill = "white", colour = NA),
        plot.title = element_text(size = 19, face = "bold", colour = tinta),
        plot.subtitle = element_text(size = 12, colour = "#364E62", margin = margin(t = 4, b = 12)),
        plot.title.position = "plot", plot.caption.position = "plot",
        panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
        axis.text = element_text(colour = tinta), axis.title = element_blank(),
        plot.caption = element_text(size = 10, colour = "#364E62", hjust = 0,
                                    margin = margin(t = 12)),
        plot.margin = margin(16, 24, 14, 18))

for (idioma in c("es", "en")) {
  esp <- idioma == "es"
  porcentaje <- function(x) {
    paste0(formatC(x, format = "f", digits = 1, decimal.mark = if (esp) "," else "."),
           if (esp) " %" else "%")
  }
  guardar <- function(figura, nombre, alto) {
    sufijo <- if (esp) "" else "-en"
    ruta <- file.path("man", "figures", paste0("README-", nombre, sufijo, ".png"))
    ggsave(ruta, figura, width = 10, height = alto, dpi = 160, bg = "white")
  }
  piramide <- ggplot(pir, aes(pos, edad, fill = sexo)) +
    geom_col(width = .8) +
    geom_vline(xintercept = 0, colour = "white", linewidth = .4) +
    facet_wrap(~anio, nrow = 1) +
    scale_fill_manual(values = c(hombre = "#2C5784", mujer = verde),
                      labels = if (esp) c("Hombres", "Mujeres") else c("Men", "Women")) +
    scale_x_continuous(limits = c(-limite, limite), breaks = -2:2 * 2,
                       labels = function(x) paste0(abs(x), if (esp) " %" else "%")) +
    labs(title = if (esp) "Ecuador por edad y sexo" else "Ecuador by age and sex",
         subtitle = if (esp) "Porcentaje de la población nacional de cada año · proyección al 30 de junio"
                    else "Share of each year’s national population · projections for 30 June",
         fill = NULL, caption = if (esp) "INEC, Revisión 2024 · Grupos quinquenales y grupo abierto de 100 años o más."
         else "INEC, 2024 Revision · Five-year age groups and an open-ended group at age 100.") +
    tema + theme(legend.position = "bottom", legend.margin = margin(0, 0, 0, 0),
                 strip.text = element_text(size = 14, face = "bold", colour = tinta),
                 panel.spacing = grid::unit(1.4, "lines"))
  guardar(piramide, "piramide-portada", 5.9)

  # El valor nacional se calcula con los dos totales, sin promediar porcentajes.
  for (completa in c(FALSE, TRUE)) {
    datos <- comparacion
    if (!completa) datos <- datos[datos$dpa_provin %in% c("01", "03", "11", "13", "19", "20"), ]
    datos$provincia <- reorder(datos$provincia, -datos$cambio)
    datos$etiqueta <- porcentaje(datos$cambio)
    figura <- ggplot(datos, aes(cambio, provincia)) +
      geom_col(fill = verde, width = .64) +
      geom_vline(xintercept = cambio_pais, colour = "#CD6A18", linewidth = .9, linetype = "dashed") +
      geom_text(aes(label = etiqueta), x = 1, hjust = 0, colour = tinta, size = 3.9) +
      scale_x_continuous(limits = c(floor(min(datos$cambio) / 5) * 5, 9),
                         breaks = seq(-35, 0, 5),
                         labels = function(x) paste0(x, if (esp) " %" else "%"),
                         expand = expansion(mult = c(0, 0))) +
      labs(title = if (esp) "Menores de cinco años en 2030" else "Children under five in 2030",
           subtitle = if (esp) paste0("Escenario central frente al INEC · Ecuador ", porcentaje(cambio_pais),
                                       " (línea discontinua)")
                      else paste0("Central scenario compared with INEC · Ecuador ", porcentaje(cambio_pais),
                                  " (dashed line)"),
           caption = if (esp) "INEC, Revisión 2024 · Escenario de planificación de pobecu ajustado por nacimientos registrados."
                     else "INEC, 2024 Revision · Planning scenario from pobecu adjusted using registered births.") +
      tema
    guardar(figura, if (completa) "menores-2030-provincias" else "menores-2030",
            if (completa) 9 else 4.7)
  }
}
