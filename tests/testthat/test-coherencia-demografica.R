test_that("las seis trayectorias comparten los nacimientos registrados hasta 2025", {
  anios <- c(2023:2026, 2030, 2035, 2050)
  menores <- function(escenario) {
    d <- suppressMessages(poblacion("nacional", anio = anios, edad = c(0, 5),
                                    escenario = escenario))
    d$poblacion[d$edad == "0-4"]
  }
  escenarios <- setdiff(pob_escenarios()$escenario, "oficial")
  n <- vapply(escenarios, menores, integer(length(anios)))
  # Controles de la revisión 2024 y el ajuste basado en registros 2023-2025.
  expect_equal(menores("oficial")[anios == 2030], 1273862L)
  expect_equal(unname(n[anios == 2030, "fecundidad_central"]), 1064178L)
  expect_equal(n[anios <= 2025, ], matrix(c(1391553L, 1337040L, 1274174L), 3, 6),
               ignore_attr = TRUE)

  # Se ordenan las cifras de población calculadas, además de los supuestos de TGF.
  futuras <- n[anios >= 2026, ]
  expect_true(all(futuras[, "fecundidad_baja"] < futuras[, "fecundidad_central"]))
  expect_true(all(futuras[, "fecundidad_central"] < futuras[, "fecundidad_constante"]))
  expect_true(all(futuras[, "fecundidad_bayesiana_p10"] < futuras[, "fecundidad_bayesiana"]))
  expect_true(all(futuras[, "fecundidad_bayesiana"] < futuras[, "fecundidad_bayesiana_p90"]))
})

test_that("la procedencia y cada ajuste corresponden a su cohorte, sexo y área", {
  consultar <- function(escenario = "oficial", mortalidad = "oficial") {
    suppressMessages(poblacion("nacional", anio = c(2022, 2023, 2035),
                               sexo = TRUE, area = TRUE, edad = c(0, 5, 15, 65, 80),
                               escenario = escenario, mortalidad = mortalidad,
                               procedencia = TRUE))
  }
  base <- consultar()
  fec <- consultar("fecundidad_central")
  mort <- consultar(mortalidad = "registrada")
  ambos <- consultar("fecundidad_central", "registrada")
  clave <- c("anio", "sexo", "area", "edad")
  expect_equal(nrow(base), 3L * 2L * 2L * 5L)
  expect_identical(anyDuplicated(base[clave]), 0L)
  for (d in list(fec, mort, ambos)) expect_identical(d[clave], base[clave])

  # En 2023 solo el grupo 0-4 incluye nacidos desde 2023. En 2035 también 5-14.
  nacidos <- (base$anio == 2023 & base$edad == "0-4") |
             (base$anio == 2035 & base$edad %in% c("0-4", "5-14"))
  mayores <- base$anio > 2022 & base$edad %in% c("65-79", "80+")
  expect_true(all(fec$poblacion[nacidos] < base$poblacion[nacidos]))
  expect_true(all(mort$poblacion[mayores] > base$poblacion[mayores]))
  expect_identical(fec$poblacion[!nacidos], base$poblacion[!nacidos])
  expect_identical(mort$poblacion[!mayores], base$poblacion[!mayores])
  esperado <- base$poblacion
  esperado[nacidos] <- fec$poblacion[nacidos]
  esperado[mayores] <- mort$poblacion[mayores]
  expect_identical(ambos$poblacion, esperado)
  origen <- ifelse(base$anio == 2022, "estimacion_inec", "proyeccion_inec")
  origen[nacidos | mayores] <- "escenario_pobecu"
  expect_identical(ambos$origen_poblacion, origen)
})

test_that("cada cantón conserva la suma parroquial por edad y sexo salvo redondeo", {
  for (e in c("oficial", "fecundidad_central", "fecundidad_bayesiana_p90")) {
    consultar <- function(nivel) suppressMessages(poblacion(
      nivel, anio = 2030, sexo = TRUE, edad = c(0, 5, 15), escenario = e
    ))
    p <- consultar("parroquia")
    censo <- consultar("canton")
    p$n <- 1L
    clave <- c("dpa_canton", "sexo", "edad")
    sumas <- aggregate(p[c("poblacion", "n")], p[clave], sum)
    x <- merge(censo, sumas, by = clave, all = TRUE)
    expect_equal(nrow(x), 221L * 2L * 3L)
    expect_false(anyNA(x[c("poblacion.x", "poblacion.y", "n")]))
    # Hay un redondeo por parroquia y uno por cantón, de hasta media persona.
    limite <- ifelse(e == "oficial" | x$edad == "15+", 0, (x$n + 1) / 2)
    expect_true(all(abs(x$poblacion.x - x$poblacion.y) <= limite))
  }
})

test_that("la mortalidad registrada sigue la semivida y reproduce el cambio en 80+", {
  s <- pob_mortalidad()
  esperado <- s$desvio_inicial * 2^(-(c(2035, 2050) - 2022) / s$semivida)
  expect_equal(c(s$desvio_2035, s$desvio_2050), esperado)
  mayores <- function(mortalidad) {
    d <- suppressMessages(poblacion("nacional", anio = c(2030, 2035, 2050),
                                    edad = c(0, 80), mortalidad = mortalidad))
    d$poblacion[d$edad == "80+"]
  }
  cambio <- 100 * (mayores("registrada") / mayores("oficial") - 1)
  expect_equal(round(cambio, 1), c(2.4, 2.2, 0.7))
})
