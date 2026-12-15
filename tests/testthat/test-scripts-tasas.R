# Ejecutar los ejemplos instalados en una carpeta aislada, incluido el CSV del 02.
ejecutar_ejemplo_tasas <- function(nombre) {
  archivo <- system.file("scripts", nombre, package = "pobecu", mustWork = TRUE)
  carpeta <- tempfile("ejemplo-tasas-")
  dir.create(carpeta)
  anterior <- setwd(carpeta)
  on.exit({
    setwd(anterior)
    unlink(carpeta, recursive = TRUE)
  })
  e <- new.env(parent = globalenv())
  utils::capture.output(suppressMessages(source(archivo, local = e, encoding = "UTF-8")))
  if (!is.null(e$archivo_salida)) {
    e$csv <- utils::read.csv(e$archivo_salida, colClasses = c(dpa_parroq = "character"))
  }
  e
}

test_that("las parroquias urbanas de Cuenca comparten una sola población", {
  e <- ejecutar_ejemplo_tasas("02_tasas_parroquiales.R")
  rurales <- dpa_pob$dpa_parroq[dpa_pob$dpa_canton == "0101" & dpa_pob$tipo == "parroquia rural"]
  casos <- data.frame(dpa_parroq = c("010101", "010115", rurales), anio = 2025,
                      casos = c(10, 20, rep(0, length(rurales))))
  x <- e$calcular_tasas_parroquiales(casos)
  expect_equal(sum(x$parroquia$dpa_parroq == "010150"), 1)
  expect_equal(x$parroquia$casos[x$parroquia$dpa_parroq == "010150"], 30)
  expect_equal(x$canton$reportadas, x$canton$esperadas)
  expect_equal(sum(x$parroquia$poblacion), x$canton$poblacion)
  expect_equal(x$canton$poblacion, 624053)
  expect_equal(x$canton$tasa, 30 / 624053 * 1e5)

  # Un código urbano sin reporte invalida la suma, incluso si el otro tiene casos.
  casos$casos[1] <- NA
  expect_warning(y <- e$calcular_tasas_parroquiales(casos), "Cobertura incompleta")
  cabecera <- y$parroquia[y$parroquia$dpa_parroq == "010150", ]
  expect_true(all(is.na(cabecera[c("casos", "tasa", "li95", "ls95")])))
  expect_true(is.na(y$canton$tasa))
})

test_that("el script parroquial distingue cero, NA y ausencia por cantón y año", {
  e <- ejecutar_ejemplo_tasas("02_tasas_parroquiales.R")
  cero <- e$csv[e$csv$casos == 0, ]
  expect_equal(cero$tasa, 0)
  expect_equal(cero$li95, 0)
  expect_gt(cero$ls95, 0)
  expect_equal(e$canton$tasa, 26 / 16559 * 1e5)

  # En 2024 falta una unidad de Puyango. En 2025 hay un cero explícito.
  datos <- rbind(transform(e$casos[-6, ], anio = 2024), e$casos,
                 data.frame(dpa_parroq = c("131250", "131251"), anio = 2025, casos = c(4, 2)))
  expect_warning(x <- e$calcular_tasas_parroquiales(datos), "Cobertura incompleta")
  faltante <- x$canton[x$canton$anio == 2024, ]
  expect_equal(faltante$reportadas, 5)
  expect_equal(faltante$esperadas, 6)
  expect_true(is.na(faltante$casos))
  expect_true(is.na(faltante$tasa))
  expect_equal(x$canton$tasa[x$canton$anio == 2025], c(26 / 16559, 6 / 46005) * 1e5)

  expect_warning(y <- e$calcular_tasas_parroquiales(transform(e$casos, casos = NA)),
                 "Cobertura incompleta")
  expect_true(all(is.na(y$parroquia$tasa)))
  expect_equal(y$canton$reportadas, 0)
})

test_that("el script parroquial valida los registros antes de agrupar", {
  e <- ejecutar_ejemplo_tasas("02_tasas_parroquiales.R")
  calcular <- e$calcular_tasas_parroquiales
  d <- e$casos[1, ]
  expect_error(calcular(transform(d, dpa_parroq = NA_character_)), "sin unidad")
  expect_error(calcular(transform(d, dpa_parroq = "131252")), "sin unidad")
  expect_error(calcular(rbind(d, d)), "repetidos")
  for (a in c(2009, 2036, NA, 2025.5)) {
    expect_error(calcular(transform(d, anio = a)), "anio")
  }
  for (n in c(-1, 0.5, Inf, NaN)) {
    expect_error(calcular(transform(d, casos = n)), "recuentos")
  }
  expect_error(calcular(transform(d, sexo = "hombre")), "desagregar")
})

test_that("el ajuste directo usa la distribución nacional de edad para ambos cantones", {
  e <- ejecutar_ejemplo_tasas("06_tasa_ajustada_edad.R")
  est <- poblacion("nacional", anio = 2025, edad = "quinquenal")
  expect_equal(e$resumen$dpa_canton, c("0101", "1101"))
  expect_equal(e$resumen$casos, c(535, 252))
  expect_equal(e$resumen$tasa_cruda, c(535 / 624053, 252 / 258514) * 1e5)
  for (i in seq_len(nrow(e$resumen))) {
    codigo <- e$resumen$dpa_canton[i]
    x <- e$tasas_edad[e$tasas_edad$dpa_canton == codigo, ]
    expect_equal(nrow(x), nrow(est))
    expect_setequal(x$edad, est$edad)
    expect_equal(sum(x$peso), 1)
    # Mismo resultado por casos esperados al aplicar las tasas al estándar.
    esperados <- sum((x$casos / x$poblacion) * est$poblacion[match(x$edad, est$edad)])
    expect_equal(e$resumen$tasa_ajustada[i], esperados / sum(est$poblacion) * 1e5)
  }
})
