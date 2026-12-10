# ==============================================================================
# Paso 4 de la hoja de ruta (#21). TGF probabilística por provincia con
# bayesTFR (método Scale-AR(1), tfr.predict.subnat)
# ==============================================================================
# Requiere 01, 03 y 05 (simulación nacional en simulaciones/bayestfr-62000).
#
# 1. TGF registrada por provincia, 2013-2025 (sin 2020-2021). El INEC no publica
#    una serie anual de nacimientos por provincia y edad de la madre; publica
#    los nacimientos anuales por provincia de residencia (serie 1.3.2, t+1) y la
#    edad simple de la madre por provincia solo para 2025 (cuadro 3.1.25). Se
#    usa un método indirecto:
#      TGF(p, t) = B(p, t) / sum_a s(p, a, t) W(p, a, t)
#    con B los nacimientos de la provincia llevados al total nacional de la
#    mejor cifra del año (t+n), W las mujeres de la proyección del INEC y
#    s(p, a, t) el calendario nacional del año t corregido por el perfil
#    relativo de la provincia en 2025: s(nac, a, t) * s(p, a, 2025) / s(nac, a, 2025),
#    normalizado. Con el calendario correcto, B = TGF * sum_a s_a W_a.
# 2. bayesTFR proyecta el cociente provincia / país con un AR(1) que tiende
#    a 1 (Ševčíková, Raftery y Gerland 2018) sobre cada trayectoria nacional.
#    El cociente de partida es el promedio de 2024-2025, como el diferencial
#    provincial de los escenarios deterministas, para no depender de un solo
#    año provisional.
# 3. Las provincias entran en la escala del modelo nacional (WPP empalmado) y
#    las trayectorias se devuelven a la escala de registro con el mismo factor
#    que el país (0,9695).
#
# Ejecutar desde la raíz del repositorio (unos minutos):
#   Rscript validacion/estadisticas-vitales/09_bayestfr_provincias.R
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readxl)
  library(ggplot2)
  library(bayesTFR)
})
source("validacion/estadisticas-vitales/funciones_escenario.R")

dir_base <- "validacion/estadisticas-vitales"
dir_res  <- file.path(dir_base, "resultados")
dir_nac  <- Sys.getenv("BAYESTFR_DIR", file.path(dir_base, "simulaciones", "bayestfr-62000"))
dir_sub  <- file.path(dir_base, "simulaciones", "bayestfr-provincias")
codigo_ecuador <- 218L
anios_tgf  <- 2013:2025
anios_part <- 2024:2025          # cociente de partida
anio_fin   <- 2050L
semilla    <- 2026L
num  <- function(x) suppressWarnings(as.numeric(x))
norm <- function(x) tolower(iconv(trimws(x), "UTF-8", "ASCII//TRANSLIT"))

# ------------------------------------------------------------------------------
# 1. Insumos
# ------------------------------------------------------------------------------
prov <- read.csv(file.path(dir_res, "provincias.csv"), colClasses = c(codigo = "character"))
nac  <- read.csv(file.path(dir_res, "nacional.csv"))
tef_nac <- read.csv(file.path(dir_res, "fecundidad_tef_observadas.csv"))
entrada <- read.csv(file.path(dir_res, "bayestfr_entrada_ecuador.csv"))

# 1.1 Nacimientos por provincia llevados al total nacional del año (t+n)
nac_prov <- prov %>%
  filter(anio %in% anios_tgf, !anio %in% anios_covid) %>%
  select(codigo, provincia, anio, b_t1 = nacimientos) %>%
  group_by(anio) %>%
  mutate(b = as.numeric(b_t1) * nac$nacimientos[match(anio[1], nac$anio)] / sum(as.numeric(b_t1))) %>%
  ungroup()

