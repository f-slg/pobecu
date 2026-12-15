test_that("pob_mortalidad() describe el supuesto", {
  s <- pob_mortalidad()
  expect_s3_class(s, "data.frame")
  expect_equal(nrow(s), 1L)
  expect_equal(s$edad_min, 65)
  expect_gt(s$desvio_inicial, 0.05)
  expect_lt(s$desvio_inicial, 0.12)
  expect_lt(s$desvio_2035, s$desvio_inicial)
})

test_that("mortalidad valida su valor", {
  expect_error(poblacion("nacional", anio = 2030, mortalidad = "baja"), "registrada")
  expect_error(poblacion("nacional", anio = 2030, mortalidad = NA_character_), "oficial")
  expect_error(pob_unir(data.frame(dpa_canton = "0101", anio = 2030), mortalidad = 1),
               "registrada")
})

test_that("mortalidad = 'oficial' no cambia nada", {
  a <- poblacion("provincia", anio = 2030, sexo = TRUE, edad = "quinquenal")
  b <- poblacion("provincia", anio = 2030, sexo = TRUE, edad = "quinquenal",
                 mortalidad = "oficial")
  expect_identical(a, b)
})

test_that("la mortalidad registrada solo cambia 65+ desde 2023", {
  suppressMessages({
    of <- poblacion("nacional", anio = c(2022, 2030), sexo = TRUE, edad = "quinquenal")
    re <- poblacion("nacional", anio = c(2022, 2030), sexo = TRUE, edad = "quinquenal",
                    mortalidad = "registrada")
  })
  expect_identical(of[, c("anio", "sexo", "edad")], re[, c("anio", "sexo", "edad")])
  inicio <- as.integer(sub("[-+].*", "", of$edad))
  # 2022 y menores de 65 años: iguales
  igual <- of$anio == 2022 | inicio < 65
  expect_equal(re$poblacion[igual], as.numeric(of$poblacion[igual]))
  # 65+ en 2030: mayores, y más cuanto mayor la edad
  r <- re$poblacion[!igual] / of$poblacion[!igual]
  expect_true(all(r > 1))
  expect_true(all(r < 1.15))
  m <- !igual & of$sexo == "mujer"
  expect_true(re$poblacion[m][1] / of$poblacion[m][1] <
                tail(re$poblacion[m], 1) / tail(of$poblacion[m], 1))
})

test_that("80+ crece alrededor de un 2 % en 2030 y el total menos de 0,2 %", {
  suppressMessages({
    of <- poblacion("nacional", anio = 2030, edad = c(0, 80))
    re <- poblacion("nacional", anio = 2030, edad = c(0, 80), mortalidad = "registrada")
  })
  r80 <- re$poblacion[2] / of$poblacion[2] - 1
  expect_gt(r80, 0.01)
  expect_lt(r80, 0.04)
  expect_lt(sum(re$poblacion) / sum(of$poblacion) - 1, 0.002)
})

test_that("edad simple y quinquenal dan el mismo total de 65+", {
  skip_if_not(pobecu_datos_disponibles())
  suppressMessages({
    s <- poblacion("nacional", anio = 2035, edad = "simple", mortalidad = "registrada")
    q <- poblacion("nacional", anio = 2035, edad = "quinquenal", mortalidad = "registrada")
  })
  x <- as.integer(sub("\\+", "", as.character(s$edad)))
  iq <- as.integer(sub("[-+].*", "", q$edad))
  expect_equal(sum(s$poblacion[x >= 65]), sum(q$poblacion[iq >= 65]), tolerance = 1e-6)
})

test_that("los factores de supervivencia conservan cada grupo de edad por sexo", {
  skip_if_not(pobecu_datos_disponibles())
  anios <- c(2023, 2030, 2035, 2050)
  consultar <- function(edad) suppressMessages(poblacion(
    "nacional", anio = anios, sexo = TRUE, edad = edad, mortalidad = "registrada"
  ))
  s <- consultar("simple")
  q <- consultar("quinquenal")
  s$inicio <- as.integer(s$edad) %/% 5L * 5L
  q$inicio <- as.integer(sub("[-+].*", "", q$edad))
  suma <- aggregate(poblacion ~ anio + sexo + inicio, s, sum)
  x <- merge(q, suma, by = c("anio", "sexo", "inicio"), all = TRUE)
  expect_equal(nrow(x), length(anios) * 2L * 21L)
  # Cinco edades redondeadas y el total quinquenal aportan hasta tres personas.
  # Bajo 65 no se ajusta y en 100+ solo hay un término.
  limite <- ifelse(x$inicio >= 65 & x$inicio < 100, 3, 0)
  expect_true(all(abs(x$poblacion.x - x$poblacion.y) <= limite))
})

test_that("las provincias suman al país con la mortalidad registrada", {
  suppressMessages({
    p <- poblacion("provincia", anio = 2030, edad = c(0, 65), mortalidad = "registrada")
    n <- poblacion("nacional", anio = 2030, edad = c(0, 65), mortalidad = "registrada")
  })
  tot <- tapply(p$poblacion, as.character(p$edad), sum)
  expect_equal(as.numeric(tot[as.character(n$edad)]), n$poblacion, tolerance = 1e-3)
})

test_that("las parroquias usan el grupo abierto 85+", {
  skip_if_not(nrow(pob_parroquias) > 0)
  suppressMessages({
    of <- poblacion("parroquia", anio = 2030, canton = "0101", edad = "quinquenal")
    re <- poblacion("parroquia", anio = 2030, canton = "0101", edad = "quinquenal",
                    mortalidad = "registrada")
  })
  g85 <- of$edad == "85+"
  expect_true(any(g85))
  expect_true(all(re$poblacion[g85] > of$poblacion[g85]))
})

test_that("se combina con un escenario de fecundidad", {
  suppressMessages({
    fe <- poblacion("nacional", anio = 2035, edad = c(0, 5, 65), escenario = "fecundidad_central")
    mo <- poblacion("nacional", anio = 2035, edad = c(0, 5, 65), mortalidad = "registrada")
    am <- poblacion("nacional", anio = 2035, edad = c(0, 5, 65),
                    escenario = "fecundidad_central", mortalidad = "registrada")
  })
  expect_equal(am$poblacion[1], fe$poblacion[1])   # menores de 5: fecundidad
  expect_equal(am$poblacion[3], mo$poblacion[3])   # 65+: mortalidad
})

test_that("pob_unir() pasa la mortalidad", {
  d <- data.frame(dpa_provin = "01", anio = 2030, edad = "80+")
  suppressMessages({
    a <- pob_unir(d, nivel = "provincia", edad = c(0, 80))
    b <- pob_unir(d, nivel = "provincia", edad = c(0, 80), mortalidad = "registrada")
  })
  expect_gt(b$poblacion, a$poblacion)
})
