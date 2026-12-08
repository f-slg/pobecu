# ==============================================================================
# Paso 1d. Verificación de la mortalidad de la proyección INEC
# ==============================================================================
# Requiere haber ejecutado 01_registros_vs_proyeccion.R (descarga edg.xlsx).
#
# El INEC no publica por año las defunciones que supone su proyección. Se
# derivan siguiendo a las mismas cohortes de mitad de año a mitad de año:
#   D_INEC(x+, t) = P(>= x, 30-jun t) - P(>= x+1, 30-jun t+1)
# Desde los 65 años la migración es pequeña, así que la diferencia son
# esencialmente las muertes supuestas. Se compara con las defunciones
# registradas de la misma población (serie EDG 1.1.2D, t+1):
#   D_REG(x+, t) ~ promedio de los años calendario t y t+1 de las muertes
#                  a edad >= x+1 más la mitad de las de edad x.
# Un factor c = D_INEC / D_REG calibrado en 2015-2019 absorbe el subregistro
# y la aproximación; luego se mira si c cambia después de la pandemia.
#
# Además: tasas de mortalidad por edad registradas y esperanza de vida de
# registro (tabla de vida abreviada), para ver si la mortalidad volvió a su
# nivel previo a la pandemia. Años COVID (2020-2021) excluidos de todo ajuste.
#
# Ejecutar desde la raíz del repositorio:
#   Rscript validacion/estadisticas-vitales/04_mortalidad.R
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readxl)
  library(ggplot2)
  library(scales)
})
source("validacion/estadisticas-vitales/funciones_escenario.R")

dir_base    <- "validacion/estadisticas-vitales"
dir_res     <- file.path(dir_base, "resultados")
anios_calib <- 2015:2019
edades_x    <- c(65, 80)
stopifnot(!any(anios_calib %in% anios_covid))

# ------------------------------------------------------------------------------
# 1. Defunciones registradas por edad simple (0 = total - suma de 1 y más)
# ------------------------------------------------------------------------------
archivo <- file.path(dir_base, "insumos", "edg.xlsx")
d <- read_excel(archivo, "1.1.2D", col_names = FALSE, col_types = "text", .name_repair = "minimal")
cab <- as.character(unlist(d[3, ]))
cab[1:2] <- c("anio", "total_1mas")
d <- d[-(1:3), !is.na(cab)]
names(d) <- cab[!is.na(cab)]
def_1mas <- d %>%
  mutate(anio = suppressWarnings(as.integer(substr(anio, 1, 4)))) %>%
  filter(!is.na(anio)) %>%
  select(-total_1mas) %>%
  pivot_longer(-anio, names_to = "edad_txt", values_to = "d") %>%
  mutate(d = coalesce(suppressWarnings(as.numeric(d)), 0),
         edad = suppressWarnings(as.integer(edad_txt))) %>%
  group_by(anio) %>%
  mutate(d = d * sum(d) / sum(d[!is.na(edad)])) %>%   # reparto de "sin información"
  filter(!is.na(edad)) %>%
  ungroup() %>%
  select(anio, edad, d)

tot <- read_excel(archivo, "1.1.1 ", col_names = FALSE, col_types = "text", .name_repair = "minimal")
tot <- tibble(anio = suppressWarnings(as.integer(substr(tot[[1]], 1, 4))),
              total = suppressWarnings(as.numeric(tot[[2]]))) %>%
  filter(!is.na(anio), !is.na(total))

defun <- bind_rows(
  def_1mas,
  def_1mas %>% group_by(anio) %>% summarise(s = sum(d), .groups = "drop") %>%
    inner_join(tot, by = "anio") %>% transmute(anio, edad = 0L, d = total - s)
) %>% arrange(anio, edad)
stopifnot(all(defun$d[defun$edad == 0] > 0))

# ------------------------------------------------------------------------------
# 2. Población INEC por edad simple (nacional)
# ------------------------------------------------------------------------------
pob <- leer_pob_inec(desde = 2010)$pob %>%
  filter(nivel == "nacional") %>%
  select(anio, edad, pob = pob_inec)
edad_max <- max(pob$edad)   # grupo abierto

