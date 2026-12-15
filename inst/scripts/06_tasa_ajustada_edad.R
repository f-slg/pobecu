# pobecu · Ajuste directo por edad para comparar dos cantones
#
# Los casos de Cuenca y Loja son ficticios. La población estándar elegida es
# la proyección del INEC para Ecuador al 30 de junio de 2025, ambos sexos.
# La tasa ajustada compara los cantones con una distribución de edad común.
# Para describir la frecuencia en cada población se utiliza la tasa cruda.
# Método: https://www.cdc.gov/nchs/hus/sources-definitions/age-adjustment.htm
#
# Para abrir una copia editable en RStudio:
# file.copy(system.file("scripts", "06_tasa_ajustada_edad.R", package = "pobecu"), ".")

library(pobecu)

# 1. Cada peso es la fracción de la población nacional en el grupo de edad.
estandar <- poblacion("nacional", anio = 2025, edad = "quinquenal")
estandar$peso <- estandar$poblacion / sum(estandar$poblacion)

# 2. Una fila por cantón, año y edad. Los 21 grupos van de 0-4 a 100+.
# Al usar datos reales, indica los ceros registrados y conserva los faltantes.
casos <- data.frame(
  dpa_canton = rep(c("0101", "1101"), each = nrow(estandar)),
  anio = 2025,
  edad = rep(estandar$edad, 2),
  casos = c(
    12, 8, 9, 10, 15, 19, 21, 25, 31, 36, 40, 43, 47, 51, 49, 43, 36, 21, 12, 5, 2,
     5, 4, 3,  5,  6,  8, 10, 12, 16, 18, 20, 21, 22, 24, 23, 20, 16, 10,  6, 2, 1
  )
)

# 3. Calcular tasas específicas y multiplicarlas por los pesos de la misma edad.
# Evitar un ajuste parcial si falta un grupo o un denominador es cero.
por <- 100000
casos$dpa_canton <- pobecu::formatear_codigo(casos$dpa_canton, "canton")
grupo <- interaction(casos$dpa_canton, casos$anio, drop = TRUE)
if (anyNA(casos) || anyDuplicated(casos[c("dpa_canton", "anio", "edad")]) ||
    any(!casos$edad %in% estandar$edad) || any(table(grupo) != nrow(estandar))) {
  stop("Cada cantón y año requiere un recuento por cada grupo de edad del estándar.")
}
tasas_edad <- pob_tasa(casos, "casos", nivel = "canton", edad = "quinquenal", por = por)
if (any(!is.finite(tasas_edad$tasa))) stop("Revisa las tasas específicas y sus denominadores.")
tasas_edad$peso <- estandar$peso[match(tasas_edad$edad, estandar$edad)]
tasas_edad$aporte <- tasas_edad$tasa * tasas_edad$peso

# 4. Sumar los aportes sin redondear. La tasa cruda usa los totales locales.
resumen <- aggregate(cbind(casos, poblacion, peso, aporte) ~ dpa_canton + anio,
                     data = tasas_edad, FUN = sum)
stopifnot(all(abs(resumen$peso - 1) < 1e-10))
resumen$canton <- dpa_pob$canton[match(resumen$dpa_canton, dpa_pob$dpa_canton)]
resumen$tasa_cruda <- resumen$casos / resumen$poblacion * por
resumen$tasa_ajustada <- resumen$aporte
resumen <- resumen[c("dpa_canton", "canton", "anio", "casos", "poblacion",
                     "tasa_cruda", "tasa_ajustada")]

cat("Casos ficticios. Tasas por 100 000 habitantes. Estándar nacional de 2025.\n")
print(transform(resumen, tasa_cruda = round(tasa_cruda, 2),
                tasa_ajustada = round(tasa_ajustada, 2)), row.names = FALSE)
