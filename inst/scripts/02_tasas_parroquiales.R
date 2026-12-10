# ==============================================================================
# pobecu · Tasas por parroquia a partir de una tabla de casos
# ==============================================================================
# Lee una tabla de casos (CSV con columnas dpa_parroq, anio, casos), une la
# población de cada parroquia y calcula la tasa por 100 000 habitantes. Agrega
# también la tasa cantonal (sumando casos y población, no promediando tasas).
#
# Códigos: 6 dígitos del Censo 2022. Las parroquias urbanas se agrupan en la
# cabecera (sufijo 50): si tus datos usan códigos urbanos o del CONALI 2026,
# conviértelos antes con homologar_parroquia().
#
# Abrir una copia editable:
#   file.copy(system.file("scripts", "02_tasas_parroquiales.R", package = "pobecu"), ".")
# ==============================================================================

library(pobecu)

archivo_casos  <- NULL             # p. ej. "casos_parroquia.csv"; NULL usa un ejemplo
por            <- 1e5
archivo_salida <- "tasas_parroquia.csv"

# ---- 1. Casos ------------------------------------------------------------------
if (is.null(archivo_casos)) {
  # Ejemplo FICTICIO con las parroquias de Puyango (Loja)
  casos <- data.frame(dpa_parroq = c("111050", "111051", "111052", "111053", "111054", "111055"),
                      anio = 2025, casos = c(14, 3, 1, 6, 2, 0))
} else {
  casos <- utils::read.csv(archivo_casos, colClasses = c(dpa_parroq = "character"))
}
casos$dpa_parroq <- homologar_parroquia(casos$dpa_parroq)   # completa ceros y convierte urbanas/CONALI

# ---- 2. Tasas parroquiales ------------------------------------------------------
tasas <- pob_tasa(casos, "casos", nivel = "parroquia", por = por)
nombres <- poblacion("parroquia", anio = unique(casos$anio)[1])
i <- match(tasas$dpa_parroq, nombres$dpa_parroq)
tasas$parroquia  <- nombres$parroquia[i]
tasas$dpa_canton <- nombres$dpa_canton[i]
tasas$canton     <- nombres$canton[i]
tasas$tasa <- round(tasas$tasa, 1)
print(tasas[order(-tasas$tasa), c("dpa_parroq", "parroquia", "canton", "anio", "casos", "poblacion", "tasa")],
      row.names = FALSE)

# ---- 3. Tasa cantonal: sumar primero numeradores y denominadores ----------------
canton <- stats::aggregate(cbind(casos, poblacion) ~ dpa_canton + canton + anio, data = tasas, FUN = sum)
canton$tasa <- round(canton$casos / canton$poblacion * por, 1)
print(canton, row.names = FALSE)

# Con pocos casos la tasa parroquial es inestable: muestra también los casos y,
# si hace falta, agrupa varios años o usa intervalos de confianza exactos.
tasas$li95 <- round(stats::qchisq(0.025, 2 * tasas$casos) / 2 / tasas$poblacion * por, 1)
tasas$ls95 <- round(stats::qchisq(0.975, 2 * (tasas$casos + 1)) / 2 / tasas$poblacion * por, 1)

utils::write.csv(tasas, archivo_salida, row.names = FALSE)
message("Guardado: ", normalizePath(archivo_salida),
        "\nLas cifras parroquiales son estimaciones de pobecu, no proyecciones oficiales del INEC.")
