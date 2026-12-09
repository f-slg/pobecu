# ==============================================================================
# Paso 2b. bayesTFR frente a las variantes de pobecu: TGF, nacimientos y
# población nacional
# ==============================================================================
# Requiere 01, 03 y 05_bayestfr_simulacion.R.
#
#   1. Las trayectorias de bayesTFR (escala WPP) se llevan a la escala de los
#      nacimientos registrados con el cociente del empalme (registro / WPP en
#      2019); así 2025 coincide con la TGF registrada.
#   2. Cada trayectoria pasa por el mismo cálculo de 03_fecundidad.R:
#      nacimientos = TGF x calendario (2023-2025) x mujeres INEC, con el eco de
#      las cohortes nacidas desde 2023; r = nacimientos / implícitos en el INEC;
#      población = INEC x factor de cohorte. Solo nivel nacional.
#   3. Se comparan los percentiles con las variantes constante, central y baja,
#      la proyección del INEC y la de WPP 2024 (en la misma escala).
#   El cálculo se valida reproduciendo las tres variantes de 03.
#
# Ejecutar desde la raíz del repositorio:
#   Rscript validacion/estadisticas-vitales/06_bayestfr_comparacion.R
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(scales)
})
source("validacion/estadisticas-vitales/funciones_escenario.R")

dir_res  <- "validacion/estadisticas-vitales/resultados"
anio_fin <- 2050L
probs    <- c(p2_5 = 0.025, p10 = 0.10, p50 = 0.50, p90 = 0.90, p97_5 = 0.975)

# ------------------------------------------------------------------------------
# 1. Insumos
# ------------------------------------------------------------------------------
bt  <- readRDS(file.path(dir_res, "bayestfr_ecuador.rds"))
fec <- readRDS(file.path(dir_res, "fecundidad_factores.rds"))$supuestos
par <- fec$parametros
nac <- read.csv(file.path(dir_res, "nacional.csv"))
tef <- read.csv(file.path(dir_res, "fecundidad_tef_observadas.csv"))

escala <- bt$empalme$registrada / bt$empalme$base_wpp     # registro / WPP en 2019
tr <- bt$trayectorias * escala                             # años x trayectorias
anio_obs <- max(par$anios_obs)
stopifnot(abs(tr[as.character(anio_obs), 1] -
                fec$tgf_observada$tgf[fec$tgf_observada$anio == anio_obs]) < 1e-9)
tr <- tr[as.character((anio_obs + 1):anio_fin), , drop = FALSE]

calendario <- tef %>%
  filter(anio %in% par$anios_calendario) %>%
  group_by(anio) %>% mutate(s = tef / sum(tef)) %>%
  group_by(edad) %>% summarise(s = mean(s), .groups = "drop")

inec_sx <- leer_pob_inec(desde = 2010, por_sexo = TRUE)$pob %>% filter(nivel == "nacional")
mujeres <- inec_sx %>% filter(sexo == "mujer", edad >= 12, edad <= 49) %>%
  select(anio, edad, mujeres = pob_inec)
pob_nac <- inec_sx %>% filter(anio >= anio_inicio_ajuste) %>%
  group_by(anio, edad) %>% summarise(pob = sum(pob_inec), .groups = "drop")

# Nacimientos implícitos en la proyección INEC (igual que en 03)
p0 <- inec_sx %>% filter(edad == 0) %>%
  group_by(anio) %>% summarise(p0 = sum(pob_inec), .groups = "drop") %>%
  arrange(anio) %>% mutate(p0_medio = (p0 + lead(p0)) / 2)
nac_inec <- p0 %>% transmute(anio, nac_inec = p0_medio / par$k_nac) %>% filter(anio <= anio_fin)
n <- nrow(nac_inec)
if (is.na(nac_inec$nac_inec[n])) {
  nac_inec$nac_inec[n] <- nac_inec$nac_inec[n - 1]^2 / nac_inec$nac_inec[n - 2]
}
r_obs <- nac %>% filter(anio %in% par$anios_obs) %>% transmute(anio, r = nacimientos / nac_inec)

