# ==============================================================================
# Paso 1b. Escenario "ajustado por nacimientos registrados"
# ==============================================================================
# Requiere haber ejecutado 01_registros_vs_proyeccion.R (usa sus CSV).
#
# Idea: la proyección INEC (Revisión 2024) supone más nacimientos de los que se
# registran desde 2023. Cada cohorte nacida desde 2023 se escala por
#   r(año) = nacimientos registrados / nacimientos implícitos en la proyección
# y conserva ese factor al envejecer (mortalidad y migración proporcionales a
# las del INEC). Las cohortes nacidas hasta 2022 no cambian.
#
# Supuestos del escenario:
#   - 2023-2025: r observado (2025 provisional).
#   - Desde 2026: r constante = promedio de `anios_r_futuro` (brecha constante).
#   - Solo se corrige la fecundidad; mortalidad y migración son las del INEC.
#   - Nacional 1950-2050 (ajuste 2023-2050); provincias y cantones 2023-2035.
#   - Provincias: r propio; se reescalan por edad para sumar el total nacional
#     ajustado. Cantones: heredan el factor de su provincia por edad.
#
# Ejecutar desde la raíz del repositorio:
#   Rscript validacion/estadisticas-vitales/02_escenario_nacimientos.R
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(scales)
})

dir_res <- "validacion/estadisticas-vitales/resultados"
anios_obs      <- 2023:2025
anios_r_futuro <- 2024:2025

# ------------------------------------------------------------------------------
# 1. Factores r por año de nacimiento
# ------------------------------------------------------------------------------
nac  <- read.csv(file.path(dir_res, "nacional.csv"))
prov <- read.csv(file.path(dir_res, "provincias.csv"), colClasses = c(codigo = "character"))

extender_r <- function(r_obs, anio_fin) {
  r_fut <- mean(r_obs$r[r_obs$anio %in% anios_r_futuro])
  bind_rows(
    r_obs,
    tibble(anio = setdiff((max(anios_obs) + 1):anio_fin, r_obs$anio), r = r_fut)
  )
}

r_nac <- nac %>%
  filter(anio %in% anios_obs) %>%
  transmute(anio, r = nacimientos / nac_inec) %>%
  extender_r(2050)

r_prov <- prov %>%
  filter(anio %in% anios_obs) %>%
  transmute(codigo, anio, r = nacimientos / nac_inec) %>%
  group_by(codigo) %>%
  group_modify(~ extender_r(.x, 2035)) %>%
  ungroup()

stopifnot(!any(c(anios_obs, anios_r_futuro) %in% 2020:2021))   # sin años COVID

# ------------------------------------------------------------------------------
# 2. Escenario (funciones compartidas)
# ------------------------------------------------------------------------------
source("validacion/estadisticas-vitales/funciones_escenario.R")
stopifnot(min(anios_obs) == anio_inicio_ajuste)

inec <- leer_pob_inec()
esc  <- construir_escenario(inec$pob, r_nac, r_prov)
esc_nac <- esc$nacional; esc_prov <- esc$provincia; esc_can <- esc$canton

# ------------------------------------------------------------------------------
# 3. Resultados
# ------------------------------------------------------------------------------
tot_nac  <- totales(esc_nac)
tot_prov <- totales(esc_prov) %>%
  left_join(distinct(inec$nombres, codigo = dpa_provin, provincia), by = "codigo")
tot_can  <- totales(esc_can) %>%
  left_join(distinct(inec$nombres, codigo = dpa_canton, provincia, canton), by = "codigo")

opts <- options(width = 140)
cat("\n=== FACTORES r (registrados / proyección INEC) ===\n")
cat(sprintf("Nacional: %s | desde 2026: %.3f\n",
            paste(sprintf("%d=%.3f", r_nac$anio[1:3], r_nac$r[1:3]), collapse = ", "),
            r_nac$r[r_nac$anio == 2026]))

