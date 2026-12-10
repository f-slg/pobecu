# ==============================================================================
# Paso 3. Sensibilidad de bayesTFR a las decisiones sobre los datos de Ecuador
# ==============================================================================
# Pregunta: ¿cuánto cambian la mediana y el intervalo del 80 % de la TGF si se
# toman otras decisiones razonables al construir la serie de Ecuador?
#
# Variantes (la base es la de 05_bayestfr_simulacion.R):
#   base             - las mismas decisiones que 05
#   empalme_2017     - WPP 2024 hasta 2017 (no 2019) y desde ahí la variación
#                      relativa de la TGF registrada
#   covid_registrado - 2020-2021 con la TGF registrada en lugar de interpolar
#                      entre 2019 y 2022. La TGF de esos años se aproxima con
#                      los nacimientos (t+n) y las mujeres de 15 a 49 años del
#                      INEC, relativos a 2019
#   sin_2025         - sin la cifra provisional de 2025 (Ecuador termina en 2024)
#   registro_tardio  - 2025 corregido por inscripción tardía: +0,55 %, la mayor
#                      diferencia entre la cifra del año (t) y la final (t+n)
#                      de 2022-2024 en la serie 1.1.1 de Nacidos Vivos
#
# Método: run.tfr.mcmc.extra() no reestima países que entraron en la
# estimación, así que se hace una corrida propia en la que Ecuador es un país
# "extra" (columna include_code = 1 en el archivo de datos): se proyecta, pero no influye en los
# parámetros mundiales. Para cada variante se copia esa corrida, se reestiman
# solo los parámetros de Ecuador y se predice Ecuador con tfr.predict.extra().
# Las trayectorias se llevan a la escala de registro con el cociente de su
# propio empalme. El p10 calibrado usa el factor de 11_bayestfr_calibracion.R.
# La corrida principal (62 000 iteraciones, Ecuador en la estimación) se
# muestra como referencia.
#
# Ejecutar desde la raíz del repositorio (una o dos horas para la corrida
# propia con 8 núcleos; luego minutos por variante):
#   Rscript validacion/estadisticas-vitales/13_bayestfr_sensibilidad.R
# Variables de entorno: BAYESTFR_VARIANTES (por defecto, todas, separadas por
# comas), BAYESTFR_ITER (10000), BAYESTFR_ITER3 (50000) y BAYESTFR_PRUEBA=1
# (corrida corta en otra carpeta, sin escribir resultados). La corrida propia se
# guarda en simulaciones/bayestfr-sens y se reutiliza si ya existe; las copias
# de cada variante se borran al terminar.
# ==============================================================================

suppressPackageStartupMessages({
  library(bayesTFR)
  library(wpp2024)
  pkgload::load_all(".", quiet = TRUE)
})

# Arreglo de bayesTFR 7.4.5: run.tfr.mcmc.extra() pasa a get.cov.gammas() el
# burnin en iteraciones, pero esa función lo aplica a las filas guardadas
# (una cada `thin` iteraciones). Con 10 000 iteraciones y thin = 10 hay 1001
# filas y falla con "Burnin is larger than the data size"; con cadenas más
# largas no falla, pero descarta 10 veces más de lo pedido al estimar la
# covarianza de las gammas. Aquí se convierte el burnin a filas.
local({
  original <- bayesTFR:::get.cov.gammas
  utils::assignInNamespace("get.cov.gammas", function(mcmc.set = NULL, sim.dir = NULL,
                                                      burnin = 200, chain.id = 1) {
    if (is.null(mcmc.set)) mcmc.set <- get.tfr.mcmc(sim.dir = sim.dir)
    original(mcmc.set = mcmc.set, chain.id = chain.id,
             burnin = bayesTFR:::get.thinned.burnin(mcmc.set$mcmc.list[[chain.id]], burnin))
  }, "bayesTFR")
})
source("validacion/estadisticas-vitales/funciones_escenario.R")   # anios_covid