# ------------------------------------------------------------------------------
# 2. Nacimientos y población por trayectoria (vectorizado)
# ------------------------------------------------------------------------------
# tgf: matriz (años anio_obs+1..anio_fin) x trayectorias, escala de registro
proyectar_nacional <- function(tgf) {
  anios_fut <- as.integer(rownames(tgf))
  J <- ncol(tgf)
  anios_r <- 1900:anio_fin
  R <- matrix(1, length(anios_r), J, dimnames = list(anios_r, NULL))
  R[as.character(r_obs$anio), ] <- r_obs$r
  fila <- function(y) match(y, anios_r)
  factor_mat <- function(t, edades) {
    (R[fila(t - edades - 1), , drop = FALSE] + R[fila(t - edades), , drop = FALSE]) / 2
  }
  B <- matrix(NA_real_, length(anios_fut), J, dimnames = list(anios_fut, NULL))
  for (t in anios_fut) {
    w <- mujeres[mujeres$anio == t, ]
    w <- w[order(w$edad), ]
    s <- calendario$s[match(w$edad, calendario$edad)]
    W <- colSums(s * w$mujeres * factor_mat(t, w$edad))
    B[as.character(t), ] <- tgf[as.character(t), ] * W
    R[as.character(t), ] <- B[as.character(t), ] / nac_inec$nac_inec[nac_inec$anio == t]
  }
  anios_p <- anio_inicio_ajuste:anio_fin
  P <- matrix(NA_real_, length(anios_p), J, dimnames = list(anios_p, NULL))
  for (t in anios_p) {
    p <- pob_nac[pob_nac$anio == t, ]
    P[as.character(t), ] <- colSums(p$pob * factor_mat(t, p$edad))
  }
  list(nacimientos = B, r = R[as.character(anios_fut), , drop = FALSE], poblacion = P)
}

# Validación: reproducir las variantes deterministas de 03
variantes <- c("constante", "central", "baja")
det <- lapply(setNames(variantes, variantes), function(v) {
  x <- fec$tgf_variantes %>% filter(variante == v) %>% arrange(anio)
  proyectar_nacional(matrix(x$tgf, ncol = 1, dimnames = list(x$anio, NULL)))
})
for (v in variantes) {
  ref <- read.csv(file.path(dir_res, sprintf("fecundidad_%s_nacional.csv", v)))
  i <- match(as.integer(rownames(det[[v]]$poblacion)), ref$anio)
  stopifnot(max(abs(round(det[[v]]$poblacion[, 1]) - ref$pob_ajustada[i])) <= 1)
  r03 <- fec$r %>% filter(variante == v)
  j <- match(as.integer(rownames(det[[v]]$r)), r03$anio)
  stopifnot(max(abs(det[[v]]$r[, 1] - r03$r[j])) < 1e-9)
}
cat("Validación: el cálculo reproduce las tres variantes de 03_fecundidad.R\n")

t0 <- Sys.time()
bay <- proyectar_nacional(tr)
cat(sprintf("%d trayectorias proyectadas en %.1f s\n", ncol(tr),
            as.numeric(difftime(Sys.time(), t0, units = "secs"))))

cuantiles <- function(m, nombre) {
  q <- t(apply(m, 1, quantile, probs = probs, names = FALSE))
  colnames(q) <- names(probs)
  data.frame(anio = as.integer(rownames(m)), medida = nombre, q, row.names = NULL)
}
# Percentil en que cae un valor dentro de la distribución de bayesTFR
percentil <- function(m, valores, anios) {
  vapply(seq_along(anios), function(k) mean(m[as.character(anios[k]), ] <= valores[k]), numeric(1))
}

# ------------------------------------------------------------------------------
# 3. Comparación
# ------------------------------------------------------------------------------
pob_inec_tot <- pob_nac %>% group_by(anio) %>% summarise(inec = sum(pob), .groups = "drop")
wpp <- local({
  data(tfrproj1dt, package = "wpp2024", envir = environment())
  tfrproj1dt[tfrproj1dt$country_code == 218 & tfrproj1dt$year <= anio_fin,
             c("year", "tfr", "tfr_80l", "tfr_80u")]
})
wpp <- data.frame(anio = wpp$year, wpp2024 = wpp$tfr * escala,
                  wpp2024_80l = wpp$tfr_80l * escala, wpp2024_80u = wpp$tfr_80u * escala)

comp_tgf <- cuantiles(tr, "tgf") %>% select(-medida) %>%
  rename_with(~ paste0("bayes_", .x), -anio) %>%
  full_join(fec$tgf_variantes %>% pivot_wider(names_from = variante, values_from = tgf), by = "anio") %>%
  full_join(fec$tgf_inec %>% rename(inec = tgf), by = "anio") %>%
  full_join(fec$tgf_observada %>% select(anio, observada = tgf), by = "anio") %>%
  left_join(wpp, by = "anio") %>%
  filter(anio >= 2013, anio <= anio_fin) %>% arrange(anio)

