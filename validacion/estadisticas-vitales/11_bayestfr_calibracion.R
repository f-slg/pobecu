# ==============================================================================
# Paso 5b. Calibración de los intervalos de bayesTFR
# ==============================================================================
# Pregunta: ¿cuánto hay que ensanchar el intervalo del 80 % de bayesTFR para
# que cubra de verdad el 80 % de lo observado después del corte?
#
# Evidencia: las corridas fuera de muestra de 07_bayestfr_validacion.R (cortes
# 2019 y 2022) predicen la TGF de TODOS los países, no solo de Ecuador. Para
# los demás países, lo "observado" después del corte es la estimación de
# WPP 2024 (hasta 2023). Ecuador no entra en la estimación: se usa como prueba,
# con su TGF registrada hasta 2025.
#
# Método (recalibración por cuantiles, con la mediana del modelo intacta):
#   s = (mediana - observada) / (mediana - p10)   desviación hacia abajo
#   t = (observada - mediana) / (p90 - mediana)   desviación hacia arriba
#   lambda_inf = percentil 90 de s;  lambda_sup = percentil 90 de t
#   p10 calibrado = mediana - lambda_inf * (mediana - p10)
#   p90 calibrado = mediana + lambda_sup * (p90 - mediana)
# Con lambda = 1 el intervalo ya estaba calibrado; lambda > 1 lo ensancha.
# Se estima en tres grupos de referencia: todos los países, América Latina y el
# Caribe, y países con TGF baja en el corte (1,4 a 2,3), comparables a Ecuador.
#
# Ejecutar desde la raíz del repositorio (unos minutos):
#   Rscript validacion/estadisticas-vitales/11_bayestfr_calibracion.R
# ==============================================================================

suppressPackageStartupMessages({
  library(bayesTFR)
  library(wpp2024)
})

dir_base <- "validacion/estadisticas-vitales"
dir_res  <- file.path(dir_base, "resultados")
cortes   <- c(2019L, 2022L)
codigo_ecuador <- 218L
ultimo_wpp <- 2023L                      # último año estimado (no proyectado) de WPP 2024
tgf_baja <- c(1.4, 2.3)                  # grupo comparable a Ecuador
data(tfr1, package = "wpp2024")

# 1. Desviaciones estandarizadas por país, corte y horizonte ---------------------
desviaciones <- function(corte) {
  pred <- get.tfr.prediction(file.path(dir_base, "simulaciones", sprintf("bayestfr-corte-%d", corte)))
  reg  <- pred$mcmc.set$meta$regions
  do.call(rbind, lapply(seq_along(reg$country_code), function(i) {
    cod <- reg$country_code[i]
    if (cod == codigo_ecuador) return(NULL)
    fila <- tfr1[tfr1$country_code == cod, ]
    if (nrow(fila) != 1) return(NULL)
    tr <- get.tfr.trajectories(pred, cod)
    anios <- (corte + 1):ultimo_wpp
    do.call(rbind, lapply(anios, function(a) {
      x <- tr[as.character(a), ]
      q <- quantile(x, c(0.1, 0.5, 0.9), names = FALSE)
      obs <- fila[[as.character(a)]]
      data.frame(corte = corte, country_code = cod, pais = reg$country_name[i],
                 area = reg$area_name[i], anio = a, horizonte = a - corte,
                 tgf_corte = fila[[as.character(corte)]], observada = obs,
                 p10 = q[1], mediana = q[2], p90 = q[3],
                 pit = mean(x <= obs))
    }))
  }))
}
d <- do.call(rbind, lapply(cortes, desviaciones))
d$s <- (d$mediana - d$observada) / (d$mediana - d$p10)
d$t <- (d$observada - d$mediana) / (d$p90 - d$mediana)
d$en_80 <- d$observada >= d$p10 & d$observada <= d$p90
d <- d[is.finite(d$s) & is.finite(d$t), ]

