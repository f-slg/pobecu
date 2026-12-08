esc <- c("fecundidad_constante", "fecundidad_central", "fecundidad_baja")

test_that("pob_escenarios describe los cuatro escenarios", {
  s <- pob_escenarios()
  expect_s3_class(s, "data.frame")
  expect_identical(s$escenario, c("oficial", esc))
  expect_true(all(c("tgf_piso", "tgf_2025", "tgf_2035", "tgf_2050") %in% names(s)))
  # la variante baja nunca supera a la central, ni esta a la constante
  expect_true(all(s[s$escenario == "fecundidad_baja", -(1:2)] <=
                    s[s$escenario == "fecundidad_central", -(1:2)]))
  expect_true(all(s[s$escenario == "fecundidad_central", -(1:2)] <=
                    s[s$escenario == "fecundidad_constante", -(1:2)]))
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
  suppressMessages(tot <- vapply(c("oficial", esc), function(e) {
    poblacion("nacional", anio = 2035, escenario = e)$poblacion
  }, numeric(1)))
  expect_true(all(diff(tot) < 0))
  # cifras de validacion/estadisticas-vitales/03_fecundidad.R
  expect_equal(unname(tot["fecundidad_central"]), 18991338, tolerance = 1e-6)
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
  expect_message(poblacion("nacional", anio = 2030, escenario = "fecundidad_baja"),
                 "no son cifras oficiales")
  expect_silent(poblacion("nacional", anio = 2030, escenario = "fecundidad_baja"))
})

test_that("las edades simples coinciden con los grupos quinquenales", {
  skip_if_not(pobecu_datos_disponibles())
  suppressMessages({
    q <- poblacion("provincia", anio = 2035, provincia = "Azuay", edad = c(0, 5, 10),
                   escenario = "fecundidad_central")
    s <- poblacion("provincia", anio = 2035, provincia = "Azuay", edad = c(0, 1, 5, 10),
                   escenario = "fecundidad_central")
  })
  expect_equal(q$poblacion[q$edad == "0-4"],
               sum(s$poblacion[s$edad %in% c("0", "1-4")]), tolerance = 1e-4)
})
