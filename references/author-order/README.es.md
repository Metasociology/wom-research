# ¿Son más pequeños los equipos que firman en orden alfabético dentro de un mismo campo?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Al restar las medias de cada campo y reunir todos los artículos, la correlación sigue siendo negativa. En contabilidad, los mismos resúmenes publicados admiten tanto una correlación positiva como una negativa.

**FC01.3** · [14](../../RESEARCH.md#es-14) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## FC-Q · El orden alfabético por azar

Steven T. Joanis & Vivek H. Patil (2021-05-05). [Alphabetical ordering of author surnames in academic publishing: A detriment to teamwork](https://doi.org/10.1371/journal.pone.0251176). *PLOS ONE* 16(5), e0251176. `sec009–011, sec013–014`.

Elegimos un estudio que informa sobre el tamaño de los equipos, el orden de firma y la composición por campo. Para cada año de 1999–2018, los autores eligieron en cuatro campos de administración las revistas en los puestos 1–4 y 11–14 del SJR. Si faltaban artículos elegibles, se pasaba a la revista siguiente. De 31.512 registros quedaron 26.720 tras filtrar por tipo de documento y tamaño. Al excluir 5.358 trabajos de autor único quedaron 21.362 artículos en coautoría. El criterio de exclusión difiere entre sec009 (más de ocho coautores) y sec013 (61 artículos con más de siete). Usamos la muestra final de la tabla 1 sin volver a restar 61.

A vale 1 si la lista completa sigue el orden alfabético de los apellidos y 0 en caso contrario. La proporción observada es del 56,0%. Dada la exclusión de trabajos de autor único y el intervalo de 1 a 7 coautores en la tabla 1, interpretamos C como el número de autores menos uno. No se comprobó el código original de la variable. Sin empates entre nombres y con permutaciones equiprobables, la probabilidad de orden alfabético para C=c es 1/(c+1)!, es decir, 1/2 para dos autores y 1/6 para tres.

Ponderamos las probabilidades por el número de artículos. Enumeramos los recuentos enteros compatibles con las medias y desviaciones típicas de los indicadores de tamaño y de C de la tabla 1, con margen de ±0,0005 y divisores n y n−1 para la varianza por separado. La proporción esperada en el modelo es de aproximadamente 30,7421–30,7652%. Aunque 30,8% es una aproximación, el extremo inferior redondeado a un decimal da 30,7%. Se desconoce qué fracción de las firmas en orden alfabético observadas se debe al azar.

## FC-P · Tras restar las medias de cuatro campos

La tabla 2 informa de una correlación simple r(A,C) de −0,307. Aquí p es la proporción del campo en la muestra final. Las correlaciones de su indicador con A y C son a y c. Suponemos los mismos artículos con pesos iguales y exactamente un campo por artículo. Ambas variables deben conservar variación tras restar las medias de cada campo.

|Campo|p|a|c|
|---|---:|---:|---:|
|Contabilidad|0,284|0,454|−0,067|
|Comportamiento organizacional|0,188|−0,129|0,056|
|Tecnología empresarial|0,268|−0,150|0,015|
|Marketing|0,260|−0,200|0,003|

La media por campo de A estandarizada en la muestra completa es a√((1−p)/p), pues la covarianza con el indicador del campo equivale a p por esa media. Se procede igual con C. Se resta B, la suma de los productos de ambas medias ponderados por p, y se divide por el producto de las desviaciones típicas residuales.

`B = Σ(1−p)ac`

`ρ = (r−B) / √[(1−Σ(1−p)a²)(1−Σ(1−p)c²)]`

Con los valores impresos, ρ ≈ −0,312315. Al permitir ±0,0005 por separado para p, a, c y r y combinar los extremos por término obtenemos el intervalo conservador −0,314 < ρ < −0,311. No representa un intervalo de confianza ni los extremos exactos. Tampoco promediamos las correlaciones de los campos. En la tabla 3, modelo 2, la regresión de Poisson ajustada por año tiene como respuesta C−1. El coeficiente de A, −0,731, tiene una escala distinta de ρ.

## FC-W · Dos tablas simuladas con signos opuestos en contabilidad

Construimos dos tablas de 21.362 artículos cada una. De I a II, en contabilidad pasamos al orden alfabético 200 artículos sin ese orden con C=1 e hicimos lo contrario con 200 artículos con C=2. Invertimos los cambios en comportamiento organizacional. Ambas tablas concuerdan con algunos resúmenes de la tabla 1 y las 15 correlaciones entre seis variables de la tabla 2 a la precisión publicada. La correlación residual conjunta se mantiene en −0,31232433 y la de contabilidad pasa de +0,04364 a −0,16462.

Basta cruzar el tamaño y el orden por campo para calcular la correlación interna. Con varianzas positivas, el signo se obtiene también comparando la media de coautores de los artículos con y sin orden alfabético. Dentro de un campo, los equipos pequeños tienen mayor probabilidad de quedar ordenados por azar. Para inferir que las reglas de firma frenaron la colaboración se necesitan más datos sobre normas y decisiones de participación previas a la lista definitiva.

## Reproducción y revisión

Ejecute en este directorio con las funciones estándar de Python 3.12 y Node.js 24. Python calcula cotas racionales y construye las dos tablas de enteros. JavaScript vuelve a enumerar las distribuciones de tamaño y comprueba las correlaciones mediante diferencias entre celdas ponderadas por frecuencias. Ambos rechazan ejemplos con recuentos negativos o sin variación residual.

```sh
python -B check.py
node crosscheck.mjs
```

```text
FC-Q 30.7421 30.7652
FC-P -0.312315 -0.314 -0.311
FC-W +0.04364 -0.16462 -0.31232433
FC-Q FC-P FC-W OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

El índice asocia cada id con la ubicación en la fuente, las condiciones, las unidades, los resultados en orden (expected) y las incógnitas (unknown). El esquema comprueba versión, estructura y salidas especificadas. El artículo se publicó bajo CC BY 4.0. No examinamos ni incluimos el [conjunto de datos citado](https://doi.org/10.17026/dans-z72-4qp3). Rigen las condiciones del repositorio para nuestros comentarios y código. No se necesitan servicios de pago.

La persona responsable definió la dirección del estudio. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la fuente, construyó las tablas, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes verificó FC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis anterior. FC01.3 reúne la interpretación del tamaño del equipo, el intervalo bajo azar y la condición de variación residual. La revisión separada de Codex abarca los cinco textos, los vínculos a las fuentes y el código. No ha habido revisión académica ni lingüística humana.
