# ¿Significa un campo confidencial en blanco que los comentarios coinciden?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

De 86 informes que recomendaban el rechazo, 48 tenían comentarios para autores y editores. Contar los 38 campos en blanco como coincidencias da 69/86. Comparar solo los casos con ambos textos da 31/48. Las tasas responden a preguntas distintas.

**EC01.2** · [12](../../RESEARCH.md#es-12) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Qué revisiones se observaron

**E** · Bridget C. O’Brien, Anthony R. Artino Jr, Joseph A. Costello, Erik Driessen & Lauren A. Maggio (2021-11-29). [Transparency in peer review: Exploring the content and tone of reviewers’ confidential comments to editors](https://doi.org/10.1371/journal.pone.0260558). *PLOS ONE* 16(11), e0260558. `sec007–013`, `sec018`.

Revista estudiada · *Perspectives on Medical Education*.

Elegimos este estudio porque registró por separado los comentarios que los autores no podían ver. En una revista con anonimato simple los revisores conocían el nombre de los autores y los autores desconocían el de los revisores. Se incluyeron las primeras revisiones externas de investigaciones originales, experiencias de innovación educativa y artículos de revisión enviados entre 2019-01-01 y 2020-08-24. Se excluyeron las reevaluaciones tras una revisión del manuscrito. Los comentarios al editor eran opcionales.

Según sec011, párrafo 3, cuatro personas codificaron por separado los primeros 15 informes y discutieron sus diferencias para revisar el manual. Dos lo aplicaron de forma independiente a los siguientes 35 y luego discutieron sus decisiones. Dos personas por informe conciliaron la codificación del resto. El consenso no revela la concordancia inicial.

## EC-U · Cambiar el denominador

Las tablas 1–2 y sec012–013 registran comentarios al editor en 176 de 358 informes. De 233 revisores, 136 usaron el campo al menos una vez y 29 lo usaron y lo dejaron en blanco en ocasiones distintas. De 168 manuscritos, 25 tuvieron un informe. La fracción 25/168 equivale aproximadamente al 14,88 %. La tabla indica el 14,8 % y el redondeo a un decimal da el 14,9 %. Se desconoce el motivo.

## EC-C · Concordancia del contenido

En sec011 y sec018 solo se comparan recomendaciones de rechazo. La discrepancia se centra en objeciones sobre el manuscrito comunicadas únicamente al editor. Con 17 discrepancias, la concordancia es del 80,23 % al incluir los campos en blanco y del 64,58 % al excluirlos. La primera tasa mide la ausencia de una objeción adicional identificada y la segunda, la concordancia cuando existen ambos textos. La recomendación no determina el rechazo final. Las tasas no miden identidad textual, tono ni omisiones de solicitudes de citas.

## EC-M · Dos extremos posibles para el número de manuscritos

En la tabla 1 los manuscritos con 1–5 informes son 25, 106, 28, 8 y 1, respectivamente. Los 64 con más informes solo pueden reunir 175, por lo que al menos 65 manuscritos tuvieron comentarios al editor. Distribuir los comentarios entre tantos manuscritos como sea posible por tipo da un máximo de 106 + 50 + 6 = 162.

Comparamos asignaciones simuladas que mantienen fijos los totales marginales por tipo y estado en el momento de observación. Las dos últimas columnas cuentan informes. Los códigos de tipo y estado empiezan en 0 en el orden de la tabla para cada grupo. Tipo y estado clasifican los mismos manuscritos. No se suman sus totales.

|Grupo|Manuscritos|Con comentarios|En blanco|
|---|---:|---:|---:|
|Investigación original|109|106|120|
|Innovación educativa|50|64|50|
|Artículos de revisión|9|6|12|
|Aceptados|56|57|64|
|Rechazados|88|99|94|
|En curso|23|18|24|
|Retirados|1|2|0|

Cada fila de groups indica tipo, estado, informes, informes con comentarios y cantidad de manuscritos con esa configuración. roster_shifts indica los desplazamientos circulares de identificadores simulados. De 233 revisores, 75 intervienen más de una vez, con 1–9 informes por persona y sin repetir revisor en un mismo manuscrito. Ambos ejemplos cumplen estas condiciones. Los límites 65 y 162 no forman un intervalo de confianza. No comprobamos todos los valores intermedios ni los vínculos reales.

## Reproducción y revisión

Ejecute los comandos aquí con las bibliotecas estándar de Python 3.12 y Node.js 24. Python verifica ambas asignaciones y los errores de recuento y categoría. JavaScript desglosa la entrada en informes para contrastarla. El índice vincula cada id con fuente y ubicación, condición y unidad, salida ordenada (expected) e incógnita (unknown). El esquema verifica la estructura del índice. Abajo figura la salida esperada.

```sh
python -B check.py
node crosscheck.mjs
```

```text
EC-U 176/358 136/233 14.9
EC-C 69/86 31/48
EC-M 65 162
EC-U EC-C EC-M OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [examples.json](examples.json) · [arrangements.py](arrangements.py) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

Datos indicados en el artículo · [10.5281/zenodo.5128723](https://doi.org/10.5281/zenodo.5128723). El artículo publicado lleva la indicación CC0 1.0. Citamos aparte los datos mencionados en el artículo sin verificar sus archivos, derechos ni filas individuales. No hacen falta esos datos ni servicios de pago para los ejemplos. Las licencias del repositorio se aplican aquí a nuestro texto y código.

La persona responsable fijó la dirección de la investigación. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó el artículo, diseñó las asignaciones simuladas, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes verificó los recuentos y límites de EC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó los cálculos y el análisis previo de la fuente. EC01.2 incorpora las etapas de codificación y la discrepancia en los porcentajes publicados. La comprobación separada de Codex abarca los cinco textos, la evidencia y el código. No ha habido revisión académica ni lingüística humana.
