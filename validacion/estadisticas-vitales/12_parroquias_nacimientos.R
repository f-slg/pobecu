# ==============================================================================
# Paso 6. Nacimientos registrados por parroquia
# ==============================================================================
# Pregunta: dentro de cada cantón, ¿las parroquias reciben la parte de los
# nacimientos que les asigna la estimación parroquial de pobecu?
#
# Hoy los escenarios aplican a cada parroquia el factor de su cantón: suponen
# que la caída de la fecundidad es igual en todas las parroquias del cantón.
# El tabulado 3.1.25 de Nacidos Vivos (2023, 2024 y 2025) da los nacimientos
# por parroquia de residencia de la madre. Para cada parroquia p del cantón c
# y cada año t:
#   s_reg = nacimientos de p en t / nacimientos de c en t
#   s_est = población de 0-4 años de p en t / la de c (pob_parroquias)
#   r     = s_reg / s_est   (1 = la estimación reparte como el registro)
# Para no sobrerreaccionar en parroquias pequeñas, r se contrae hacia 1:
#   r_aj = (nacimientos + a) / (esperados + a),  esperados = s_est * nac. de c
# con a = 20 nacimientos, y se reescala para que el cantón no cambie. La
# referencia es 2025. Si el cociente ya se aparta de 1 en 2023 (el
# año siguiente al censo) y no cambia después, la diferencia viene del
# registro (residencia declarada), no de una caída distinta de la fecundidad.
#
# Ejecutar desde la raíz del repositorio (segundos):
#   Rscript validacion/estadisticas-vitales/12_parroquias_nacimientos.R
# Usa insumos/env.xlsx (de 01) y descarga los tabulados de 2023 y 2024.
# ==============================================================================

suppressPackageStartupMessages({
  library(readxl)
  pkgload::load_all(".", quiet = TRUE)
})

dir_base <- "validacion/estadisticas-vitales"
dir_res  <- file.path(dir_base, "resultados")
anio_ref <- 2025L
a_prior  <- 20

# 1. Nacimientos por parroquia de residencia (tabulado 3.1.25) ----------------
archivos <- c("2023" = "env_2023.xlsx", "2024" = "env_2024.xlsx", "2025" = "env.xlsx")
url_base <- paste0("https://www.ecuadorencifras.gob.ec/documentos/web-inec/",
                   "Poblacion_y_Demografia/Nacimientos_Defunciones")
norm <- function(s) gsub("[^a-z0-9]", "", iconv(tolower(trimws(s)), "UTF-8", "ASCII//TRANSLIT"))
d <- pobecu::dpa_pob
k3 <- paste(norm(d$provincia), norm(d$canton), norm(d$parroquia))
kp <- paste(norm(d$provincia), norm(d$parroquia))
unico <- !(duplicated(kp) | duplicated(kp, fromLast = TRUE))
# Parroquias con otro nombre o creadas después del Censo 2022: a la parroquia
# censal que las contiene (o a la cabecera cantonal)
manual <- c("ibarra|lacarolina" = "100153",      # Carolina
            "rocafuerte|sosote" = "131250",       # creada desde Rocafuerte
            "cayambe|juanmontalvo" = "170250",    # parroquia urbana de Cayambe
            "shushufindi|lamagdalena" = "210450",
            "shushufindi|laprimavera" = "210450",
            "guayaquil|090151" = "090150")        # parroquia urbana de Guayaquil

# Cantón por nombre dentro de la provincia (sin paréntesis; "Quito" está en
# "Distrito Metropolitano De Quito")
cantones <- unique(d[, c("dpa_canton", "canton", "provincia")])
cantones$k <- paste(norm(cantones$provincia), norm(sub("\\(.*", "", cantones$canton)))
codigo_canton <- function(provincia, canton) {
  k <- paste(norm(provincia), norm(sub("\\(.*", "", canton)))
  out <- cantones$dpa_canton[match(k, cantones$k)]
  out[is.na(out) & k == "pichincha quito"] <- "1701"   # "Puerto Quito" también contiene "quito"
  for (i in which(is.na(out))) {
    m <- cantones$dpa_canton[norm(cantones$provincia) == norm(provincia[i]) &
                               grepl(norm(sub("\\(.*", "", canton[i])), norm(cantones$canton), fixed = TRUE)]
    if (length(m) == 1) out[i] <- m
  }
  out
}

