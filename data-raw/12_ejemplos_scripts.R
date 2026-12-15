# Desde la raíz del repositorio: Rscript data-raw/12_ejemplos_scripts.R
# Ejecuta los scripts de inst/scripts con su configuración por defecto y guarda
# lo que muestra GUIA.md en la sección "Ejemplos de los scripts":
#   - figuras en man/figures/README-script-*.png
#   - salidas de consola en data-raw/ejemplos-scripts/*.txt
# Volver a ejecutarlo cuando cambie un script o los datos; luego 08_generar_guia.R.
pkgload::load_all(quiet = TRUE)
if (file.exists("data-raw/release/pobecu_edad_simple.rds")) {
  pobecu::pobecu_usar_carpeta("data-raw/release")
}
raiz <- normalizePath(".")
dir_txt <- file.path(raiz, "data-raw", "ejemplos-scripts")
dir.create(dir_txt, showWarnings = FALSE)
figura <- function(g, nombre, w = 10, h = 5.5) {
  ggplot2::ggsave(file.path(raiz, "man", "figures", paste0("README-script-", nombre, ".png")),
                  g, width = w, height = h, dpi = 110, bg = "white")
}

# Ejecuta un script en una carpeta temporal y devuelve su entorno; guarda la
# salida de consola (sin los mensajes) recortada a `max_lineas`.
correr <- function(script, max_lineas = 40) {
  tmp <- tempfile("script_"); dir.create(tmp)
  viejo <- setwd(tmp); on.exit(setwd(viejo))
  env <- new.env(parent = globalenv())
  viejas <- options(width = 160); on.exit(options(viejas), add = TRUE)
  grDevices::pdf(NULL)
  salida <- utils::capture.output(suppressMessages(
    sys.source(file.path(raiz, "inst", "scripts", script), envir = env)))
  grDevices::dev.off()
  if (length(salida) > max_lineas) {
    salida <- c(salida[seq_len(max_lineas)], sprintf("# ... (%d líneas más)", length(salida) - max_lineas))
  }
  writeLines(salida, file.path(dir_txt, sub("\\.R$", ".txt", script)), useBytes = TRUE)
  env$.carpeta <- tmp
  env
}

e1 <- correr("01_coberturas_vacunacion.R", 6)
figura(e1$g, "01", h = 4)

correr("02_tasas_parroquiales.R", 30)
correr("06_tasa_ajustada_edad.R", 10)

e3 <- correr("03_escenarios_territorio.R", 8)
figura(e3$g, "03")

e4 <- correr("04_exportar_poblacion.R")
# El script 04 informa con message(); se resume lo que exporta.
writeLines(c(sprintf("%-10s %7d filas", names(e4$tablas), vapply(e4$tablas, nrow, 1L)),
             "", "Primeras filas de la tabla provincial:",
             utils::capture.output(print(utils::head(e4$tablas$provincia, 6), row.names = FALSE))),
           file.path(dir_txt, "04_exportar_poblacion.txt"), useBytes = TRUE)

e5 <- correr("05_menores_un_anio.R", 24)
for (f in c("serie", "por_provincia")) {
  file.copy(file.path(e5$.carpeta, "menores_1_anio", paste0(f, "_Ecuador.png")),
            file.path(raiz, "man", "figures", paste0("README-script-05-", f, ".png")), overwrite = TRUE)
}
message("Ejemplos de los scripts actualizados.")
