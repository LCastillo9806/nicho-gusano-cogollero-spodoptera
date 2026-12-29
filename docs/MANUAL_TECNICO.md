# Manual técnico

## Requisitos

R 4.1 o posterior, conexión a internet para la descarga y estos paquetes:

```r
install.packages(c("terra", "sf", "maxnet", "jsonlite", "geodata", "rnaturalearth",
                   "rnaturalearthdata", "ggplot2", "patchwork", "ggspatial", "scales"))
```

## Ejecución

```
Rscript R/01_descarga.R
Rscript R/ejecutar_todo.R
```

La descarga se puede interrumpir y repetir: continúa donde quedó. El análisis usa hasta 10 procesos en paralelo.

## Datos

| Dato | Fuente | Uso |
|---|---|---|
| 14.988 registros de la especie | GBIF, clave 5109855 | Presencias |
| 33,5 millones de registros de Noctuidae | GBIF, clave 7015, mapas de densidad | Esfuerzo de muestreo |
| Registros por mes y latitud | GBIF | Estacionalidad |
| Clima a 10 minutos | WorldClim 2.1 | Variables del modelo |

Los registros se consultaron el 29 de diciembre de 2026 y proceden de 69 conjuntos de datos. Una consulta posterior puede dar cifras algo distintas.

La consulta por API no genera DOI. Quien use estos registros en una publicación científica debe solicitar una descarga formal en GBIF y citar su DOI.

## Pasos

| Script | Qué hace | Resultados |
|---|---|---|
| `01_descarga.R` | Descarga registros, esfuerzo y clima | `datos/` |
| `02_datos.R` | Depura los registros y prepara el esfuerzo | `depuracion.csv`, `presencias_celdas.csv`, `estacionalidad.csv` |
| `03_modelo.R` | Repite el AUC de 2022, valida 12 configuraciones y prueba en la zona invadida | `auc_2022.csv`, `validacion_modelos.csv`, `prueba_invadida.csv` |
| `04_prediccion.R` | Mapas, países, Colombia y reglas simples | `idoneidad.tif`, `paises.csv`, `colombia_temperatura.csv`, `reglas_simples.csv`, `respuesta.csv` |
| `05_figuras.R` | Dibuja las cinco figuras | `figuras/`, `estacionalidad_normalizada.csv` |

`idoneidad.tif` se genera al ejecutar; no está en el repositorio.

## Depuración

| Paso | Quedan |
|---|---:|
| Registros descargados | 14.988 |
| Incertidumbre de hasta 20 km, o sin declarar | 14.053 |
| Sin coordenadas enteras | 14.052 |
| En tierra y con clima | 14.051 |
| Celdas distintas | 2.750 |

## Decisiones

- **Variables.** Temperatura máxima y mínima (bio5, bio6), lluvia del mes más lluvioso (bio13) y estacionalidad de la lluvia (bio15). La correlación más alta entre ellas es 0,57.
- **Puntos de comparación.** 5.000 celdas de América con registros de Noctuidae y sin la especie.
- **Validación.** Cinco grupos de bloques de 10°, para que los sitios de prueba no sean vecinos de los de ajuste.
- **Configuración.** Se probaron dos familias de curvas y tres niveles de suavizado para cada juego de datos. Se eligió el mayor AUC.
- **AUC dentro de América.** Vale 0,94 para residentes y 0,74 para todos los registros. No son comparables entre sí, porque cada uno se evalúa con presencias distintas. La comparación válida es la de la zona invadida.
- **Umbral.** El valor que deja fuera el 10 % de las presencias usadas en el ajuste.
- **Intervalos.** Los de `reglas_simples.csv` remuestrean bloques de 10° y son los que cita el informe. Los de `prueba_invadida.csv` remuestrean celdas sueltas y resultan demasiado estrechos.

## Comprobaciones

El código se detiene si:

- el mapa guardado no coincide con el calculado;
- el título de una figura deja de cumplirse con los datos.

Además, `02_datos.R` informa de cuántas presencias caen en celdas con registros de Noctuidae: el 96,4 %. Eso confirma que los mapas de densidad están bien situados.

## Cambios respecto a 2022

| Aspecto | 2022 | Ahora |
|---|---|---|
| Registros | 6.025 | 14.988 |
| Puntos de comparación | Recuadro del noroccidente de Sudamérica | Celdas con polillas de la misma familia |
| Migración | No se consideró | Modelo solo con zonas de residencia |
| Validación | Partición al azar | Bloques de 10° y otra región |
| Comparación con reglas simples | No | Sí |
| Programa | Maxent (Java) | `maxnet`, en R |
