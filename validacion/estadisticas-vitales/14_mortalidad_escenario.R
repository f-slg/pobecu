# ==============================================================================
# Escenario de mortalidad registrada (65 años y más)
# ==============================================================================
# Requiere 04_mortalidad.R (resultados/mortalidad_cohortes.csv).
#
# 04 mide, siguiendo a las cohortes, que la proyección del INEC supone en
# 2022-2024 alrededor de un 8 % más de defunciones de 65 y más años que las
# registradas (después de calibrar el subregistro con 2015-2019). El escenario
# "registrada" corrige ese desvío:
#   1. Tasa de mortalidad que implica la proyección, por sexo, edad simple x
#      (65-99) y periodo t -> t+1 (30 de junio a 30 de junio), siguiendo a la
#      cohorte: m(x, t) = -log(P(x+1, t+1) / P(x, t)). Desde los 65 años la
#      migración es pequeña. Grupo abierto: P(100+, t+1) / (P(99, t) + P(100+, t)).
#   2. Desvío g(t): el medido en 2022-2024 (g0) en el periodo 2022-2023 y
#      desde ahí se reduce a la mitad cada 5 años, g(t) = g0 * 2^(-(t - 2022) / 5).
#      Solo hay dos años sin COVID-19 para medirlo; si el desvío es una cola
#      transitoria de la pandemia en la proyección, se irá cerrando.
#   3. Tasa del escenario: m*(x, t) = m(x, t) * (1 - g(t)). La supervivencia
#      del periodo cambia en exp(g(t) * m(x, t)); el factor de una cohorte es
#      el producto de esos cocientes desde 2022-2023 (solo en las edades de 65
#      y más).
#   4. Factores por edad simple (0-100+) y por grupo quinquenal (hasta 100+ y,
#      para las parroquias, hasta 85+), promediados con la población nacional
#      del INEC. El mismo factor se aplica en todos los niveles territoriales.
#
# Ejecutar desde la raíz del repositorio:
#   Rscript validacion/estadisticas-vitales/14_mortalidad_escenario.R
# ==============================================================================

suppressPackageStartupMessages(pkgload::load_all(".", quiet = TRUE))

dir_res <- "validacion/estadisticas-vitales/resultados"
anio_ini <- 2022L      # primer periodo corregido: 2022-2023
anio_fin <- 2050L
semivida <- 5
edad_min <- 65L

# 1. Desvío medido en 04 ----------------------------------------------------------
coh <- read.csv(file.path(dir_res, "mortalidad_cohortes.csv"))
med <- coh[coh$edad_desde == edad_min & !coh$covid & coh$anio >= 2022, ]
g0 <- -mean(med$dif_pct) / 100           # la proyección supone g0 más muertes
cat(sprintf("Desvío medido (65+, %s): %.2f %% más defunciones en la proyección\n",
            paste(med$periodo, collapse = ", "), 100 * g0))
stopifnot(g0 > 0, g0 < 0.3)
g <- function(t) g0 * 2^(-(t - anio_ini) / semivida)

# 2. Tasas que implica la proyección ------------------------------------------------
p <- poblacion("nacional", anio = anio_ini:anio_fin, sexo = TRUE, edad = "simple")
p$x <- as.integer(sub("\\+", "", as.character(p$edad)))
pob <- function(s, x, t) p$poblacion[p$sexo == s & p$x == x & p$anio == t]
tasas <- do.call(rbind, lapply(c("hombre", "mujer"), function(s) {
  do.call(rbind, lapply(anio_ini:(anio_fin - 1), function(t) {
    x <- edad_min:99
    sup <- vapply(x, function(a) {
      if (a < 99) pob(s, a + 1, t + 1) / pob(s, a, t)
      else pob(s, 100, t + 1) / (pob(s, 99, t) + pob(s, 100, t))
    }, numeric(1))
    data.frame(sexo = s, anio = t, x = x, m = -log(pmin(sup, 1)))
  }))
}))
cat("Tasa implícita en 2023-2024 (por mil), mujeres y hombres de 65, 80 y 95 años:\n")
print(reshape(tasas[tasas$anio == 2023 & tasas$x %in% c(65, 80, 95), ], idvar = "x",
              timevar = "sexo", direction = "wide", drop = "anio"), row.names = FALSE)

