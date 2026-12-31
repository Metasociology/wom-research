# ¿Con cuánta antelación se pueden identificar los artículos que acabarán en cabeza?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Conocer cuántos líderes finales se detectaron pronto deja abierta la comparación de exactitud. También importa cuántos artículos se seleccionaron al principio. Examinamos si las trayectorias sintéticas que respetan los totales anuales y el solapamiento de los grupos superiores reproducen la correlación de rangos de todos los artículos.

## R-G · El 20% superior y los aciertos

Seguimos a Stern (2014), pp. 3–4 y 8–9, tablas 11 y 12. Las cohortes de 2006 incluyen 8715 artículos de economía en 184 revistas y 2983 de ciencia política en 79 revistas. Mantenemos los requisitos de indicadores de revista y el tipo documental artículo. Excluimos revisiones y la cohorte de 1999. Las citas acumuladas en 2006–2012 incluyen el primer año.

De los D líderes de 2012, K estaban entre los E iniciales. La proporción publicada es K/D. La ganancia en aciertos frente a clasificar todos fuera del grupo superior es 2K−E. Resolvemos los empates de citas con un orden fijo de revistas ficticias e incluimos a todos los que sigan empatados. Redondeamos los tamaños nominales del 1, 2, 5, 10 y 20% superior a enteros y las proporciones a tres decimales, con mitades hacia arriba. Mantenemos los tamaños finales nominales y elegimos el menor K compatible.

Conservamos las cuentas acumuladas no decrecientes por artículo, los totales anuales y 60 proporciones. Tres casos varían las citas en torno al corte del 20% superior de 2006. Otros tres distribuyen citas entre varios líderes. En economía, D=1743 y K=889 dan diferencias de +35, 0, −1 artículos. En ciencia política, D=597 y K=302 dan +7, 0, −1. En economía, para 2009, 37586/95771 se redondea a 39.2% y la tabla 1 indica 39.5%. Conservamos los totales. Desconocemos la causa.

## R-F · Asignaciones fijas y dos pasajes

Asignamos rangos medios a los empates de citas y calculamos la correlación de Pearson entre rangos. Para seis series sintéticas por campo comparamos cada año de 2006–2011 con 2012. Hay 12 valores publicados de referencia. Para 2007, en economía y ciencia política respectivamente, la tabla 1 de la p. 4 da 0.729 y 0.723, y el texto de la p. 5 da 0.723 y 0.724. Las asignaciones originales coinciden en 0/72 en ambos casos. El intervalo de un valor publicado p es [p−0.0005, p+0.0005).

## R-P · Emparejar dos años cada vez

Conservamos cada distribución de frecuencias e impedimos descensos. Ordenar ambas listas en el mismo sentido maximiza la correlación. Para minimizarla, recorremos los recuentos finales de menor a mayor y tomamos el mayor recuento inicial admisible. Si antes se asignó uno menor, intercambiar las parejas conserva la admisibilidad y no aumenta el producto escalar.

Con rangos medios, el máximo queda corto en 36 casos de 2006, 2010 y 2011. Los dos mínimos de ciencia política de 2007, 0.723990995865 y 0.723553827515, superan el intervalo de la tabla y caen dentro del intervalo del texto. Construcciones separadas alcanzan 34/72 valores de la tabla o 36/72 del texto. No garantizan una trayectoria que satisfaga varios años o conserve también las proporciones superiores.

Los 46 emparejamientos identificados por trayectoria, año y valor objetivo usan 30 entradas distintas. Las 34 coincidencias con la tabla 1 corresponden a 18 entradas. Las 36 coincidencias al usar los valores de 2007 del texto corresponden a 20. [¿Cuántas veces contamos la misma entrada?](../input-checks/README.es.md#ranks)

## R-B · Empates y cotas inferiores

En orden ascendente usamos rango medio, primera posición empatada, última posición empatada y rango denso. Los máximos quedan cortos en 36, 48, 12, 12 casos respectivamente. Los mínimos exceden el intervalo en 2, 12, 0, 0 casos con la tabla y 0, 12, 0, 0 con el texto. Invertir ambos órdenes intercambia primera y última posición. Solo verificamos construcciones individuales para los rangos medios.

Los z artículos sin citas iniciales empatan. Para los rangos medios finales centrados, B es la suma de cuadrados y C y Q la suma y la suma de cuadrados de los z valores inferiores. Promediar ese bloque conserva el producto escalar máximo. Con estas distribuciones finales sintéticas fijas, la cota de Cauchy–Schwarz que sigue exige al menos 244 artículos citados de economía y 92 de ciencia política en 2006. La condición por sí sola no basta. Desconocemos las asignaciones reales y la función usada por el autor para los empates.

`ρ ≤ √((B−Q+C²/z)/B)   (B>0, z>0)`

## Reproducción y alcance

Ejecute desde la raíz del repositorio con la biblioteca estándar de Python 3.10 o posterior. Se usa el punto decimal. Se rechazan descensos y cambios de frecuencias marginales. Cada fila indica recuento inicial, recuento final y número de artículos. La verificación empírica requiere trayectorias por artículo y la regla de desempate del autor.

Python comprueba todos los ejemplos y entradas inválidas. Node.js 18 o posterior verifica con las mismas series sintéticas las comparaciones de rangos originales, los emparejamientos y las exclusiones por puntuación.

```sh
python -B references/citation-ranks/check.py
node references/citation-ranks/crosscheck.cjs
```

Salida esperada (Python) — `R-G +35/+7 0 -1 | R-F 0/72 | R-P [34, 36] | R-B … | tiny 276`

[panels.py](panels.py) · [extrema.py](extrema.py) · [inputs.json](inputs.json) · [histories.json](histories.json) · [pairs.json](pairs.json) · [check.py](check.py) · [crosscheck.cjs](crosscheck.cjs)

## Fuentes

Stern, D. I. (2014). [High-Ranked Social Science Journal Articles Can Be Identified from Early Citation Information](https://doi.org/10.1371/journal.pone.0112520). *PLOS ONE*, 9(11), e112520.

R1.0 · [Afirmaciones](claims.json) · [Esquema](schema.json) · [Registro](../../RESEARCH.md#es-18) · [Condiciones](../../LICENSING.md#es)