pob_det <- bind_rows(lapply(variantes, function(v) {
  data.frame(anio = as.integer(rownames(det[[v]]$poblacion)), variante = v,
             pob = det[[v]]$poblacion[, 1])
})) %>% pivot_wider(names_from = variante, values_from = pob)
comp_pob <- cuantiles(bay$poblacion, "poblacion") %>% select(-medida) %>%
  rename_with(~ paste0("bayes_", .x), -anio) %>%
  left_join(pob_det, by = "anio") %>%
  left_join(pob_inec_tot, by = "anio")

nac_det <- bind_rows(lapply(variantes, function(v) {
  data.frame(anio = as.integer(rownames(det[[v]]$nacimientos)), variante = v,
             nac = det[[v]]$nacimientos[, 1])
})) %>% pivot_wider(names_from = variante, values_from = nac)
comp_nac <- cuantiles(bay$nacimientos, "nacimientos") %>% select(-medida) %>%
  rename_with(~ paste0("bayes_", .x), -anio) %>%
  left_join(nac_det, by = "anio") %>%
  left_join(nac_inec %>% rename(inec = nac_inec), by = "anio")

anios_clave <- c(2030, 2035, 2040, 2050)
ubicacion <- bind_rows(lapply(c(variantes, "inec"), function(v) {
  tg <- comp_tgf[match(anios_clave, comp_tgf$anio), v]
  pb <- comp_pob[match(anios_clave, comp_pob$anio), v]
  data.frame(serie = v, anio = anios_clave,
             percentil_tgf = round(100 * percentil(tr, tg, anios_clave)),
             percentil_poblacion = round(100 * percentil(bay$poblacion, pb, anios_clave)))
}))

tgf_ultima <- fec$tgf_observada$tgf[fec$tgf_observada$anio == anio_obs]
prob <- data.frame(
  anio = anios_clave,
  tgf_menor_1_20 = sapply(anios_clave, function(a) mean(tr[as.character(a), ] < 1.20)),
  tgf_menor_2025 = sapply(anios_clave, function(a) mean(tr[as.character(a), ] < tgf_ultima)),
  tgf_mayor_inec = sapply(anios_clave, function(a) {
    mean(tr[as.character(a), ] > fec$tgf_inec$tgf[fec$tgf_inec$anio == a])
  })
)

write.csv(comp_tgf, file.path(dir_res, "bayestfr_comparacion_tgf.csv"), row.names = FALSE)
write.csv(comp_nac, file.path(dir_res, "bayestfr_comparacion_nacimientos.csv"), row.names = FALSE)
write.csv(comp_pob, file.path(dir_res, "bayestfr_comparacion_poblacion.csv"), row.names = FALSE)
write.csv(ubicacion, file.path(dir_res, "bayestfr_ubicacion_variantes.csv"), row.names = FALSE)
write.csv(prob, file.path(dir_res, "bayestfr_probabilidades.csv"), row.names = FALSE)

opts <- options(width = 160)
cat(sprintf("\nbayesTFR %s, WPP %s: %d trayectorias; fase II con %d de %d cadenas de %d iteraciones\n",
            bt$versiones[["bayesTFR"]], bt$versiones[["wpp2024"]], ncol(tr),
            length(bt$parametros$cadenas_usadas), bt$parametros$cadenas, bt$parametros$iter))
cat("\n=== TGF (escala de registro) ===\n")
print(comp_tgf %>% filter(anio %in% c(2025, 2026, anios_clave)) %>%
        select(anio, observada, inec, wpp2024, constante, central, baja, starts_with("bayes")) %>%
        mutate(across(-anio, ~ round(.x, 2))), row.names = FALSE)
cat("\n=== NACIMIENTOS ===\n")
print(comp_nac %>% filter(anio %in% c(2026, anios_clave)) %>% mutate(across(-anio, round)), row.names = FALSE)
cat("\n=== POBLACIÓN TOTAL ===\n")
print(comp_pob %>% filter(anio %in% anios_clave) %>% mutate(across(-anio, round)), row.names = FALSE)
cat("\n=== PERCENTIL DE CADA VARIANTE EN LA DISTRIBUCIÓN DE bayesTFR ===\n")
print(ubicacion, row.names = FALSE)
cat("\n=== PROBABILIDADES SEGÚN bayesTFR ===\n")
print(prob %>% mutate(across(-anio, ~ round(.x, 3))), row.names = FALSE)
options(opts)

