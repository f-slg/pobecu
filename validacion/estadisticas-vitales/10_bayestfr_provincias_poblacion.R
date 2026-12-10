# ==============================================================================
# Paso 4b. Trayectorias provinciales de bayesTFR llevadas a nacimientos y
# población, y comparación con el diferencial fijo de los escenarios
# ==============================================================================
# Requiere 01, 03, 05, 06 y 09_bayestfr_provincias.R.
#
# Para cada provincia p y cada trayectoria j (las 2000 de 09, alineadas con las
# nacionales de 05):
#   1. Nacimientos: B(p,t,j) = TGF(p,t,j) * sum_a s(p,a) W(p,a,t) * eco, con el
#      calendario 2023-2025 del país corregido por el perfil de la provincia en
#      2025 (como en 09) y las mujeres del INEC; las nacidas desde 2023 llevan
#      el factor de su cohorte (eco, solo afecta a las de 12 años en 2035).
#   2. r(p,t,j) = B / nacimientos implícitos en la proyección provincial del
#      INEC, P0 medio / k(p), con k(p) calibrado en 2015-2019 con los
#      nacimientos de 09 (llevados al total nacional de cada año), de modo que
#      las provincias suman al país. 2023-2025: r observado.
#   3. Población: INEC x factor de cohorte (igual que los escenarios).
# Se compara con el escenario determinista "fecundidad_central", que aplica a
# cada provincia el r nacional por su diferencial fijo de 2024-2025 y reescala
# al total nacional.
#
# Ejecutar desde la raíz del repositorio (un par de minutos):
#   Rscript validacion/estadisticas-vitales/10_bayestfr_provincias_poblacion.R
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(bayesTFR)
})
source("validacion/estadisticas-vitales/funciones_escenario.R")

dir_base <- "validacion/estadisticas-vitales"
dir_res  <- file.path(dir_base, "resultados")
dir_sub  <- file.path(dir_base, "simulaciones", "bayestfr-provincias", "subnat", "c218")
dir_nac  <- Sys.getenv("BAYESTFR_DIR", file.path(dir_base, "simulaciones", "bayestfr-62000"))
anio_fin <- 2035L                  # horizonte de la proyección provincial del INEC
anios_obs <- 2023:2025
anios_calib <- 2015:2019
probs <- c(p10 = 0.10, p50 = 0.50, p90 = 0.90)

# ------------------------------------------------------------------------------
# 1. Insumos
# ------------------------------------------------------------------------------
obs  <- read.csv(file.path(dir_res, "bayestfr_provincias_observada.csv"), colClasses = c(codigo = "character"))
tef  <- read.csv(file.path(dir_res, "fecundidad_tef_observadas.csv"))
ent  <- read.csv(file.path(dir_res, "bayestfr_entrada_ecuador.csv"))
prov <- read.csv(file.path(dir_res, "provincias.csv"), colClasses = c(codigo = "character"))
nac  <- read.csv(file.path(dir_res, "nacional.csv"))
fac  <- readRDS(file.path(dir_res, "fecundidad_factores.rds"))$factores
nombres <- distinct(obs, codigo, provincia)
codigos <- sort(unique(obs$codigo))

escala <- ent$tgf_registrada[ent$anio == 2019] / ent$tgf_wpp2024[ent$anio == 2019]

# Trayectorias provinciales (escala de registro), años 2026..anio_fin
p_sub <- get.tfr.prediction(sim.dir = dir_sub)
anios_fut <- (max(anios_obs) + 1):anio_fin
TGF <- lapply(setNames(codigos, codigos), function(cd) {
  get.tfr.trajectories(p_sub, as.integer(cd))[as.character(anios_fut), ] * escala
})
J <- ncol(TGF[[1]])

inec <- leer_pob_inec(desde = 2010, por_sexo = TRUE)$pob
pob_prov <- inec %>% filter(nivel == "provincia", anio >= anio_inicio_ajuste, anio <= anio_fin) %>%
  group_by(codigo, anio, edad) %>% summarise(pob = sum(pob_inec), .groups = "drop")
mujeres <- inec %>% filter(nivel == "provincia", sexo == "mujer", edad >= 12, edad <= 49) %>%
  select(codigo, anio, edad, w = pob_inec)

