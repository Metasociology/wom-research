# ¿Puede haber más artículos citados y a la vez más desigualdad entre ellos?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português do Brasil](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Sí. Imaginemos dos grupos de cuatro artículos publicados en años distintos, con periodos de observación de igual duración. Cada grupo recibió cuatro citas en total. En el primero, los dos artículos citados recibieron dos citas cada uno. En el segundo, los tres artículos citados recibieron una, una y dos. **En el segundo grupo hay más desigualdad entre los artículos citados y menos entre los cuatro en conjunto.** En ambos grupos, un artículo con el máximo de citas reúne la mitad del total.

|Citas recibidas por artículo|Proporción con al menos una cita p|Índice de Gini de todos los artículos G|Índice de Gini de los artículos citados G+|
|---|---:|---:|---:|
|0, 0, 2, 2|1/2|1/2|0|
|0, 1, 1, 2|3/4|3/8|1/6|

Usamos el índice de Gini poblacional en la escala 0–1. Sumamos las diferencias absolutas entre los recuentos de todos los pares ordenados de artículos. Dividimos la suma por el doble del producto del número de artículos y el total de citas. Si los recuentos son no negativos y el total es positivo, **G = (1 − p) + p × G+**. El primer término corresponde a los pares con un valor igual a cero y otro positivo. Si todos los recuentos son cero, dejamos ambos índices sin definir. Con recuentos enteros, al menos una cita equivale a un valor positivo. Si se trabaja con números reales no negativos, se conservan los valores x > 0. Un dato desconocido no cuenta como cero.

Para calcular G+ se incluyen solo los artículos con un valor positivo (x > 0). Su proporción en el conjunto de artículos es p. Excluir los ceros no altera la suma. Los pares de ceros no contribuyen a G. Los pares de valores positivos aportan p × G+ a G. La tabla ilustra una posibilidad. Un valor mayor de p no determina por sí solo en qué sentido varía cada índice.

## Qué observaron los estudios anteriores

El análisis principal de la referencia 4 toma como eje el año del artículo que cita. Para cada año de 1998–2014 se contaron las citas de artículos de sociología y trabajo social a artículos en inglés del mismo campo publicados en los diez años anteriores (de t−10 a t−1). Los datos terminan a mediados de 2014 y cambió la cobertura de revistas (p. 6, nota 4, pp. 7–8). Un artículo podía figurar entre los candidatos varios años. Otra prueba siguió durante dos años las citas procedentes de cualquier campo a artículos de sociología de 1998–2011.

El borrador público de la referencia 4 describe una tendencia en sociología y trabajo social. El índice de Gini aumentó entre los artículos citados al menos una vez (G+) y disminuyó en el conjunto de artículos (G) (pp. 10–11, figuras 2–3). En la nota 11 de la p. 10, los autores explican que seguían examinando si esta tendencia obedecía a cambios de comportamiento de quienes investigan o al aumento del número de artículos y del total de citas. En la nota 12 de la misma página sostienen que el aumento de la figura 2 era independiente del rápido crecimiento del número de artículos a partir de 2005, dado que el índice de Gini es una medida relativa.

G y G+ distinguen aquí los conjuntos de artículos incluidos. Se desconocen el programa y las opciones de corrección del borrador. Los autores también atribuyeron parte de la diferencia al aumento del número de artículos citados una o dos veces (pp. 11–12, figura 4).

La referencia 1 agrupa los artículos citados por año de publicación. Se contaron las citas recibidas durante dos años dentro del mismo campo por artículos de investigación publicados en revistas en inglés en 1996–2014. Los cuatro campos fueron salud, ciencias sociales, matemáticas e informática, y humanidades. Se excluyeron los textos ajenos a la investigación y un artículo de 2004 excepcionalmente citado en matemáticas e informática (p. 317).

En los datos de la referencia 1, publicada en 2020, el total de citas creció por lo general más deprisa que el número de artículos (p. 315). Mediante simulaciones y remuestreo para igualar ambos totales, los autores atribuyeron a sus variaciones la mayor parte del descenso de la desigualdad en las citas observado en cuatro campos de Web of Science en 1996–2014 (pp. 314 y 317–321, notas 11–13). El índice de Gini del conjunto incluye los artículos sin citas.

