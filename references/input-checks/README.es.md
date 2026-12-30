# ¿Cuántas veces contamos la misma entrada?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

Varias trayectorias simuladas pueden usar el mismo emparejamiento. Por eso el número de llamadas puede superar al de entradas distintas. Dos implementaciones pueden coincidir en los valores y diferir al aceptar las entradas. Las tres comprobaciones se limitan a los ejemplos simulados existentes.

[Registro de investigación y aportes de la IA](../../RESEARCH.md#es-input-checks) · [results.json](results.json) · [results.schema.json](results.schema.json)

<a name="ranks"></a>

## Rangos medios y emparejamientos por separado

Los 46 emparejamientos identificados por trayectoria, año y valor objetivo usan 30 entradas distintas. Las 34 coincidencias con la tabla 1 corresponden a 18 entradas. Las 36 coincidencias al usar los valores de 2007 del texto corresponden a 20.

A los empates se les asigna el rango medio. Dos entradas coinciden si son iguales los dos objetivos y la secuencia de ternas de citas iniciales, citas finales y número de artículos. Se comprueba que los totales marginales anuales se conserven y que las citas acumuladas no disminuyan. Se usan enteros para determinar si la correlación de los rangos centrados cae en el intervalo de redondeo. Algunas entradas cumplen ambas lecturas. Las 72 entradas fijas distintas dan 0/72 en ambas. Con asignaciones separadas, 34/72 y 36/72 siguen contando comparaciones alcanzables. Las 30 entradas no constituyen muestras independientes. Queda sin verificar si una sola trayectoria satisface varios años a la vez.

[Rangos de citas y fuente](../citation-ranks/README.es.md) · [histories.json](../citation-ranks/histories.json) · [pairs.json](../citation-ranks/pairs.json)

## Cuando la respuesta sobre el cambio de salud es una lista o un objeto

Los 779 y 780 meses marcan el paso a los 65 años. Tras superar los demás controles, el código Python anterior generaba 63 excepciones con cada respuesta final `[]`, `[1]` y `{}`. En 28 224 llamadas, las excepciones bajaron de 189 a 0. Las 28 035 respuestas anteriores se mantuvieron. En las otras 189, los cuatro primeros campos se trataron según las reglas anteriores y el quinto quedó sin determinar. El tercero y el cuarto también quedan sin determinar si no se reciben valores booleanos. Se combinaron 6×14×7×3×16 opciones de cinco argumentos. El programa reconstruye la decisión anterior para estas combinaciones. También se cotejó directamente el código público anterior. Los 192 ejemplos de límites, incluidas las listas de personas, se contabilizan aparte.

[Entradas de salud](../health-networks/README.es.md#input-boundaries) · [H25_cut](../health-networks/rules/c/rules.py)

## Coincidencia de valores y criterios de rechazo

En los 111 ejemplos originales de 24 reglas de redes sociales, las dos implementaciones coincidieron en 87 resultados y 24 rechazos. Se hicieron 150 intentos por ejemplo sumando −1, 1, 2, −3 o 7 a un entero seleccionado. Se excluyeron los booleanos. De 16 650 intentos, 3 300 repitieron la entrada por falta de un entero apto.

En 8 615 llamadas los dos resultados coincidieron y en 7 434 ambas implementaciones rechazaron la entrada. Solo Python devolvió un valor en 0 llamadas. Las 601 llamadas en las que SQLite devolvió un valor y Python rechazó la entrada representan 101 de 2 303 combinaciones distintas de regla y argumentos. Las consultas permiten reproducir la diferencia. Devolver un valor no garantiza la validez de la entrada. La concordancia de las otras 20 reglas se limita a estos casos. Por ejemplo, con un umbral de participación de −1, Python rechaza la entrada y SQLite devuelve las proporciones de los grupos.

|Regla|Intentos|Solo SQLite|Entradas distintas de ese grupo|Condiciones de rechazo de Python y frecuencias|
|---|---:|---:|---:|---|
|R13|600|356|47|Conducta 176 e informe 180 fuera de {0, 1}|
|C02|750|144|14|Recuentos negativos de colegas 70 y guionistas 67, años transcurridos negativos 7|
|C10|750|12|3|Umbral de participación negativo 12|
|C16|750|89|37|Contactos 10 y puntuaciones de síntomas 11 negativos, soledad fuera de 1–4 en 68 casos|

[Teoría](../social-capital/studies/claims/theory/README.es.md) · [Redes](../social-capital/studies/claims/networks/README.es.md) · [Salud](../social-capital/studies/claims/health/README.es.md) · [Recuentos de las 24 reglas](network_counts.tsv) · [diagnostic.sql](diagnostic.sql)

## Reproducción y fuentes

Ejecutar desde la raíz del repositorio. Se comprobó con Python 3.12.10 y SQLite 3.49.1. Se siguió el orden de los archivos de theory, networks y health con semilla 9. Se compararon los objetos por orden de los campos y los booleanos como 0 o 1, con una tolerancia numérica absoluta de 10⁻¹¹. Se excluyeron registros individuales y la reestimación de modelos.

```sh
python -I -B references/input-checks/check.py
```

[check.py](check.py) · [Registro de investigación y aportes de la IA](../../RESEARCH.md#es-input-checks) · [LICENSING.md](../../LICENSING.md#es)
