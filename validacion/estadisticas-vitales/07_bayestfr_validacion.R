# ==============================================================================
# Paso 2c. Validación fuera de muestra de bayesTFR
# ==============================================================================
# Pregunta: si el modelo se hubiera ajustado con los datos disponibles hasta un
# año de corte, ¿habría anticipado la caída de la fecundidad registrada después?
#
# Para cada corte (2019 y 2022 por defecto):
#   - Todos los países terminan en el corte (no se usan WPP 2024 posteriores) y
#     present.year = corte. Ecuador, como en 05_bayestfr_simulacion.R: WPP 2024
#     hasta 2019 y, desde 2022, la variación relativa de la TGF registrada; 2020-
#     2021 interpolados. Con corte 2019 Ecuador es solo WPP 2024 hasta 2019.
#   - Fase II, fase III y predicción hasta 2035 con la misma especificación.
#   - Se comparan los años retenidos (corte+1 a 2025, sin 2020-2021) con la TGF
#     registrada: error de la mediana, percentil de lo observado y si cae en
#     los intervalos del 80 % y del 95 %. Referentes deterministas desde el
#     mismo corte: TGF constante y convergencia a 1,20 con semivida de 5 años
#     (la regla de la variante central), y la TGF implícita del INEC.
#
# Limitación: WPP 2024 para los demás países hasta el corte ya incorpora
# información posterior (revisiones de 2024); no es una prueba en tiempo real.
#
# Ejecutar desde la raíz del repositorio (unas dos horas por corte con 8 núcleos):
#   Rscript validacion/estadisticas-vitales/07_bayestfr_validacion.R
# Variables de entorno: BAYESTFR_CORTES ("2019,2022"), BAYESTFR_ITER (10000),
# BAYESTFR_CADENAS (8), BAYESTFR_ITER3 (200000), BAYESTFR_REUSAR=1 (solo
# rehace el diagnóstico y la predicción con las simulaciones guardadas).
# ==============================================================================

suppressPackageStartupMessages({
  library(bayesTFR)
  library(wpp2024)
})
source("validacion/estadisticas-vitales/funciones_escenario.R")   # anios_covid

dir_base <- "validacion/estadisticas-vitales"
dir_res  <- file.path(dir_base, "resultados")
cortes   <- as.integer(strsplit(Sys.getenv("BAYESTFR_CORTES", "2019,2022"), ",")[[1]])
iter     <- as.integer(Sys.getenv("BAYESTFR_ITER", "10000"))
cadenas  <- as.integer(Sys.getenv("BAYESTFR_CADENAS", "8"))
iter3    <- as.integer(Sys.getenv("BAYESTFR_ITER3", "200000"))
reusar   <- Sys.getenv("BAYESTFR_REUSAR") == "1"
# Calentamiento y trayectorias: cambiarlos solo para pruebas rápidas
burnin  <- as.integer(Sys.getenv("BAYESTFR_BURNIN", "2000"))
burnin3 <- as.integer(Sys.getenv("BAYESTFR_BURNIN3", "10000"))
nr_traj <- as.integer(Sys.getenv("BAYESTFR_TRAJ", "2000"))
thin <- 10L
dir_prueba <- Sys.getenv("BAYESTFR_PRUEBA")   # sufijo de carpeta para pruebas
semilla <- 2026L; anio_fin <- 2035L; anio_empalme <- 2019L; codigo_ecuador <- 218L
umbral_atasco <- 10
piso_central <- 1.20; semivida <- 5

data(tfr1, package = "wpp2024")
reg <- read.csv(file.path(dir_res, "fecundidad_tgf_observada.csv"))
reg <- setNames(reg$tgf, reg$anio)
inec <- read.csv(file.path(dir_res, "fecundidad_tgf_variantes.csv"))
inec <- inec[inec$variante == "inec_implicita", ]
inec <- setNames(inec$tgf, inec$anio)
e0 <- which(tfr1$country_code == codigo_ecuador)
base <- tfr1[e0, as.character(anio_empalme)]
escala <- reg[[as.character(anio_empalme)]] / base          # registro / WPP en 2019

