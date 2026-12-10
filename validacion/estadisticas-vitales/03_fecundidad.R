# ==============================================================================
# Paso 1c. Escenario con nacimientos proyectados por fecundidad
# ==============================================================================
# Requiere haber ejecutado 01_registros_vs_proyeccion.R.
#
# Método:
#   1. Tasas específicas de fecundidad por edad simple de la madre (TEF):
#      nacimientos registrados (serie ENV 1.2.1, llevados a la mejor cifra
#      disponible del año) / mujeres de esa edad en la proyección INEC.
#      TGF = suma de las TEF (hijos por mujer, escala de registro).
#   2. Desde 2026 la TGF sigue una de tres variantes (supuestos explícitos):
#        constante: se queda en el nivel de 2025.
#        central:   converge a `tgf_piso["central"]` con semivida `semivida`.
#        baja:      converge a `tgf_piso["baja"]`.
#      El calendario por edad es el promedio de 2023-2025.
#      Variantes bayesianas (si existe resultados/bayestfr_comparacion_tgf.csv):
#        bayesiana, bayesiana_p10, bayesiana_p90: percentiles 50, 10 y 90 de
#        la TGF de bayesTFR en cada año (trayectorias de percentiles); el
#        p10 calibrado con 11_bayestfr_calibracion.R.
#   3. Nacimientos(t) = TGF(t) * sum(calendario(a) * mujeres(a, t)), con las
#      mujeres nacidas desde 2023 ya reducidas por el propio escenario (eco).
#   4. r(t) = nacimientos proyectados / nacimientos implícitos en la proyección
#      INEC, y se construye el escenario igual que en 02 (cohortes escaladas).
#   Provincias: r provincial = r nacional * (r provincial / r nacional)
#   promedio de 2024-2025; luego se reescalan al total nacional.
#   Años COVID (2020-2021) excluidos de todo cálculo.
#
# Ejecutar desde la raíz del repositorio:
#   Rscript validacion/estadisticas-vitales/03_fecundidad.R
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readxl)
  library(ggplot2)
  library(scales)
})
source("validacion/estadisticas-vitales/funciones_escenario.R")

dir_base <- "validacion/estadisticas-vitales"
dir_res  <- file.path(dir_base, "resultados")

anios_obs        <- 2023:2025          # r observado
anios_calendario <- 2023:2025          # calendario por edad para proyectar
anios_rel_prov   <- 2024:2025          # diferencial provincial
anios_calib      <- 2015:2019          # factor k (igual que en 01)
tgf_piso <- c(central = 1.20, baja = 1.00)
semivida <- 5                          # años para recorrer la mitad hasta el piso
anio_fin <- 2050
stopifnot(!any(c(anios_obs, anios_calendario, anios_rel_prov, anios_calib) %in% anios_covid))

# ------------------------------------------------------------------------------
# 1. Insumos
# ------------------------------------------------------------------------------
nac  <- read.csv(file.path(dir_res, "nacional.csv"))
prov <- read.csv(file.path(dir_res, "provincias.csv"), colClasses = c(codigo = "character"))

# 1.1 Nacimientos por edad simple de la madre (t+1)
d <- read_excel(file.path(dir_base, "insumos", "env.xlsx"), "1.2.1",
                col_names = FALSE, col_types = "text", .name_repair = "minimal")
cab <- as.character(unlist(d[2, ]))
d <- d[-(1:2), !is.na(cab)]
names(d) <- cab[!is.na(cab)]
names(d)[1:2] <- c("anio", "total")
nac_edad <- d %>%
  mutate(anio = suppressWarnings(as.integer(substr(anio, 1, 4)))) %>%
  filter(!is.na(anio)) %>%
  select(-total) %>%
  pivot_longer(-anio, names_to = "edad_txt", values_to = "b") %>%
  mutate(b    = coalesce(suppressWarnings(as.numeric(b)), 0),
         edad = case_when(edad_txt == "50 años y más"   ~ 49L,
                          edad_txt == "Sin información" ~ NA_integer_,
                          TRUE ~ suppressWarnings(as.integer(edad_txt)))) %>%
  group_by(anio) %>%
  # reparto proporcional de "sin información"; menores de 12 se suman a 12
  mutate(b = b * sum(b) / sum(b[!is.na(edad)])) %>%
  filter(!is.na(edad)) %>%
  group_by(anio, edad = pmin(pmax(edad, 12L), 49L)) %>%
  summarise(b = sum(b), .groups = "drop") %>%
  # llevar al total de la mejor cifra disponible del año (t+n si existe)
  inner_join(nac %>% select(anio, nacimientos), by = "anio") %>%
  group_by(anio) %>%
  mutate(b = b * nacimientos / sum(b)) %>%
  ungroup() %>%
  select(anio, edad, b)