# 1.2 Perfil por edad de la madre en 2025, por provincia (cuadro 3.1.25)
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
  mutate(b = coalesce(num(b), 0),
         edad = suppressWarnings(as.integer(edad_txt))) %>%
  group_by(clave) %>%
  mutate(b = b * sum(b) / sum(b[!is.na(edad)])) %>%      # reparte "sin información"
  filter(!is.na(edad)) %>%
  group_by(clave, edad = pmin(pmax(edad, 12L), 49L)) %>%
  summarise(b = sum(b), .groups = "drop") %>%
  inner_join(distinct(prov, codigo, clave), by = "clave")
stopifnot(n_distinct(perfil$codigo) == 24)

# 1.3 Mujeres por provincia y edad simple (proyección del INEC)
inec <- leer_pob_inec(desde = min(anios_tgf), por_sexo = TRUE)
mujeres <- inec$pob %>%
  filter(nivel == "provincia", sexo == "mujer", edad >= 12, edad <= 49, anio <= anio_fin) %>%
  select(codigo, anio, edad, w = pob_inec)

# ------------------------------------------------------------------------------
# 2. TGF registrada por provincia (método indirecto)
# ------------------------------------------------------------------------------
s_nac <- tef_nac %>%
  group_by(anio) %>% mutate(s = tef / sum(tef)) %>% ungroup() %>% select(anio, edad, s_nac = s)
s_nac25 <- s_nac %>% filter(anio == 2025) %>% select(edad, s_nac25 = s_nac)

# perfil relativo de cada provincia en 2025 (tasas: nacimientos / mujeres)
rel <- perfil %>%
  inner_join(mujeres %>% filter(anio == 2025), by = c("codigo", "edad")) %>%
  group_by(codigo) %>% mutate(s25 = (b / w) / sum(b / w)) %>% ungroup() %>%
  inner_join(s_nac25, by = "edad") %>%
  transmute(codigo, edad, rel = ifelse(s_nac25 > 0, s25 / s_nac25, 0))

tgf_prov <- mujeres %>%
  filter(anio %in% unique(nac_prov$anio)) %>%
  inner_join(s_nac, by = c("anio", "edad")) %>%
  inner_join(rel, by = c("codigo", "edad")) %>%
  group_by(codigo, anio) %>%
  mutate(s = s_nac * rel / sum(s_nac * rel)) %>%
  summarise(base = sum(s * w), .groups = "drop") %>%
  inner_join(nac_prov, by = c("codigo", "anio")) %>%
  mutate(tgf = b / base)

# Control: el país reconstruido con las provincias frente a la TGF de 03
tgf_obs <- read.csv(file.path(dir_res, "fecundidad_tgf_observada.csv"))
control <- tgf_prov %>%
  group_by(anio) %>% summarise(tgf_desde_prov = sum(b) / sum(base), .groups = "drop") %>%
  inner_join(tgf_obs %>% select(anio, tgf_nacional = tgf), by = "anio") %>%
  mutate(dif = tgf_desde_prov - tgf_nacional)
cat("Control: TGF nacional reconstruida con las provincias frente a la de 03\n")
print(control, digits = 3, row.names = FALSE)
stopifnot(max(abs(control$dif)) < 0.05)

tgf_reg_nac <- setNames(tgf_obs$tgf, tgf_obs$anio)
tgf_prov <- tgf_prov %>%
  mutate(cociente = tgf / tgf_reg_nac[as.character(anio)])

# ------------------------------------------------------------------------------
# 3. Archivo de entrada de bayesTFR (escala del modelo nacional)
# ------------------------------------------------------------------------------
esc_modelo <- setNames(entrada$tgf_modelo, entrada$anio)       # país en el modelo
part <- tgf_prov %>%
  filter(anio %in% anios_part) %>%
  group_by(codigo) %>% summarise(cociente_partida = mean(cociente), .groups = "drop")

ent <- tgf_prov %>%
  mutate(valor = cociente * esc_modelo[as.character(anio)]) %>%
  left_join(part, by = "codigo") %>%
  mutate(valor = ifelse(anio == max(anios_tgf),
                        cociente_partida * esc_modelo[as.character(anio)], valor)) %>%
  select(codigo, provincia, anio, valor)
