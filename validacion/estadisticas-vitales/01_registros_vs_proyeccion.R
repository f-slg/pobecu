# ==============================================================================
# Paso 1. Registros vitales observados vs. proyección INEC (Revisión 2024)
# ==============================================================================
# Pregunta: ¿los nacimientos y defunciones registrados después del Censo 2022
# se parecen a los que supone la proyección oficial del INEC?
#
# Fuentes (INEC, descarga automática):
#   - ENV: Estadísticas de Nacidos Vivos, tabulados de series históricas 2025.
#   - EDG: Estadísticas de Defunciones Generales, tabulados y series 2024.
#   - Proyección INEC Revisión 2024 en edades simples (data-raw/build de pobecu).
#
# El INEC no publica por año los nacimientos que supone su proyección. Se
# aproximan con la población de 0 años:
#   P0 al 30 de junio del año t ~ nacidos entre jul(t-1) y jun(t) que sobreviven.
#   B_INEC(t) ~ [P0(t) + P0(t+1)] / 2 / k
# donde k (sobrevivencia y ajuste por subregistro implícitos) se calibra con
# 2015-2019, años con registro casi completo y anteriores a la pandemia.
#
# Ejecutar desde la raíz del repositorio:
#   Rscript validacion/estadisticas-vitales/01_registros_vs_proyeccion.R
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readxl)
  library(ggplot2)
  library(scales)
})

dir_base   <- "validacion/estadisticas-vitales"
dir_ins    <- file.path(dir_base, "insumos")
dir_res    <- file.path(dir_base, "resultados")
dir.create(dir_ins, showWarnings = FALSE, recursive = TRUE)
dir.create(dir_res, showWarnings = FALSE, recursive = TRUE)

anios_calib <- 2015:2019
# Años COVID: mortalidad y natalidad atípicas. No entran en ningún ajuste ni
# en las tablas; en los CSV quedan marcados con covid = TRUE.
anios_covid <- 2020:2021
stopifnot(!any(anios_calib %in% anios_covid))

# ------------------------------------------------------------------------------
# 1. Descarga de insumos
# ------------------------------------------------------------------------------
url_base <- "https://www.ecuadorencifras.gob.ec/documentos/web-inec/Poblacion_y_Demografia"
insumos <- c(
  env = paste0(url_base, "/Nacimientos_Defunciones/2025/Tabulados_series_historicas_ENV_EDF_2025.xlsx"),
  edg = paste0(url_base, "/Defunciones_Generales/2024/Tabulados_y_series_EDG_2024_VF.xlsx")
)
archivos <- file.path(dir_ins, paste0(names(insumos), ".xlsx"))
names(archivos) <- names(insumos)
for (n in names(insumos)) {
  if (!file.exists(archivos[[n]])) {
    download.file(insumos[[n]], archivos[[n]], mode = "wb", quiet = TRUE)
  }
}

# ------------------------------------------------------------------------------
# 2. Lectura de registros vitales
# ------------------------------------------------------------------------------
num <- function(x) suppressWarnings(as.numeric(x))
anio_de <- function(x) suppressWarnings(as.integer(substr(as.character(x), 1, 4)))

# 2.1 Nacidos vivos nacionales (serie 1.1.1): t, t+1 y t+n
env_nac <- read_excel(archivos[["env"]], "1.1.1", col_names = FALSE, .name_repair = "minimal")
names(env_nac) <- paste0("c", seq_along(env_nac))
env_nac <- env_nac %>%
  mutate(anio = anio_de(c1)) %>%
  filter(!is.na(anio), anio >= 1990, anio <= 2100) %>%
  transmute(
    anio,
    estado     = case_when(grepl("p\\*\\*", c1) ~ "provisional",
                           grepl("sd\\*", c1)  ~ "semidefinitivo",
                           TRUE                ~ "definitivo"),
    nac_t      = num(c5),
    nac_t1     = num(c8),
    nac_tn     = num(c11)
  ) %>%
  # mejor cifra disponible por año (t+n: final; si no, la más completa)
  mutate(nacimientos = pmax(nac_t, nac_t1, nac_tn, na.rm = TRUE))

# 2.2 Defunciones nacionales (serie 1.1.1 EDG): t+1
edg_nac <- read_excel(archivos[["edg"]], "1.1.1 ", col_names = FALSE, .name_repair = "minimal")
names(edg_nac) <- paste0("c", seq_along(edg_nac))
edg_nac <- edg_nac %>%
  mutate(anio = anio_de(c1)) %>%
  filter(!is.na(anio), anio >= 1990, anio <= 2100) %>%
  transmute(anio,
            estado_def  = ifelse(grepl("p\\*\\*", c1), "provisional", "definitivo"),
            defunciones = num(c2))

