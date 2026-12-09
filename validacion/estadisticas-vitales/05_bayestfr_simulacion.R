# ==============================================================================
# Paso 2a. Proyección probabilística de la TGF con bayesTFR (modelo de la ONU)
# ==============================================================================
# Requiere haber ejecutado 03_fecundidad.R (TGF registrada) y los paquetes
# bayesTFR (CRAN) y wpp2024 (https://github.com/PPgp/wpp2024).
#
# Método: modelo bayesiano jerárquico de la División de Población de la ONU,
# versión anual (Alkema et al. 2011; Raftery et al. 2014; Liu y Raftery 2020).
#   - Datos: estimaciones anuales de la TGF de World Population Prospects 2024
#     (WPP 2024) para todos los países, 1950-2023.
#   - Ecuador: WPP 2024 hasta 2019 y, desde 2022, la variación relativa de la
#     TGF registrada (03_fecundidad.R) aplicada al nivel de WPP en 2019
#     (empalme). Así se conserva la escala de los demás países y se incorpora
#     la caída reciente, que WPP 2024 no recoge. 2020-2021 (COVID) no se usan:
#     se interpolan linealmente entre 2019 y 2022.
#   - Fase II (descenso) con autocorrelación, fase III (postransición) y
#     predicción hasta 2050. Los demás países terminan en 2023 y el modelo
#     imputa 2024-2025.
#   - Se usa use.wpp.data = FALSE con un archivo completo: con TRUE, bayesTFR
#     descarta los años del archivo propio que no están en WPP (2024-2025).
#
# Ejecutar desde la raíz del repositorio (entre una y dos horas con 8 núcleos):
#   Rscript validacion/estadisticas-vitales/05_bayestfr_simulacion.R
# Longitud: variables de entorno BAYESTFR_ITER (fase II, 10000 por cadena),
# BAYESTFR_CADENAS (8) y BAYESTFR_ITER3 (fase III, 50000 por cadena). La ONU
# usa 3 cadenas de 62000 iteraciones en la fase II. BAYESTFR_BURNIN,
# BAYESTFR_BURNIN3, BAYESTFR_THIN, BAYESTFR_TRAJ y BAYESTFR_DIR existen solo
# para pruebas rápidas.
# ==============================================================================

suppressPackageStartupMessages({
  library(bayesTFR)
  library(wpp2024)
})
source("validacion/estadisticas-vitales/funciones_escenario.R")   # anios_covid

dir_base <- "validacion/estadisticas-vitales"
dir_res  <- file.path(dir_base, "resultados")
dir_sim  <- file.path(dir_base, "simulaciones", "bayestfr")
archivo_entrada <- file.path(dir_base, "simulaciones", "tfr_entrada.txt")

iter     <- as.integer(Sys.getenv("BAYESTFR_ITER", "10000"))
cadenas  <- as.integer(Sys.getenv("BAYESTFR_CADENAS", "8"))
iter3    <- as.integer(Sys.getenv("BAYESTFR_ITER3", "50000"))
# Calentamiento, espaciado y trayectorias (cambiarlos solo para pruebas rápidas)
burnin   <- as.integer(Sys.getenv("BAYESTFR_BURNIN", "2000"))    # fase II (ONU)
burnin3  <- as.integer(Sys.getenv("BAYESTFR_BURNIN3", "10000"))  # fase III (ONU)
thin     <- as.integer(Sys.getenv("BAYESTFR_THIN", "10"))        # 1 de cada 10
nr_traj  <- as.integer(Sys.getenv("BAYESTFR_TRAJ", "2000"))
dir_sim  <- Sys.getenv("BAYESTFR_DIR", dir_sim)
semilla  <- 2026L
anio_fin <- 2050L
anio_empalme   <- 2019L
codigo_ecuador <- 218L     # código de país de la ONU
stopifnot(iter > burnin, iter3 > burnin3, !anio_empalme %in% anios_covid)

# ------------------------------------------------------------------------------
# 1. Datos de entrada
# ------------------------------------------------------------------------------
data(tfr1, package = "wpp2024")
reg <- read.csv(file.path(dir_res, "fecundidad_tgf_observada.csv"))
reg <- setNames(reg$tgf, reg$anio)
anios_reg  <- as.integer(names(reg))
anios_post <- anios_reg[anios_reg > anio_empalme]
ultimo     <- max(anios_reg)
stopifnot(!any(anios_post %in% anios_covid), anio_empalme %in% anios_reg)