ancho <- ent %>%
  mutate(anio = as.character(anio)) %>%
  pivot_wider(names_from = anio, values_from = valor) %>%
  transmute(country_code = codigo_ecuador, country = "Ecuador",
            reg_code = as.integer(codigo), name = provincia, include_code = 2L,
            last.observed = max(anios_tgf), across(matches("^[0-9]{4}$")))
archivo_ent <- file.path(dir_base, "simulaciones", "tfr_entrada_provincias.txt")
write.table(ancho, archivo_ent, sep = "\t", row.names = FALSE, quote = FALSE)

# ------------------------------------------------------------------------------
# 4. Proyección Scale-AR(1)
# ------------------------------------------------------------------------------
unlink(dir_sub, recursive = TRUE)
t0 <- Sys.time()
pred <- tfr.predict.subnat(codigo_ecuador, my.tfr.file = archivo_ent, sim.dir = dir_nac,
                           output.dir = dir_sub, end.year = anio_fin, annual = TRUE,
                           seed = semilla, verbose = FALSE)
cat(sprintf("\ntfr.predict.subnat: %.1f minutos\n", as.numeric(difftime(Sys.time(), t0, units = "mins"))))
p <- pred[[1]]

escala <- unname(tgf_reg_nac["2019"] / entrada$tgf_wpp2024[entrada$anio == 2019])   # 0,9695
cuantiles <- c(0.025, 0.1, 0.5, 0.9, 0.975)
proy <- bind_rows(lapply(unique(ancho$reg_code), function(rc) {
  tr <- get.tfr.trajectories(p, rc) * escala
  q <- t(apply(tr, 1, quantile, cuantiles, na.rm = TRUE))
  data.frame(codigo = sprintf("%02d", rc), anio = as.integer(rownames(tr)), q, check.names = FALSE)
}))
names(proy)[3:7] <- c("p2_5", "p10", "p50", "p90", "p97_5")
proy <- proy %>%
  filter(anio > max(anios_tgf)) %>%
  left_join(distinct(prov, codigo, provincia), by = "codigo")

# Trayectorias nacionales en la misma escala, para comparar
tr_nac <- get.tfr.trajectories(get.tfr.prediction(dir_nac), codigo_ecuador) * escala
nac_q <- data.frame(anio = as.integer(rownames(tr_nac)),
                    p50 = apply(tr_nac, 1, median)) %>% filter(anio > max(anios_tgf))

# Coherencia: TGF del país implícita en las medianas provinciales
# (ponderada por la base de cada provincia, sum_a s_a W_a, con el calendario de 2025)
base_fut <- mujeres %>%
  filter(anio > max(anios_tgf)) %>%
  inner_join(s_nac25, by = "edad") %>%
  inner_join(rel, by = c("codigo", "edad")) %>%
  group_by(codigo, anio) %>%
  mutate(s = s_nac25 * rel / sum(s_nac25 * rel)) %>%
  summarise(base = sum(s * w), .groups = "drop")
coh <- proy %>%
  inner_join(base_fut, by = c("codigo", "anio")) %>%
  group_by(anio) %>% summarise(tgf_pais_desde_prov = sum(p50 * base) / sum(base), .groups = "drop") %>%
  inner_join(nac_q %>% rename(tgf_pais_mediana = p50), by = "anio")

# ------------------------------------------------------------------------------
# 5. Resultados
# ------------------------------------------------------------------------------
write.csv(tgf_prov %>% select(codigo, provincia, anio, nacimientos = b, tgf, cociente),
          file.path(dir_res, "bayestfr_provincias_observada.csv"), row.names = FALSE)
write.csv(proy, file.path(dir_res, "bayestfr_provincias_tgf.csv"), row.names = FALSE)
write.csv(coh, file.path(dir_res, "bayestfr_provincias_coherencia.csv"), row.names = FALSE)