validar_corte <- function(corte) {
  cat(sprintf("\n================ Corte %d ================\n", corte))
  stopifnot(corte >= anio_empalme, !corte %in% anios_covid)
  dir_sim <- file.path(dir_base, "simulaciones", sprintf("bayestfr-corte-%d%s", corte, dir_prueba))
  archivo <- file.path(dir_base, "simulaciones", sprintf("tfr_entrada_corte_%d.txt", corte))

  # 1. Datos hasta el corte
  d <- tfr1
  for (a in as.character((corte + 1):2023)) if (a %in% names(d)) d[[a]] <- NA_real_
  d$last.observed <- corte
  e <- which(d$country_code == codigo_ecuador)
  anios_post <- as.integer(names(reg))
  anios_post <- anios_post[anios_post > anio_empalme & anios_post <= corte]
  for (a in anios_post) d[e, as.character(a)] <- base * reg[[as.character(a)]] / reg[[as.character(anio_empalme)]]
  if (length(anios_post)) {
    a1 <- min(anios_post)
    for (a in anios_covid) d[e, as.character(a)] <- base + (d[e, as.character(a1)] - base) *
      (a - anio_empalme) / (a1 - anio_empalme)
  }
  d$last.observed[e] <- corte
  dir.create(dirname(archivo), recursive = TRUE, showWarnings = FALSE)
  write.table(d, archivo, sep = "\t", row.names = FALSE, na = "")
  cat("Ecuador, TGF que entra al modelo (escala WPP), 2013-corte:\n")
  print(round(unlist(d[e, as.character(2013:corte)]), 3))

  # 2. MCMC
  tiempos <- c()
  if (!reusar) {
    t0 <- Sys.time()
    run.tfr.mcmc(output.dir = dir_sim, iter = iter, nr.chains = cadenas, thin = thin,
                 annual = TRUE, ar.phase2 = TRUE, wpp.year = 2024, start.year = 1950,
                 present.year = corte, my.tfr.file = archivo, use.wpp.data = FALSE,
                 replace.output = TRUE, seed = semilla, parallel = TRUE, nr.nodes = cadenas)
    tiempos["fase_II_min"] <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
    t0 <- Sys.time()
    run.tfr3.mcmc(sim.dir = dir_sim, nr.chains = cadenas, iter = iter3, thin = thin,
                  replace.output = TRUE, seed = semilla, parallel = TRUE, nr.nodes = cadenas)
    tiempos["fase_III_min"] <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
  }
  mc2 <- get.tfr.mcmc(dir_sim); mc3 <- get.tfr3.mcmc(dir_sim)
  stopifnot(mc2$meta$present.year == corte)
  ids2 <- as.integer(names(mc2$mcmc.list))

  # Cadenas atascadas (misma regla que 05_bayestfr_simulacion.R)
  clh <- coda.list.mcmc(mc2, par.names = setdiff(tfr.parameter.names(), "alpha"),
                        par.names.cs = NULL, burnin = burnin)
  medias <- sapply(clh, colMeans)
  sd_dentro <- sqrt(rowMeans(sapply(clh, function(x) apply(x, 2, var))))
  z <- abs(medias - apply(medias, 1, median)) / sd_dentro
  z[is.nan(z)] <- 0
  # Con menos de 3 cadenas la mediana no identifica una cadena atascada
  excl <- if (length(ids2) >= 3) apply(z, 2, max) > umbral_atasco else rep(FALSE, length(ids2))
  cadenas2 <- ids2[!excl]
  stopifnot(length(cadenas2) >= 2)
  cat("Cadenas excluidas:", if (any(excl)) ids2[excl] else "ninguna", "\n")

  conv <- function(cl) coda::gelman.diag(cl, autoburnin = FALSE, multivariate = FALSE)$psrf[, 1]
  r2 <- conv(coda.list.mcmc(mc2, country = codigo_ecuador, chain.ids = cadenas2, burnin = burnin))
  r3 <- conv(coda.list.mcmc3(mc3, burnin = burnin3))
  r_all <- c(r2, r3); r_all <- r_all[!grepl("^(alpha|gamma)_", names(r_all))]
  cat(sprintf("Convergencia: %d de %d parámetros identificados con R > 1,1\n",
              sum(r_all > 1.1, na.rm = TRUE), sum(!is.na(r_all))))

  # 3. Predicción
  t0 <- Sys.time()
  pred <- tfr.predict(mcmc.set = get.tfr.mcmc(dir_sim, chain.ids = cadenas2), mcmc3.set = mc3,
                      end.year = anio_fin, replace.output = TRUE, nr.traj = nr_traj,
                      burnin = burnin, burnin3 = burnin3, use.tfr3 = TRUE, seed = semilla,
                      verbose = FALSE)
  tiempos["prediccion_min"] <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
  tr <- get.tfr.trajectories(pred, codigo_ecuador) * escala      # escala de registro

  # 4. Evaluación en los años retenidos
  anios_eval <- as.integer(names(reg)); anios_eval <- anios_eval[anios_eval > corte & !anios_eval %in% anios_covid]
  tgf_corte <- reg[[as.character(corte)]]
  q <- function(a, p) unname(quantile(tr[as.character(a), ], p))
  ev <- do.call(rbind, lapply(anios_eval, function(a) {
    obs <- reg[[as.character(a)]]
    central <- piso_central + (tgf_corte - piso_central) * 2^(-(a - corte) / semivida)
    data.frame(corte = corte, anio = a, horizonte = a - corte, observada = obs,
               bayes_mediana = q(a, 0.5), bayes_p10 = q(a, 0.1), bayes_p90 = q(a, 0.9),
               bayes_p2_5 = q(a, 0.025), bayes_p97_5 = q(a, 0.975),
               percentil_observada = mean(tr[as.character(a), ] <= obs),
               en_80 = obs >= q(a, 0.1) & obs <= q(a, 0.9),
               en_95 = obs >= q(a, 0.025) & obs <= q(a, 0.975),
               constante = tgf_corte, central = central, inec = unname(inec[as.character(a)]))
  }))
  for (m in c("bayes_mediana", "constante", "central", "inec")) ev[[paste0("error_", m)]] <- ev[[m]] - ev$observada
  cat("\nAños retenidos (TGF, escala de registro):\n")
  print(ev[, c("anio", "observada", "bayes_mediana", "bayes_p10", "bayes_p90", "percentil_observada",
               "constante", "central", "inec")], digits = 3, row.names = FALSE)

  proy <- data.frame(corte = corte, anio = as.integer(rownames(tr)),
                     mediana = apply(tr, 1, median), p10 = apply(tr, 1, quantile, 0.1),
                     p90 = apply(tr, 1, quantile, 0.9))
  if (length(tiempos)) { cat("Tiempos (minutos):\n"); print(round(tiempos, 1)) }
  list(evaluacion = ev, proyeccion = proy,
       convergencia = data.frame(corte = corte, parametro = names(r_all), r_hat = unname(r_all)),
       cadenas_excluidas = ids2[excl], tiempos = tiempos)
}

