esc_det <- c("fecundidad_constante", "fecundidad_central", "fecundidad_baja")
esc_bay <- c("fecundidad_bayesiana", "fecundidad_bayesiana_p10", "fecundidad_bayesiana_p90")
esc <- c(esc_det, esc_bay)

test_that("pob_escenarios describe los siete escenarios", {
  s <- pob_escenarios()
  expect_s3_class(s, "data.frame")
  expect_identical(s$escenario, c("oficial", esc))
  expect_true(all(c("tgf_piso", "tgf_2025", "tgf_2035", "tgf_2050") %in% names(s)))
  # la variante baja nunca supera a la central, ni esta a la constante
  expect_true(all(s[s$escenario == "fecundidad_baja", -(1:2)] <=
                    s[s$escenario == "fecundidad_central", -(1:2)]))
  expect_true(all(s[s$escenario == "fecundidad_central", -(1:2)] <=
                    s[s$escenario == "fecundidad_constante", -(1:2)]))
  # bayesianos: sin piso y con p10 <= mediana <= p90
  expect_true(all(is.na(s$tgf_piso[s$escenario %in% esc_bay])))
  tgf <- function(e) unlist(s[s$escenario == e, grep("^tgf_[0-9]", names(s))])
  expect_true(all(tgf("fecundidad_bayesiana_p10") <= tgf("fecundidad_bayesiana")))
  expect_true(all(tgf("fecundidad_bayesiana") <= tgf("fecundidad_bayesiana_p90")))
  # p10 calibrado (11_bayestfr_calibracion.R): más lejos de la mediana que el
  # p10 original de bayesTFR (1,03 en 2035); el p90 no se modifica (1,57)
  expect_lt(tgf("fecundidad_bayesiana_p10")[["tgf_2035"]], 1.00)
  expect_equal(tgf("fecundidad_bayesiana_p90")[["tgf_2035"]], 1.57, tolerance = 0.01)
  # todos parten de la TGF registrada de 2025
  expect_identical(length(unique(s$tgf_2025[s$escenario %in% esc])), 1L)
})

test_that("escenario = 'oficial' no cambia nada", {
  expect_identical(
    poblacion("provincia", anio = 2030, edad = "quinquenal"),
    poblacion("provincia", anio = 2030, edad = "quinquenal", escenario = "oficial")
  )
})

test_that("los escenarios no tocan los años hasta 2022 ni las cohortes previas", {
  suppressMessages({
    for (e in esc) {
      expect_identical(poblacion("nacional", anio = 2000:2022, escenario = e),
                       poblacion("nacional", anio = 2000:2022))
      o <- poblacion("canton", anio = 2035, edad = c(0, 15), provincia = "Loja")
      a <- poblacion("canton", anio = 2035, edad = c(0, 15), provincia = "Loja",
                     escenario = e)
      mayores <- o$edad == "15+"
      expect_identical(a$poblacion[mayores], o$poblacion[mayores])
    }
  })
})

test_that("la población ajustada es menor y ordenada entre variantes", {
  pob35 <- function(e) poblacion("nacional", anio = 2035, escenario = e)$poblacion
  suppressMessages({
    tot <- vapply(c("oficial", esc_det), pob35, numeric(1))
    bay <- vapply(c("oficial", "fecundidad_bayesiana_p90", "fecundidad_bayesiana",
                    "fecundidad_bayesiana_p10"), pob35, numeric(1))
  })
  expect_true(all(diff(tot) < 0))
  expect_true(all(diff(bay) < 0))
})

test_that("los totales coinciden con la validación que generó los factores", {
  # data-raw/10_escenarios_fecundidad.R guarda los totales de
  # validacion/estadisticas-vitales/03_fecundidad.R junto con los factores
  control <- attr(.esc_supuestos, "control")
  expect_true(all(esc %in% control$escenario))
  suppressMessages({
    for (e in esc) {
      cn <- control[control$escenario == e & control$nivel == "nacional", ]
      n <- poblacion("nacional", anio = cn$anio, escenario = e)
      expect_lte(max(abs(n$poblacion - cn$poblacion[match(n$anio, cn$anio)])), 1)
      cp <- control[control$escenario == e & control$nivel == "provincia", ]
      p <- poblacion("provincia", anio = unique(cp$anio), escenario = e)
      i <- match(paste(p$dpa_provin, p$anio), paste(cp$codigo, cp$anio))
      expect_false(anyNA(i))
      expect_lte(max(abs(p$poblacion - cp$poblacion[i])), 1)
    }
  })
})

test_that("provincias, cantones y parroquias suman al nivel superior", {
  suppressMessages({
    for (e in esc) {
      nac <- poblacion("nacional", anio = c(2025, 2035), escenario = e)
      prov <- poblacion("provincia", anio = c(2025, 2035), escenario = e)
      expect_equal(tapply(prov$poblacion, prov$anio, sum), nac$poblacion,
                   tolerance = 1e-5, ignore_attr = TRUE)
      can <- poblacion("canton", anio = 2035, escenario = e)
      p35 <- prov[prov$anio == 2035, ]
      s <- tapply(can$poblacion, can$dpa_provin, sum)
      expect_equal(as.vector(s[p35$dpa_provin]), p35$poblacion, tolerance = 1e-3)
      par <- poblacion("parroquia", anio = 2035, canton = "Cuenca", escenario = e)
      cue <- can$poblacion[can$canton == "Cuenca"]
      expect_equal(sum(par$poblacion), cue, tolerance = 1e-3)
    }
  })
})

