# Nicho climático del gusano cogollero: qué puede y qué no puede decir el modelo

**Luis Alberto Castillo Sanabria**

## Resumen

El gusano cogollero (*Spodoptera frugiperda*) es una plaga americana del maíz que se detectó en África en 2016 (Goergen et al., 2016) y después se extendió a Asia y Oceanía. Early et al. (2018) ofrecen otra proyección mundial. Un [modelo publicado en 2022](https://rpubs.com/lcastillo21_/978925) obtuvo un AUC de 0,98. Aquí se muestra que ese valor se debía a la forma de elegir los puntos de comparación: la latitud sola, sin modelo, da 0,997.

Se ajustó un modelo nuevo con 14.988 registros de GBIF, separando las zonas donde la plaga vive todo el año de aquellas a las que solo migra. Al probarlo en la zona invadida, que no se usó en el ajuste, alcanzó un AUC de 0,90. Es mejor que el modelo con todos los registros (0,86), pero no supera a la simple cercanía al ecuador (0,94).

**Cómo leer el AUC.** Es la probabilidad de que el modelo dé un valor más alto a un sitio con la plaga que a uno de comparación. 0,5 equivale al azar y 1 es perfecto.

## 1. Por qué el resultado de 2022 era engañoso

El modelo de 2022 usó presencias de toda América, desde Canadá hasta Argentina. Los puntos de comparación, en cambio, salieron de un recuadro pequeño entre Ecuador, Colombia y el norte de Perú.

![AUC de 2022](../figuras/fig01_auc.png)

*Figura 1. AUC publicado, AUC repetido con datos actuales y AUC de una regla sin modelo.*

Casi todas las presencias están fuera del recuadro. Para acertar bastaba con distinguir los sitios lejanos del ecuador de los cercanos. Una regla que solo mira la latitud ordena bien el 99,7 % de las parejas de sitios, sin saber nada de la plaga.

Los puntos de comparación deben salir de la misma región que las presencias y tener el mismo sesgo de muestreo (Phillips et al., 2009). Por eso aquí se tomaron de celdas donde alguien registró alguna polilla de la misma familia, Noctuidae.

## 2. Presencia no significa residencia

El gusano cogollero no soporta inviernos fríos. En Estados Unidos sobrevive el invierno solo en el sur de Florida y de Texas, y desde allí migra al norte cada año (Tessnow et al., 2023). El límite invernal está cerca de 28 a 29° N (Garcia et al., 2018).

Los registros de GBIF muestran ese ciclo.

![Estacionalidad](../figuras/fig02_estacionalidad.png)

*Figura 2. Frecuencia mensual de la plaga frente a todas las polillas Noctuidae.*

Entre 25 y 29° N la plaga aparece todos los meses. Al norte de 35° N, solo 2 de 3.131 registros son de diciembre, enero o febrero. Entre 29 y 35° N quedan adultos en diciembre y enero, y casi desaparecen de febrero a abril.

De las 2.130 celdas con la plaga en América, 1.386 (65 %) están al norte de 29° N. Un modelo que las incluya aprende que los inviernos fríos son adecuados. Por eso se ajustaron dos modelos: uno con todos los registros y otro solo con las 744 celdas al sur de ese límite.

## 3. Prueba en la zona invadida

Los modelos se ajustaron solo con América. África, Asia y Oceanía sirvieron de examen, con 620 celdas ocupadas (incluidas unas pocas de Europa). Los mismos sitios se evaluaron con dos reglas sin modelo: la temperatura mínima del mes más frío y la cercanía al ecuador.

![Prueba](../figuras/fig04_prueba.png)

*Figura 3. AUC en la zona invadida, con intervalos del 95 %.*

| Regla | Toda la zona | A menos de 35° de latitud |
|---|---:|---:|
| Modelo, solo residentes | 0,90 (0,84-0,93) | 0,70 (0,58-0,76) |
| Modelo, todos los registros | 0,86 (0,78-0,90) | 0,66 (0,52-0,75) |
| Solo temperatura mínima | 0,90 (0,85-0,93) | 0,67 (0,59-0,72) |
| Solo cercanía al ecuador | 0,94 (0,89-0,96) | 0,80 (0,68-0,85) |

*Tabla 1. AUC e intervalo del 95 %.*

Hay tres lecturas:

1. **Separar a los migrantes ayuda.** La mejora es de 0,04 (intervalo: 0,02 a 0,09). Dentro de los trópicos y subtrópicos va en el mismo sentido, pero no es concluyente (−0,01 a 0,10).
2. **El modelo distingue bien el frío del calor, y poco más.** Dentro de la zona cálida su AUC baja a 0,70.
3. **No supera a la cercanía al ecuador.** La diferencia es clara en las dos comparaciones.

Una explicación posible es que los registros de la zona invadida reflejan también dónde se vigila la plaga. Más de la mitad de las celdas (350 de 620) están en África oriental. Con estos datos no se puede separar ese efecto del clima.

Con el umbral elegido, el modelo de residentes reconoce el 78 % de las celdas invadidas y marca como aptas el 13 % de las de comparación. El modelo con todos los registros reconoce el 91 %, pero marca el 32 %.

## 4. Mapa de similitud climática

![Mapa mundial](../figuras/fig03_mundo.png)

*Figura 4. Idoneidad climática para residir todo el año, según el modelo de residentes.*

Entre los países de más de 50.000 km², los valores medios más altos están en Bangladés (0,77), Laos (0,73), Malaui (0,68), Tanzania (0,67) y Mozambique (0,67). En Estados Unidos solo es apto el 1,8 % del territorio, lo que concuerda con el refugio invernal conocido. En España es el 2,7 %.

El 12 % de la tierra tiene climas que el modelo nunca vio al ajustarse. Allí el valor es una extrapolación.

## 5. Colombia

![Colombia](../figuras/fig05_colombia.png)

*Figura 5. Idoneidad en Colombia y promedio por clase de temperatura.*

| Temperatura media anual | Área (km²) | Idoneidad media | Área apta |
|---|---:|---:|---:|
| Menos de 12 °C | 40.194 | 0,04 | 0 % |
| 12 a 17 °C | 62.997 | 0,27 | 1 % |
| 17 a 24 °C | 158.231 | 0,53 | 84 % |
| Más de 24 °C | 954.675 | 0,43 | 45 % |

*Tabla 2. Idoneidad en Colombia según la temperatura.*

El 48 % del país supera el umbral. Este resultado pide cautela: GBIF solo tiene 5 registros de la plaga en Colombia. Un valor bajo en tierra caliente no significa ausencia, porque el modelo mide parecido con los sitios donde hay registros.

## Conclusiones

1. Un AUC alto no prueba que un modelo sirva. Hay que compararlo con una regla simple y probarlo en otra región.
2. En una plaga migratoria, los registros deben separarse en residentes y migrantes antes de modelar el clima.
3. Con temperatura y lluvia a esta escala, el modelo separa zonas frías y cálidas, pero no predice bien dónde está la plaga dentro de los trópicos.
4. Para Colombia hacen falta registros de campo. Con cinco no se puede validar ningún mapa.

## Limitaciones

- El modelo no incluye cultivos hospedantes, riego, vientos ni enemigos naturales.
- El límite de 29° N es una simplificación: cambia con la temperatura de cada invierno.
- Los registros de GBIF dependen de dónde hay observadores.
- El clima usado es el promedio de 1970 a 2000.
- Las celdas miden unos 18 km de lado en el ecuador. En la montaña, cada una mezcla climas distintos.

## Referencias

- Garcia, A. G., et al. (2018). *Journal of Economic Entomology*, 111(1), 120-126. https://doi.org/10.1093/jee/tox329
- Goergen, G., et al. (2016). *PLOS ONE*, 11(10), e0165632. https://doi.org/10.1371/journal.pone.0165632
- Early, R., et al. (2018). *NeoBiota*, 40, 25-50. https://doi.org/10.3897/neobiota.40.28165
- Phillips, S. J., et al. (2009). *Ecological Applications*, 19(1), 181-197. https://doi.org/10.1890/07-2153.1
- Tessnow, A. E., et al. (2023). *Frontiers in Insect Science*, 3, 1104793. https://doi.org/10.3389/finsc.2023.1104793