# ------------------------------------------------------------------------------
# 3. Muertes supuestas por el INEC (cohortes) vs. registradas, 65+ y 80+
# ------------------------------------------------------------------------------
cohortes <- function(x) {
  p_t  <- pob %>% filter(edad >= x)     %>% group_by(anio) %>% summarise(p0 = sum(pob))
  p_t1 <- pob %>% filter(edad >= x + 1) %>% group_by(anio) %>% summarise(p1 = sum(pob)) %>%
    mutate(anio = anio - 1L)
  d_cal <- defun %>% group_by(anio) %>%
    summarise(dx = sum(d[edad >= x + 1]) + 0.5 * sum(d[edad == x]), .groups = "drop")
  inner_join(p_t, p_t1, by = "anio") %>%
    mutate(d_inec = p0 - p1) %>%
    inner_join(d_cal, by = "anio") %>%
    inner_join(d_cal %>% transmute(anio = anio - 1L, dx_sig = dx), by = "anio") %>%
    transmute(edad_desde = x, anio, periodo = paste0(anio, "-", anio + 1),
              d_inec, d_reg = (dx + dx_sig) / 2,
              covid = anio %in% anios_covid | (anio + 1) %in% anios_covid)
}

comp <- bind_rows(lapply(edades_x, cohortes)) %>%
  group_by(edad_desde) %>%
  mutate(c = sum(d_inec[anio %in% anios_calib]) / sum(d_reg[anio %in% anios_calib]),
         d_reg_aj = d_reg * c,                      # registradas en escala INEC
         dif_pct  = (d_reg_aj - d_inec) / d_inec * 100) %>%
  ungroup()

# Muertes que supone el INEC hacia adelante (para ver la tendencia supuesta)
fut <- bind_rows(lapply(edades_x, function(x) {
  p_t  <- leer_pob_inec(desde = 2022)$pob %>% filter(nivel == "nacional", edad >= x) %>%
    group_by(anio) %>% summarise(p0 = sum(pob_inec))
  p_t1 <- leer_pob_inec(desde = 2022)$pob %>% filter(nivel == "nacional", edad >= x + 1) %>%
    group_by(anio) %>% summarise(p1 = sum(pob_inec)) %>% mutate(anio = anio - 1L)
  inner_join(p_t, p_t1, by = "anio") %>%
    transmute(edad_desde = x, anio, d_inec = p0 - p1, tasa_inec = d_inec / p0 * 1000)
}))

# ------------------------------------------------------------------------------
# 4. Tasas por edad y esperanza de vida de registro
# ------------------------------------------------------------------------------
grupos <- c(0, 1, seq(5, 85, 5))
m <- inner_join(defun, pob, by = c("anio", "edad")) %>%
  mutate(g = grupos[findInterval(edad, grupos)]) %>%
  group_by(anio, g) %>% summarise(d = sum(d), p = sum(pob), .groups = "drop") %>%
  mutate(m = d / p)

tabla_vida <- function(mx, edad, n) {
  ax <- ifelse(edad == 0, 0.1, n / 2)
  qx <- ifelse(is.na(n), 1, n * mx / (1 + (n - ax) * mx))
  lx <- cumprod(c(1, 1 - head(qx, -1)))
  dx <- lx * qx
  Lx <- ifelse(is.na(n), lx / mx, n * lx - (n - ax) * dx)
  sum(Lx)
}
e0 <- m %>% arrange(anio, g) %>% group_by(anio) %>%
  summarise(e0_registro = tabla_vida(m, g, c(diff(g), NA)), .groups = "drop")

tasas_comp <- m %>%
  mutate(grupo = cut(g, c(-1, 0, 14, 39, 64, 79, Inf),
                     labels = c("0", "1-14", "15-39", "40-64", "65-79", "80+"))) %>%
  group_by(anio, grupo) %>% summarise(tasa = sum(d) / sum(p) * 1000, .groups = "drop") %>%
  filter(anio %in% c(anios_calib, 2022:2024)) %>%
  mutate(periodo = case_when(anio %in% anios_calib ~ "2015-2019",
                             anio == 2022 ~ "2022", TRUE ~ "2023-2024")) %>%
  group_by(periodo, grupo) %>% summarise(tasa = mean(tasa), .groups = "drop") %>%
  pivot_wider(names_from = periodo, values_from = tasa) %>%
  mutate(cambio_pct_2023_24 = (`2023-2024` / `2015-2019` - 1) * 100)

