# ==============================================================================
# Funciones compartidas de los escenarios ajustados por nacimientos
# (02_escenario_nacimientos.R y 03_fecundidad.R)
# ==============================================================================

anio_inicio_ajuste <- 2023   # primera cohorte que se corrige
anios_covid        <- 2020:2021

# Proyección INEC en edades simples desde `desde`, por nivel, código, año, edad
# (y sexo si se pide). Unos años traen "total" y otros solo "urbana" y "rural":
# se usa "total" si existe y, si no, la suma.
leer_pob_inec <- function(desde = anio_inicio_ajuste, por_sexo = FALSE,
                          ruta = "data-raw/build/inec_edad_simple.rds") {
  inec <- readRDS(ruta)
  claves <- c("nivel", "codigo", "anio", "edad", if (por_sexo) "sexo")
  pob <- inec$datos %>%
    filter(anio >= desde) %>%
    group_by(nivel, codigo, anio) %>%
    filter(if (any(area == "total")) area == "total" else area %in% c("urbana", "rural")) %>%
    group_by(across(all_of(claves))) %>%
    summarise(pob_inec = sum(poblacion), .groups = "drop")
  list(pob = pob, nombres = inec$nombres)
}

# Factor de una cohorte de edad a al 30 de junio del año t: nació entre
# jul(t-a-1) y jun(t-a) -> promedio de r de esos dos años (1 antes del ajuste).
factor_cohorte <- function(t, a, r_tab) {
  r_de <- function(y) {
    v <- r_tab$r[match(y, r_tab$anio)]
    ifelse(y < anio_inicio_ajuste, 1, v)
  }
  (r_de(t - a - 1) + r_de(t - a)) / 2
}

# Escenario completo. r_nac: (anio, r); r_prov: (codigo, anio, r).
# Provincias: r propio, reescaladas por año y edad al total nacional ajustado.
# Cantones: heredan el factor provincial por año y edad.
construir_escenario <- function(pob, r_nac, r_prov) {
  esc_nac <- pob %>%
    filter(nivel == "nacional") %>%
    mutate(f = factor_cohorte(anio, edad, r_nac),
           pob_ajustada = pob_inec * f)

  esc_prov <- pob %>%
    filter(nivel == "provincia") %>%
    group_by(codigo) %>%
    group_modify(~ {
      r_tab <- r_prov %>% filter(codigo == .y$codigo) %>% select(anio, r)
      mutate(.x, f_bruto = factor_cohorte(anio, edad, r_tab))
    }) %>%
    ungroup() %>%
    mutate(pob_bruta = pob_inec * f_bruto) %>%
    left_join(esc_nac %>% select(anio, edad, nac_ajustada = pob_ajustada), by = c("anio", "edad")) %>%
    group_by(anio, edad) %>%
    mutate(pob_ajustada = pob_bruta * nac_ajustada / sum(pob_bruta)) %>%
    ungroup() %>%
    mutate(f = pob_ajustada / pob_inec) %>%
    select(-f_bruto, -pob_bruta, -nac_ajustada)

  esc_can <- pob %>%
    filter(nivel == "canton") %>%
    mutate(cod_prov = substr(codigo, 1, 2)) %>%
    left_join(esc_prov %>% select(cod_prov = codigo, anio, edad, f),
              by = c("cod_prov", "anio", "edad")) %>%
    mutate(pob_ajustada = pob_inec * f) %>%
    select(-cod_prov)

  # Coherencia: provincias suman al país y cantones a su provincia
  chk <- function(hijos, padres, por) {
    a <- hijos  %>% group_by(across(all_of(por))) %>% summarise(h = sum(pob_ajustada), .groups = "drop")
    b <- padres %>% group_by(across(all_of(por))) %>% summarise(p = sum(pob_ajustada), .groups = "drop")
    max(abs(inner_join(a, b, by = por) %>% mutate(d = h - p) %>% pull(d)))
  }
  stopifnot(
    chk(esc_prov, filter(esc_nac, anio <= max(esc_prov$anio)), c("anio", "edad")) < 1e-6,
    chk(esc_can %>% mutate(codigo = substr(codigo, 1, 2)), esc_prov, c("codigo", "anio", "edad")) < 1e-6,
    all(esc_nac$f[esc_nac$anio - esc_nac$edad < anio_inicio_ajuste - 1] == 1)
  )

  list(nacional = esc_nac, provincia = esc_prov, canton = esc_can)
}

# Totales por unidad y año
totales <- function(d, ...) {
  d %>% group_by(nivel, codigo, anio, ...) %>%
    summarise(pob_inec = sum(pob_inec), pob_ajustada = round(sum(pob_ajustada)), .groups = "drop") %>%
    mutate(diferencia = pob_ajustada - pob_inec,
           dif_pct    = round(diferencia / pob_inec * 100, 2))
}
