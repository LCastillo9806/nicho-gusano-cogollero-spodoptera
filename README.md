# Nicho climático del gusano cogollero (*Spodoptera frugiperda*)

Revisión de un modelo de distribución publicado en RPubs en 2022, con 14.988 registros de GBIF y clima de WorldClim. Explica por qué su buena calificación era engañosa, separa las zonas donde la plaga vive todo el año de aquellas a las que solo migra, y prueba el modelo en África, Asia y Oceanía. Código reproducible en R.

![Mapa mundial](figuras/fig03_mundo.png)

## Qué encontró

1. **El AUC de 0,98 publicado era engañoso.** Las presencias eran de toda América y la comparación, de un recuadro en el noroccidente de Sudamérica. Usar solo la latitud, sin modelo, da 0,997.
2. **Dos de cada tres celdas con la plaga en América son zonas de migración.** Al norte de 35° N hay 2 registros de invierno entre 3.131.
3. **Quitar los registros migratorios mejora la predicción.** En la zona invadida, el AUC sube de 0,86 a 0,90.
4. **Aun así, el modelo no supera a una regla simple.** La cercanía al ecuador, sola, alcanza 0,94. El mapa sirve para comparar climas, no para anunciar dónde aparecerá la plaga.
5. **En Colombia, el clima más favorable está entre 17 y 24 °C.** Las zonas de menos de 12 °C quedan fuera.

![Prueba en la zona invadida](figuras/fig04_prueba.png)

## Documentos

- Informe: [Markdown](docs/INFORME.md) · [PDF](docs/INFORME.pdf)
- Manual técnico: [Markdown](docs/MANUAL_TECNICO.md) · [PDF](docs/MANUAL_TECNICO.pdf)

## Cómo reproducirlo

```
Rscript R/01_descarga.R
Rscript R/ejecutar_todo.R
```

El primer paso descarga los datos y necesita internet. El segundo tarda unos cinco minutos. Los paquetes están en el manual técnico.

## Contenido

| Carpeta | Contenido |
|---|---|
| `R/` | Scripts, numerados en orden de ejecución |
| `resultados/` | Tablas en CSV |
| `figuras/` | Figuras a 300 ppp |
| `docs/` | Informe y manual técnico |

Los datos descargados no se incluyen.

## Fuentes

Registros: [GBIF](https://www.gbif.org), consultados el 29 de diciembre de 2026. Clima: [WorldClim 2.1](https://www.worldclim.org). Casi la mitad de los registros de GBIF tiene licencia CC BY-NC, que no permite el uso comercial.

## Autor

Luis Alberto Castillo Sanabria