# ------------------------------------------------------------------------------
# 4. Gráficos
# ------------------------------------------------------------------------------
col_ser <- c("Registrada" = "#000000", "Proyección INEC" = "#7f7f7f", "WPP 2024 (ONU)" = "#9467bd",
             "Constante" = "#2ca02c", "Central" = "#1f77b4", "Baja" = "#d62728",
             "bayesTFR (mediana)" = "#ff7f0e")
lin <- bind_rows(
  comp_tgf %>% filter(!is.na(observada)) %>% transmute(anio, valor = observada, serie = "Registrada"),
  comp_tgf %>% transmute(anio, valor = inec, serie = "Proyección INEC"),
  comp_tgf %>% filter(anio >= anio_obs) %>% transmute(anio, valor = wpp2024, serie = "WPP 2024 (ONU)"),
  comp_tgf %>% filter(!is.na(central)) %>%
    pivot_longer(c(constante, central, baja), names_to = "serie", values_to = "valor") %>%
    transmute(anio, valor, serie = tools::toTitleCase(serie)),
  comp_tgf %>% filter(!is.na(bayes_p50)) %>% transmute(anio, valor = bayes_p50, serie = "bayesTFR (mediana)")
)
g1 <- ggplot() +
  geom_ribbon(data = filter(comp_tgf, !is.na(bayes_p50)),
              aes(anio, ymin = bayes_p2_5, ymax = bayes_p97_5), fill = "#ff7f0e", alpha = .15) +
  geom_ribbon(data = filter(comp_tgf, !is.na(bayes_p50)),
              aes(anio, ymin = bayes_p10, ymax = bayes_p90), fill = "#ff7f0e", alpha = .25) +
  geom_line(data = lin, aes(anio, valor, color = serie), linewidth = .9) +
  geom_point(data = filter(lin, serie == "Registrada"), aes(anio, valor), size = 1.6) +
  scale_color_manual(values = col_ser) +
  scale_y_continuous(labels = label_number(accuracy = 0.1, decimal.mark = ",")) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom") +
  guides(color = guide_legend(nrow = 2)) +
  labs(title = "Ecuador: TGF proyectada por bayesTFR frente a las variantes de pobecu",
       subtitle = "Escala de nacimientos registrados. Bandas: intervalos de 80 % y 95 % de bayesTFR",
       x = "Año", y = "Hijos por mujer", color = NULL)
ggsave(file.path(dir_res, "bayestfr_tgf.png"), g1, width = 9.5, height = 6, dpi = 150, bg = "white")
# Figura de la sección 14 del README
invisible(file.copy(file.path(dir_res, "bayestfr_tgf.png"),
                    file.path("man", "figures", "README-escenarios-bayestfr.png"),
                    overwrite = TRUE))

dif <- comp_pob %>% filter(anio >= anio_obs)
g2 <- ggplot(dif) +
  geom_ribbon(aes(anio, ymin = bayes_p2_5 - inec, ymax = bayes_p97_5 - inec), fill = "#ff7f0e", alpha = .15) +
  geom_ribbon(aes(anio, ymin = bayes_p10 - inec, ymax = bayes_p90 - inec), fill = "#ff7f0e", alpha = .25) +
  geom_hline(yintercept = 0, color = "#7f7f7f") +
  geom_line(data = dif %>% pivot_longer(c(constante, central, baja, bayes_p50), names_to = "serie") %>%
              mutate(serie = recode(serie, constante = "Constante", central = "Central", baja = "Baja",
                                    bayes_p50 = "bayesTFR (mediana)")),
            aes(anio, value - inec, color = serie), linewidth = .9) +
  scale_color_manual(values = col_ser) +
  scale_y_continuous(labels = label_comma(big.mark = ".", decimal.mark = ",")) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom") +
  labs(title = "Ecuador: diferencia de población frente a la proyección del INEC",
       subtitle = "Bandas: intervalos de 80 % y 95 % de bayesTFR; mortalidad y migración del INEC",
       x = "Año", y = "Habitantes (escenario - INEC)", color = NULL)
ggsave(file.path(dir_res, "bayestfr_poblacion.png"), g2, width = 9.5, height = 6, dpi = 150, bg = "white")
cat("\nResultados guardados en", dir_res, "\n")
