# -----------------------------------------------------------------------------
# pobecu · Paso 11: escenario de mortalidad registrada
#
# Añade a R/sysdata.rda los objetos que usa `poblacion(mortalidad = ...)`:
#   .mort_factores factor de supervivencia por tipo de tabla ("simple",
#                  "quinquenal" hasta 100+, "quinquenal85" para parroquias),
#                  año, sexo y edad de inicio; solo los distintos de 1
#   .mort_supuesto supuesto del escenario (lo devuelve pob_mortalidad())
#
# Los factores se calculan en validacion/estadisticas-vitales/ (04 mide el
# desvío con las defunciones registradas; 14 calcula los factores). 04 usa
# los tabulados que descarga 01.
#
# Uso: Rscript data-raw/11_escenario_mortalidad.R
# -----------------------------------------------------------------------------
dir_val <- "validacion/estadisticas-vitales"
for (s in c("04_mortalidad.R", "14_mortalidad_escenario.R")) {
  message("Ejecutando ", s)
  if (system2("Rscript", file.path(dir_val, s), stdout = FALSE) != 0) stop("Falló ", s)
}
f <- read.csv(file.path(dir_val, "resultados", "mortalidad_factores.csv"))
f$tipo <- as.character(f$tipo)
f$sexo <- as.character(f$sexo)
f$anio <- as.integer(f$anio)
f$edad_inicio <- as.integer(f$edad_inicio)
stopifnot(setequal(unique(f$tipo), c("simple", "quinquenal", "quinquenal85")),
          all(f$factor > 1), !anyDuplicated(f[c("tipo", "anio", "sexo", "edad_inicio")]))
rownames(f) <- NULL
s <- read.csv(file.path(dir_val, "resultados", "mortalidad_escenario_supuesto.csv"))

interno <- new.env()
if (file.exists("R/sysdata.rda")) load("R/sysdata.rda", envir = interno)
assign(".mort_factores", f, envir = interno)
assign(".mort_supuesto", s, envir = interno)
save(list = ls(interno, all.names = TRUE), envir = interno, file = "R/sysdata.rda",
     compress = "xz")
message("R/sysdata.rda: ", nrow(f), " factores de mortalidad; ",
        format(file.size("R/sysdata.rda"), big.mark = " "), " bytes")
print(s)