# Calendario provincial: país 2023-2025 x perfil relativo de 2025 (como en 09)
s_nac <- tef %>% group_by(anio) %>% mutate(s = tef / sum(tef)) %>% ungroup()
cal_nac <- s_nac %>% filter(anio %in% anios_obs) %>% group_by(edad) %>% summarise(s = mean(s), .groups = "drop")
s25 <- s_nac %>% filter(anio == 2025) %>% select(edad, s25 = s)
# perfil relativo: se reconstruye desde la TGF y los nacimientos de 2025 de 09
# (la razón s(p,a)/s(nac,a) se guarda en el paso 1 de 09; aquí se recalcula igual)
source_rel <- new.env()
local({
  suppressPackageStartupMessages(library(readxl))
  num  <- function(x) suppressWarnings(as.numeric(x))
  norm <- function(x) tolower(iconv(trimws(x), "UTF-8", "ASCII//TRANSLIT"))
  d <- read_excel(file.path(dir_base, "insumos", "env.xlsx"), "3.1.25",
                  col_names = FALSE, col_types = "text", .name_repair = "minimal")
  edades <- as.character(unlist(d[3, ]))
  d <- as.data.frame(d[-(1:3), ])
  names(d) <- c("prov_txt", "canton_txt", "parroq_txt", "total", edades[-(1:4)])
  perfil <- d %>%
    filter(grepl("^Total ", canton_txt), canton_txt != "Total Nacional") %>%
    mutate(clave = norm(sub("^Total ", "", canton_txt))) %>%
    select(-prov_txt, -canton_txt, -parroq_txt, -total) %>%
    pivot_longer(-clave, names_to = "edad_txt", values_to = "b") %>%
    mutate(b = coalesce(num(b), 0), edad = suppressWarnings(as.integer(edad_txt))) %>%
    group_by(clave) %>% mutate(b = b * sum(b) / sum(b[!is.na(edad)])) %>%
    filter(!is.na(edad)) %>%
    group_by(clave, edad = pmin(pmax(edad, 12L), 49L)) %>% summarise(b = sum(b), .groups = "drop") %>%
    inner_join(distinct(prov, codigo, clave), by = "clave")
  source_rel$rel <- perfil %>%
    inner_join(mujeres %>% filter(anio == 2025), by = c("codigo", "edad")) %>%
    group_by(codigo) %>% mutate(sp = (b / w) / sum(b / w)) %>% ungroup() %>%
    inner_join(s25, by = "edad") %>%
    transmute(codigo, edad, rel = ifelse(s25 > 0, sp / s25, 0))
})
cal_prov <- source_rel$rel %>% inner_join(cal_nac, by = "edad") %>%
  group_by(codigo) %>% mutate(s = s * rel / sum(s * rel)) %>% ungroup() %>% select(codigo, edad, s)

# Nacimientos implícitos en la proyección provincial del INEC (k recalibrado)
p0 <- inec %>% filter(nivel == "provincia", edad == 0) %>%
  group_by(codigo, anio) %>% summarise(p0 = sum(pob_inec), .groups = "drop") %>%
  group_by(codigo) %>% arrange(anio, .by_group = TRUE) %>%
  mutate(p0_medio = (p0 + lead(p0)) / 2) %>% ungroup()
b_calib <- prov %>% filter(anio %in% anios_calib) %>%
  group_by(anio) %>%
  mutate(b = as.numeric(nacimientos) * nac$nacimientos[match(anio[1], nac$anio)] / sum(as.numeric(nacimientos))) %>%
  ungroup() %>% select(codigo, anio, b)
k <- p0 %>% inner_join(b_calib, by = c("codigo", "anio")) %>%
  group_by(codigo) %>% summarise(k = sum(p0_medio) / sum(b), .groups = "drop")
nac_inec <- p0 %>% inner_join(k, by = "codigo") %>%
  transmute(codigo, anio, nac_inec = p0_medio / k) %>%
  group_by(codigo) %>% arrange(anio, .by_group = TRUE) %>%
  mutate(nac_inec = ifelse(is.na(nac_inec) & anio == anio_fin,
                           lag(nac_inec)^2 / lag(nac_inec, 2), nac_inec)) %>%
  ungroup() %>% filter(anio <= anio_fin)

r_obs <- obs %>% filter(anio %in% anios_obs) %>%
  inner_join(nac_inec, by = c("codigo", "anio")) %>% transmute(codigo, anio, r = nacimientos / nac_inec)

