# ¿Puede el hallazgo tardío de citas cambiar qué predicción acierta más?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Imaginemos 200 artículos de 2004. Aparecen citas de 13 artículos que constaban como no citados. Según cuáles sean esos 13, el modelo puede empatar con la regla de clasificar todos los artículos como citados o acertar 26 más. Importa cómo se habían clasificado esos artículos.

**CT01.3** · [16](../../RESEARCH.md#es-16) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## CT-W · Cuándo se produjo la cita y cuándo se detectó

Dani Yogatama, Michael Heilman, Brendan O’Connor, Chris Dyer, Bryan R. Routledge & Noah A. Smith (2011). [Predicting a Scientific Community’s Response to an Article](https://aclanthology.org/D11-1055/). *Proceedings of EMNLP*, 594–604. D11-1055. §2.2 (595), Fig. 3 (599), §5.3 (600).

La tabla 1 y el §2.2 abarcan 4026 artículos de ACL, EACL, HLT y NAACL publicados en 1980–2006. Se incluyeron trabajos breves, demostraciones y trabajos estudiantiles de volúmenes complementarios. Se excluyeron revistas, talleres y, en esta colección, EMNLP. Se consideró citado todo artículo que recibió al menos una cita de esos congresos en los tres años siguientes a su publicación, excluidas las autocitas. El 54% global sin citas no identifica la clase mayoritaria de cada año.

§2.2 → D. R. Radev, M. T. Joseph, B. Gibson & P. Muthukrishnan (2009a). *A bibliometric and network analysis of the field of computational linguistics*. JASIST. D. R. Radev, P. Muthukrishnan & V. Qazvinian (2009b). *The ACL Anthology Network corpus*. ACL Workshop on Natural Language Processing and Information Retrieval for Digital Libraries.

En la figura 3 y el §5.3 los autores extrapolaron resultados incompletos de los últimos años de entrenamiento. Tras leer las predicciones anuales de la tabla 4 estudiamos la sensibilidad de las etiquetas de evaluación. Una cita realizada dentro de los tres años cuenta aunque se descubra más tarde. Las citas realizadas después de esa ventana quedan fuera. No hay pruebas de omisiones reales.

## CT-J · Cuándo pierde el modelo su ventaja

Fijamos las predicciones para los mismos n artículos de prueba de un año, con igual peso. Inicialmente hay P artículos citados y T aciertos del modelo de series temporales con texto y metadatos. Suponemos T > max(P, n−P). Solo pasamos k etiquetas de no citado a citado. El modelo pierde j aciertos en artículos que había identificado correctamente como no citados y gana k−j en los demás.

El modelo pasa a tener T+k−2j aciertos. Su ventaja sobre clasificar siempre como citado es T−P−2j y sobre clasificar siempre como no citado es T−(n−P)+2(k−j). La segunda no disminuye. La ventaja estricta frente a la mejor predicción constante tras la corrección desaparece por primera vez en j=⌈(T−P)/2⌉. Como hay al menos T−P aciertos iniciales entre los no citados, es posible elegir esa cantidad en un ejemplo hipotético. Si T−P es par hay empate y si es impar el modelo queda un acierto por detrás.

M es la exactitud de predecir siempre la clase mayoritaria del entrenamiento. Si esa clase era citado, P/n=M. Si era no citado, P/n=1−M. Admitimos ±0,5 puntos porcentuales en cada exactitud impresa. Los intervalos expresan (T−P)/(2n) en porcentaje antes del redondeo al entero superior en cada supuesto. La última columna da j para 200 artículos hipotéticos con las tasas impresas.

| Año | M | T/n | Mayoría citada en entrenamiento | Mayoría no citada en entrenamiento | j en ese orden |
|---|---:|---:|---:|---:|---:|
|2004|56%|69%|6–7%|12–13%|13 · 25|
|2005|60%|70%|4,5–5,5%|14,5–15,5%|10 · 30|
|2006|50%|72%|10,5–11,5%|10,5–11,5%|22 · 22|

Los límites inferiores conservadores de la proporción necesaria sobre el total evaluado son 6%, 4,5% y 10,5%, respectivamente. Se desconoce la tasa real de corrección. Frente a una regla fija que sigue eligiendo no citado por ser la mayoría del entrenamiento, la ventaja del modelo no puede disminuir.

## CT-P · Igual número de correcciones, distinto resultado

En el ejemplo hipotético de 2004 el modelo acierta los 112 artículos citados y 26 de los 88 no citados, en total 138. Si se corrigen 13 de esos 26, los aciertos son 125, 125 y 75. Si se corrigen 13 de los 62 errores, son 151, 125 y 75. El orden es modelo, siempre citado y siempre no citado.

Se mantienen fijas la muestra de prueba y las predicciones y solo se corrigen etiquetas de no citado a citado. Añadir o quitar artículos, permitir correcciones inversas o volver a entrenar exige otro cálculo. La comparación empírica requiere predicciones individuales, fechas de citación y detección, fin de la observación y clase mayoritaria del entrenamiento.

## Reproducción y límites

`check.py` no lee ni verifica el texto ni las tablas de este documento. En esta carpeta se usan las funciones estándar de Python 3.12 y Node.js 24. Python comprueba las fórmulas, los umbrales enteros, un artículo a cada lado y cuatro entradas inválidas. JavaScript construye las etiquetas y predicciones de 200 artículos individuales. La salida sigue el orden de los comandos.

```sh
python -B check.py
node crosscheck.mjs
```

```text
CT-W 6-7 12-13 4.5-5.5 14.5-15.5 10.5-11.5 10.5-11.5
CT-J 13 25 10 30 22 22
CT-P 125 125 75 / 151 125 75
CT-J 13 25 10 30 22 22 OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

En el índice, forecast presenta el año, M y T/n, con ambas tasas en porcentaje. fields indica las unidades y el orden de salida. unknown registra la información sin confirmar. El esquema fija la estructura y los valores de esta edición. Se distinguen las cifras publicadas y los ejemplos hipotéticos. No se verificaron la versión original de los datos ni las predicciones individuales ni se entrenaron de nuevo los modelos. Cada titular conserva los derechos sobre el artículo o el corpus.

La persona responsable de la investigación fijó la orientación. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la bibliografía, derivó las fórmulas, preparó ejemplos y código, redactó las cinco versiones y realizó comprobaciones internas. Otro Codex con la misma configuración revisó CT01.1 y la precisión temporal CT01.2. Anthropic Claude Code `claude-opus-5-6` (high) revisó los análisis previos. CT01.3 vincula la ventana de observación y ambos criterios en un ejemplo. El Codex que preparó esta edición comprobó la edición, las traducciones y las implementaciones. No hubo revisión académica ni de traducción por una persona.