leer_nacimientos <- function(anio) {
  archivo <- file.path(dir_base, "insumos", archivos[[as.character(anio)]])
  if (!file.exists(archivo)) {
    download.file(sprintf("%s/%d/Tabulados_series_historicas_ENV_EDF_%d.xlsx", url_base, anio, anio),
                  archivo, mode = "wb", quiet = TRUE)
  }
  x <- as.data.frame(suppressMessages(read_excel(archivo, sheet = "3.1.25", col_names = FALSE)))
  enc <- paste(x[2, ], x[3, ])
  edades <- which(grepl("^[0-9]+$", trimws(as.character(unlist(x[3, ])))))
  col_total <- which(grepl("^Total", trimws(as.character(unlist(x[2, ])))))
  x <- x[-(1:3), ]
  nacimientos <- if (length(col_total)) suppressWarnings(as.numeric(x[[col_total[1]]])) else
    rowSums(sapply(x[, edades], function(v) suppressWarnings(as.numeric(v))), na.rm = TRUE)
  x <- data.frame(provincia = x[[1]], canton = x[[2]], parroquia = x[[3]], nacimientos = nacimientos)
  # Provincia y cantón solo en la primera fila de cada grupo (2023 y 2024)
  for (j in c("provincia", "canton")) {
    v <- x[[j]]
    for (i in seq_along(v)[-1]) if (is.na(v[i])) v[i] <- v[i - 1]
    x[[j]] <- v
  }
  x <- x[!is.na(x$nacimientos) & !is.na(x$parroquia) & !grepl("^Total", x$parroquia) &
           !grepl("^(Total|Nacional)", x$provincia), ]
  exterior <- norm(x$provincia) == "exterior"
  x$dpa_canton <- codigo_canton(x$provincia, x$canton)
  # Parroquia: cantón + nombre; si no, provincia + nombre cuando es única. Se
  # prueban variantes del nombre: completo, antes de la coma o del paréntesis
  # ("Checa (Chilpa)") y dentro del paréntesis ("Velasco Ibarra (El Empalme)")
  k_c <- paste(d$dpa_canton, norm(d$parroquia))
  variantes_nombre <- list(
    function(v) v,
    function(v) sub("\\s*[(,].*$", "", v),
    function(v) ifelse(grepl("\\(", v), sub("^.*\\(\\s*(cab\\. en )?([^)]*)\\).*$", "\\2", v, ignore.case = TRUE), NA))
  x$dpa_parroq <- NA_character_
  for (fn in variantes_nombre) {
    f <- is.na(x$dpa_parroq); nom <- norm(fn(x$parroquia[f]))
    x$dpa_parroq[f] <- d$dpa_parroq[match(paste(x$dpa_canton[f], nom), k_c)]
  }
  for (fn in variantes_nombre) {
    f <- is.na(x$dpa_parroq); nom <- norm(fn(x$parroquia[f]))
    x$dpa_parroq[f] <- d$dpa_parroq[unico][match(paste(norm(x$provincia[f]), nom), kp[unico])]
  }
  # Aproximado dentro del cantón, entre las parroquias rurales ("Gral. Pedro J.
  # Montero (Boliche)" frente a "General Pedro J. Montero")
  abrev <- function(v) {
    v <- gsub("\\bgral\\.?", "general", v, ignore.case = TRUE)
    v <- gsub("\\bcrnel\\.?", "coronel", v, ignore.case = TRUE)
    v <- gsub("\\bdr\\.?", "doctor", v, ignore.case = TRUE)
    norm(sub("\\s*[(,].*$", "", v))
  }
  rurales <- d[d$tipo == "parroquia rural", ]
  for (i in which(is.na(x$dpa_parroq) & !is.na(x$dpa_canton))) {
    cand <- rurales[rurales$dpa_canton == x$dpa_canton[i], ]
    if (!nrow(cand)) next
    m <- agrep(abrev(x$parroquia[i]), norm(cand$parroquia), max.distance = 0.15, value = FALSE)
    if (length(m) == 1) x$dpa_parroq[i] <- cand$dpa_parroq[m]
  }
  # "…, cabecera cantonal": la cabecera de su cantón
  cab <- is.na(x$dpa_parroq) & grepl("cabecera cantonal", x$parroquia, ignore.case = TRUE)
  x$dpa_parroq[cab] <- paste0(x$dpa_canton[cab], "50")
  # Códigos en lugar de nombres (parroquias urbanas o posteriores al censo)
  cod <- is.na(x$dpa_parroq) & grepl("^[0-9]{6}$", x$parroquia)
  x$dpa_parroq[cod] <- homologar_parroquia(x$parroquia[cod])
  clave <- paste(sub("\\(.*", "", norm(x$canton)), norm(x$parroquia), sep = "|")
  i <- clave %in% names(manual)
  x$dpa_parroq[i] <- manual[clave[i]]
  # Resto con cantón conocido: parroquias urbanas, que forman la cabecera
  resto <- (is.na(x$dpa_parroq) | !x$dpa_parroq %in% d$dpa_parroq) & !is.na(x$dpa_canton) & !exterior
  cabecera <- d$dpa_parroq[d$tipo == "cabecera cantonal"][match(x$dpa_canton[resto],
                                                               d$dpa_canton[d$tipo == "cabecera cantonal"])]
  x$dpa_parroq[resto] <- cabecera
  sin_par <- is.na(x$dpa_parroq) | !x$dpa_parroq %in% d$dpa_parroq
  cat(sprintf("%d: %d nacimientos; en el exterior: %d; a la cabecera (urbanas): %d en %d filas; sin parroquia: %d\n",
              anio, sum(x$nacimientos), sum(x$nacimientos[exterior]), sum(x$nacimientos[resto]),
              sum(resto), sum(x$nacimientos[sin_par & !exterior])))
  if (any(sin_par & !exterior)) print(x[sin_par & !exterior, 1:4], row.names = FALSE)
  x <- x[!sin_par, ]
  n <- aggregate(nacimientos ~ dpa_parroq, data = x, FUN = sum)
  n$anio <- anio
  attr(n, "urbanas") <- x[resto, c("canton", "parroquia", "nacimientos")]
  n
}
nac <- do.call(rbind, lapply(as.integer(names(archivos)), leer_nacimientos))