dir_base <- "validacion/estadisticas-vitales"
dir_res  <- file.path(dir_base, "resultados")
dir_simu <- file.path(dir_base, "simulaciones")
dir_ppal <- file.path(dir_simu, "bayestfr-62000")
prueba   <- Sys.getenv("BAYESTFR_PRUEBA") == "1"       # corrida corta para probar el script
dir_sens <- file.path(dir_simu, if (prueba) "bayestfr-sens-prueba" else "bayestfr-sens")
codigo_ecuador <- 218L
todas <- c("base", "empalme_2017", "covid_registrado", "sin_2025", "registro_tardio")
variantes <- strsplit(Sys.getenv("BAYESTFR_VARIANTES", paste(todas, collapse = ",")), ",")[[1]]
stopifnot(all(variantes %in% todas))
iter  <- as.integer(Sys.getenv("BAYESTFR_ITER", "10000"))
iter3 <- as.integer(Sys.getenv("BAYESTFR_ITER3", "50000"))
burnin <- 2000L; burnin3 <- 10000L; nr_traj <- 2000L; semilla <- 2026L; nucleos <- 8L
if (prueba) { burnin <- 20L; burnin3 <- 20L; nr_traj <- 50L }
anios_tabla <- c(2030L, 2035L, 2040L, 2050L)
correccion_tardia <- 1.0055

data(tfr1, package = "wpp2024")
reg <- read.csv(file.path(dir_res, "fecundidad_tgf_observada.csv"))
reg <- setNames(reg$tgf, reg$anio)
fc <- read.csv(file.path(dir_res, "bayestfr_calibracion_factores.csv"))
lambda_inf <- fc$lambda_inf[fc$grupo == "tgf_baja"]
entrada0 <- read.delim(file.path(dir_simu, "tfr_entrada.txt"), check.names = FALSE)
e <- which(entrada0$country_code == codigo_ecuador)

# TGF registrada aproximada de 2020-2021: TGF 2019 x nacimientos relativos /
# mujeres de 15 a 49 años relativas. Se comprueba con 2022, que sí se observa.
nac <- c("2019" = 287092, "2020" = 268120, "2021" = 252726, "2022" = 251475)  # t+n, serie 1.1.1
mujeres <- sapply(names(nac), function(a) {
  p <- poblacion("nacional", anio = as.integer(a), sexo = TRUE, edad = c(15, 50))
  p$poblacion[p$sexo == "mujer" & p$edad == "15-49"]
})
tgf_aprox <- reg[["2019"]] * (nac / nac[["2019"]]) / (mujeres / mujeres[["2019"]])
cat(sprintf("TGF aproximada 2020: %.3f; 2021: %.3f; 2022: %.3f (registrada %.3f)\n",
            tgf_aprox[["2020"]], tgf_aprox[["2021"]], tgf_aprox[["2022"]], reg[["2022"]]))
reg_covid <- c(reg, tgf_aprox[c("2020", "2021")] * reg[["2022"]] / tgf_aprox[["2022"]])
reg_covid <- reg_covid[order(as.integer(names(reg_covid)))]

# Serie de Ecuador (escala WPP) según la variante, como en 05 ------------------
serie_ecuador <- function(variante) {
  d <- entrada0
  anio_emp <- if (variante == "empalme_2017") 2017L else 2019L
  r <- if (variante == "covid_registrado") reg_covid else reg
  if (variante == "registro_tardio") r[["2025"]] <- r[["2025"]] * correccion_tardia
  if (variante == "sin_2025") r <- r[names(r) != "2025"]
  base <- tfr1[tfr1$country_code == codigo_ecuador, as.character(anio_emp)]
  anios <- as.integer(names(r)); anios <- anios[anios > anio_emp]
  for (a in as.character((anio_emp + 1):2025)) d[e, a] <- NA_real_
  for (a in anios) d[e, as.character(a)] <- base * r[[as.character(a)]] / r[[as.character(anio_emp)]]
  faltan <- setdiff(anios_covid, anios)
  if (length(faltan)) {
    a1 <- min(anios[anios > max(anios_covid)])
    for (a in faltan) d[e, as.character(a)] <- base + (d[e, as.character(a1)] - base) *
      (a - anio_emp) / (a1 - anio_emp)
  }
  d$last.observed[e] <- max(as.integer(names(r)))
  # Código de inclusión: -1 usa el de bayesTFR; Ecuador, 1 (proyectado, no estimado)
  d$include_code <- -1L
  d$include_code[e] <- 1L
  list(datos = d, escala = r[[as.character(anio_emp)]] / base)
}

