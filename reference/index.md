# Package index

## Consultar población

- [`poblacion()`](https://f-slg.github.io/pobecu/reference/poblacion.md)
  : Población por provincia, cantón o parroquia
- [`pob_fuentes()`](https://f-slg.github.io/pobecu/reference/pob_fuentes.md)
  : Fuentes y versión de los datos

## Escenarios ajustados por la fecundidad y la mortalidad registradas

Argumentos `escenario` y `mortalidad` de poblacion(), pob_unir(),
pob_tasa() y pob_mapa(); no son cifras oficiales.

- [`pob_escenarios()`](https://f-slg.github.io/pobecu/reference/pob_escenarios.md)
  : Escenarios ajustados por la fecundidad registrada
- [`pob_mortalidad()`](https://f-slg.github.io/pobecu/reference/pob_mortalidad.md)
  : Escenario de mortalidad registrada

## Escenarios territoriales 1900-2100

- [`pob_ajustar()`](https://f-slg.github.io/pobecu/reference/pob_ajustar.md)
  : Ajustar un modelo territorial de población para 1900-2100
- [`pob_estimar()`](https://f-slg.github.io/pobecu/reference/pob_estimar.md)
  : Reconstruir y proyectar población territorial entre 1900 y 2100

## Tasas y denominadores

- [`pob_unir()`](https://f-slg.github.io/pobecu/reference/pob_unir.md) :
  Unir la población con una tabla propia
- [`pob_tasa()`](https://f-slg.github.io/pobecu/reference/pob_tasa.md) :
  Calcular tasas con la población de pobecu

## Mapas con geoecu

- [`pob_mapa()`](https://f-slg.github.io/pobecu/reference/pob_mapa.md) :
  Mapa con población: capas de geoecu unidas a pobecu
- [`agrupar_unidades()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md)
  [`agrupar_cabeceras()`](https://f-slg.github.io/pobecu/reference/agrupar_unidades.md)
  : Convertir una capa de geoecu a las unidades del Censo 2022

## Datos

Tablas incluidas en el paquete.

- [`pob_nacional`](https://f-slg.github.io/pobecu/reference/pob_inec.md)
  [`pob_provincias`](https://f-slg.github.io/pobecu/reference/pob_inec.md)
  [`pob_cantones`](https://f-slg.github.io/pobecu/reference/pob_inec.md)
  : Población nacional, provincial y cantonal del INEC
- [`pob_parroquias`](https://f-slg.github.io/pobecu/reference/pob_parroquias.md)
  : Población parroquial estimada, 2010-2035
- [`dpa_pob`](https://f-slg.github.io/pobecu/reference/dpa_pob.md) :
  Catálogo de parroquias, cantones y provincias de pobecu

## Códigos y nombres

- [`homologar_parroquia()`](https://f-slg.github.io/pobecu/reference/homologar_parroquia.md)
  : Homologar códigos parroquiales a las unidades del Censo 2022
- [`homologar_canton()`](https://f-slg.github.io/pobecu/reference/homologar_canton.md)
  : Homologar códigos de cantón a las unidades del Censo 2022
- [`buscar_pob()`](https://f-slg.github.io/pobecu/reference/buscar_pob.md)
  : Buscar en el catálogo de pobecu
- [`formatear_codigo()`](https://f-slg.github.io/pobecu/reference/formatear_codigo.md)
  : Formatear códigos DPA
- [`normalizar_nombre()`](https://f-slg.github.io/pobecu/reference/normalizar_nombre.md)
  : Normalizar nombres geográficos

## Datos descargados

- [`pobecu_cache_dir()`](https://f-slg.github.io/pobecu/reference/pobecu_cache_dir.md)
  : Carpeta de caché de pobecu
- [`pobecu_datos_disponibles()`](https://f-slg.github.io/pobecu/reference/pobecu_datos_disponibles.md)
  : ¿Están disponibles los datos por edad simple sin descargar?
- [`pobecu_limpiar_cache()`](https://f-slg.github.io/pobecu/reference/pobecu_limpiar_cache.md)
  : Borrar los datos descargados
- [`pobecu_usar_carpeta()`](https://f-slg.github.io/pobecu/reference/pobecu_usar_carpeta.md)
  : Usar datos desde una carpeta local
