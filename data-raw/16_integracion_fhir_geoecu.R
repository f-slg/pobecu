# Prueba manual fuera de CRAN. Ejecutar desde la raíz de pobecu:
# Rscript --vanilla data-raw/16_integracion_fhir_geoecu.R
# Necesita R >= 4.1, fhirviews, pobecu y geoecu instalados con sus dependencias,
# más geoecu_dpa_baja.gpkg en caché o en GEOECU_CARPETA. Sin descargas ni servidor.
paquetes <- c("fhirviews", "pobecu", "geoecu")
print(vapply(paquetes, function(x) as.character(utils::packageVersion(x)), character(1)))
if (!geoecu::geoecu_datos_disponibles("baja")) {
  stop("Falta el GeoPackage local de baja resolución. Revisa GEOECU_CARPETA.")
}

# Adaptado de https://f-slg.github.io/fhirviews/articles/tasas-pobecu.html
# Recursos ficticios de Esmeraldas y Morona Santiago. No se requiere conexión a un servidor FHIR.
casos_fhir <- function() {
  codigos <- c("0809", "0802", "0801", "0805", "1413", "1401")
  dpa <- rep(codigos, c(8, 17, 120, 33, 4, 6))
  url <- "https://f-slg.github.io/fhirviews/StructureDefinition/codigo-dpa"
  pacientes <- lapply(seq_along(dpa), function(i) {
    list(resourceType = "Patient", id = paste0("p", i),
         address = list(list(use = "home",
           extension = list(list(url = url, valueString = dpa[i])))))
  })
  # Dos controles adicionales para comprobar los filtros de estado y año.
  n <- length(pacientes)
  eventos <- lapply(seq_len(n + 2L), function(i) {
    list(resourceType = "Condition", id = paste0("c", i),
         subject = list(reference = paste0("Patient/p", min(i, n))),
         code = list(text = "Evento simulado"),
         verificationStatus = list(coding = list(list(
           system = "http://terminology.hl7.org/CodeSystem/condition-ver-status",
           code = if (i == n + 1L) "refuted" else "confirmed"))),
         onsetDateTime = if (i == n + 2L) "2024-06-30" else "2025-06-30")
  })
  recursos <- fhirviews::fhir_recursos(c(pacientes, eventos))
  vp <- fhirviews::vista_leer(r"-({
    "name":"pacientes","resource":"Patient",
    "constant":[{"name":"dpa","valueUri":"https://f-slg.github.io/fhirviews/StructureDefinition/codigo-dpa"}],
    "select":[{"column":[
      {"name":"id","path":"getResourceKey()"},
      {"name":"dpa_canton","path":"address.where(use = 'home').extension(%dpa).value.first()"}
    ]}]
  })-")
  ve <- fhirviews::vista_leer(r"-({
    "name":"eventos","resource":"Condition",
    "where":[{"path":"verificationStatus.coding.where(code = 'confirmed').exists()"}],
    "select":[{"column":[
      {"name":"id","path":"subject.getReferenceKey(Patient)"},
      {"name":"inicio","path":"onset.ofType(dateTime)","type":"date"}
    ]}]
  })-")
  p <- fhirviews::vista_ejecutar(recursos, vp)
  e <- fhirviews::vista_ejecutar(recursos, ve)
  x <- merge(e, p, by = "id", all.x = TRUE)
  stopifnot(nrow(p) == n, !anyDuplicated(p$id), nrow(e) == n + 1L, !anyNA(x))
  x$anio <- as.integer(substr(x$inicio, 1, 4))
  x <- x[x$anio == 2025L, ]
  stopifnot(nrow(x) == n, all(x$dpa_canton %in% codigos))
  data.frame(dpa_canton = codigos, anio = 2025L,
             casos = tabulate(match(x$dpa_canton, codigos), nbins = length(codigos)))
}

# Homologar antes de unir. Las dos divisiones posteriores al censo deben
# reconstruir Eloy Alfaro (0802) y Morona (1401) sin duplicar denominadores.
casos <- casos_fhir()
stopifnot(identical(casos$casos, c(8L, 17L, 120L, 33L, 4L, 6L)))
casos$dpa_canton <- pobecu::homologar_canton(casos$dpa_canton)
agrupar <- function(x) aggregate(casos ~ dpa_canton + anio, x, sum, na.action = na.pass)
tasas <- pobecu::pob_tasa(agrupar(casos), "casos", procedencia = TRUE, estricto = TRUE)
stopifnot(identical(tasas$dpa_canton, c("0801", "0802", "0805", "1401")),
          all(tasas$casos == c(120, 25, 33, 10)),
          all(tasas$poblacion == c(232221, 52040, 55584, 59992)),
          all(round(tasas$tasa, 2) == c(51.67, 48.04, 59.37, 16.67)),
          all(tasas$anio_denominador == 2025), all(tasas$origen_poblacion == "proyeccion_inec"),
          all(tasas$version_pobecu == as.character(utils::packageVersion("pobecu"))))

# Comparar la superficie reconstruida con la suma de los polígonos de origen.
provincias <- c("08", "14")
capa <- geoecu::read_cantones(provincia = provincias, resolucion = "baja")
mapa <- pobecu::pob_mapa("canton", anio = 2025, provincia = provincias, resolucion = "baja")
i <- match(tasas$dpa_canton, mapa$dpa_canton)
stopifnot(nrow(mapa) == 19L, !anyDuplicated(mapa$dpa_canton), !anyNA(i),
          all(mapa$poblacion[i] == tasas$poblacion),
          isTRUE(all.equal(mapa$densidad[i], tasas$poblacion / mapa$area_km2[i])))
for (par in list(c("0802", "0809"), c("1401", "1413"))) {
  area <- capa$area_km2[capa$dpa_canton %in% par]
  stopifnot(length(area) == 2L, !par[2] %in% mapa$dpa_canton,
            isTRUE(all.equal(mapa$area_km2[mapa$dpa_canton == par[1]], sum(area))))
}

# Un reporte desconocido invalida su suma. Un cero explícito sí produce tasa cero.
casos$casos[1] <- NA_integer_
casos$casos[3] <- 0L
control <- pobecu::pob_tasa(agrupar(casos), "casos", estricto = TRUE)
stopifnot(is.na(control$tasa[control$dpa_canton == "0802"]),
          control$tasa[control$dpa_canton == "0801"] == 0)

# Asignación ficticia por área. Los denominadores deben sumar el total de Morona.
areas <- data.frame(dpa_canton = "1401", anio = 2025L,
                    area = c("urbana", "rural"), casos = c(6L, 4L))
detalle <- pobecu::pob_tasa(areas, "casos", area = TRUE, procedencia = TRUE, estricto = TRUE)
stopifnot(all(detalle$poblacion == c(24304, 35688)), sum(detalle$poblacion) == 59992,
          all(detalle$anio_denominador == 2025),
          isTRUE(all.equal(detalle$tasa, c(6 / 24304, 4 / 35688) * 1e5)))
print(tasas[c("dpa_canton", "anio", "casos", "poblacion", "tasa")], row.names = FALSE)
message("Integración FHIR, población y cartografía verificada con datos ficticios.")