cat("\n=== NACIONAL: POBLACIÓN TOTAL AL 30 DE JUNIO ===\n")
tot_nac %>% filter(anio %in% c(2023:2027, 2030, 2035, 2040, 2045, 2050)) %>%
  select(anio, pob_inec, pob_ajustada, diferencia, dif_pct) %>% print(n = Inf)

cat("\n=== NACIONAL 2035: MENORES DE 13 AÑOS ===\n")
esc_nac %>% filter(anio == 2035, edad <= 12) %>%
  summarise(inec = sum(pob_inec), ajustada = round(sum(pob_ajustada))) %>%
  mutate(dif_pct = round((ajustada / inec - 1) * 100, 1)) %>% print()

cat("\n=== PROVINCIAS 2035 ===\n")
tot_prov %>% filter(anio == 2035) %>% arrange(dif_pct) %>%
  select(codigo, provincia, pob_inec, pob_ajustada, diferencia, dif_pct) %>% print(n = Inf)
options(opts)

write.csv(tot_nac,  file.path(dir_res, "escenario_nacional.csv"),   row.names = FALSE)
write.csv(tot_prov, file.path(dir_res, "escenario_provincias.csv"), row.names = FALSE)
write.csv(tot_can,  file.path(dir_res, "escenario_cantones.csv"),   row.names = FALSE)
write.csv(
  bind_rows(esc_nac, esc_prov, esc_can) %>%
    select(nivel, codigo, anio, edad, pob_inec, pob_ajustada, factor = f),
  gzfile(file.path(dir_res, "escenario_edades_simples.csv.gz")), row.names = FALSE
)

# ------------------------------------------------------------------------------
# 4. Gráficos
# ------------------------------------------------------------------------------
g1 <- tot_nac %>%
  filter(anio >= 2015) %>%
  bind_rows(
    read.csv(file.path(dir_res, "nacional.csv")) %>%
      filter(anio >= 2015, anio < min(anios_obs)) %>%
      transmute(anio, pob_inec = pob_total, pob_ajustada = pob_total)
  ) %>%
  select(anio, `Proyección INEC` = pob_inec, `Ajustado por nacimientos registrados` = pob_ajustada) %>%
  pivot_longer(-anio, names_to = "serie", values_to = "pob") %>%
  ggplot(aes(anio, pob, color = serie, linetype = serie)) +
  geom_vline(xintercept = max(anios_obs), linetype = "dotted", color = "gray40") +
  geom_line(linewidth = 1) +
  scale_y_continuous(labels = label_comma(big.mark = ".", decimal.mark = ",")) +
  scale_color_manual(values = c("#d62728", "#1f77b4")) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom") +
  labs(title = "Ecuador: población total con y sin ajuste por nacimientos registrados",
       subtitle = sprintf("Cohortes desde 2023 escaladas por nacimientos registrados; desde 2026 brecha constante (r = %.3f)",
                          r_nac$r[r_nac$anio == 2026]),
       x = "Año", y = "Habitantes", color = NULL, linetype = NULL)
ggsave(file.path(dir_res, "escenario_nacional.png"), g1, width = 9, height = 5.5, dpi = 150, bg = "white")

g2 <- tot_prov %>%
  filter(anio == 2035) %>%
  mutate(provincia = reorder(provincia, dif_pct)) %>%
  ggplot(aes(dif_pct, provincia)) +
  geom_col(fill = "#d62728") +
  geom_vline(xintercept = 0, color = "gray30") +
  scale_x_continuous(labels = function(x) paste0(x, "%")) +
  theme_minimal(base_size = 11) +
  labs(title = "Población 2035: escenario ajustado vs. proyección INEC",
       subtitle = "Diferencia porcentual de la población total por provincia",
       x = "Diferencia (%)", y = NULL)
ggsave(file.path(dir_res, "escenario_provincias_2035.png"), g2, width = 8, height = 7, dpi = 150, bg = "white")

cat("\nResultados guardados en", dir_res, "\n")
