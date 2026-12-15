# pobecu · Tasas parroquiales y cantonales por 100 000 habitantes
#
# El CSV debe tener un recuento anual de toda la población por código de
# origen. Escribe 0 para un reporte sin casos y NA para un dato desconocido.
# Usa unidades disjuntas y comprueba que los códigos urbanos cubran toda la
# cabecera. El control automático solo verifica las unidades del Censo 2022.
#
# Para abrir una copia editable en RStudio:
# file.copy(system.file("scripts", "02_tasas_parroquiales.R", package = "pobecu"), ".")

library(pobecu)

archivo_casos  <- NULL  # Sustituye NULL por la ruta a tu CSV.
por            <- 1e5
archivo_salida <- "tasas_parroquia.csv"

calcular_tasas_parroquiales <- function(casos, por = 1e5) {
  # 1. Verificar las claves antes de agregar para conservar los faltantes.
  claves <- c("dpa_parroq", "anio")
  if (!nrow(casos) || !all(c(claves, "casos") %in% names(casos))) {
    stop("Se requiere una tabla con dpa_parroq, anio y casos.")
  }
  if (any(c("sexo", "edad", "area") %in% names(casos))) {
    stop("Usa recuentos de toda la población, sin desagregar por sexo, edad o área.")
  }
  if (!is.numeric(casos$anio) || !all(casos$anio %in% 2010:2035)) {
    stop("Cada anio debe ser un entero de 2010 a 2035.")
  }
  # read.csv() puede interpretar una columna llena de NA como lógica.
  if (is.logical(casos$casos) && all(is.na(casos$casos))) casos$casos <- NA_real_
  n <- casos$casos
  if (!is.numeric(n) || any(is.nan(n)) ||
      any(!is.na(n) & (!is.finite(n) | n < 0 | n != trunc(n)))) {
    stop("Los casos deben ser recuentos enteros no negativos o NA.")
  }
  casos$dpa_parroq <- pobecu::formatear_codigo(casos$dpa_parroq, "parroquia")
  if (anyDuplicated(casos[claves])) stop("Revisa los códigos de origen repetidos por año.")

  # 2. Varios códigos de origen pueden corresponder a una sola cabecera.
  # Sumar los casos primero permite asignar su población una sola vez.
  casos$dpa_parroq <- homologar_parroquia(casos$dpa_parroq)
  if (any(!casos$dpa_parroq %in% dpa_pob$dpa_parroq)) {
    stop("Hay códigos sin unidad parroquial de referencia. Revisa los DPA.")
  }
  grupos <- aggregate(casos ~ dpa_parroq + anio, casos, sum, na.action = na.pass)
  tasas <- pob_tasa(grupos, "casos", nivel = "parroquia", por = por)
  i <- match(tasas$dpa_parroq, dpa_pob$dpa_parroq)
  tasas$parroquia  <- dpa_pob$parroquia[i]
  tasas$dpa_canton <- dpa_pob$dpa_canton[i]
  tasas$canton     <- dpa_pob$canton[i]

  # 3. Intervalos exactos de Poisson del 95 % con la población como referencia fija.
  # Para cero casos, el límite inferior es cero y el superior es positivo.
  base <- tasas$poblacion
  base[base == 0] <- NA_real_
  tasas$li95 <- stats::qchisq(0.025, 2 * tasas$casos) / (2 * base) * por
  tasas$ls95 <- stats::qchisq(0.975, 2 * (tasas$casos + 1)) / (2 * base) * por

  # 4. Contrastar los reportes con el catálogo completo para cada cantón y año.
  tasas$reportadas <- as.integer(!is.na(tasas$casos))
  canton <- aggregate(cbind(casos, reportadas) ~ dpa_canton + canton + anio,
                      tasas, sum, na.action = na.pass)
  tasas$reportadas <- NULL
  esperadas <- table(dpa_pob$dpa_canton)
  canton$esperadas <- as.integer(esperadas[canton$dpa_canton])
  incompleto <- canton$reportadas < canton$esperadas
  if (any(incompleto)) {
    canton$casos[incompleto] <- NA_real_
    warning("Cobertura incompleta. Los casos y la tasa cantonal quedan en NA donde faltan reportes.")
  }
  # El denominador es la población oficial del cantón completo en ese año.
  canton <- pob_tasa(canton, "casos", nivel = "canton", por = por)
  list(parroquia = tasas, canton = canton)
}

if (is.null(archivo_casos)) {
  # Casos ficticios de Puyango (Loja).
  casos <- data.frame(dpa_parroq = c("111050", "111051", "111052", "111053", "111054", "111055"),
                      anio = 2025, casos = c(14, 3, 1, 6, 2, 0))
} else {
  casos <- utils::read.csv(archivo_casos, colClasses = c(dpa_parroq = "character"),
                           na.strings = c("", "NA"))
}

resultado <- calcular_tasas_parroquiales(casos, por)
tasas <- resultado$parroquia
canton <- resultado$canton
# Redondear solo al presentar los resultados. El CSV conserva la precisión.
columnas <- c("dpa_parroq", "parroquia", "canton", "anio", "casos", "poblacion", "tasa")
print(transform(tasas[order(-tasas$tasa), columnas], tasa = round(tasa, 1)), row.names = FALSE)
print(transform(canton, tasa = round(tasa, 1)), row.names = FALSE)
utils::write.csv(tasas, archivo_salida, row.names = FALSE)
message("Tasas parroquiales guardadas en ", normalizePath(archivo_salida),
        "\nLas cifras parroquiales son estimaciones de pobecu.")