resumen <- function(tr, variante) {
  q <- t(apply(tr[as.character(anios_tabla), ], 1, quantile, c(0.1, 0.5, 0.9)))
  data.frame(variante = variante, anio = anios_tabla, p10 = q[, 1], mediana = q[, 2],
             p90 = q[, 3], p10_calibrado = q[, 2] - lambda_inf * (q[, 2] - q[, 1]))
}

# Copia una corrida en una carpeta nueva (nunca sobre sí misma)
copiar_corrida <- function(origen, destino) {
  stopifnot(dir.exists(origen), normalizePath(destino, mustWork = FALSE) != normalizePath(origen))
  unlink(destino, recursive = TRUE)
  tmp <- tempfile("copia-", tmpdir = dirname(destino))
  dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE))
  stopifnot(file.copy(origen, tmp, recursive = TRUE))
  stopifnot(file.rename(file.path(tmp, basename(origen)), destino))
}

# 1. Corrida propia con Ecuador como país extra --------------------------------
if (!file.exists(file.path(dir_sens, "predictions", "prediction.rda"))) {
  archivo_base <- file.path(dir_simu, "tfr_entrada_sens_base.txt")
  write.table(serie_ecuador("base")$datos, archivo_base, sep = "\t", row.names = FALSE, na = "")

  t0 <- Sys.time()
  # Si la fase II ya terminó (p. ej. falló un paso posterior), se reutiliza.
  fase2_lista <- tryCatch(all(vapply(get.tfr.mcmc(dir_sens)$mcmc.list,
                                     function(x) x$finished.iter >= iter, TRUE)),
                          error = function(e) FALSE)
  if (!fase2_lista) {
    run.tfr.mcmc(output.dir = dir_sens, iter = iter, nr.chains = nucleos, thin = 10,
                 annual = TRUE, ar.phase2 = TRUE, wpp.year = 2024, start.year = 1950,
                 present.year = 2025, my.tfr.file = archivo_base,
                 use.wpp.data = FALSE, replace.output = TRUE, seed = semilla,
                 parallel = TRUE, nr.nodes = nucleos)
  } else cat("Fase II ya terminada: se reutiliza.\n")
  m <- get.tfr.mcmc(dir_sens)
  stopifnot(!codigo_ecuador %in% m$meta$regions$country_code[seq_len(m$meta$nr_countries_estimation)])
  run.tfr.mcmc.extra(sim.dir = dir_sens, countries = codigo_ecuador, my.tfr.file = archivo_base,
                     burnin = burnin, use.wpp.data = FALSE,
                     parallel = TRUE, nr.nodes = nucleos)
  run.tfr3.mcmc(sim.dir = dir_sens, nr.chains = nucleos, iter = iter3, thin = 10,
                replace.output = TRUE, seed = semilla, parallel = TRUE, nr.nodes = nucleos)
  # Cadenas atascadas: misma regla que 05
  mc2 <- get.tfr.mcmc(dir_sens)
  clh <- coda.list.mcmc(mc2, par.names = setdiff(tfr.parameter.names(), "alpha"),
                        par.names.cs = NULL, burnin = burnin)
  medias <- sapply(clh, colMeans)
  sd_dentro <- sqrt(rowMeans(sapply(clh, function(x) apply(x, 2, var))))
  z <- abs(medias - apply(medias, 1, median)) / sd_dentro; z[is.nan(z)] <- 0
  cadenas <- as.integer(names(mc2$mcmc.list))[apply(z, 2, max) <= 10]
  cat("Cadenas usadas:", cadenas, "\n")
  tfr.predict(mcmc.set = get.tfr.mcmc(dir_sens, chain.ids = cadenas), mcmc3.set = get.tfr3.mcmc(dir_sens),
              end.year = 2050, replace.output = TRUE, nr.traj = nr_traj, burnin = burnin,
              burnin3 = burnin3, use.tfr3 = TRUE, seed = semilla, verbose = FALSE)
  cat(sprintf("Corrida propia: %.0f min\n", as.numeric(difftime(Sys.time(), t0, units = "mins"))))
}

