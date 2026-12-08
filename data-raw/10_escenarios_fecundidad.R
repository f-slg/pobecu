# -----------------------------------------------------------------------------
# pobecu · Paso 10: escenarios ajustados por fecundidad registrada
#
# Genera R/sysdata.rda con los factores que usa `poblacion(escenario = ...)`:
#   .esc_simple     factor por escenario, nivel, código, año y edad simple
#   .esc_quinquenal factor por grupo quinquenal (promedio ponderado por la
#                   población INEC de cada edad simple)
#   .esc_supuestos  TGF observada, implícita en el INEC y de cada variante
#
# Los factores se calculan en validacion/estadisticas-vitales/ (scripts 01 y
# 03), que descargan las estadísticas vitales del INEC. Este paso los ejecuta
# y compacta. Solo se guardan las cohortes corregidas (factor distinto de 1).
#
# Uso: Rscript data-raw/10_escenarios_fecundidad.R
# -----------------------------------------------------------------------------
dir_val <- "validacion/estadisticas-vitales"
for (s in c("01_registros_vs_proyeccion.R", "03_fecundidad.R")) {
  message("Ejecutando ", s)
  status <- system2("Rscript", file.path(dir_val, s), stdout = FALSE)
  if (status != 0) stop("Falló ", s)
}
x <- readRDS(file.path(dir_val, "resultados", "fecundidad_factores.rds"))
f <- x$factores

# --- Edad simple ----------------------------------------------------------------
esc_simple <- f[abs(f$factor - 1) > 1e-12,
                c("escenario", "nivel", "codigo", "anio", "edad", "factor")]

# --- Grupos quinquenales ----------------------------------------------------------
f$edad_inicio <- 5L * (f$edad %/% 5L)
clave <- interaction(f$escenario, f$nivel, f$codigo, f$anio, f$edad_inicio, drop = TRUE)
num <- tapply(f$pob_inec * f$factor, clave, sum)
den <- tapply(f$pob_inec, clave, sum)
primera <- f[!duplicated(clave), c("escenario", "nivel", "codigo", "anio", "edad_inicio")]
primera$factor <- as.numeric(num[as.character(clave[!duplicated(clave)])] /
                               den[as.character(clave[!duplicated(clave)])])
# Un grupo incompleto (cohortes de 1-4 años no corregidas) también se pondera:
# las edades sin corrección tienen factor 1 y no están en `f`, así que se suman
inec <- readRDS("data-raw/build/inec_edad_simple.rds")$datos
inec <- inec[inec$nivel %in% c("nacional", "provincia", "canton") & inec$anio >= 2023 &
               inec$edad < 30, ]
tiene_total <- tapply(inec$area == "total", paste(inec$nivel, inec$codigo, inec$anio), any)
usar <- ifelse(tiene_total[paste(inec$nivel, inec$codigo, inec$anio)],
               inec$area == "total", inec$area %in% c("urbana", "rural"))
inec <- inec[usar, ]
inec$edad_inicio <- 5L * (inec$edad %/% 5L)
pob_grupo <- aggregate(poblacion ~ nivel + codigo + anio + edad_inicio, inec, sum)
primera$pob_grupo <- pob_grupo$poblacion[match(
  paste(primera$nivel, primera$codigo, primera$anio, primera$edad_inicio),
  paste(pob_grupo$nivel, pob_grupo$codigo, pob_grupo$anio, pob_grupo$edad_inicio))]
stopifnot(!anyNA(primera$pob_grupo))
den_parcial <- as.numeric(den[as.character(clave[!duplicated(clave)])])
primera$factor <- (primera$factor * den_parcial + (primera$pob_grupo - den_parcial)) /
  primera$pob_grupo
esc_quinquenal <- primera[abs(primera$factor - 1) > 1e-12,
                          c("escenario", "nivel", "codigo", "anio", "edad_inicio", "factor")]

# --- Supuestos -------------------------------------------------------------------
s <- x$supuestos
anios_tab <- c(2025, 2030, 2035, 2040, 2050)
tgf_de <- function(v) {
  if (v == "inec") return(s$tgf_inec$tgf[match(anios_tab, s$tgf_inec$anio)])
  obs <- s$tgf_observada$tgf[s$tgf_observada$anio == 2025]
  t <- s$tgf_variantes[s$tgf_variantes$variante == v, ]
  c(obs, t$tgf[match(anios_tab[-1], t$anio)])
}
esc_supuestos <- data.frame(
  escenario = c("oficial", "fecundidad_constante", "fecundidad_central", "fecundidad_baja"),
  tgf_piso  = c(NA, s$tgf_observada$tgf[s$tgf_observada$anio == 2025],
                s$parametros$tgf_piso[["central"]], s$parametros$tgf_piso[["baja"]]),
  do.call(rbind, lapply(c("inec", "constante", "central", "baja"), function(v) {
    stats::setNames(as.data.frame(t(round(tgf_de(v), 2))), paste0("tgf_", anios_tab))
  })),
  stringsAsFactors = FALSE
)
attr(esc_supuestos, "parametros") <- s$parametros

# --- Guardar -------------------------------------------------------------------
for (v in c("escenario", "nivel", "codigo")) {
  esc_simple[[v]] <- as.character(esc_simple[[v]])
  esc_quinquenal[[v]] <- as.character(esc_quinquenal[[v]])
}
esc_simple$anio <- as.integer(esc_simple$anio)
esc_simple$edad <- as.integer(esc_simple$edad)
esc_quinquenal$anio <- as.integer(esc_quinquenal$anio)
rownames(esc_simple) <- rownames(esc_quinquenal) <- NULL
.esc_simple <- esc_simple
.esc_quinquenal <- esc_quinquenal
.esc_supuestos <- esc_supuestos
save(.esc_simple, .esc_quinquenal, .esc_supuestos, file = "R/sysdata.rda",
     compress = "xz")
message("R/sysdata.rda: ", nrow(.esc_simple), " factores por edad simple, ",
        nrow(.esc_quinquenal), " por grupo quinquenal; ",
        format(file.size("R/sysdata.rda"), big.mark = " "), " bytes")
print(.esc_supuestos)