# 1.2 Proyección INEC: mujeres por edad y nacimientos implícitos (escala registro)
inec_sx <- leer_pob_inec(desde = 2010, por_sexo = TRUE)
mujeres <- inec_sx$pob %>%
  filter(nivel == "nacional", sexo == "mujer", edad >= 12, edad <= 49) %>%
  select(anio, edad, mujeres = pob_inec)

p0 <- inec_sx$pob %>%
  filter(nivel == "nacional", edad == 0) %>%
  group_by(anio) %>% summarise(p0 = sum(pob_inec), .groups = "drop") %>%
  arrange(anio) %>%
  mutate(p0_medio = (p0 + lead(p0)) / 2)
k_nac <- with(inner_join(p0, nac %>% select(anio, nacimientos), by = "anio") %>%
                filter(anio %in% anios_calib), sum(p0_medio) / sum(nacimientos))
nac_inec <- p0 %>%
  transmute(anio, nac_inec = p0_medio / k_nac) %>%
  filter(anio <= anio_fin)
# 2050 necesita P0 de 2051: se extrapola con la razón del último año
n <- nrow(nac_inec)
if (is.na(nac_inec$nac_inec[n])) {
  nac_inec$nac_inec[n] <- nac_inec$nac_inec[n - 1]^2 / nac_inec$nac_inec[n - 2]
}

# ------------------------------------------------------------------------------
# 2. Fecundidad observada
# ------------------------------------------------------------------------------
tef <- inner_join(nac_edad, mujeres, by = c("anio", "edad")) %>%
  filter(!anio %in% anios_covid) %>%
  mutate(tef = b / mujeres)

tgf_obs <- tef %>%
  group_by(anio) %>%
  summarise(tgf = sum(tef), edad_media = sum(tef * edad) / sum(tef), .groups = "drop") %>%
  filter(anio >= 2013)   # antes de 2013 faltan edades en la serie publicada

calendario <- tef %>%
  filter(anio %in% anios_calendario) %>%
  group_by(anio) %>% mutate(s = tef / sum(tef)) %>%
  group_by(edad) %>% summarise(s = mean(s), .groups = "drop")

# TGF que implica la proyección INEC (mismo calendario, escala de registro)
tgf_inec <- mujeres %>%
  inner_join(calendario, by = "edad") %>%
  group_by(anio) %>% summarise(base = sum(s * mujeres), .groups = "drop") %>%
  inner_join(nac_inec, by = "anio") %>%
  transmute(anio, tgf = nac_inec / base)

# ------------------------------------------------------------------------------
# 3. Variantes de TGF y nacimientos con eco de cohortes
# ------------------------------------------------------------------------------
tgf_base <- tgf_obs$tgf[tgf_obs$anio == max(anios_obs)]
anios_fut <- (max(anios_obs) + 1):anio_fin
lambda <- log(2) / semivida
tgf_var <- bind_rows(
  tibble(variante = "constante", anio = anios_fut, tgf = tgf_base),
  tibble(variante = "central", anio = anios_fut,
         tgf = tgf_piso[["central"]] + (tgf_base - tgf_piso[["central"]]) * exp(-lambda * (anios_fut - max(anios_obs)))),
  tibble(variante = "baja", anio = anios_fut,
         tgf = tgf_piso[["baja"]] + (tgf_base - tgf_piso[["baja"]]) * exp(-lambda * (anios_fut - max(anios_obs))))
)
variantes_det <- c("constante", "central", "baja")

