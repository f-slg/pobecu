# Figuras de bayesTFR para el README del paquete (sección 14).
#
# Lee las tablas que escriben 05, 06 y 07 en resultados/ y guarda en
# man/figures/:
#   README-bayestfr-abanico.png      TGF registrada y abanico de bayesTFR
#                                    (intervalos del 50, 80 y 95 %) frente a
#                                    las variantes deterministas y el INEC.
#   README-bayestfr-validacion.png   Validación fuera de muestra: lo que cada
#                                    método proyectaba con datos hasta 2019 y
#                                    hasta 2022 frente a la TGF registrada.
#   README-bayestfr-convergencia.png Diagnóstico de Gelman-Rubin (R) de los
#                                    parámetros identificados de la corrida de
#                                    62 000 iteraciones.
#
# Se ejecuta desde la raíz del repositorio:
#   Rscript validacion/estadisticas-vitales/08_bayestfr_figuras.R

suppressPackageStartupMessages({
  library(ggplot2)
})

dir_res <- file.path("validacion", "estadisticas-vitales", "resultados")
dir_fig <- file.path("man", "figures")

# Paleta: azul para bayesTFR (una sola tonalidad, de claro a oscuro para los
# intervalos) y colores categóricos fijos para los demás métodos.
col_bayes <- c(i95 = "#d6e6f9", i80 = "#a8cbf2", i50 = "#6fa8e8", med = "#1c64b8")
col_metodo <- c(
  "INEC (oficial)"       = "#f47230",
  "Central (pobecu)"     = "#00a083",
  "Constante"            = "#8a6d00",
  "Baja"                 = "#c2457a"
)
tinta <- "#191919"
tinta2 <- "#5c5c5c"
rejilla <- "#e6e6e6"

tema <- theme_minimal(base_size = 12) +
  theme(
    text = element_text(colour = tinta),
    plot.title = element_text(face = "bold", size = 15, margin = margin(b = 4)),
    plot.title.position = "plot",
    plot.subtitle = element_text(colour = tinta2, size = 11, margin = margin(b = 10)),
    plot.caption = element_text(colour = tinta2, size = 8.5, hjust = 0,
                                margin = margin(t = 10)),
    plot.caption.position = "plot",
    axis.text = element_text(colour = tinta2),
    axis.title = element_text(colour = tinta2, size = 10.5),
    panel.grid.major = element_line(colour = rejilla, linewidth = 0.35),
    panel.grid.minor = element_blank(),
    legend.position = "top",
    legend.justification = "left",
    legend.title = element_blank(),
    legend.text = element_text(size = 10),
    strip.text = element_text(face = "bold", size = 11.5, hjust = 0),
    plot.margin = margin(14, 18, 10, 14)
  )

guardar <- function(g, nombre, w = 10, h = 6.2) {
  ggsave(file.path(dir_fig, nombre), g, width = w, height = h, dpi = 160,
         bg = "white")
  message("Guardada ", file.path(dir_fig, nombre))
}

# 1. Abanico --------------------------------------------------------------

tgf <- read.csv(file.path(dir_res, "bayestfr_comparacion_tgf.csv"))
obs <- tgf[!is.na(tgf$observada), c("anio", "observada")]
obs$covid <- obs$anio %in% 2020:2021
ult <- max(obs$anio)
proy <- tgf[!is.na(tgf$bayes_p50), ]

# El intervalo del 50 % no está en la tabla de 06: se interpola en escala
# normal entre la mediana y el p10/p90 (z del 25 % = 0,674; del 10 % = 1,282).
k50 <- qnorm(0.75) / qnorm(0.90)
proy$bayes_p25 <- proy$bayes_p50 - k50 * (proy$bayes_p50 - proy$bayes_p10)
proy$bayes_p75 <- proy$bayes_p50 + k50 * (proy$bayes_p90 - proy$bayes_p50)

variantes <- rbind(
  data.frame(anio = proy$anio, tgf = proy$inec, metodo = "INEC (oficial)"),
  data.frame(anio = proy$anio, tgf = proy$central, metodo = "Central (pobecu)"),
  data.frame(anio = proy$anio, tgf = proy$constante, metodo = "Constante"),
  data.frame(anio = proy$anio, tgf = proy$baja, metodo = "Baja")
)
variantes <- variantes[!is.na(variantes$tgf), ]
variantes$metodo <- factor(variantes$metodo, levels = names(col_metodo))
etiq <- do.call(rbind, lapply(split(variantes, variantes$metodo),
                              function(d) d[which.max(d$anio), ]))

