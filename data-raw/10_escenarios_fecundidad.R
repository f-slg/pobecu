# -----------------------------------------------------------------------------
# pobecu · Paso 10: escenarios ajustados por fecundidad registrada
#
# Genera R/sysdata.rda con los factores que usa `poblacion(escenario = ...)`:
#   .esc_simple     factor por escenario, nivel, código, año, sexo y edad;
#                   el nacional en 2023–2035 se distingue también por área
#   .esc_quinquenal factor ponderado por la población de cada edad simple
#                   dentro de cada sexo y área; total cantonal para parroquias
#   .esc_supuestos  TGF observada, implícita en el INEC y de cada variante
#                   (deterministas y bayesianas; tgf_piso NA en las bayesianas);
#                   atributo "control" con totales de la validación (pruebas)
#
# Los factores se calculan en validacion/estadisticas-vitales/ (scripts 01 y
# 03), que descargan las estadísticas vitales del INEC. Ese cálculo da un
# factor por unidad, año y edad, igual para ambos sexos. Aquí:
#   - provincias y cantones conservan ese factor para cada edad simple;
#   - el nacional por sexo y área de 2023-2035 es la suma de las provincias;
#     desde 2036 se conserva el factor común;
#   - los factores quinquenales se calculan por sexo y área, y se ponderan
#     sobre ambas áreas del cantón para aplicarlos a sus parroquias.
# Solo se guardan los factores distintos de 1.
#
# Uso: Rscript data-raw/10_escenarios_fecundidad.R
# Añadir --usar-resultados para usar los resultados existentes de 01 y 03.
# -----------------------------------------------------------------------------
dir_val <- "validacion/estadisticas-vitales"
if (!"--usar-resultados" %in% commandArgs(trailingOnly = TRUE)) {
  for (s in c("01_registros_vs_proyeccion.R", "03_fecundidad.R")) {
    message("Ejecutando ", s)
    if (system2("Rscript", file.path(dir_val, s), stdout = FALSE) != 0) stop("Falló ", s)
  }
}
x <- readRDS(file.path(dir_val, "resultados", "fecundidad_factores.rds"))
f <- as.data.frame(x$factores[, c("escenario", "nivel", "codigo", "anio", "edad", "factor")])
f$codigo <- as.character(f$codigo)

# --- Población INEC por sexo, área y edad simple -------------------------------
# En 2010–2035 el insumo contiene urbana y rural; los demás años traen el total.
inec <- readRDS("data-raw/build/inec_edad_simple.rds")$datos
pob <- inec[inec$anio >= 2023 & inec$edad < 30, ]
stopifnot(!anyDuplicated(pob[c("nivel", "codigo", "anio", "sexo", "area", "edad")]))
pob$codigo <- as.character(pob$codigo)
pob$sexo <- as.character(pob$sexo)
pob$area <- as.character(pob$area)

# --- Factores por sexo, área y edad simple -------------------------------------
fs <- merge(f, pob, by = c("nivel", "codigo", "anio", "edad"))
stopifnot(nrow(fs) == sum(ifelse(f$anio <= 2035, 4L, 2L)))
fs$ajustada <- fs$factor * fs$poblacion
total_previo <- aggregate(ajustada ~ escenario + anio + edad,
                          fs[fs$nivel == "nacional", ], sum)

prov <- fs[fs$nivel == "provincia", ]
suma <- aggregate(cbind(ajustada, poblacion) ~ escenario + anio + edad + sexo + area,
                  prov, sum)
nac <- which(fs$nivel == "nacional" & fs$anio <= max(prov$anio))
clave_nacional <- c("escenario", "anio", "edad", "sexo", "area")
i <- match(do.call(paste, fs[nac, clave_nacional]),
           do.call(paste, suma[clave_nacional]))
stopifnot(!anyNA(i))
message("Diferencia máxima entre la suma provincial y el nacional del INEC ",
        "(personas, por sexo, área y edad): ", max(abs(suma$poblacion[i] - fs$poblacion[nac])))
fs$factor[nac] <- suma$ajustada[i] / fs$poblacion[nac]
fs$ajustada <- fs$factor * fs$poblacion

# El total nacional por año y edad no cambia
total_nuevo <- aggregate(ajustada ~ escenario + anio + edad, fs[fs$nivel == "nacional", ], sum)
j <- match(paste(total_previo$escenario, total_previo$anio, total_previo$edad),
           paste(total_nuevo$escenario, total_nuevo$anio, total_nuevo$edad))
stopifnot(max(abs(total_nuevo$ajustada[j] - total_previo$ajustada)) < 1e-6)

# --- Grupos quinquenales por sexo y área ----------------------------------------
# Las edades del grupo sin factor (cohortes no corregidas) cuentan con factor 1.
fs$edad_inicio <- 5L * (fs$edad %/% 5L)
pob$edad_inicio <- 5L * (pob$edad %/% 5L)
num <- aggregate(cbind(ajustada, poblacion) ~ escenario + nivel + codigo + anio +
                   sexo + area + edad_inicio, fs, sum)
