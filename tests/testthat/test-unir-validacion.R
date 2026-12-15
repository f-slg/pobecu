test_that("los años factor y texto se interpretan por su valor", {
  d <- data.frame(dpa_canton = c("1101", "0701"), anio = c(2025, 2024))
  esperado <- pob_unir(d)$poblacion
  d$anio <- factor(d$anio, levels = c(2025, 2024))
  expect_equal(pob_unir(d)$poblacion, esperado)
  d$anio <- as.character(d$anio)
  expect_equal(pob_unir(d)$poblacion, esperado)
  d$anio[2] <- NA_character_
  expect_warning(x <- pob_unir(d), "sin poblaci")
  expect_equal(x$poblacion[1], esperado[1])
  expect_true(is.na(x$poblacion[2]))
})

test_that("los años inválidos no se truncan ni se pierden silenciosamente", {
  d <- data.frame(dpa_canton = "1101", anio = 2025.9)
  expect_error(pob_unir(d), "enteros finitos")
  expect_error(pob_unir(d, anio = 2025.9), "enteros finitos")
  for (a in list(Inf, "202x", "", 1e20)) {
    d$anio <- a
    expect_error(pob_unir(d), "enteros finitos")
  }
})

test_that("las tasas distinguen población cero, casos cero y datos faltantes", {
  d <- data.frame(dpa_parroq = rep("060256", 3), anio = 2025,
                  sexo = "hombre", edad = "70-74", casos = c(1, 0, NA_real_))
  expect_warning(x <- pob_tasa(d, "casos", "parroquia", sexo = TRUE,
                               edad = "quinquenal"), "poblaci.*cero")
  expect_equal(x$poblacion, rep(0L, 3))
  expect_identical(x$tasa, rep(NA_real_, 3))
  d <- data.frame(dpa_canton = "1101", anio = 2025, casos = c(0, NA, 2.5))
  x <- pob_tasa(d, "casos")
  expect_equal(x$tasa[1], 0)
  expect_true(is.na(x$tasa[2]))
  expect_equal(x$tasa[3], 2.5 / x$poblacion[3] * 1e5)
})

test_that("tasas rechazan bases y numeradores inválidos", {
  d <- data.frame(dpa_canton = "1101", anio = 2025, casos = 1)
  for (p in list(0, -1, Inf, NA_real_, c(100, 1000), "100")) {
    expect_error(pob_tasa(d, "casos", por = p), "finito mayor")
  }
  for (n in list(-1, Inf, "10", factor("10"))) {
    d$casos <- n
    expect_error(pob_tasa(d, "casos"), "casos deben")
  }
})

test_that("unir y calcular tasas conserva tablas vacías", {
  d <- data.frame(dpa_canton = character(), anio = integer(), casos = numeric())
  x <- pob_tasa(d, "casos")
  expect_equal(nrow(x), 0L)
  expect_named(x, c(names(d), "poblacion", "tasa"))
})

test_that("las tasas por área usan el denominador de residencia en Loja", {
  d <- data.frame(dpa_provin = "11", anio = 2025, casos = c(3, 5),
                  area = factor(c(" Rural ", "URBANA")))
  x <- pob_tasa(d, "casos", "provincia", area = TRUE, estricto = TRUE)
  expect_identical(x$area, d$area)
  expect_equal(x$poblacion, c(194948, 303509))
  expect_equal(x$tasa, d$casos / c(194948, 303509) * 1e5)
  expect_warning(total <- pob_unir(d, "provincia"), "sin usar.*area")
  expect_equal(total$poblacion, rep(sum(x$poblacion), 2))
  expect_error(pob_unir(d, "provincia", estricto = TRUE), "sin usar.*area")
})