# 3. Factores por cohorte -----------------------------------------------------------
m_de <- function(s, x, t) {
  x <- pmin(x, 99L)
  tasas$m[match(paste(s, t, x), paste(tasas$sexo, tasas$anio, tasas$x))]
}
simple <- do.call(rbind, lapply(c("hombre", "mujer"), function(s) {
  do.call(rbind, lapply((anio_ini + 1):anio_fin, function(t) {
    x <- 0:100
    f <- vapply(x, function(a) {
      # periodos v -> v+1 que vivió la cohorte con 65 o más años
      v <- anio_ini:(t - 1)
      edad_v <- a - (t - v)
      if (a == 100) edad_v <- pmax(edad_v, edad_min)   # grupo abierto: aproximación
      usar <- edad_v >= edad_min
      if (!any(usar)) return(1)
      exp(sum(g(v[usar]) * m_de(s, edad_v[usar], v[usar])))
    }, numeric(1))
    data.frame(anio = t, sexo = s, edad = x, factor = f)
  }))
}))
stopifnot(!anyNA(simple$factor), all(simple$factor >= 1))

# Quinquenales: promedio ponderado con la población del INEC
pond <- merge(simple, p[, c("anio", "sexo", "x", "poblacion")],
              by.x = c("anio", "sexo", "edad"), by.y = c("anio", "sexo", "x"))
quinq <- function(tope) {
  pond$edad_inicio <- pmin(5L * (pond$edad %/% 5L), tope)
  a <- aggregate(cbind(fp = factor * poblacion, poblacion) ~ anio + sexo + edad_inicio,
                 data = pond, FUN = sum)
  data.frame(anio = a$anio, sexo = a$sexo, edad_inicio = a$edad_inicio, factor = a$fp / a$poblacion)
}
factores <- rbind(
  data.frame(tipo = "simple", simple[, c("anio", "sexo")], edad_inicio = simple$edad,
             factor = simple$factor),
  data.frame(tipo = "quinquenal", quinq(100L)),
  data.frame(tipo = "quinquenal85", quinq(85L)))
# Solo se guardan los factores distintos de 1 (las demás claves valen 1)
factores <- factores[factores$factor > 1 + 1e-9, ]
factores <- factores[order(factores$tipo, factores$anio, factores$sexo, factores$edad_inicio), ]

# 4. Efecto en la población nacional -------------------------------------------------
efecto <- do.call(rbind, lapply(c(2025L, 2030L, 2035L, 2040L, 2050L), function(t) {
  d <- pond[pond$anio == t, ]
  grupos <- list(`65+` = d$edad >= 65, `80+` = d$edad >= 80, total = rep(TRUE, nrow(d)))
  do.call(rbind, lapply(names(grupos), function(k) {
    i <- grupos[[k]]
    data.frame(anio = t, grupo = k, oficial = sum(d$poblacion[i]),
               registrada = sum(d$poblacion[i] * d$factor[i]))
  }))
}))
efecto$dif <- efecto$registrada - efecto$oficial
efecto$dif_pct <- 100 * efecto$dif / efecto$oficial
cat("\nPoblación nacional con la mortalidad registrada frente a la oficial:\n")
print(efecto, digits = 4, row.names = FALSE)

supuesto <- data.frame(edad_min = edad_min, desvio_inicial = g0, semivida = semivida,
                       desvio_2035 = g(2035), desvio_2050 = g(2050),
                       periodos_medidos = paste(med$periodo, collapse = ", "))
write.csv(factores, file.path(dir_res, "mortalidad_factores.csv"), row.names = FALSE)
write.csv(efecto, file.path(dir_res, "mortalidad_escenario_efecto.csv"), row.names = FALSE)
write.csv(supuesto, file.path(dir_res, "mortalidad_escenario_supuesto.csv"), row.names = FALSE)
cat("\nFactores:", nrow(factores), "filas en", file.path(dir_res, "mortalidad_factores.csv"), "\n")