den <- aggregate(poblacion ~ nivel + codigo + anio + sexo + area + edad_inicio, pob, sum)
names(den)[names(den) == "poblacion"] <- "pob_grupo"
q <- merge(num, den, by = c("nivel", "codigo", "anio", "sexo", "area", "edad_inicio"))
stopifnot(nrow(q) == nrow(num), all(q$pob_grupo >= q$poblacion))
q$ajustada <- q$ajustada + (q$pob_grupo - q$poblacion)

# Las parroquias usan un factor común que reproduce el total ajustado de su
# cantón al sumar ambas áreas, por sexo y grupo quinquenal.
cant <- aggregate(cbind(ajustada, pob_grupo) ~ escenario + nivel + codigo +
                    anio + sexo + edad_inicio, q[q$nivel == "canton", ], sum)
cant$area <- "total"
q <- rbind(q[names(cant)], cant)
q <- q[q$pob_grupo > 0, ]
q$factor <- q$ajustada / q$pob_grupo

# --- Totales de control (para las pruebas del paquete) ----------------------------
variantes <- sub("^fecundidad_", "", unique(f$escenario))
control <- do.call(rbind, lapply(variantes, function(v) {
  leer <- function(n) {
    read.csv(file.path(dir_val, "resultados", sprintf("fecundidad_%s_%s.csv", v, n)),
             colClasses = c(codigo = "character"))
  }
  n <- leer("nacional")
  n <- n[n$anio %in% c(2025, 2030, 2035, 2040, 2050), ]
  p <- leer("provincias")
  p <- p[p$anio %in% c(2030, 2035), ]
  data.frame(escenario = paste0("fecundidad_", v),
             nivel = c(rep("nacional", nrow(n)), rep("provincia", nrow(p))),
             codigo = c(n$codigo, p$codigo), anio = c(n$anio, p$anio),
             poblacion = c(n$pob_ajustada, p$pob_ajustada), stringsAsFactors = FALSE)
}))

# --- Supuestos -------------------------------------------------------------------
s <- x$supuestos
anios_tab <- c(2025, 2030, 2035, 2040, 2050)
tgf_de <- function(v) {
  if (v == "inec") return(s$tgf_inec$tgf[match(anios_tab, s$tgf_inec$anio)])
  obs <- s$tgf_observada$tgf[s$tgf_observada$anio == 2025]
  t <- s$tgf_variantes[s$tgf_variantes$variante == v, ]
  c(obs, t$tgf[match(anios_tab[-1], t$anio)])
}
piso <- c(constante = s$tgf_observada$tgf[s$tgf_observada$anio == 2025],
          central = s$parametros$tgf_piso[["central"]], baja = s$parametros$tgf_piso[["baja"]])
esc_supuestos <- data.frame(
  escenario = c("oficial", paste0("fecundidad_", variantes)),
  tgf_piso  = c(NA, unname(piso[variantes])),
  do.call(rbind, lapply(c("inec", variantes), function(v) {
    stats::setNames(as.data.frame(t(round(tgf_de(v), 2))), paste0("tgf_", anios_tab))
  })),
  stringsAsFactors = FALSE
)
attr(esc_supuestos, "parametros") <- s$parametros
attr(esc_supuestos, "control") <- control

# --- Guardar -------------------------------------------------------------------
ordenar <- function(d, edad) {
  clave <- c("escenario", "nivel", "codigo", "anio", "sexo", "area", edad)
  d <- d[abs(d$factor - 1) > 1e-12, c(clave, "factor")]
  for (v in c("escenario", "nivel", "codigo", "sexo", "area")) d[[v]] <- as.character(d[[v]])
  d$anio <- as.integer(d$anio)
  d[[edad]] <- as.integer(d[[edad]])
  stopifnot(!anyNA(d$factor), !anyDuplicated(d[clave]))
  d <- d[do.call(order, unname(as.list(d[clave]))), ]
  rownames(d) <- NULL
  d
}
simple <- fs[fs$nivel == "nacional" | fs$area == "urbana", ]
simple$area[simple$nivel != "nacional"] <- "total"  # mismo factor en ambas áreas
.esc_simple <- ordenar(simple, "edad")
.esc_quinquenal <- ordenar(q, "edad_inicio")
.esc_supuestos <- esc_supuestos
# Conserva los demás objetos de R/sysdata.rda (mortalidad: data-raw/11)
interno <- new.env()
if (file.exists("R/sysdata.rda")) load("R/sysdata.rda", envir = interno)
assign(".esc_simple", .esc_simple, envir = interno)
assign(".esc_quinquenal", .esc_quinquenal, envir = interno)
assign(".esc_supuestos", .esc_supuestos, envir = interno)
save(list = ls(interno, all.names = TRUE), envir = interno, file = "R/sysdata.rda",
     compress = "xz")
message("R/sysdata.rda: ", nrow(.esc_simple), " factores por edad simple, ",
        nrow(.esc_quinquenal), " por grupo quinquenal; ",
        format(file.size("R/sysdata.rda"), big.mark = " "), " bytes")
print(.esc_supuestos)