grupos <- list(
  todos   = rep(TRUE, nrow(d)),
  america_latina = d$area == "Latin America and the Caribbean",
  tgf_baja = d$tgf_corte >= tgf_baja[1] & d$tgf_corte <= tgf_baja[2]
)

# 2. Factores de calibración ------------------------------------------------------
factores <- do.call(rbind, lapply(names(grupos), function(g) {
  x <- d[grupos[[g]], ]
  data.frame(grupo = g, paises = length(unique(x$country_code)), casos = nrow(x),
             cobertura_80 = mean(x$en_80),
             bajo_p10 = mean(x$observada < x$p10), sobre_p90 = mean(x$observada > x$p90),
             sesgo_mediana = median(x$observada - x$mediana),
             lambda_inf = unname(quantile(x$s, 0.9)), lambda_sup = unname(quantile(x$t, 0.9)))
}))
cat("Cobertura del intervalo del 80 % y factores de calibración:\n")
print(factores, digits = 3, row.names = FALSE)

por_horizonte <- aggregate(cbind(en_80, bajo_p10 = observada < p10, sobre_p90 = observada > p90) ~
                             horizonte, data = d[grupos$tgf_baja, ], FUN = mean)
cat("\nGrupo de TGF baja, por horizonte:\n"); print(por_horizonte, digits = 3)

# 3. Prueba en Ecuador (no usado para estimar) ------------------------------------
ev <- read.csv(file.path(dir_res, "bayestfr_validacion_evaluacion.csv"))
prueba <- do.call(rbind, lapply(seq_len(nrow(factores)), function(k) {
  f <- factores[k, ]
  p10c <- ev$bayes_mediana - f$lambda_inf * (ev$bayes_mediana - ev$bayes_p10)
  p90c <- ev$bayes_mediana + f$lambda_sup * (ev$bayes_p90 - ev$bayes_mediana)
  data.frame(grupo = f$grupo, casos = nrow(ev),
             cobertura_80_original = mean(ev$en_80),
             cobertura_80_calibrada = mean(ev$observada >= p10c & ev$observada <= p90c))
}))
cat("\nEcuador (TGF registrada 2022-2025, cortes 2019 y 2022):\n")
print(prueba, digits = 3, row.names = FALSE)

# 4. Intervalo calibrado de la corrida principal ----------------------------------
tgf <- read.csv(file.path(dir_res, "bayestfr_comparacion_tgf.csv"))
tgf <- tgf[!is.na(tgf$bayes_p50), c("anio", "bayes_p10", "bayes_p50", "bayes_p90")]
cal <- do.call(rbind, lapply(seq_len(nrow(factores)), function(k) {
  f <- factores[k, ]
  data.frame(grupo = f$grupo, anio = tgf$anio, mediana = tgf$bayes_p50,
             p10 = tgf$bayes_p10, p90 = tgf$bayes_p90,
             p10_calibrado = tgf$bayes_p50 - f$lambda_inf * (tgf$bayes_p50 - tgf$bayes_p10),
             p90_calibrado = tgf$bayes_p50 + f$lambda_sup * (tgf$bayes_p90 - tgf$bayes_p50))
}))
cat("\nTGF de Ecuador, intervalo del 80 % original y calibrado:\n")
print(cal[cal$anio %in% c(2030, 2035, 2040, 2050), ], digits = 3, row.names = FALSE)

write.csv(d, file.path(dir_res, "bayestfr_calibracion_casos.csv"), row.names = FALSE)
write.csv(factores, file.path(dir_res, "bayestfr_calibracion_factores.csv"), row.names = FALSE)
write.csv(prueba, file.path(dir_res, "bayestfr_calibracion_prueba_ecuador.csv"), row.names = FALSE)
write.csv(cal, file.path(dir_res, "bayestfr_calibracion_tgf.csv"), row.names = FALSE)
cat("\nResultados en", dir_res, "\n")
