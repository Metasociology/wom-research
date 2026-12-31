# ¿Se aceptan con más frecuencia los artículos de autores de prestigio?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Supongamos que, de 10 artículos aceptados, 6 tienen autores de prestigio con revisión de anonimato simple y 4 con anonimato doble. Basta cambiar los denominadores de los envíos para invertir el orden de las tasas de aceptación con esos mismos 6 y 4 artículos.

**PV01.2** · [11](../../RESEARCH.md#es-11) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Por qué comparar estos estudios

F clasifica el prestigio de los autores de artículos aceptados. S relaciona las citas a trabajos del revisor con la puntuación inicial. Elegimos estos estudios para distinguir la visibilidad del nombre del autor, la presencia de una cita al revisor y la percepción de esas señales antes de puntuar. No agregamos las estimaciones.

- **F** · Eitan Frachtenberg & Kelly S. McConville (2022-02-25). [Metrics and methods in the evaluation of prestige bias in peer review: A case study in computer systems conferences](https://doi.org/10.1371/journal.pone.0264131). *PLOS ONE* 17(2), e0264131.
- **S** · Ivan Stelmakh, Charvi Rastogi, Ryan Liu, Shuchi Chawla, Federico Echenique & Nihar B. Shah (2023-07-07). [Cite-seeing and reviewing: A study on citation bias in peer review](https://doi.org/10.1371/journal.pone.0283980). *PLOS ONE* 18(7), e0283980.

### F

F, tabla 1 y figuras 5–6, compara 2439 artículos aceptados en 56 congresos de 2017. La revisión de anonimato simple (SB) oculta la identidad del revisor y la de anonimato doble (DB) oculta también la del autor. Si basta que un coautor alcance o supere un umbral de publicaciones, la proporción de SB fue mayor con umbrales superiores a unos 100 artículos. Al exigir que el índice h supere el umbral, DB aventajó a SB en unos 5–10 puntos porcentuales. Se desconoce el prestigio de los autores de trabajos rechazados.

En F, sec004 y sec019 y los pies de las figuras 3–4 difieren entre Welch y Student para las medias, y entre la prueba de rangos con signo de Wilcoxon y una prueba bilateral no pareada para otra comparación. Al usar en cada par las filas disponibles de la tabla 1, las pruebas bilaterales de correlación de Pearson no cumplen p < 0,01 en 2 de 6 pares. Desconocemos las filas y los comandos originales, por lo que dejamos en suspenso la afirmación de significación en todos los pares.

Los pares son envíos con antigüedad del congreso (54 congresos, p ≈ 0,0479) y envíos con citas históricas por artículo (40 congresos, p ≈ 0,2804). Aplicamos `pearsonr` de SciPy 1.17.1 a las filas completas de cada par entre tasa de aceptación, envíos, antigüedad y citas históricas por artículo de la tabla 1.

### S · EC 2021 / ICML 2020

S, sec009–016 y tablas 1–2, parte de los envíos que seguían activos al terminar la primera revisión en dos congresos. EC aumentó las asignaciones a revisores citados. ICML no modificó la asignación según ese criterio. Las citas no se asignaron al azar. Con 283 envíos y 840 pares de revisor y envío, el análisis paramétrico de EC estimó una diferencia inicial de +0,23 en una escala de 5 puntos, restando la puntuación del revisor no citado de la del citado. Los trabajos incluidos tenían puntuaciones más altas que los excluidos (sec021). La generalización a trabajos de baja puntuación o a la aceptación final es incierta.

Si un revisor no citado penaliza la falta de una cita pertinente, la diferencia puede aumentar. Si el citado penaliza otra omisión, puede ocurrir lo contrario. El análisis paramétrico de ICML no ajustó por separado este mecanismo. El dato de 3/63 corresponde a la comparación no paramétrica. En sec020, los errores de 1/50 entre las relaciones clasificadas como citas y 0/50 entre las clasificadas como ausencias proceden de muestras distintas según la clasificación observada.

## PV-A · Cambiar el denominador

Cada modalidad recibe 20 trabajos y acepta 10. En conjunto, 20 envíos tienen un autor de prestigio. Si x de ellos van a SB, los enteros viables son 6–16. La diferencia de proporciones entre los aceptados es 1/5. La diferencia de tasas de aceptación entre envíos con autores de prestigio es 6/x − 4/(20−x). Para x igual a 10, 12 y 14 resulta 1/5, 0 y −5/21. No estimamos la composición real de los congresos.

|x|SB|DB|SB − DB|
|---:|---:|---:|---:|
|10|6/10|4/10|1/5|
|12|6/12|4/8|0|
|14|6/14|4/6|−5/21|

## PV-B · En qué par está el error

En cada uno de 50 envíos emparejamos las puntuaciones de un revisor clasificado como citado y otro como no citado. Los primeros pares son (5,1) y (1,3). Los otros 48 son (3,3). La diferencia media es 1/25. Al corregir un falso positivo, ese envío se queda sin revisor citado y sale de la comparación. Excluir el primero, el segundo o cualquier otro da −2/49, 4/49 o 2/49. Las muestras separadas de S no permiten reconstruir estos pares.

## PV-C · Si solo se conoce el número de citas que se advirtieron

El indicador vale 1 si el revisor advirtió la cita y 0 si no la advirtió.

Mantenemos las puntuaciones con todos los vínculos correctos. Los 25 casos en que se advirtió una cita no requieren 25 personas distintas. Comparamos la media de las diferencias dentro de cada envío entre esos 25 casos y los otros 25. Si los dos primeros se codifican como 00, 01, 10 y 11, las diferencias son −2/25, −6/25, 6/25 y 2/25. Hay 126410606437752 configuraciones. Para estimar un efecto habría que observar si se advirtió la cita antes de puntuar y distinguir otras explicaciones como la especialización.

## Reproducción y revisión

Los tres ejemplos son simulados. Ejecute los comandos en este directorio con las bibliotecas estándar de Python 3.12 y Node.js 24. Python también rechaza recuentos inviables, indicadores inválidos y puntuaciones incorrectas. JavaScript cuenta por separado las configuraciones según el tamaño del grupo y la suma de puntuaciones. Abajo figura la salida esperada.

```sh
python -B check.py
node crosscheck.mjs
```

```text
PV-A 1/5 0 -5/21
PV-B 1/25 -2/49 4/49 2/49
PV-C -2/25 -6/25 6/25 2/25 126410606437752
PV-A PV-B PV-C OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

Para cada id, el índice indica la fuente y ubicación en source y locator, la condición y unidad en condition y unit, la salida ordenada en expected y lo no observado en unknown. El esquema comprueba la estructura y los identificadores. No recogimos los datos originales ni volvimos a ajustar los modelos. Los artículos F y S se publicaron bajo CC BY 4.0. Las licencias del repositorio se aplican aquí a nuestro texto y código. No se necesitan servicios de pago.

La persona responsable de la investigación fijó la dirección. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó las fuentes, calculó los ejemplos, diseñó los contraejemplos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes comprobó las tablas y los cálculos de PV01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis previo de las fuentes y los ejemplos. PV01.2 precisa las discrepancias en las pruebas, las exclusiones, la dirección del sesgo por omisión de citas y la unidad de percepción. La comprobación separada de Codex para esta versión abarca los cinco textos y la conexión con las fuentes y el código. No ha habido revisión académica ni lingüística humana.
