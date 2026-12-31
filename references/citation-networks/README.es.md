# ¿Podemos saber quién leyó qué artículos a partir de las listas de autores y de referencias?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Una **red de coautoría** muestra quiénes escribieron artículos juntos. Una **red de acoplamiento bibliográfico** muestra qué artículos citan las mismas fuentes.

En la primera red, cada punto representa a una persona. Unimos a dos personas si han escrito juntas un artículo. En la segunda, cada punto representa un artículo. Unimos dos artículos si tienen al menos una referencia en común.

Dos artículos pueden citar el mismo libro sin que los autores de uno conozcan el trabajo de los del otro. Para saber si alguien tuvo ocasión de leer un artículo, si realmente lo leyó y si estuvo de acuerdo con su contenido, necesitamos pruebas distintas.

El artículo H conserva sus referencias y los mismos cuatro vecinos, pero su centralidad de intermediación pasa de 1/2 a 0. Basta con que los vecinos citen una misma obra. Sus autores podrían no haberse leído entre sí. ¿Qué permiten inferir esos vínculos sobre la lectura o el reconocimiento individual?

**N4.2** · [10](../../RESEARCH.md#es-10) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Reproducción y cita

Ejecute los comandos en este directorio con las bibliotecas estándar de Python 3.12 y Node.js 24. El primero comprueba los cuatro casos, una red desconectada y totales inviables. El segundo verifica por separado N4-B y N4-D. Abajo figura la salida esperada. No recogimos los registros originales, no volvimos a ajustar las regresiones ni reconstruimos figuras o ecuaciones presentadas como imágenes.

```sh
python -B check.py
node crosscheck.mjs
```

```text
N4-A 3 6/11 9
N4-B 1 3 3 1
N4-T 1 0
N4-D 1606 1561
N4-B N4-D OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [networks.py](networks.py) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

Busque cada caso por id. El índice indica la fuente y su ubicación en source y locator, la condición y la unidad en condition y unit, la salida ordenada en expected y lo que no se midió en unknown. El esquema comprueba la estructura y los identificadores. Ejecute los programas para verificar cifras y contraejemplos.

## Por qué comparamos estos estudios

Elegimos B porque relaciona una red de autores y otra de artículos para las mismas publicaciones. Seguimos su referencia 9 hasta Z. Este estudio de caso compara los máximos y el control de la reputación en B con las tasas de citación de trabajos anteriores en Z. No realizamos una revisión sistemática.

- **B** · Claudio Biscaro & Carlo Giupponi (2014-06-09). [Co-Authorship and Bibliographic Coupling Network Effects on Citations](https://doi.org/10.1371/journal.pone.0099502). *PLOS ONE* 9(6), e99502. `s2a–b`, `s2c1`, `s2d7`, `s3a–c`.
- **Z** · Amin Mazloumian, Young-Ho Eom, Dirk Helbing, Sergi Lozano & Santo Fortunato (2011-05-04). [How Citation Boosts Promote Scientific Paradigm Shifts and Nobel Prizes](https://doi.org/10.1371/journal.pone.0018975). *PLOS ONE* 6(5), e18975. `s1`, `s2`, `s4`.

B, en Métodos y las tablas 1–3, analiza 3343 de 5585 artículos sobre vulnerabilidad, publicados entre 1989 y 2010. Los autores usaron 75 temas de títulos y resúmenes para la selección y el ajuste. Excluyeron artículos posteriores, ajenos al campo o sin referencias. Identificamos 270 exclusiones temáticas, pero no todas las bajas por etapa. Los vínculos se acumulan hasta el final del año de publicación. Las citas se cuentan en los dos años naturales siguientes. Tras retirar tres valores atípicos, quedaron 3340 artículos para la regresión. Para el periodo más reciente el texto indica 1683 y la tabla 3 indica 1684. La correlación por rangos de la intermediación de los autores con las citas es 0,31 y el coeficiente ajustado del modelo 2 es −51,98. Las escalas y los ajustes impiden comparar las magnitudes directamente.

B asigna a cada artículo el máximo de los coautores por separado para cada indicador. Distinguimos la correlación de rangos de Spearman de la regresión binomial negativa para recuentos con sobredispersión. El modelo 3 abarca 2008–2010.

Z, en Resultados y las figuras 1–4, compara las citas anuales por artículo antes y después de una fecha de referencia, manteniendo fijo el conjunto de trabajos previos. Incluye los de 124 galardonados. Citar Z no demuestra que la centralidad máxima entre los coautores se traduzca en visibilidad para el artículo.

En las referencias 4–7 de la introducción de Z, la obra de Merton de 1968 es la 4 y la de 1988 es la 5. Atribuimos este vínculo a Z y no lo contamos como cita directa de B.

## Qué cambia en las redes simuladas

Las mayúsculas identifican autores y las minúsculas, obras citadas. Una arista no dirigida y sin ponderar une a dos coautores o a dos artículos con alguna referencia común en la red correspondiente. El grado cuenta vecinos. La cercanía divide el número de otros nodos por la suma de distancias. La intermediación suma, para cada par no ordenado de otros nodos, la fracción de caminos mínimos que pasan por el nodo. Para normalizar se divide por el número de pares. El coeficiente de agrupamiento es la proporción de pares de vecinos conectados entre sí.

|Artículo|Autores|Referencias I|Referencias II|
|---|---|---|---|
|H|A, B|u, v|u, v|
|L|A, C, D|u, x|u, x|
|R|B, E|v, y|v, x|
|S|E, F|v, z|v, x|
|T|F, G|v, w|v, x|

Comparamos I con 0 sustituciones y II con 3. Las reglas para la intermediación y el agrupamiento se fijaron para este ejemplo.

### N4-A

En la red de coautoría, los valores de (grado, cercanía, intermediación sin normalizar) son (3, 1/2, 8) para A y (2, 6/11, 9) para B. Nadie reúne los máximos (3, 6/11, 9). Al quitar H la red se desconecta y el programa interrumpe el cálculo de cercanía.

### N4-B

En ambas versiones de la red de acoplamiento bibliográfico, H tiene cuatro vecinos y dos referencias. El cociente es 2. R, S y T pueden sustituir su segunda referencia por x por separado. La tabla muestra las cuatro combinaciones de intermediación normalizada y agrupamiento. No se observa la lectura ni la conformidad con lo leído.

|Sustituciones|Intermediación normalizada|Agrupamiento|Configuraciones|
|---|---|---|---|
|0|1/2|1/2|1|
|1|1/6|2/3|3|
|2|1/18|5/6|3|
|3|0|1|1|

### N4-T

B identificó a 309 autores de 33 artículos del 1 % más citado a finales de 2012 y marcó otros 199 artículos desde dos años antes de la obra destacada. En un ejemplo aparte con tres artículos, las citas acumuladas a finales de 2010 son H 8, K 1 y U 10. H y K comparten autor. Si solo K recibe 11 citas más o si nada cambia, en 2012 encabezan la lista K o U, respectivamente. El indicador de autor compartido con el líder para H vale 1 o 0 sin que cambien sus 8 citas en dos años. Ilustramos el uso de información posterior sin replicar la selección del 1 % superior.

## N4-D · ¿Son compatibles el pie de figura y la distribución?

En B, el pie de la figura 5 da 1164 artículos y un 72,48 %, lo que implica un denominador de 1606 con el redondeo habitual. Se usan tanto el umbral de al menos 10 citas como el de más de 10. Para 3343 artículos usamos el intervalo entero 0–273, la media 4,95 y la desviación estándar 9,890 con la precisión del primer párrafo de Resultados.

La suma S va de 16532 a 16564. Si 1606 artículos superan las 10 citas, hacen falta al menos 17666. Con el umbral inclusivo, asignamos 10 a cada uno de 1562 artículos y concentramos el resto en los mayores valores hasta 273. Pasar una unidad de un valor menor a otro mayor aumenta la suma de cuadrados. Ni siquiera este máximo alcanza la cota inferior indicada para ninguna de las 33 sumas. La distribución simulada alcanza 1561 con la desviación estándar muestral. N4.2 afina la cota conservadora de 1567 de N4.1. La ventana y la población reales de la figura siguen sin determinarse.

`Σx² ≥ S²/3343 + 3342 × 9.8895²`

|Citas|Artículos|
|---|---|
|0|1782|
|10|1556|
|13|1|
|172|1|
|273|3|

## Fuentes y alcance de la revisión

La versión publicada de B enlaza a CC BY 4.0. Z indica CC BY sin que hayamos podido confirmar la versión. Las licencias del repositorio se aplican aquí solo a nuestro texto y código. Los ejemplos no requieren datos originales ni servicios de pago.

La dirección de la investigación fue definida por la persona responsable del estudio. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó los artículos, diseñó los contraejemplos, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con el mismo modelo y nivel de razonamiento verificó N4.1 de forma independiente y afinó la cota entera. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis anterior de las fuentes y los cálculos simulados. El texto completo y los programas de N4.2 se prepararon después. No ha habido revisión académica ni lingüística humana. La comprobación separada de Codex para N4.2 abarca los cinco textos, los ejemplos y los enlaces a las fuentes.