El panel inferior de la figura 3 muestra los índices de Gini calculados con los datos observados (Obs) y los obtenidos tras un remuestreo que iguala los totales de artículos y citas de cada campo a los de 1996 (Adj). Ambas curvas están suavizadas. En salud, los autores consideraron que la caída de G parecía real incluso tras el ajuste, con pocos cambios después de 2005. En humanidades se omitieron las estimaciones ajustadas de 1997–2002 por falta de citas suficientes (pp. 323–324 y p. 337, nota 12).

- Las secciones 2.1–2.3 de la referencia 2 distinguen la difusión de una prepublicación de la publicación en revista. Si el intervalo es corto, queda poco tiempo para recibir citas antes de la publicación en revista.
- La versión de autor de la referencia 3 (pp. 4–5 y 9) agrupa las referencias de las publicaciones de 1980–2012 por el año de publicación de las obras citadas, de 1650 a 2012.

## Nuestra interpretación y sus límites

Los años de referencia y las poblaciones difieren entre estudios. Las tendencias no se pueden unir en una sola serie temporal. La referencia 1 no aborda directamente este borrador. Su explicación del descenso de G no permite determinar por qué aumentó G+ en el borrador. A nuestro juicio, dado que los cambios en los totales pueden afectar al índice de Gini, resulta difícil descartar su influencia basándose únicamente en el carácter relativo de la medida que señala la nota 12 de la p. 10 del borrador de la referencia 4. Tampoco cabe esperar que G disminuya siempre que aumenten ambos totales.

Los resultados de búsqueda y las condiciones de suscripción pueden variar aunque los totales coincidan. La ausencia de citas no demuestra que nadie leyera un artículo. Las citas posteriores no permiten observar las herramientas de búsqueda disponibles cuando apareció la obra citada.

Comparemos disciplinas y periodos de observación equivalentes. Registremos por separado cuándo se eligieron las referencias, si se podía localizar el registro bibliográfico, si el texto completo estaba en línea, si era gratuito, qué se leyó y qué cubría la base de datos. Mantengamos explícitos los datos desconocidos. La disponibilidad actual de un archivo no prueba que fuera gratuito en el pasado. Una diferencia entre periodos no basta para atribuir un efecto causal a internet.

## Referencias

1. Lanu Kim, Christopher Adolph, Jevin D. West & Katherine Stovel (2020). [The Influence of Changing Marginals on Measures of Inequality in Scholarly Citations: Evidence of Bias and a Resampling Correction](https://doi.org/10.15195/v7.a13). *Sociological Science* 7, 314–341.
2. Lanu Kim, Jason H. Portenoy, Jevin D. West & Katherine W. Stovel (2020). [Scientific Journals Still Matter in the Era of Academic Search Engines and Preprint Archives](https://doi.org/10.1002/asi.24326). *Journal of the Association for Information Science and Technology* 71(10), 1218–1226.
3. Lutz Bornmann & Rüdiger Mutz (2015). [Growth rates of modern science: A bibliometric analysis based on the number of publications and cited references](https://doi.org/10.1002/asi.23329). *Journal of the Association for Information Science and Technology* 66(11), 2215–2222. [arXiv:1402.4578v3](https://arxiv.org/abs/1402.4578v3).
4. Lanu Kim, Jevin West & Katherine Stovel. [Echo Chambers in Science?](https://jevinwest.org/papers/Kim2017asa.pdf) Borrador público sin terminar. La portada indica enero de 2016, pero la bibliografía incluye una obra de 2017. Se desconoce la fecha de esta versión.

Ambos estudios usaron Web of Science de Clarivate (referencia 4, pp. 5–8, y referencia 1, p. 317). Se desconocen las versiones exactas de los datos. Los ejemplos son ficticios.

## Contribuciones y verificación

Quien planteó la investigación propuso distinguir las épocas y las condiciones de acceso. OpenAI Codex (gpt-6.3-astra, ultra) cotejó las fuentes, elaboró el ejemplo, redactó y tradujo el texto y verificó los cálculos. Otra instancia de Codex con la misma configuración y Anthropic Claude Code 2.1.358 (claude-opus-5-6, high) revisaron el borrador actualizado. Véanse las [fuentes y el alcance de la revisión de CN-04.3](../../RESEARCH.md#es-09).