res <- lapply(cortes, validar_corte)
ev   <- do.call(rbind, lapply(res, `[[`, "evaluacion"))
proy <- do.call(rbind, lapply(res, `[[`, "proyeccion"))
conv <- do.call(rbind, lapply(res, `[[`, "convergencia"))
if (nzchar(dir_prueba)) dir_res <- tempdir()
write.csv(ev,   file.path(dir_res, "bayestfr_validacion_evaluacion.csv"), row.names = FALSE)
write.csv(proy, file.path(dir_res, "bayestfr_validacion_proyeccion.csv"), row.names = FALSE)
write.csv(conv, file.path(dir_res, "bayestfr_validacion_convergencia.csv"), row.names = FALSE)

# Resumen por corte: error absoluto medio de cada método y cobertura de bayesTFR
resumen <- do.call(rbind, lapply(split(ev, ev$corte), function(x) data.frame(
  corte = x$corte[1], anios = paste(range(x$anio), collapse = "-"),
  mae_bayes = mean(abs(x$error_bayes_mediana)), mae_constante = mean(abs(x$error_constante)),
  mae_central = mean(abs(x$error_central)), mae_inec = mean(abs(x$error_inec)),
  cobertura_80 = mean(x$en_80), cobertura_95 = mean(x$en_95))))
write.csv(resumen, file.path(dir_res, "bayestfr_validacion_resumen.csv"), row.names = FALSE)
cat("\n=== Resumen: error absoluto medio de la TGF (hijos por mujer) y cobertura ===\n")
print(resumen, digits = 3, row.names = FALSE)