# 2.3 Nacidos vivos por provincia de residencia de la madre (serie 1.3.2, t+1)
env_prov <- read_excel(archivos[["env"]], "1.3.2", col_names = FALSE, col_types = "text",
                       .name_repair = "minimal")
cab <- as.character(unlist(env_prov[2, ]))
env_prov <- env_prov[-(1:2), ]
names(env_prov) <- c("provincia", anio_de(cab[-1]))
env_prov <- env_prov %>%
  filter(!is.na(provincia), !grepl("^(Total|Región|Zonas|Exterior|Fuente|[0-9]/|p\\*)", provincia)) %>%
  pivot_longer(-provincia, names_to = "anio", values_to = "nacimientos") %>%
  mutate(anio = as.integer(anio), nacimientos = num(nacimientos)) %>%
  filter(!is.na(nacimientos))

# ------------------------------------------------------------------------------
# 3. Proyección INEC: población total y de 0 años
# ------------------------------------------------------------------------------
# En la tabla de edades simples unos años traen "total" y otros solo
# "urbana" y "rural": se usa "total" si existe y, si no, la suma.
inec <- readRDS("data-raw/build/inec_edad_simple.rds")
pob <- inec$datos %>%
  filter(nivel %in% c("nacional", "provincia")) %>%
  group_by(nivel, codigo, anio) %>%
  filter(if (any(area == "total")) area == "total" else area %in% c("urbana", "rural")) %>%
  summarise(pob_total = sum(poblacion), pob_0 = sum(poblacion[edad == 0]), .groups = "drop") %>%
  arrange(nivel, codigo, anio) %>%
  group_by(nivel, codigo) %>%
  mutate(
    p0_medio  = (pob_0 + lead(pob_0)) / 2,     # aproxima nacidos del año calendario t
    delta_pob = lead(pob_total) - pob_total     # cambio 30-jun(t) a 30-jun(t+1)
  ) %>%
  ungroup()

nombres_prov <- inec$nombres %>% distinct(codigo = dpa_provin, provincia)
norm <- function(x) tolower(iconv(trimws(x), "UTF-8", "ASCII//TRANSLIT"))

# ------------------------------------------------------------------------------
# 4. Nacional: nacimientos observados vs. implícitos en la proyección
# ------------------------------------------------------------------------------
nac <- pob %>%
  filter(nivel == "nacional") %>%
  select(anio, pob_total, p0_medio, delta_pob) %>%
  inner_join(env_nac, by = "anio") %>%
  left_join(edg_nac, by = "anio")

k_nac <- with(filter(nac, anio %in% anios_calib), sum(p0_medio) / sum(nacimientos))

nac <- nac %>%
  mutate(
    nac_inec      = p0_medio / k_nac,
    dif_nac       = nacimientos - nac_inec,
    dif_nac_pct   = dif_nac / nac_inec * 100,
    crec_natural  = nacimientos - defunciones,
    # cambio anual de la proyección a año calendario (promedio de dos tramos)
    delta_cal     = (delta_pob + lag(delta_pob)) / 2,
    migracion_imp = delta_cal - crec_natural,  # saldo migratorio implícito
    covid         = anio %in% anios_covid
  )

# Efecto acumulado en la población al 30 de junio:
# se suman las diferencias de nacimientos desde enero de 2023
# (medio año del año en curso). No se descuenta mortalidad infantil (~1 %).
efecto <- nac %>%
  filter(anio >= 2023) %>%
  arrange(anio) %>%
  mutate(
    efecto_30jun = lag(cumsum(dif_nac), default = 0) + dif_nac / 2,
    efecto_pct   = efecto_30jun / pob_total * 100
  ) %>%
  select(anio, estado, pob_total, efecto_30jun, efecto_pct)

# ------------------------------------------------------------------------------
# 5. Provincias: nacimientos observados (t+1) vs. implícitos
# ------------------------------------------------------------------------------
prov <- pob %>%
  filter(nivel == "provincia") %>%
  left_join(nombres_prov, by = "codigo") %>%
  mutate(clave = norm(provincia)) %>%
  inner_join(env_prov %>% mutate(clave = norm(provincia)) %>% select(clave, anio, nacimientos),
             by = c("clave", "anio"))

stopifnot(n_distinct(prov$codigo) == 24)

k_prov <- prov %>%
  filter(anio %in% anios_calib) %>%
  group_by(codigo) %>%
  summarise(k = sum(p0_medio) / sum(nacimientos), .groups = "drop")

prov <- prov %>%
  left_join(k_prov, by = "codigo") %>%
  mutate(nac_inec = p0_medio / k,
         dif_pct  = (nacimientos - nac_inec) / nac_inec * 100,
         covid    = anio %in% anios_covid)

prov_resumen <- prov %>%
  filter(anio %in% 2023:2025) %>%
  select(codigo, provincia, anio, dif_pct) %>%
  pivot_wider(names_from = anio, values_from = dif_pct, names_prefix = "dif_") %>%
  arrange(dif_2024)

