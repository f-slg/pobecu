# Ejercicios resueltos del README en inglés.
#
# README.en.md se escribe a mano, pero sus ejercicios se ejecutan: este script
# genera data-raw/ejercicios_en.Rmd y coloca el resultado en README.en.md, entre
# las marcas <!-- exercises:start --> y <!-- exercises:end -->. La versión en
# español está en README.Rmd (data-raw/08_generar_guia.R); si cambia una, hay
# que cambiar la otra.
#
# Se ejecuta desde la raíz del repositorio: Rscript data-raw/14_ejercicios_en.R

pkgload::load_all(quiet = TRUE)
if (file.exists("data-raw/release/pobecu_edad_simple.rds")) {
  pobecu::pobecu_usar_carpeta("data-raw/release")
}
salida <- tempfile(fileext = ".md")
knitr::knit("data-raw/ejercicios_en.Rmd", output = salida, quiet = TRUE,
            envir = new.env(parent = globalenv()))
ejercicios <- sub("[ \t]+$", "", readLines(salida, encoding = "UTF-8"))
ejercicios <- sub("^```r$", "``` r", ejercicios)
while (!nzchar(ejercicios[1])) ejercicios <- ejercicios[-1]

readme <- readLines("README.en.md", encoding = "UTF-8")
ini <- which(readme == "<!-- exercises:start -->")
fin <- which(readme == "<!-- exercises:end -->")
stopifnot(length(ini) == 1, length(fin) == 1, fin > ini,
          !any(grepl("^#> Error|^## Error", ejercicios)))
writeLines(c(readme[seq_len(ini)], "", ejercicios, "", readme[fin:length(readme)]),
           "README.en.md", useBytes = TRUE)