# Variantes bayesianas: percentiles 10, 50 y 90 de la TGF de bayesTFR para cada
# año (05 y 06, corrida de 62 000 iteraciones), en la escala de registro. Cada
# una se trata como una trayectoria determinista más (trayectoria de
# percentiles), así los niveles siguen sumando entre sí. Si el archivo no
# existe (primera ejecución, antes de 05 y 06) se omiten.
# Calibración (11_bayestfr_calibracion.R): en los países con TGF baja, el p10
# de bayesTFR quedó corto fuera de muestra, así que se aleja de la mediana con
# el factor lambda_inf de ese grupo. El p90 no se estrecha: esa evidencia viene
# de estimaciones suavizadas de WPP y de horizontes de solo 4 años.
archivo_bayes <- file.path(dir_res, "bayestfr_comparacion_tgf.csv")
variantes_bayes <- character(0)
if (file.exists(archivo_bayes)) {
  bay <- read.csv(archivo_bayes) %>% filter(anio %in% anios_fut)
  stopifnot(identical(sort(bay$anio), anios_fut))
  archivo_cal <- file.path(dir_res, "bayestfr_calibracion_factores.csv")
  lambda_inf <- if (file.exists(archivo_cal)) {
    fc <- read.csv(archivo_cal); fc$lambda_inf[fc$grupo == "tgf_baja"]
  } else {
    message("Sin ", archivo_cal, ": p10 de bayesTFR sin calibrar"); 1
  }
  stopifnot(length(lambda_inf) == 1, lambda_inf > 0)
  bay$bayes_p10 <- bay$bayes_p50 - lambda_inf * (bay$bayes_p50 - bay$bayes_p10)
  message(sprintf("p10 de bayesTFR calibrado con lambda_inf = %.3f", lambda_inf))
  tgf_var <- bind_rows(tgf_var,
    tibble(variante = "bayesiana",     anio = bay$anio, tgf = bay$bayes_p50),
    tibble(variante = "bayesiana_p10", anio = bay$anio, tgf = bay$bayes_p10),
    tibble(variante = "bayesiana_p90", anio = bay$anio, tgf = bay$bayes_p90))
  variantes_bayes <- c("bayesiana", "bayesiana_p10", "bayesiana_p90")
} else {
  message("Sin ", archivo_bayes, ": se omiten las variantes bayesianas")
}

r_obs <- nac %>% filter(anio %in% anios_obs) %>% transmute(anio, r = nacimientos / nac_inec)

proyectar_r <- function(tgf_tab) {
  r_tab <- r_obs
  nac_proj <- numeric(0)
  for (t in anios_fut) {
    w <- mujeres %>% filter(anio == t) %>%
      mutate(mujeres = mujeres * factor_cohorte(t, edad, r_tab)) %>%
      inner_join(calendario, by = "edad")
    b <- tgf_tab$tgf[tgf_tab$anio == t] * sum(w$s * w$mujeres)
    nac_proj <- c(nac_proj, b)
    r_tab <- bind_rows(r_tab, tibble(anio = t, r = b / nac_inec$nac_inec[nac_inec$anio == t]))
  }
  list(r = r_tab, nacimientos = tibble(anio = anios_fut, nacimientos = nac_proj))
}

rel_prov <- prov %>%
  filter(anio %in% anios_rel_prov) %>%
  transmute(codigo, anio, r_p = nacimientos / nac_inec) %>%
  inner_join(r_obs, by = "anio") %>%
  group_by(codigo) %>% summarise(rel = mean(r_p / r), .groups = "drop")

r_prov_obs <- prov %>% filter(anio %in% anios_obs) %>%
  transmute(codigo, anio, r = nacimientos / nac_inec)

pob <- leer_pob_inec()$pob
variantes <- c(variantes_det, variantes_bayes)
res <- lapply(setNames(variantes, variantes), function(v) {
  pr <- proyectar_r(filter(tgf_var, variante == v))
  r_prov <- bind_rows(
    r_prov_obs,
    tidyr::crossing(rel_prov, pr$r %>% filter(anio %in% anios_fut, anio <= 2035)) %>%
      transmute(codigo, anio, r = r * rel)
  )
  esc <- construir_escenario(pob, pr$r, r_prov)
  list(r = pr$r, nacimientos = pr$nacimientos, esc = esc)
})

