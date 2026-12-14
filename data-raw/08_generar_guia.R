# Desde la raíz del repositorio: Rscript data-raw/08_generar_guia.R
# Ejecuta los ejemplos, guarda las figuras y genera Markdown, HTML y R.
pkgload::load_all(quiet = TRUE)
if (file.exists("data-raw/release/pobecu_edad_simple.rds")) {
  pobecu::pobecu_usar_carpeta("data-raw/release")
}
dir.create("inst/examples", recursive = TRUE, showWarnings = FALSE)
for (entrada in c("README.Rmd", "GUIA.Rmd")) {
  rmarkdown::render(entrada, output_format = "github_document", quiet = TRUE,
                    envir = new.env(parent = globalenv()))
}
rmarkdown::render("GUIA.Rmd", output_format = "html_document",
                  output_file = "guia-pobecu.html", quiet = TRUE,
                  envir = new.env(parent = globalenv()))
knitr::purl("GUIA.Rmd", output = "inst/examples/guia-pobecu.R",
            documentation = 2, quiet = TRUE)
# Quita los espacios finales de los archivos generados por knitr.
for (archivo in c("README.md", "GUIA.md", "inst/examples/guia-pobecu.R")) {
  lineas <- readLines(archivo, warn = FALSE, encoding = "UTF-8")
  writeLines(sub("[ \t]+$", "", lineas), archivo, useBytes = TRUE)
}