# 2. Comparación con la estimación parroquial ----------------------------------
comparar <- function(anio, n) {
  p <- pobecu::pob_parroquias
  p <- p[p$anio == anio & p$area == "total" & p$grupo_edad == "0-4", ]
  p <- aggregate(poblacion ~ dpa_parroq, data = p, FUN = sum)
  names(p)[2] <- "pob_0_4"
  p$dpa_parroq <- as.character(p$dpa_parroq)
  r <- merge(d[, c("dpa_parroq", "parroquia", "tipo", "dpa_canton", "canton", "provincia")],
             p, by = "dpa_parroq")
  r <- merge(r, n[, c("dpa_parroq", "nacimientos")], by = "dpa_parroq", all.x = TRUE)
  r$nacimientos[is.na(r$nacimientos)] <- 0
  tot <- aggregate(cbind(nac_c = nacimientos, pob_c = pob_0_4) ~ dpa_canton, data = r, FUN = sum)
  r <- merge(r, tot, by = "dpa_canton")
  r$s_reg <- r$nacimientos / r$nac_c
  r$s_est <- r$pob_0_4 / r$pob_c
  r$esperados <- r$s_est * r$nac_c
  r$r <- r$s_reg / r$s_est
  r$r_aj <- (r$nacimientos + a_prior) / (r$esperados + a_prior)
  # Reescalar: dentro del cantón, sum(s_est * r_aj) = 1
  r$r_aj <- r$r_aj / ave(r$s_est * r$r_aj, r$dpa_canton, FUN = sum)
  r$unica <- r$pob_c == r$pob_0_4               # cantón de una sola parroquia
  r$anio <- anio
  r[order(r$dpa_parroq), ]
}
anios <- sort(unique(nac$anio))
todos <- do.call(rbind, lapply(anios, function(a) comparar(a, nac[nac$anio == a, ])))
# Referencia: 2025. En 2023 y 2024 el cuadro lista las parroquias urbanas por
# separado y algunas parroquias rurales tienen cifras incoherentes con 2025
# (Eloy Alfaro, Chone: 775 nacimientos en 2023 y 47 en 2025; San Carlos,
# Quevedo: 971 y 180); se usan solo para la tendencia agregada.
r <- comparar(anio_ref, nac[nac$anio == anio_ref, ])
r$anio <- NULL