# ------------------------------------------------------------------------------
# 6. Resultados
# ------------------------------------------------------------------------------
opts <- options(width = 140)
cat(sprintf("\nFactor k nacional (P0 medio / nacimientos, %d-%d): %.4f\n",
            min(anios_calib), max(anios_calib), k_nac))

cat("\n=== NACIONAL: NACIMIENTOS REGISTRADOS vs. IMPLÍCITOS EN LA PROYECCIÓN ===\n")
nac %>%
  filter(anio >= 2010, !covid) %>%
  transmute(anio, estado, registrados = nacimientos, segun_inec = round(nac_inec),
            dif = round(dif_nac), dif_pct = round(dif_nac_pct, 1)) %>%
  print(n = Inf)

cat("\n=== NACIONAL: CRECIMIENTO NATURAL Y MIGRACIÓN IMPLÍCITA ===\n")
cat("migracion_imp = cambio anual de la proyección - (nacimientos - defunciones registrados)\n")
nac %>%
  filter(anio >= 2010, !is.na(defunciones), !covid) %>%
  transmute(anio, nacimientos, defunciones, crec_natural,
            cambio_proyeccion = round(delta_cal), migracion_imp = round(migracion_imp)) %>%
  print(n = Inf)

cat("\n=== EFECTO ACUMULADO DE LA DIFERENCIA DE NACIMIENTOS (30 de junio) ===\n")
print(efecto %>% mutate(across(c(efecto_30jun), round), efecto_pct = round(efecto_pct, 2)))

cat("\n=== PROVINCIAS: DIFERENCIA % NACIMIENTOS REGISTRADOS vs. PROYECCIÓN ===\n")
print(prov_resumen %>% mutate(across(starts_with("dif_"), ~ round(.x, 1))), n = Inf)
options(opts)

write.csv(nac,          file.path(dir_res, "nacional.csv"),               row.names = FALSE)
write.csv(efecto,       file.path(dir_res, "efecto_acumulado.csv"),       row.names = FALSE)
write.csv(prov,         file.path(dir_res, "provincias.csv"),             row.names = FALSE)
write.csv(prov_resumen, file.path(dir_res, "provincias_resumen.csv"),     row.names = FALSE)

# ------------------------------------------------------------------------------
# 7. Gráficos
# ------------------------------------------------------------------------------
g1 <- nac %>%
  filter(anio >= 2010, !covid) %>%
  select(anio, `Registrados (INEC, ENV)` = nacimientos, `Implícitos en la proyección INEC` = nac_inec) %>%
  pivot_longer(-anio, names_to = "fuente", values_to = "nacimientos") %>%
  ggplot(aes(anio, nacimientos, color = fuente)) +
  annotate("rect", xmin = min(anios_calib) - .5, xmax = max(anios_calib) + .5,
           ymin = -Inf, ymax = Inf, alpha = .08) +
  annotate("rect", xmin = min(anios_covid) - .5, xmax = max(anios_covid) + .5,
           ymin = -Inf, ymax = Inf, alpha = .15, fill = "orange") +
  geom_vline(xintercept = 2022, linetype = "dashed", color = "gray40") +
  geom_line(linewidth = 1) + geom_point(size = 1.8) +
  scale_y_continuous(labels = label_comma(big.mark = ".", decimal.mark = ",")) +
  scale_color_manual(values = c("#1f77b4", "#d62728")) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom") +
  labs(title = "Nacimientos registrados vs. implícitos en la proyección INEC",
       subtitle = "Gris: calibración; naranja: COVID (excluidos); línea: Censo 2022. 2025 provisional.",
       x = "Año", y = "Nacidos vivos", color = NULL)
ggsave(file.path(dir_res, "nacional_nacimientos.png"), g1, width = 9, height = 5.5, dpi = 150, bg = "white")

g2 <- prov %>%
  filter(anio == 2024) %>%
  mutate(provincia = reorder(provincia, dif_pct)) %>%
  ggplot(aes(dif_pct, provincia, fill = dif_pct < 0)) +
  geom_col(show.legend = FALSE) +
  geom_vline(xintercept = 0, color = "gray30") +
  scale_fill_manual(values = c("TRUE" = "#d62728", "FALSE" = "#2ca02c")) +
  scale_x_continuous(labels = function(x) paste0(x, "%")) +
  theme_minimal(base_size = 11) +
  labs(title = "Nacimientos 2024: registrados vs. proyección INEC, por provincia",
       subtitle = "Residencia habitual de la madre; registro t+1",
       x = "Diferencia (%)", y = NULL)
ggsave(file.path(dir_res, "provincias_2024.png"), g2, width = 8, height = 7, dpi = 150, bg = "white")

cat("\nResultados guardados en", dir_res, "\n")