res <- tgf_prov %>% filter(anio == 2025) %>% select(codigo, provincia, tgf_2025 = tgf) %>%
  left_join(part, by = "codigo") %>%
  left_join(proy %>% filter(anio == 2030) %>% select(codigo, med_2030 = p50, p10_2030 = p10, p90_2030 = p90), by = "codigo") %>%
  left_join(proy %>% filter(anio == 2035) %>% select(codigo, med_2035 = p50, p10_2035 = p10, p90_2035 = p90), by = "codigo") %>%
  arrange(med_2035)
write.csv(res, file.path(dir_res, "bayestfr_provincias_resumen.csv"), row.names = FALSE)
cat("\nTGF por provincia (escala de registro): 2025 registrada, cociente de partida y mediana con intervalo del 80 %\n")
print(res, digits = 3, row.names = FALSE)
cat("\nCoherencia con el país (medianas)\n")
print(coh %>% filter(anio %in% c(2026, 2030, 2035, 2040, 2050)), digits = 3, row.names = FALSE)

# Figura: una faceta por provincia
orden <- res$provincia[order(-res$med_2035)]
proy$provincia <- factor(proy$provincia, levels = orden)
obs_fig <- tgf_prov %>% select(provincia, anio, tgf) %>% mutate(provincia = factor(provincia, levels = orden))
g <- ggplot() +
  geom_ribbon(data = proy, aes(anio, ymin = p10, ymax = p90), fill = "#a8cbf2") +
  geom_line(data = proy, aes(anio, p50), colour = "#1c64b8", linewidth = 0.7) +
  geom_line(data = nac_q, aes(anio, p50), colour = "#5c5c5c", linewidth = 0.4, linetype = "22") +
  geom_point(data = obs_fig, aes(anio, tgf), size = 0.9, colour = "#191919") +
  facet_wrap(~ provincia, ncol = 6) +
  scale_y_continuous(labels = function(x) format(x, decimal.mark = ",")) +
  labs(title = "TGF por provincia: registrada y proyectada con bayesTFR (Scale-AR(1))",
       subtitle = "Puntos: TGF registrada (método indirecto). Banda: intervalo del 80 %; línea azul: mediana; línea gris: mediana nacional",
       x = NULL, y = "Hijos por mujer",
       caption = "Fuente: INEC, Estadísticas Vitales y proyección de población (Revisión 2024); cálculos propios con bayesTFR.") +
  theme_minimal(base_size = 10) +
  theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank(),
        strip.text = element_text(face = "bold", hjust = 0))
ggsave(file.path(dir_res, "bayestfr_provincias.png"), g, width = 13, height = 9, dpi = 150, bg = "white")
cat("\nResultados guardados en", dir_res, "\n")

# ------------------------------------------------------------------------------
# 6. Control del supuesto Scale-AR(1): ¿el cociente provincia / país vuelve a 1?
# ------------------------------------------------------------------------------
# Con el cociente de 2019 se predicen 2022-2025 con el AR(1) anual por defecto
# (rho = 0,98445) y con un cociente constante, y se comparan con lo observado.
rho <- 0.98445
c19 <- tgf_prov %>% filter(anio == 2019) %>% select(codigo, r0 = cociente)
ctrl <- tgf_prov %>%
  filter(anio >= 2022) %>%
  inner_join(c19, by = "codigo") %>%
  mutate(ar1 = 1 + (r0 - 1) * rho^(anio - 2019)) %>%
  group_by(anio) %>%
  summarise(error_ar1 = mean(abs(ar1 - cociente)), error_constante = mean(abs(r0 - cociente)),
            se_alejan_de_1 = sum(abs(cociente - 1) > abs(r0 - 1)), .groups = "drop")
write.csv(ctrl, file.path(dir_res, "bayestfr_provincias_control_cociente.csv"), row.names = FALSE)
cat("\nControl del cociente provincia / país desde 2019 (error absoluto medio)\n")
print(ctrl, digits = 3, row.names = FALSE)