d <- tfr1
for (a in as.character(2024:ultimo)) d[[a]] <- NA_real_
d$last.observed <- 2023L
e <- which(d$country_code == codigo_ecuador)
stopifnot(length(e) == 1)
base <- d[e, as.character(anio_empalme)]
for (a in anios_post) {
  d[e, as.character(a)] <- base * reg[[as.character(a)]] / reg[[as.character(anio_empalme)]]
}
a1 <- min(anios_post)
for (a in anios_covid) {
  d[e, as.character(a)] <- base + (d[e, as.character(a1)] - base) *
    (a - anio_empalme) / (a1 - anio_empalme)
}
d$last.observed[e] <- ultimo

anios_todos <- 1950:ultimo
wpp_ec <- unlist(tfr1[tfr1$country_code == codigo_ecuador, as.character(1950:2023)])
entrada <- data.frame(
  anio           = anios_todos,
  tgf_wpp2024    = c(wpp_ec, rep(NA, ultimo - 2023)),
  tgf_registrada = unname(reg[match(anios_todos, anios_reg)]),
  tgf_modelo     = unlist(d[e, as.character(anios_todos)]),
  covid_interpolado = anios_todos %in% anios_covid
)
write.csv(entrada, file.path(dir_res, "bayestfr_entrada_ecuador.csv"), row.names = FALSE)
dir.create(dirname(archivo_entrada), recursive = TRUE, showWarnings = FALSE)
write.table(d, archivo_entrada, sep = "\t", row.names = FALSE, na = "")
cat("Ecuador, TGF que entra al modelo (escala WPP):\n")
print(round(entrada$tgf_modelo[entrada$anio >= 2013], 3))
cat(sprintf("Escala: registro / WPP en %d = %.4f\n", anio_empalme, reg[[as.character(anio_empalme)]] / base))

# ------------------------------------------------------------------------------
# 2. Cadenas de Markov Monte Carlo (MCMC): fase II y fase III
# ------------------------------------------------------------------------------
# BAYESTFR_REUSAR=1 reutiliza la simulación ya guardada en dir_sim y solo rehace
# el diagnóstico y la predicción.
reusar  <- Sys.getenv("BAYESTFR_REUSAR") == "1"
tiempos <- c()
if (!reusar) {
  t0 <- Sys.time()
  run.tfr.mcmc(output.dir = dir_sim, iter = iter, nr.chains = cadenas, thin = thin,
               annual = TRUE, ar.phase2 = TRUE, wpp.year = 2024, start.year = 1950,
               present.year = ultimo, my.tfr.file = archivo_entrada,
               use.wpp.data = FALSE, replace.output = TRUE, seed = semilla,
               parallel = TRUE, nr.nodes = cadenas)
  tiempos["fase_II_min"] <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
  t0 <- Sys.time()
  run.tfr3.mcmc(sim.dir = dir_sim, nr.chains = cadenas, iter = iter3, thin = thin,
                replace.output = TRUE, seed = semilla, parallel = TRUE, nr.nodes = cadenas)
  tiempos["fase_III_min"] <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
}
mc2 <- get.tfr.mcmc(dir_sim)
mc3 <- get.tfr3.mcmc(dir_sim)
stopifnot(!is.null(mc2), !is.null(mc3))
i_ec <- which(mc2$meta$regions$country_code == codigo_ecuador)
stopifnot(isTRUE(all.equal(unname(mc2$meta$tfr_matrix_all[as.character(ultimo), i_ec]),
                           entrada$tgf_modelo[entrada$anio == ultimo])))
ids2 <- as.integer(names(mc2$mcmc.list))
iter_real  <- unique(sapply(mc2$mcmc.list, function(m) m$finished.iter))
iter3_real <- unique(sapply(mc3$mcmc.list, function(m) m$finished.iter))

# Cadenas atascadas: se descarta una cadena de la fase II si la media de algún
# hiperparámetro se aleja de la mediana de las medias de las cadenas más de
# `umbral_atasco` desviaciones típicas dentro de cadena. Las alpha en bruto no
# se usan porque su nivel no está identificado (el modelo usa las alphat).
umbral_atasco <- 10
clh <- coda.list.mcmc(mc2, par.names = setdiff(tfr.parameter.names(), "alpha"),
                      par.names.cs = NULL, burnin = burnin)