# ------------------------------------------------------------------------------
# 2. Nacimientos, r y población por provincia y trayectoria
# ------------------------------------------------------------------------------
proyectar_prov <- function(cd, tgf) {
  anios_r <- 1900:anio_fin
  R <- matrix(1, length(anios_r), ncol(tgf), dimnames = list(anios_r, NULL))
  ro <- r_obs[r_obs$codigo == cd, ]
  R[as.character(ro$anio), ] <- ro$r
  fila <- function(y) match(y, anios_r)
  fmat <- function(t, e) (R[fila(t - e - 1), , drop = FALSE] + R[fila(t - e), , drop = FALSE]) / 2
  cal <- cal_prov[cal_prov$codigo == cd, ]
  ni <- nac_inec[nac_inec$codigo == cd, ]
  B <- matrix(NA_real_, length(anios_fut), ncol(tgf), dimnames = list(anios_fut, NULL))
  for (t in anios_fut) {
    w <- mujeres[mujeres$codigo == cd & mujeres$anio == t, ]
    w <- w[order(w$edad), ]
    s <- cal$s[match(w$edad, cal$edad)]
    B[as.character(t), ] <- tgf[as.character(t), ] * colSums(s * w$w * fmat(t, w$edad))
    R[as.character(t), ] <- B[as.character(t), ] / ni$nac_inec[ni$anio == t]
  }
  pp <- pob_prov[pob_prov$codigo == cd, ]
  anios_p <- anio_inicio_ajuste:anio_fin
  tot <- men5 <- men1 <- matrix(NA_real_, length(anios_p), ncol(tgf), dimnames = list(anios_p, NULL))
  for (t in anios_p) {
    p <- pp[pp$anio == t, ]
    f <- fmat(t, p$edad)
    tot[as.character(t), ]  <- colSums(p$pob * f)
    men5[as.character(t), ] <- colSums((p$pob * f)[p$edad <= 4, , drop = FALSE])
    men1[as.character(t), ] <- (p$pob * f)[p$edad == 0, ]
  }
  list(nacimientos = B, r = R[as.character(anios_fut), , drop = FALSE],
       total = tot, menores5 = men5, menores1 = men1)
}

t0 <- Sys.time()
res <- lapply(setNames(codigos, codigos), function(cd) proyectar_prov(cd, TGF[[cd]]))
cat(sprintf("24 provincias x %d trayectorias en %.1f s\n", J, as.numeric(difftime(Sys.time(), t0, units = "secs"))))

cuant <- function(m) {
  q <- t(apply(m, 1, quantile, probs = probs, names = FALSE)); colnames(q) <- names(probs)
  data.frame(anio = as.integer(rownames(m)), q, row.names = NULL)
}
tabla <- function(medida) bind_rows(lapply(codigos, function(cd)
  cuant(res[[cd]][[medida]]) %>% mutate(codigo = cd, medida = medida)))
q_all <- bind_rows(lapply(c("nacimientos", "total", "menores5", "menores1"), tabla))

# ------------------------------------------------------------------------------
# 3. Coherencia con el país (por trayectoria)
# ------------------------------------------------------------------------------
suma_prov <- Reduce(`+`, lapply(res, `[[`, "nacimientos"))
nac_bayes <- read.csv(file.path(dir_res, "bayestfr_comparacion_nacimientos.csv"))
coh <- cuant(suma_prov) %>% rename_with(~ paste0("suma_prov_", .x), -anio) %>%
  inner_join(nac_bayes %>% select(anio, nacional_p10 = bayes_p10, nacional_p50 = bayes_p50,
                                  nacional_p90 = bayes_p90), by = "anio") %>%
  mutate(dif_mediana_pct = 100 * (suma_prov_p50 / nacional_p50 - 1))
cat("\nNacimientos: suma de las provincias frente al país (06)\n")
print(coh %>% filter(anio %in% c(2026, 2030, 2035)), digits = 4, row.names = FALSE)

# ------------------------------------------------------------------------------
# 4. Comparación con el escenario determinista central
# ------------------------------------------------------------------------------
inec_men5 <- pob_prov %>% filter(edad <= 4) %>% group_by(codigo, anio) %>%
  summarise(inec = sum(pob), .groups = "drop")
central_men5 <- fac %>% filter(escenario == "fecundidad_central", nivel == "provincia", edad <= 4) %>%
  group_by(codigo, anio) %>% summarise(central = sum(pob_inec * factor), inec_f = sum(pob_inec), .groups = "drop") %>%
  inner_join(inec_men5, by = c("codigo", "anio")) %>%
  mutate(central = central + (inec - inec_f)) %>% select(codigo, anio, central)

