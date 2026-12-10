# ==============================================================================
# pobecu · Menores de 1 año: proyección oficial del INEC frente a pobecu
# ==============================================================================
# Revisa la población de 0 años (menores de 1 año) en un rango de años:
#   1. Serie por escenario: proyección oficial del INEC y escenarios de pobecu
#      ajustados por la fecundidad registrada, con el intervalo del 80 % de los
#      escenarios bayesianos.
#   2. Diferencia de cada escenario con la proyección oficial (personas y %).
#   3. En el país: nacimientos registrados por el INEC y cociente entre la
#      población de 0 años al 30 de junio y los nacimientos del año (cuánto se
#      aparta la proyección de los registros).
#   4. En el país o en una provincia: diferencia por provincia o por cantón en
#      dos años de corte.
# Guarda las tablas (CSV) y los gráficos (PNG) en la carpeta `salida`.
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "05_menores_un_anio.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

# Configuración ----------------------------------------------------------------
territorio <- NULL               # NULL = país; o una provincia ("Azuay", "01")
nivel      <- "provincia"        # nivel de `territorio`: "provincia" o "canton"
anios      <- 2020:2030
cortes     <- c(2025, 2030)      # años de la comparación por provincia o cantón
escenarios <- c("oficial", "fecundidad_constante", "fecundidad_central",
                "fecundidad_baja", "fecundidad_bayesiana")
banda      <- c("fecundidad_bayesiana_p10", "fecundidad_bayesiana_p90")
mortalidad <- "oficial"          # "registrada" no cambia a los menores de 1 año
salida     <- "menores_1_anio"

# Nacimientos registrados (Estadísticas de Nacidos Vivos del INEC, serie 1.1.1:
# nacidos en el año e inscritos hasta la última fecha publicada; 2025 es
# provisional). Actualizar cuando el INEC publique un año nuevo.
nacimientos <- c(`2019` = 287092, `2020` = 268120, `2021` = 252726, `2022` = 251475,
                 `2023` = 240077, `2024` = 216360, `2025` = 208985)

dir.create(salida, showWarnings = FALSE)
nombre <- if (is.null(territorio)) "Ecuador" else as.character(territorio)
archivo <- function(x, ext) file.path(salida, paste0(x, "_", gsub("[^A-Za-z0-9]", "_", nombre), ".", ext))

# Población de 0 años de un escenario
menores_1 <- function(esc, anio = anios, nivel_c = NULL, filtro = territorio) {
  niv <- if (!is.null(nivel_c)) nivel_c else if (is.null(filtro)) "nacional" else nivel
  args <- list(nivel = niv, anio = anio, edad = c(0, 1), escenario = esc, mortalidad = mortalidad)
  if (!is.null(filtro)) args[[if (niv == "canton" && nivel == "provincia") "provincia" else nivel]] <- filtro
  d <- suppressMessages(do.call(poblacion, args))
  d <- d[d$edad == "0", ]
  d$escenario <- esc
  d
}

# 1. Serie por escenario ---------------------------------------------------------
serie <- do.call(rbind, lapply(escenarios, function(e) {
  d <- menores_1(e)
  d <- stats::aggregate(poblacion ~ anio + escenario, data = d, FUN = sum)
  d
}))
lim <- lapply(banda, function(e) stats::aggregate(poblacion ~ anio, data = menores_1(e), FUN = sum))
intervalo <- data.frame(anio = lim[[1]]$anio, p10 = lim[[1]]$poblacion, p90 = lim[[2]]$poblacion)

# 2. Diferencia con la proyección oficial -----------------------------------------
ref <- serie[serie$escenario == "oficial", ]
k <- match(serie$anio, ref$anio)
serie$dif_oficial     <- round(serie$poblacion - ref$poblacion[k])
serie$dif_oficial_pct <- round(100 * (serie$poblacion / ref$poblacion[k] - 1), 1)
serie$poblacion       <- round(serie$poblacion)

ancho <- reshape(serie[, c("anio", "escenario", "poblacion")], idvar = "anio",
                 timevar = "escenario", direction = "wide")
names(ancho) <- sub("^poblacion\\.", "", names(ancho))
ancho <- merge(ancho, transform(intervalo, p10 = round(p10), p90 = round(p90)), by = "anio", all.x = TRUE)
cat("\nMenores de 1 año,", nombre, "(población al 30 de junio)\n")
print(ancho, row.names = FALSE)

# 3. Nacimientos registrados (solo el país) ----------------------------------------
if (is.null(territorio)) {
  nac <- data.frame(anio = as.integer(names(nacimientos)), nacimientos = unname(nacimientos))
  ancho <- merge(ancho, nac, by = "anio", all.x = TRUE)
  # Población de 0 años al 30 de junio frente a los nacimientos del año: en un
  # año estable es cercano a 1 (nacidos de julio del año anterior a junio,
  # menos las defunciones). Si la proyección se aleja de los registros, el
  # cociente oficial crece y el de los escenarios se mantiene.
  ancho$cociente_oficial <- round(ancho$oficial / ancho$nacimientos, 3)
  ancho$cociente_central <- round(ancho$fecundidad_central / ancho$nacimientos, 3)
  cat("\nPoblación de 0 años / nacimientos registrados del año:\n")
  print(ancho[!is.na(ancho$nacimientos), c("anio", "nacimientos", "oficial", "cociente_oficial",
                                            "fecundidad_central", "cociente_central")],
        row.names = FALSE)
}
utils::write.csv(ancho, archivo("serie", "csv"), row.names = FALSE)