medias    <- sapply(clh, colMeans)
sd_dentro <- sqrt(rowMeans(sapply(clh, function(x) apply(x, 2, var))))
z <- abs(medias - apply(medias, 1, median)) / sd_dentro
z[is.nan(z)] <- 0                                   # parámetros constantes
cadenas_diag <- data.frame(
  cadena = ids2, z_max = round(apply(z, 2, max), 1),
  parametro_z_max = rownames(z)[apply(z, 2, which.max)],
  excluida = apply(z, 2, max) > umbral_atasco
)
cadenas2 <- ids2[!cadenas_diag$excluida]
stopifnot(length(cadenas2) >= 2)
write.csv(cadenas_diag, file.path(dir_res, "bayestfr_cadenas.csv"), row.names = FALSE)

# Convergencia de las cadenas que se usan: R de Gelman-Rubin (cercano a 1) y
# tamaño efectivo de muestra. Las alpha y gamma en bruto no están
# identificadas; cuentan sus versiones transformadas (alphat, gammat).
convergencia <- function(cl, fase) {
  g <- coda::gelman.diag(cl, autoburnin = FALSE, multivariate = FALSE)$psrf
  data.frame(fase = fase, parametro = rownames(g), r_hat = g[, 1], r_hat_sup = g[, 2],
             n_efectivo = round(coda::effectiveSize(cl)[rownames(g)]), row.names = NULL)
}
conv <- rbind(
  convergencia(coda.list.mcmc(mc2, country = codigo_ecuador, chain.ids = cadenas2,
                              burnin = burnin), "II"),
  convergencia(coda.list.mcmc3(mc3, burnin = burnin3), "III")
)
conv$identificado <- !grepl("^(alpha|gamma)_", conv$parametro)
write.csv(conv, file.path(dir_res, "bayestfr_convergencia.csv"), row.names = FALSE)

# ------------------------------------------------------------------------------
# 3. Predicción
# ------------------------------------------------------------------------------
t0 <- Sys.time()
pred <- tfr.predict(mcmc.set = get.tfr.mcmc(dir_sim, chain.ids = cadenas2), mcmc3.set = mc3,
                    end.year = anio_fin, replace.output = TRUE, nr.traj = nr_traj,
                    burnin = burnin, burnin3 = burnin3, use.tfr3 = TRUE, seed = semilla,
                    verbose = FALSE)
tiempos["prediccion_min"] <- as.numeric(difftime(Sys.time(), t0, units = "mins"))

tr <- get.tfr.trajectories(pred, codigo_ecuador)   # años x trayectorias, escala WPP
tab <- tfr.trajectories.table(pred, country = codigo_ecuador, pi = c(80, 95))
tab <- data.frame(anio = as.integer(rownames(tab)), tab, check.names = FALSE, row.names = NULL)
write.csv(tab, file.path(dir_res, "bayestfr_tgf_ecuador_wpp.csv"), row.names = FALSE)

saveRDS(list(
  trayectorias = tr, entrada = entrada, empalme = list(anio = anio_empalme, base_wpp = base,
                                                      registrada = reg[[as.character(anio_empalme)]]),
  convergencia = conv, cadenas = cadenas_diag, tiempos = tiempos,
  parametros = list(iter = iter_real, cadenas = length(ids2), cadenas_usadas = cadenas2,
                    iter3 = iter3_real, cadenas3 = length(mc3$mcmc.list), burnin = burnin,
                    burnin3 = burnin3, thin = thin, nr_traj = nr_traj, semilla = semilla,
                    umbral_atasco = umbral_atasco, annual = TRUE, ar.phase2 = TRUE,
                    wpp.year = 2024, present.year = ultimo),
  versiones = c(bayesTFR = as.character(packageVersion("bayesTFR")),
                wpp2024 = as.character(packageVersion("wpp2024")), R = R.version.string)
), file.path(dir_res, "bayestfr_ecuador.rds"))

if (length(tiempos)) { cat("\nTiempos (minutos):\n"); print(round(tiempos, 1)) }
cat("\nCadenas de la fase II (z_max: mayor alejamiento de un hiperparámetro, en desviaciones típicas):\n")
print(cadenas_diag, row.names = FALSE)
id <- conv[conv$identificado, ]
cat(sprintf("\nConvergencia: %d de %d parámetros identificados con R de Gelman-Rubin > 1,1. Peores:\n",
            sum(id$r_hat > 1.1, na.rm = TRUE), sum(!is.na(id$r_hat))))
print(head(id[order(-id$r_hat), 1:5], 6), row.names = FALSE)
cat("\nEcuador, TGF proyectada (escala WPP):\n")
print(tab[tab$anio %in% c(ultimo, 2026, 2030, 2035, 2040, 2045, 2050), ], row.names = FALSE, digits = 3)