# ------------------------------------------------------------------------------
# 4. Resultados
# ------------------------------------------------------------------------------
opts <- options(width = 140)
cat(sprintf("\nTGF registrada 2025: %.2f | pisos: central %.2f, baja %.2f | semivida %d años\n",
            tgf_base, tgf_piso[["central"]], tgf_piso[["baja"]], semivida))

cat("\n=== TGF: OBSERVADA (sin 2020-2021), IMPLÍCITA EN EL INEC Y VARIANTES ===\n")
tabla_tgf <- tgf_inec %>% rename(inec = tgf) %>%
  left_join(tgf_obs %>% select(anio, observada = tgf), by = "anio") %>%
  left_join(tgf_var %>% pivot_wider(names_from = variante, values_from = tgf), by = "anio") %>%
  filter(anio %in% c(2015, 2019, 2022:2027, 2030, 2035, 2040, 2045, 2050), !anio %in% anios_covid)
print(tabla_tgf %>% mutate(across(-anio, ~ round(.x, 2))), n = Inf)

cat("\n=== NACIMIENTOS (escala de registro) ===\n")
tabla_nac <- nac_inec %>% filter(anio %in% c(2026, 2030, 2035, 2040, 2045, 2050)) %>%
  rename(inec = nac_inec) %>%
  left_join(bind_rows(lapply(variantes, function(v) mutate(res[[v]]$nacimientos, variante = v))) %>%
              pivot_wider(names_from = variante, values_from = nacimientos), by = "anio") %>%
  mutate(across(-anio, round))
print(tabla_nac, n = Inf)

cat("\n=== POBLACIÓN TOTAL AL 30 DE JUNIO ===\n")
tot_var <- bind_rows(lapply(variantes, function(v) totales(res[[v]]$esc$nacional) %>% mutate(variante = v)))
tabla_pob <- tot_var %>%
  filter(anio %in% c(2025, 2030, 2035, 2040, 2045, 2050)) %>%
  select(anio, inec = pob_inec, variante, pob_ajustada) %>%
  pivot_wider(names_from = variante, values_from = pob_ajustada)
print(tabla_pob, n = Inf)
cat("\nDiferencia % frente al INEC:\n")
print(tot_var %>% filter(anio %in% c(2030, 2035, 2050)) %>%
        select(anio, variante, dif_pct) %>%
        pivot_wider(names_from = variante, values_from = dif_pct))
options(opts)

# Factores por edad simple (solo cohortes corregidas, f != 1) para el paquete:
# data-raw/10_escenarios_fecundidad.R los lleva a R/sysdata.rda
factores <- bind_rows(lapply(variantes, function(v) {
  bind_rows(res[[v]]$esc) %>%
    filter(anio - edad >= anio_inicio_ajuste - 1) %>%
    transmute(escenario = paste0("fecundidad_", v), nivel, codigo, anio, edad,
              pob_inec, factor = f)
}))
supuestos <- list(
  tgf_observada = tgf_obs, tgf_inec = tgf_inec, tgf_variantes = tgf_var,
  r = bind_rows(lapply(variantes, function(v) mutate(res[[v]]$r, variante = v))),
  parametros = list(anios_obs = anios_obs, anios_calendario = anios_calendario,
                    anios_rel_prov = anios_rel_prov, anios_calib = anios_calib,
                    anios_covid = anios_covid, tgf_piso = tgf_piso,
                    semivida = semivida, k_nac = k_nac)
)
saveRDS(list(factores = factores, supuestos = supuestos),
        file.path(dir_res, "fecundidad_factores.rds"))

write.csv(tgf_obs,  file.path(dir_res, "fecundidad_tgf_observada.csv"), row.names = FALSE)
write.csv(tef,      file.path(dir_res, "fecundidad_tef_observadas.csv"), row.names = FALSE)
write.csv(bind_rows(tgf_inec %>% mutate(variante = "inec_implicita"), tgf_var),
          file.path(dir_res, "fecundidad_tgf_variantes.csv"), row.names = FALSE)
for (v in variantes) {
  e <- res[[v]]$esc
  write.csv(totales(e$nacional), file.path(dir_res, sprintf("fecundidad_%s_nacional.csv", v)), row.names = FALSE)
  write.csv(totales(e$provincia) %>%
              left_join(distinct(inec_sx$nombres, codigo = dpa_provin, provincia), by = "codigo"),
            file.path(dir_res, sprintf("fecundidad_%s_provincias.csv", v)), row.names = FALSE)
  write.csv(totales(e$canton) %>%
              left_join(distinct(inec_sx$nombres, codigo = dpa_canton, provincia, canton), by = "codigo"),
            file.path(dir_res, sprintf("fecundidad_%s_cantones.csv", v)), row.names = FALSE)
}