g1 <- ggplot() +
  geom_ribbon(data = proy, aes(anio, ymin = bayes_p2_5, ymax = bayes_p97_5),
              fill = col_bayes[["i95"]]) +
  geom_ribbon(data = proy, aes(anio, ymin = bayes_p10, ymax = bayes_p90),
              fill = col_bayes[["i80"]]) +
  geom_ribbon(data = proy, aes(anio, ymin = bayes_p25, ymax = bayes_p75),
              fill = col_bayes[["i50"]], alpha = 0.75) +
  geom_line(data = proy, aes(anio, bayes_p50), colour = col_bayes[["med"]],
            linewidth = 1.1) +
  geom_line(data = variantes, aes(anio, tgf, colour = metodo),
            linewidth = 0.8, linetype = "22") +
  geom_text(data = etiq, aes(anio + 0.6, tgf, label = metodo, colour = metodo),
            hjust = 0, size = 3.3, show.legend = FALSE) +
  geom_line(data = obs, aes(anio, observada), colour = tinta, linewidth = 0.6) +
  geom_point(data = obs, aes(anio, observada, shape = covid), colour = tinta,
             fill = "white", size = 2.1, stroke = 0.9, show.legend = FALSE) +
  scale_shape_manual(values = c(`FALSE` = 19, `TRUE` = 21)) +
  annotate("text", x = ult - 0.3, y = max(obs$observada) * 0.995,
           label = "TGF registrada\n(INEC)", hjust = 1, vjust = 1,
           size = 3.3, colour = tinta, lineheight = 0.95) +
  annotate("text", x = 2050, y = proy$bayes_p97_5[proy$anio == 2050] + 0.03,
           label = "bayesTFR: mediana e intervalos\ndel 50, 80 y 95 %",
           hjust = 1, vjust = 0, size = 3.3, colour = col_bayes[["med"]],
           lineheight = 0.95) +
  scale_colour_manual(values = col_metodo) +
  scale_x_continuous(breaks = seq(2015, 2050, 5),
                     expand = expansion(mult = c(0.01, 0.13))) +
  scale_y_continuous(labels = function(x) format(x, decimal.mark = ",", nsmall = 1)) +
  labs(
    title = "Ecuador: la fecundidad seguirá por debajo de lo que supone el INEC",
    subtitle = sprintf(paste0("Tasa global de fecundidad (hijos por mujer), registrada hasta %d ",
                              "y proyectada con bayesTFR (62 000 iteraciones, 7 cadenas)"), ult),
    x = NULL, y = "Hijos por mujer",
    caption = paste0("2020-2021 (COVID-19) sin dato: se excluyen del ajuste. ",
                     "Escala de registro (TGF de WPP 2024 × 0,9695).\n",
                     "Fuente: INEC, Estadísticas Vitales; ONU, WPP 2024; ",
                     "cálculos propios con bayesTFR (Ševčíková, Alkema y Raftery).")
  ) +
  tema + theme(legend.position = "none")
guardar(g1, "README-bayestfr-abanico.png")

# 2. Validación fuera de muestra ------------------------------------------

ev <- read.csv(file.path(dir_res, "bayestfr_validacion_evaluacion.csv"))
pv <- read.csv(file.path(dir_res, "bayestfr_validacion_proyeccion.csv"))
res <- read.csv(file.path(dir_res, "bayestfr_validacion_resumen.csv"))
cortes <- sort(unique(ev$corte))
pv <- pv[pv$anio <= ult, ]

rotulo <- function(cc) {
  r <- res[res$corte == cc, ]
  sprintf("Datos hasta %d · error medio: bayesTFR %s · central %s · INEC %s",
          cc, format(round(r$mae_bayes, 2), decimal.mark = ","),
          format(round(r$mae_central, 2), decimal.mark = ","),
          format(round(r$mae_inec, 2), decimal.mark = ","))
}
pv$panel <- factor(vapply(pv$corte, rotulo, ""), levels = vapply(cortes, rotulo, ""))
ev$panel <- factor(vapply(ev$corte, rotulo, ""), levels = levels(pv$panel))

obs_v <- do.call(rbind, lapply(cortes, function(cc) {
  d <- obs[obs$anio >= 2013, ]
  d$corte <- cc
  d$fuera <- d$anio > cc & !d$covid
  d
}))
obs_v$panel <- factor(vapply(obs_v$corte, rotulo, ""), levels = levels(pv$panel))

ref <- rbind(
  data.frame(panel = ev$panel, anio = ev$anio, tgf = ev$inec, metodo = "INEC (oficial)"),
  data.frame(panel = ev$panel, anio = ev$anio, tgf = ev$central, metodo = "Central (pobecu)"),
  data.frame(panel = ev$panel, anio = ev$anio, tgf = ev$constante, metodo = "Constante")
)
ref$metodo <- factor(ref$metodo, levels = names(col_metodo))
cortes_df <- data.frame(panel = factor(vapply(cortes, rotulo, ""), levels = levels(pv$panel)),
                        corte = cortes)

