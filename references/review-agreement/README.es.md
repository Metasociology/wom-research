# ¿Hay menos acuerdo entre revisores cuando la calificación bibliométrica no es concluyente?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Depende del grupo de referencia. En el segundo ejercicio, el acuerdo en el grupo sin calificación concluyente fue mayor en seis de diez áreas al compararlo con el grupo de calificación definitiva y en cinco al compararlo con toda el área.

**AM01.3** · [15](../../RESEARCH.md#es-15) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## AM-N · Muestras y evaluaciones ausentes

Alberto Baccini, Lucio Barabesi & Giuseppe De Nicolao (2020-11-18). [On the agreement between bibliometrics and peer review: Evidence from the Italian research assessment exercises](https://doi.org/10.1371/journal.pone.0242520). *PLOS ONE* 15(11), e0242520. § 1 ¶ 4, §§ 3–6. AM-K · § 5 ¶¶ 11–12 (3)–(4), ¶¶ 5, 8 (1)–(2).

Elegimos un estudio que aplicó la bibliometría y la revisión por pares a los mismos artículos y también informó del acuerdo entre dos revisores. Utilizó muestras estratificadas por área de los artículos de revista presentados a los ejercicios italianos de evaluación de la investigación. EXP1 abarca los trabajos de 2004–2010 y EXP2 los de 2011–2014. Esos años no bastan para conocer la ventana de citación de cada artículo.

La primera muestra de la tabla 1 comprende 9.199 artículos. Para la segunda, la suma por áreas en la tabla 2 es de 7.559 y el total publicado de 7.667. Se desconoce el origen de la diferencia de 108. Por separado, faltan 503 evaluaciones por pares de artículos. Cambiaron a la vez el periodo, el número de categorías, el conocimiento de la participación en el experimento y los datos ausentes, por lo que no podemos atribuir las diferencias únicamente al tiempo.

## AM-R · Acuerdo entre dos revisores

DBR designa el grupo con calificación definitiva basada en citas e indicadores de revista, IR el de calificación no concluyente y ALL el área completa. Excluimos de ambas comparaciones el área 13, que usó solo la clasificación de revistas y carece de IR. Los revisores recibieron también información bibliométrica cuando estaba disponible. Distinguimos las dos calificaciones individuales de la calificación final posterior.

En las tablas 5–6 comparamos estimaciones puntuales del coeficiente kappa ponderado κ₁ entre los dos revisores cuando se dispone de ambas calificaciones. Cada celda muestra el número de áreas con una estimación mayor en IR sobre el número de áreas comparables. Cada área cuenta una vez. Ninguna columna mide el acuerdo entre los dos métodos de evaluación.

|Ejercicio|IR > DBR|IR > ALL|
|---|---:|---:|
|EXP1|2/9|2/9|
|EXP2|6/10|5/10|

En el área 2 de EXP2, DBR 19,50 < IR 20,29 < ALL 21,13. Las cifras corresponden a 100 veces κ₁ y difieren del porcentaje de calificaciones idénticas. Solo esta área cambia de clasificación entre las dos comparaciones. No evaluamos la significación estadística ni el efecto causal de una calificación no concluyente.

## AM-K · Qué dejan abierto las calificaciones ausentes

Comparamos ahora la calificación bibliométrica con la calificación final por pares. En los artículos con ambas, o es el acuerdo observado y e el esperado al combinar las distribuciones marginales de forma independiente. Entonces κ=(o−e)/(1−e). No se define si e=1 o si no hay casos completos. Simplificamos los pesos del acuerdo parcial y del muestreo para un ejemplo simulado con dos categorías, un punto solo por coincidencia exacta y pesos iguales por artículo.

Las filas son las categorías bibliométricas y las columnas las dos categorías finales por pares y la ausencia de evaluación. Con filas (3,1,0) y (1,3,2), coinciden seis de ocho casos completos y κ=1/2. Al asignar la primera categoría a cero, uno o dos casos ausentes, κ para los diez artículos es 7/12, 2/5 o 3/13, respectivamente. El valor puede subir o bajar. Estos ejemplos no estiman las calificaciones ausentes reales.

## Reproducción y revisión

Ejecute en este directorio con las funciones estándar de Python 3.12 y Node.js 24. Python usa enteros y fracciones. JavaScript enumera los pares de calificaciones y las asignaciones de los casos ausentes. Python rechaza recuentos negativos o fraccionarios y tablas de dimensiones incorrectas.

```sh
python -B check.py
node crosscheck.mjs
```

```text
AM-N 7559 7667 108 503
AM-R 2/9 2/9 6/10 5/10
AM-K 1/2 7/12 2/5 3/13
AM-N AM-R AM-K OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

El índice vincula cada id con ubicaciones, condiciones, unidades, salidas ordenadas (expected) e incógnitas (unknown). El campo inputs incluye los pares de recuentos de muestra y datos ausentes por área de la tabla 2, el total muestral publicado y dos diferencias por área elegible (IR−DBR, IR−ALL) en unidades de 1/10000 de κ. El esquema comprueba la versión, la estructura y los valores especificados. El artículo está bajo CC BY 4.0. No verificamos los [datos citados](https://doi.org/10.5281/zenodo.3727460) ni replicamos la estimación original. Se aplican las condiciones del repositorio a nuestros comentarios y código. No se requieren servicios de pago.

La persona responsable definió la dirección del estudio. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la fuente, diseñó ejemplos, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes verificó AM01.1 y AM01.A05.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis anterior. AM01.3 distingue los dos grupos de referencia del ejemplo de datos ausentes. La revisión separada de Codex abarca los cinco textos, los vínculos a la fuente y el código. No ha habido revisión académica ni lingüística humana.