# ------------------------------------------------------------------------------
# 5. Gráficos
# ------------------------------------------------------------------------------
col_var <- c("Implícita INEC" = "#7f7f7f", "Observada" = "#000000",
             "Constante" = "#2ca02c", "Central" = "#1f77b4", "Baja" = "#d62728")

g1 <- bind_rows(
  tgf_inec %>% filter(anio >= 2013) %>% mutate(serie = "Implícita INEC"),
  tgf_obs %>% select(anio, tgf) %>% mutate(serie = "Observada"),
  tgf_var %>% filter(variante %in% variantes_det) %>% mutate(serie = tools::toTitleCase(variante)) %>% select(-variante)
) %>%
  ggplot(aes(anio, tgf, color = serie)) +
  annotate("rect", xmin = min(anios_covid) - .5, xmax = max(anios_covid) + .5,
           ymin = -Inf, ymax = Inf, alpha = .15, fill = "orange") +
  geom_line(linewidth = 1) +
  geom_point(data = ~ filter(.x, serie == "Observada"), size = 1.8) +
  scale_color_manual(values = col_var) +
  scale_y_continuous(labels = label_number(accuracy = 0.1, decimal.mark = ",")) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom") +
  labs(title = "Tasa global de fecundidad: observada, implícita en el INEC y variantes",
       subtitle = "Escala de nacimientos registrados; naranja: 2020-2021 (COVID, excluidos)",
       x = "Año", y = "Hijos por mujer", color = NULL)
ggsave(file.path(dir_res, "fecundidad_tgf.png"), g1, width = 9, height = 5.5, dpi = 150, bg = "white")

g2 <- bind_rows(
  nac %>% filter(anio >= 2013, !anio %in% anios_covid) %>% transmute(anio, nacimientos, serie = "Observada"),
  nac_inec %>% filter(anio >= 2013) %>% transmute(anio, nacimientos = nac_inec, serie = "Implícita INEC"),
  bind_rows(lapply(variantes_det, function(v) mutate(res[[v]]$nacimientos, serie = tools::toTitleCase(v))))
) %>%
  ggplot(aes(anio, nacimientos, color = serie)) +
  geom_line(linewidth = 1) +
  scale_color_manual(values = col_var) +
  scale_y_continuous(labels = label_comma(big.mark = ".", decimal.mark = ",")) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom") +
  labs(title = "Nacimientos anuales: registrados, implícitos en el INEC y proyectados",
       x = "Año", y = "Nacidos vivos", color = NULL)
ggsave(file.path(dir_res, "fecundidad_nacimientos.png"), g2, width = 9, height = 5.5, dpi = 150, bg = "white")
# Figuras de la sección 14 del README
invisible(file.copy(file.path(dir_res, c("fecundidad_tgf.png", "fecundidad_nacimientos.png")),
                    file.path("man", "figures", c("README-escenarios-tgf.png",
                                                  "README-escenarios-nacimientos.png")),
                    overwrite = TRUE))

g3 <- bind_rows(
  tot_var %>% filter(variante == "central") %>% transmute(anio, pob = pob_inec, serie = "Implícita INEC"),
  tot_var %>% filter(variante %in% variantes_det) %>% transmute(anio, pob = pob_ajustada, serie = tools::toTitleCase(variante))
) %>%
  ggplot(aes(anio, pob, color = serie)) +
  geom_line(linewidth = 1) +
  scale_color_manual(values = col_var, labels = c("Implícita INEC" = "Proyección INEC")) +
  scale_y_continuous(labels = label_comma(big.mark = ".", decimal.mark = ",")) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom") +
  labs(title = "Ecuador: población total según variante de fecundidad",
       x = "Año", y = "Habitantes", color = NULL)
ggsave(file.path(dir_res, "fecundidad_poblacion.png"), g3, width = 9, height = 5.5, dpi = 150, bg = "white")

cat("\nResultados guardados en", dir_res, "\n")