# ------------------------------------------------------------------------------
# 5. Resultados
# ------------------------------------------------------------------------------
opts <- options(width = 140)
cat("\n=== MUERTES SUPUESTAS POR EL INEC (cohortes) vs. REGISTRADAS ===\n")
cat("d_reg_aj = registradas x c (c calibrado 2015-2019); dif_pct = (d_reg_aj - d_inec) / d_inec\n")
for (x in edades_x) {
  cat(sprintf("\n-- %d años y más (c = %.3f) --\n", x, unique(comp$c[comp$edad_desde == x])))
  comp %>% filter(edad_desde == x, !covid) %>%
    transmute(periodo, d_inec = round(d_inec), d_reg = round(d_reg), d_reg_aj = round(d_reg_aj),
              dif_pct = round(dif_pct, 1)) %>% print(n = Inf)
}

cat("\n=== TASA DE MORTALIDAD QUE SUPONE EL INEC (por 1.000, cohortes) ===\n")
fut %>% filter(anio %in% c(2022:2026, 2030, 2035, 2040, 2049)) %>%
  select(edad_desde, anio, tasa_inec) %>%
  pivot_wider(names_from = edad_desde, values_from = tasa_inec, names_prefix = "edad_") %>%
  mutate(across(-anio, ~ round(.x, 1))) %>% print(n = Inf)

cat("\n=== TASAS DE MORTALIDAD REGISTRADAS (por 1.000) ===\n")
print(tasas_comp %>% mutate(across(-grupo, ~ round(.x, 2))))

cat("\n=== ESPERANZA DE VIDA AL NACER, DE REGISTRO (sin corregir subregistro) ===\n")
print(e0 %>% filter(!anio %in% anios_covid, anio >= 2013) %>% mutate(e0_registro = round(e0_registro, 1)), n = Inf)
options(opts)

write.csv(comp,       file.path(dir_res, "mortalidad_cohortes.csv"),     row.names = FALSE)
write.csv(fut,        file.path(dir_res, "mortalidad_inec_futuro.csv"),  row.names = FALSE)
write.csv(m,          file.path(dir_res, "mortalidad_tasas_grupos.csv"), row.names = FALSE)
write.csv(tasas_comp, file.path(dir_res, "mortalidad_tasas_comparadas.csv"), row.names = FALSE)
write.csv(e0,         file.path(dir_res, "mortalidad_e0_registro.csv"),  row.names = FALSE)

# ------------------------------------------------------------------------------
# 6. Gráfico
# ------------------------------------------------------------------------------
g <- comp %>%
  mutate(grupo = paste0(edad_desde, " años y más")) %>%
  select(grupo, anio, covid, `Supuestas por el INEC` = d_inec, `Registradas (escala INEC)` = d_reg_aj) %>%
  pivot_longer(c(`Supuestas por el INEC`, `Registradas (escala INEC)`), names_to = "serie", values_to = "muertes") %>%
  ggplot(aes(anio + 0.5, muertes, color = serie)) +
  annotate("rect", xmin = min(anios_covid) - 1, xmax = max(anios_covid) + 1,
           ymin = -Inf, ymax = Inf, alpha = .15, fill = "orange") +
  geom_line(linewidth = 1) + geom_point(size = 1.6) +
  facet_wrap(~ grupo, scales = "free_y") +
  scale_y_continuous(labels = label_comma(big.mark = ".", decimal.mark = ",")) +
  scale_color_manual(values = c("#d62728", "#1f77b4")) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom") +
  labs(title = "Muertes de 65+ y 80+: supuestas por la proyección INEC vs. registradas",
       subtitle = "Periodos de mitad de año a mitad de año; naranja: periodos que tocan 2020-2021 (COVID)",
       x = "Año (mitad del periodo)", y = "Defunciones", color = NULL)
ggsave(file.path(dir_res, "mortalidad_cohortes.png"), g, width = 10, height = 5.5, dpi = 150, bg = "white")

cat("\nResultados guardados en", dir_res, "\n")