test_that("la procedencia por sexo, edad y área sigue a cada denominador", {
  ref <- suppressMessages(poblacion("canton", canton = "1101", anio = c(2022, 2025),
                                    edad = c(0, 5), sexo = TRUE, area = TRUE,
                                    escenario = "fecundidad_central", procedencia = TRUE))
  ref <- ref[rev(seq_len(nrow(ref))), ]
  d <- ref[c("dpa_canton", "anio", "sexo", "area", "edad")]
  d$casos <- 1
  x <- pob_tasa(d, "casos", edad = c(0, 5), sexo = TRUE, area = TRUE,
                escenario = "fecundidad_central", procedencia = TRUE, estricto = TRUE)
  expect_equal(x$anio_denominador, ref$anio)
  for (campo in c("poblacion", "origen_poblacion", "revision_inec",
                  "escenario", "mortalidad", "version_pobecu")) {
    expect_identical(x[[campo]], ref[[campo]])
  }
  expect_setequal(x$origen_poblacion, c("estimacion_inec", "proyeccion_inec",
                                        "escenario_pobecu"))
  expect_warning(pob_unir(d), "sin usar.*sexo.*edad.*area")
  expect_error(pob_unir(d, area = TRUE, estricto = TRUE), "sin usar.*sexo.*edad")
})

test_that("el año fijo discrepante queda visible y puede rechazarse", {
  d <- data.frame(dpa_canton = "0802", anio = factor("2025"), casos = 25)
  expect_warning(x <- pob_tasa(d, "casos", anio = 2026, procedencia = TRUE),
                 "fijo.*2026.*difiere")
  expect_identical(x$anio, d$anio)
  expect_equal(x$anio_denominador, 2026)
  expect_equal(x$poblacion, 52520)
  expect_error(pob_unir(d, anio = 2026, estricto = TRUE), "fijo.*difiere")
  expect_equal(pob_unir(d, anio = 2025, estricto = TRUE)$poblacion, 52040)
})

test_that("el modo estricto comprueba las claves normalizadas de la unión", {
  d <- data.frame(dpa_canton = c("802", "0802"), anio = 2025,
                  area = c(" Rural", "RURAL"), casos = c(8, 17))
  expect_error(pob_tasa(d, "casos", area = TRUE, estricto = TRUE), "duplicadas")
  expect_equal(nrow(pob_unir(d, area = TRUE)), 2)
  d$area[2] <- "urbana"
  expect_equal(sum(pob_unir(d, area = TRUE, estricto = TRUE)$poblacion), 52040)
  d$area[2] <- "X"
  expect_error(pob_unir(d, area = TRUE, estricto = TRUE), "rea no reconocida")
  d$area <- NULL
  d$dpa_canton[2] <- "9999"
  expect_error(pob_unir(d, estricto = TRUE), "sin poblaci")
  expect_error(pob_unir(d, area = TRUE), "columna .*area")
})

test_that("la cobertura por área restringe los años de la unión provincial", {
  d <- data.frame(dpa_provin = "11", anio = c(2009, 2025), area = "rural")
  expect_warning(x <- pob_unir(d, "provincia", area = TRUE, procedencia = TRUE),
                 "2010-2035")
  expect_equal(x$poblacion, c(NA, 194948))
  expect_true(all(is.na(x[1, setdiff(names(x), names(d))])))
  expect_error(pob_unir(d[1, ], "provincia", area = TRUE), "2010-2035")
  expect_error(pob_unir(d, "parroquia", area = TRUE), "urbana/rural")
})

test_that("la procedencia conserva el esquema y protege las columnas de entrada", {
  d <- data.frame(dpa_canton = "1101", anio = 2025, casos = 1)
  vacia <- pob_tasa(d[0, ], "casos", procedencia = TRUE)
  expect_equal(nrow(vacia), 0L)
  expect_named(vacia, names(pob_tasa(d, "casos", procedencia = TRUE)))
  expect_error(pob_unir(d, procedencia = NA), "procedencia")
  expect_error(pob_tasa(d, "casos", area = 1), "area")
  expect_error(pob_unir(d, estricto = c(TRUE, FALSE)), "estricto")
  d$escenario <- "propio"
  expect_error(pob_unir(d, procedencia = TRUE), "procedencia.*escenario")
  expect_identical(pob_unir(d)$escenario, "propio")
})