cat("\nCociente registro / estimación por tipo de parroquia y año (cantones con más de una):\n")
v_t <- todos[!todos$unica, ]
tipo_anio <- aggregate(cbind(nacimientos, esperados) ~ tipo + anio, data = v_t, FUN = sum)
tipo_anio$cociente <- round(tipo_anio$nacimientos / tipo_anio$esperados, 3)
print(reshape(tipo_anio[, c("tipo", "anio", "cociente")], idvar = "tipo",
              timevar = "anio", direction = "wide"), row.names = FALSE)
# Estabilidad: correlación del log del cociente entre años (parroquias con
# al menos 50 nacimientos esperados)
w <- reshape(v_t[v_t$esperados >= 50, c("dpa_parroq", "anio", "r_aj")],
             idvar = "dpa_parroq", timevar = "anio", direction = "wide")
w <- w[stats::complete.cases(w), ]
cat("\nCorrelación de log(r_aj) entre años (", nrow(w), " parroquias):\n", sep = "")
print(round(cor(log(w[, -1])), 2))

# 3. Resumen (2025) ------------------------------------------------
v <- r[!r$unica, ]
cat(sprintf("\nParroquias: %d (en cantones de más de una parroquia: %d)\n", nrow(r), nrow(v)))
cat("Cociente ajustado r_aj (registro / estimación), parroquias de cantones con más de una:\n")
print(round(quantile(v$r_aj, c(0, 0.05, 0.25, 0.5, 0.75, 0.95, 1)), 2))
cat(sprintf("Fuera de 0,8-1,25: %d parroquias (%.1f %% de los menores de 5 años)\n",
            sum(v$r_aj < 0.8 | v$r_aj > 1.25),
            100 * sum(v$pob_0_4[v$r_aj < 0.8 | v$r_aj > 1.25]) / sum(r$pob_0_4)))
por_tipo <- aggregate(cbind(nacimientos, esperados) ~ tipo, data = v, FUN = sum)
por_tipo$cociente <- por_tipo$nacimientos / por_tipo$esperados
cat("\nPor tipo de parroquia (cantones con más de una):\n"); print(por_tipo, digits = 3)
cat("\nMayores diferencias (parroquias con al menos 100 nacimientos esperados):\n")
g <- v[v$esperados >= 100, ]
g <- g[order(-abs(log(g$r_aj))), c("parroquia", "canton", "tipo", "nacimientos", "esperados", "r", "r_aj")]
print(head(g, 15), digits = 3, row.names = FALSE)

write.csv(r, file.path(dir_res, "parroquias_nacimientos.csv"), row.names = FALSE)
write.csv(todos, file.path(dir_res, "parroquias_nacimientos_anual.csv"), row.names = FALSE)
cat("\nResultados en", file.path(dir_res, "parroquias_nacimientos.csv"), "\n")