g2 <- ggplot() +
  geom_vline(data = cortes_df, aes(xintercept = corte + 0.5), colour = tinta2,
             linewidth = 0.4, linetype = "dotted") +
  geom_ribbon(data = pv, aes(anio, ymin = p10, ymax = p90),
              fill = col_bayes[["i80"]]) +
  geom_line(data = pv, aes(anio, mediana), colour = col_bayes[["med"]],
            linewidth = 1.05) +
  geom_line(data = ref, aes(anio, tgf, colour = metodo), linewidth = 0.8,
            linetype = "22") +
  geom_line(data = obs_v, aes(anio, observada), colour = tinta, linewidth = 0.5) +
  geom_point(data = obs_v, aes(anio, observada, shape = interaction(fuera, covid)),
             colour = tinta, fill = "white", size = 2.2, stroke = 0.9) +
  scale_shape_manual(
    values = c(`FALSE.FALSE` = 19, `TRUE.FALSE` = 23, `FALSE.TRUE` = 21),
    labels = c(`FALSE.FALSE` = "Registrada, usada en el ajuste",
               `TRUE.FALSE` = "Registrada, retenida (a predecir)",
               `FALSE.TRUE` = "2020-2021, excluida"),
    breaks = c("FALSE.FALSE", "TRUE.FALSE", "FALSE.TRUE")
  ) +
  scale_colour_manual(values = col_metodo[1:3]) +
  facet_wrap(~panel, ncol = 1) +
  scale_x_continuous(breaks = seq(2013, 2025, 2)) +
  scale_y_continuous(labels = function(x) format(x, decimal.mark = ",", nsmall = 1)) +
  guides(shape = guide_legend(order = 1, nrow = 1),
         colour = guide_legend(order = 2, override.aes = list(linewidth = 1))) +
  labs(
    title = "Validación fuera de muestra: la TGF cayó más rápido de lo que esperaba bayesTFR",
    subtitle = paste0("Banda: intervalo del 80 % de bayesTFR; línea azul: mediana.\n",
                      "Error medio: error absoluto medio en hijos por mujer en los años retenidos"),
    x = NULL, y = "Hijos por mujer",
    caption = paste0("Cada corte vuelve a estimar el modelo con todos los países truncados en ese año ",
                     "(10 000 iteraciones, 8 cadenas). Escala de registro.\n",
                     "Central: desde la TGF del corte, semivida de 5 años hacia un piso de 1,20; piso y semivida se fijaron ",
                     "conociendo 2025,\nasí que su ventaja no es del todo fuera de muestra (tampoco la del INEC, ",
                     "Revisión 2024, en el corte 2019).")
  ) +
  tema + theme(legend.box = "vertical", legend.spacing.y = unit(2, "pt"))
guardar(g2, "README-bayestfr-validacion.png", h = 7.6)

# 3. Convergencia ---------------------------------------------------------

cv <- read.csv(file.path(dir_res, "bayestfr_convergencia.csv"))
cv <- cv[cv$identificado & !is.na(cv$r_hat), ]
cv$fase <- ifelse(cv$fase == "II", "Fase II (parámetros mundiales)",
                  "Fase III (fecundidad baja, por país)")
cv <- cv[order(cv$fase, cv$r_hat), ]
cv$orden <- ave(cv$r_hat, cv$fase, FUN = seq_along)
top <- do.call(rbind, lapply(split(cv, cv$fase), function(d) tail(d, if (nrow(d) > 40) 1 else 3)))
n_mal <- sum(cv$r_hat > 1.1)

g3 <- ggplot(cv, aes(r_hat, orden)) +
  annotate("rect", xmin = 1.1, xmax = Inf, ymin = -Inf, ymax = Inf,
           fill = "#fbe3e3") +
  geom_vline(xintercept = 1, colour = tinta2, linewidth = 0.35) +
  geom_vline(xintercept = 1.1, colour = "#c0392b", linewidth = 0.5,
             linetype = "22") +
  geom_segment(aes(x = 1, xend = r_hat, yend = orden), colour = "#a8cbf2",
               linewidth = 0.45) +
  geom_point(colour = col_bayes[["med"]], size = 1.7) +
  geom_text(data = top, aes(label = parametro), hjust = 0, nudge_x = 0.002,
            size = 3, colour = tinta2) +
  annotate("text", x = 1.098, y = Inf, label = "umbral 1,1", hjust = 1,
           vjust = 1.5, size = 3.2, colour = "#c0392b") +
  facet_wrap(~fase, ncol = 2, scales = "free_y") +
  scale_x_continuous(limits = c(0.995, 1.115),
                     breaks = c(1, 1.025, 1.05, 1.075, 1.1),
                     labels = function(x) format(x, decimal.mark = ",")) +
  scale_y_continuous(breaks = NULL) +
  labs(
    title = sprintf("Convergencia: %d de %d parámetros superan el umbral de Gelman-Rubin",
                    n_mal, nrow(cv)),
    subtitle = "R-hat por parámetro identificado; 1 indica que las cadenas exploran la misma distribución",
    x = "R-hat (diagnóstico de Gelman-Rubin)", y = NULL,
    caption = paste0("Fase II: 62 000 iteraciones × 8 cadenas (cadena 7 excluida por quedar atascada, ",
                     "z = 66,8). Fase III: 200 000 iteraciones × 8 cadenas.\n",
                     "Se omiten los parámetros no identificados (alpha, gamma de Ecuador), ",
                     "que bayesTFR no usa para juzgar la convergencia.")
  ) +
  tema
guardar(g3, "README-bayestfr-convergencia.png", h = 6)