# 2. Variantes ------------------------------------------------------------------
res <- list()
if (file.exists(file.path(dir_ppal, "predictions", "prediction.rda"))) {
  b0 <- readRDS(file.path(dir_res, "bayestfr_ecuador.rds"))
  res$principal <- resumen(get.tfr.trajectories(get.tfr.prediction(dir_ppal), codigo_ecuador) *
                             b0$empalme$registrada / b0$empalme$base_wpp, "principal_62000")
}
entradas <- list()
for (v in variantes) {
  cat(sprintf("\n=== %s ===\n", v))
  s <- serie_ecuador(v)
  entradas[[v]] <- data.frame(variante = v, anio = 2013:2025,
                              tgf_wpp = unlist(s$datos[e, as.character(2013:2025)]),
                              escala = s$escala)
  archivo <- file.path(dir_simu, paste0("tfr_entrada_sens_", v, ".txt"))
  write.table(s$datos, archivo, sep = "\t", row.names = FALSE, na = "")
  dir_v <- file.path(dir_simu, paste0("bayestfr-sens-", v, if (prueba) "-prueba"))
  copiar_corrida(dir_sens, dir_v)
  t0 <- Sys.time()
  run.tfr.mcmc.extra(sim.dir = dir_v, countries = codigo_ecuador, my.tfr.file = archivo,
                     burnin = burnin, use.wpp.data = FALSE, parallel = TRUE, nr.nodes = nucleos)
  pred <- tfr.predict.extra(sim.dir = dir_v, countries = codigo_ecuador, verbose = FALSE)
  m <- get.tfr.mcmc(dir_v)
  i <- which(m$meta$regions$country_code == codigo_ecuador)
  ultimo <- max(which(!is.na(m$meta$tfr_matrix_all[, i])))
  stopifnot(isTRUE(all.equal(unname(m$meta$tfr_matrix_all[ultimo, i]),
                             unname(unlist(s$datos[e, rownames(m$meta$tfr_matrix_all)[ultimo]])))))
  cat(sprintf("Reestimación y predicción: %.1f min\n",
              as.numeric(difftime(Sys.time(), t0, units = "mins"))))
  res[[v]] <- resumen(get.tfr.trajectories(pred, codigo_ecuador) * s$escala, v)
  print(res[[v]], digits = 3, row.names = FALSE)
  unlink(dir_v, recursive = TRUE)
}

tabla <- do.call(rbind, res)
ref <- tabla[tabla$variante == "base", ]
tabla$dif_mediana <- tabla$mediana - ref$mediana[match(tabla$anio, ref$anio)]
tabla$dif_p10_cal <- tabla$p10_calibrado - ref$p10_calibrado[match(tabla$anio, ref$anio)]
tabla$dif_p90 <- tabla$p90 - ref$p90[match(tabla$anio, ref$anio)]
cat("\nTGF de Ecuador por variante (escala de registro):\n")
print(tabla, digits = 3, row.names = FALSE)
if (prueba) quit(save = "no")
write.csv(tabla, file.path(dir_res, "bayestfr_sensibilidad.csv"), row.names = FALSE)
write.csv(do.call(rbind, entradas), file.path(dir_res, "bayestfr_sensibilidad_entrada.csv"),
          row.names = FALSE)
cat("\nResultados en", file.path(dir_res, "bayestfr_sensibilidad.csv"), "\n")