comp <- q_all %>% filter(medida == "menores5", anio %in% c(2030, 2035)) %>%
  inner_join(inec_men5, by = c("codigo", "anio")) %>%
  inner_join(central_men5, by = c("codigo", "anio")) %>%
  inner_join(nombres, by = "codigo") %>%
  mutate(bayes_dif = 100 * (p50 / inec - 1), bayes_p10_dif = 100 * (p10 / inec - 1),
         bayes_p90_dif = 100 * (p90 / inec - 1), central_dif = 100 * (central / inec - 1),
         central_dentro_80 = central >= p10 & central <= p90) %>%
  select(codigo, provincia, anio, inec, central, bayes_p10 = p10, bayes_p50 = p50, bayes_p90 = p90,
         central_dif, bayes_dif, bayes_p10_dif, bayes_p90_dif, central_dentro_80) %>%
  arrange(anio, bayes_dif)

write.csv(q_all %>% inner_join(nombres, by = "codigo"),
          file.path(dir_res, "bayestfr_provincias_poblacion.csv"), row.names = FALSE)
write.csv(comp, file.path(dir_res, "bayestfr_provincias_menores5.csv"), row.names = FALSE)
write.csv(coh, file.path(dir_res, "bayestfr_provincias_coherencia_nacimientos.csv"), row.names = FALSE)

cat("\nMenores de 5 años en 2030: diferencia % frente al INEC (escenario central y bayesTFR, mediana e intervalo del 80 %)\n")
print(comp %>% filter(anio == 2030) %>%
        transmute(provincia = substr(provincia, 1, 20), central_dif, bayes_dif, bayes_p10_dif, bayes_p90_dif, central_dentro_80),
      digits = 3, row.names = FALSE)
nac_tot <- comp %>% group_by(anio) %>%
  summarise(inec = sum(inec), central = sum(central), bayes_mediana_suma = sum(bayes_p50), .groups = "drop") %>%
  mutate(central_dif = 100 * (central / inec - 1), bayes_dif = 100 * (bayes_mediana_suma / inec - 1))
cat("\nPaís (suma de provincias), menores de 5 años\n")
print(nac_tot, digits = 4, row.names = FALSE)
cat(sprintf("\nProvincias en que el escenario central cae dentro del intervalo del 80 %% de bayesTFR: %d de 24 (2030), %d de 24 (2035)\n",
            sum(comp$central_dentro_80[comp$anio == 2030]), sum(comp$central_dentro_80[comp$anio == 2035])))

# Figura: diferencia de menores de 5 años en 2030, central frente a bayesTFR
fig <- comp %>% filter(anio == 2030) %>% mutate(provincia = factor(provincia, levels = provincia[order(bayes_dif)]))
g <- ggplot(fig, aes(y = provincia)) +
  geom_vline(xintercept = 0, colour = "#5c5c5c", linewidth = 0.35) +
  geom_errorbar(aes(xmin = bayes_p10_dif, xmax = bayes_p90_dif), width = 0, orientation = "y", colour = "#a8cbf2", linewidth = 3) +
  geom_point(aes(x = bayes_dif, colour = "bayesTFR (mediana e intervalo del 80 %)"), size = 2.4) +
  geom_point(aes(x = central_dif, colour = "Escenario central de pobecu"), shape = 18, size = 3.2) +
  scale_colour_manual(values = c("bayesTFR (mediana e intervalo del 80 %)" = "#1c64b8",
                                 "Escenario central de pobecu" = "#c2457a")) +
  scale_x_continuous(labels = function(x) paste0(format(x, decimal.mark = ","), " %")) +
  labs(title = "Menores de 5 años en 2030: diferencia frente a la proyección del INEC",
       subtitle = "bayesTFR por provincia (Scale-AR(1)) frente al diferencial fijo de 2024-2025 del escenario central",
       x = NULL, y = NULL, colour = NULL,
       caption = "Fuente: INEC, Estadísticas Vitales y proyección de población (Revisión 2024); cálculos propios con bayesTFR.") +
  theme_minimal(base_size = 11) +
  theme(legend.position = "top", legend.justification = "left", plot.title = element_text(face = "bold"),
        plot.title.position = "plot", panel.grid.minor = element_blank(), panel.grid.major.y = element_blank())
ggsave(file.path(dir_res, "bayestfr_provincias_menores5.png"), g, width = 9.5, height = 7.5, dpi = 150, bg = "white")
cat("\nResultados guardados en", dir_res, "\n")