# 4. Por provincia o por cantón ----------------------------------------------------
nivel_det <- if (is.null(territorio)) "provincia" else "canton"
det <- do.call(rbind, lapply(c("oficial", "fecundidad_central"), function(e) {
  menores_1(e, anio = cortes, nivel_c = nivel_det,
            filtro = if (is.null(territorio)) NULL else territorio)
}))
nom <- if (nivel_det == "provincia") "provincia" else "canton"
det <- reshape(det[, c(nom, "anio", "escenario", "poblacion")], idvar = c(nom, "anio"),
               timevar = "escenario", direction = "wide")
names(det) <- sub("^poblacion\\.", "", names(det))
det$dif <- round(det$fecundidad_central - det$oficial)
det$dif_pct <- round(100 * (det$fecundidad_central / det$oficial - 1), 1)
det$oficial <- round(det$oficial); det$fecundidad_central <- round(det$fecundidad_central)
det <- det[order(det$anio, det$dif_pct), ]
cat("\nMenores de 1 año por ", nom, ": escenario central frente a la proyección oficial\n", sep = "")
print(det, row.names = FALSE)
utils::write.csv(det, archivo(paste0("por_", nom), "csv"), row.names = FALSE)

# Gráficos ------------------------------------------------------------------------
if (requireNamespace("ggplot2", quietly = TRUE)) {
  library(ggplot2)
  etiquetas <- c(oficial = "Oficial INEC", fecundidad_constante = "Fecundidad constante",
                 fecundidad_central = "Fecundidad central", fecundidad_baja = "Fecundidad baja",
                 fecundidad_bayesiana = "Bayesiana (mediana)")
  serie$escenario <- factor(serie$escenario, levels = escenarios, labels = etiquetas[escenarios])
  g <- ggplot(serie, aes(anio, poblacion / 1000)) +
    geom_ribbon(data = intervalo, aes(anio, ymin = p10 / 1000, ymax = p90 / 1000),
                inherit.aes = FALSE, fill = "#A8CBF2", alpha = 0.6) +
    geom_vline(xintercept = 2022.5, linetype = "dashed", color = "grey60") +
    geom_line(aes(color = escenario, linetype = escenario), linewidth = 1) +
    scale_color_manual(values = c("#153F57", "#5B8C5A", "#BA6518", "#8E2C2C", "#1C64B8")) +
    scale_linetype_manual(values = c("solid", "longdash", "solid", "longdash", "dotted")) +
    scale_x_continuous(breaks = anios) +
    labs(title = paste0(nombre, ": menores de 1 año"),
         subtitle = "Población de 0 años al 30 de junio. Banda: intervalo del 80 % de bayesTFR",
         x = NULL, y = "Miles", color = NULL, linetype = NULL,
         caption = "Fuente: INEC, Revisión 2024 y Nacidos Vivos; escenarios de pobecu (no oficiales).") +
    theme_minimal(base_size = 12) + theme(legend.position = "bottom")
  if (is.null(territorio)) {
    g <- g + geom_point(data = nac[nac$anio %in% anios, ], aes(anio, nacimientos / 1000),
                        inherit.aes = FALSE, shape = 21, fill = "white", size = 2.5) +
      labs(subtitle = paste("Población de 0 años al 30 de junio. Puntos: nacimientos registrados.",
                            "Banda: intervalo del 80 % de bayesTFR"))
  }
  ggsave(archivo("serie", "png"), g, width = 10, height = 6, dpi = 150, bg = "white")

  d2 <- det[det$anio == max(cortes), ]
  d2[[nom]] <- factor(d2[[nom]], levels = d2[[nom]][order(d2$dif_pct)])
  g2 <- ggplot(d2, aes(dif_pct, .data[[nom]])) +
    geom_col(fill = "#BA6518", width = 0.7) +
    geom_text(aes(label = format(dif_pct, decimal.mark = ",")), hjust = 1.15, size = 3, color = "grey20") +
    scale_x_continuous(expand = expansion(mult = c(0.12, 0.02))) +
    labs(title = paste0("Menores de 1 año en ", max(cortes), ": escenario central frente a la proyección oficial"),
         subtitle = nombre, x = "Diferencia (%)", y = NULL) +
    theme_minimal(base_size = 11)
  ggsave(archivo(paste0("por_", nom), "png"), g2, width = 9, height = max(4, 0.28 * nrow(d2) + 1.5),
         dpi = 150, bg = "white")
}
cat("\nArchivos en", normalizePath(salida), "\n")