test_that("por sexo, las provincias suman al total nacional", {
  suppressMessages({
    for (e in esc) {
      nac <- poblacion("nacional", anio = c(2025, 2030, 2035), sexo = TRUE, escenario = e)
      prov <- poblacion("provincia", anio = c(2025, 2030, 2035), sexo = TRUE,
                        escenario = e)
      s <- aggregate(poblacion ~ anio + sexo, prov, sum)
      i <- match(paste(nac$anio, nac$sexo), paste(s$anio, s$sexo))
      # solo diferencias de redondeo: a lo sumo media persona por provincia
      expect_lte(max(abs(s$poblacion[i] - nac$poblacion)), 24 / 2 + 1)
      can <- poblacion("canton", anio = 2030, sexo = TRUE, provincia = "Azuay",
                       escenario = e)
      pa <- prov[prov$anio == 2030 & prov$dpa_provin == "01", ]
      sc <- aggregate(poblacion ~ sexo, can, sum)
      expect_lte(max(abs(sc$poblacion - pa$poblacion[match(sc$sexo, pa$sexo)])),
                 nrow(can) / 4 + 1)
    }
  })
})

test_that("una unidad sin factores da un error en lugar de cifras mezcladas", {
  d <- data.frame(codigo = c("0101", "9999"), anio = 2030L, sexo = "hombre",
                  area = "urbana", edad_inicio = 0L, poblacion = c(10, 10))
  expect_error(.aplicar_escenario(d, "canton", "fecundidad_central", "quinquenal"),
               "9999")
  # fuera del periodo ajustado no hay nada que comprobar
  d$anio <- 2020L
  expect_identical(.aplicar_escenario(d, "canton", "fecundidad_central", "quinquenal"), d)
})

test_that("pob_unir y pob_tasa pasan el escenario", {
  casos <- data.frame(dpa_provin = "01", anio = 2035, casos = 10)
  suppressMessages({
    o <- pob_unir(casos, nivel = "provincia")
    a <- pob_unir(casos, nivel = "provincia", escenario = "fecundidad_central")
    t <- pob_tasa(casos, "casos", nivel = "provincia", escenario = "fecundidad_central")
  })
  expect_lt(a$poblacion, o$poblacion)
  expect_identical(t$poblacion, a$poblacion)
})

test_that("escenario inválido da un error claro", {
  expect_error(poblacion("nacional", escenario = "bajo"), "pob_escenarios")
  expect_error(poblacion("nacional", escenario = NA_character_), "escenario")
  expect_error(poblacion("nacional", escenario = c("oficial", "fecundidad_baja")),
               "escenario")
  expect_error(pob_unir(data.frame(dpa_canton = "0101", anio = 2025),
                        escenario = "x"), "escenario")
})

test_that("el aviso de cifras no oficiales sale una vez por sesión", {
  .pobecu_env$aviso_escenario <- NULL
  # una consulta que no cambia nada no gasta el aviso
  expect_silent(poblacion("nacional", anio = 2015:2022, escenario = "fecundidad_baja"))
  expect_message(poblacion("nacional", anio = 2030, escenario = "fecundidad_baja"),
                 "no son cifras oficiales")
  expect_silent(poblacion("nacional", anio = 2030, escenario = "fecundidad_baja"))
})

test_that("los escenarios suman por sexo y área desde los territorios al país", {
  consulta <- function(nivel, ...) suppressMessages(poblacion(
    nivel, anio = c(2025, 2035), sexo = TRUE, area = TRUE, edad = c(0, 5, 10),
    escenario = "fecundidad_central", ...
  ))
  nac <- consulta("nacional")
  prov <- consulta("provincia")
  can <- consulta("canton", provincia = "Guayas")
  sumar <- function(hijos, padre, n) {
    tot <- aggregate(poblacion ~ anio + sexo + area + edad, hijos, sum)
    cru <- merge(tot, padre, by = c("anio", "sexo", "area", "edad"))
    expect_equal(nrow(cru), nrow(padre))
    expect_lte(max(abs(cru$poblacion.x - cru$poblacion.y)), (n + 1) / 2)
  }
  sumar(prov, nac, length(unique(prov$dpa_provin)))
  sumar(can, prov[prov$dpa_provin == "09", ], length(unique(can$dpa_canton)))
})

test_that("el grupo 0-4 coincide con 0 y 1-4 por sexo y área", {
  skip_if_not(pobecu_datos_disponibles())
  territorios <- list(nacional = list(), provincia = list(provincia = "Guayas"),
                      canton = list(canton = "Guayaquil"))
  for (e in c("fecundidad_central", "fecundidad_bayesiana_p10")) {
    for (n in names(territorios)) {
      args <- c(list(nivel = n, anio = c(2025, 2035), sexo = TRUE, area = TRUE,
                     escenario = e), territorios[[n]])
      q <- suppressMessages(do.call(poblacion, c(args, list(edad = c(0, 5)))))
      s <- suppressMessages(do.call(poblacion, c(args, list(edad = c(0, 1, 5)))))
      q <- q[q$edad == "0-4", ]
      s <- s[s$edad %in% c("0", "1-4"), ]
      s <- aggregate(poblacion ~ anio + sexo + area, s, sum)
      cru <- merge(q, s, by = c("anio", "sexo", "area"))
      expect_equal(nrow(cru), nrow(q))
      expect_lte(max(abs(cru$poblacion.x - cru$poblacion.y)), 1)
    }
  }
})
