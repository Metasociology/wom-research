# ¿Se incorporan con mayor frecuencia las citas solicitadas a trabajos del propio revisor?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Sí, al contar solicitudes individuales. La comparación se invierte al contar por separado dos grupos entre los 373 manuscritos. En 72 se añadió al menos una obra del revisor (S) y en 102 se añadió al menos una obra clasificada en la otra categoría (I).

**RC01.3** · [13](../../RESEARCH.md#es-13) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## CR-U · Fuente y unidades de observación

Erin Peebles, Marissa Scandlyn & Blair R. Hesp (2020-08-20). [A retrospective study investigating requests for self-citation during open peer review in a general medicine journal](https://doi.org/10.1371/journal.pone.0237804). *PLOS ONE* 15(8), e0237804. `sec006–009`.

Elegimos un estudio que contrastó las referencias solicitadas durante la revisión con las versiones publicadas y especificó cómo clasificar los casos con información insuficiente. De 466 artículos publicados en BMC Medicine en 2017–2018, se incluyeron 373. Se excluyeron los artículos sin revisión por pares, los retractados después de la publicación y aquellos con al menos un informe de revisión inaccesible. No conocemos el desglose de las 93 exclusiones. El estudio no siguió todos los envíos rechazados.

En sec006–007 y la tabla 1, las rondas del mismo revisor sobre un manuscrito se agrupan en un informe. Salvo las obras ya citadas en el envío inicial, toda referencia mencionada en un informe cuenta como solicitud de cita, incluso sin una petición explícita. S corresponde a solicitudes de citar obras de las que el revisor es autor o coautor. I incluye las clasificadas como otras, incluso cuando faltan datos para identificarlas. De 932 informes, 241 contienen solicitudes y 107 de estos contienen S. Los informes no cuentan personas distintas.

|Unidad|S|I|
|---|---:|---:|
|Solicitudes individuales|127/195|201/386|
|Manuscritos que recibieron ese tipo|72/94|102/149|
|Todos los manuscritos incluidos|72/373|102/373|

Comparamos las tasas de incorporación en la dirección S−I. En 581 solicitudes la diferencia es de unos +13,06 puntos porcentuales. Para los manuscritos medimos la incorporación de al menos una solicitud de ese tipo entre quienes la recibieron. Los denominadores comparten 59 artículos. Si ambos son los 373 artículos, la diferencia es −30/373. La prueba de asociación entre tres grupos de manuscritos del artículo no contrasta directamente la diferencia entre las dos tasas condicionales.

## CR-S · Correcciones hipotéticas de solicitudes

Mantenemos fijos los registros S originales. Pasar por alto más incorporaciones reales en I podría reducir su tasa aparente y exagerar S−I. Corregir un registro I de no incorporado a incorporado reduciría la diferencia en 1/386. La información insuficiente por sí sola no determina la dirección. Se desconocen el número, la composición y los resultados de los casos ambiguos.

Supongamos que hasta k registros I originales pueden cambiar de clasificación, estado de incorporación o ambos y que se desconoce su composición. Trasladamos q a S. La expresión siguiente acota por abajo la diferencia multiplicada por los dos denominadores positivos. S tiene al menos 127 incorporaciones e I como máximo 201+k−q. La expresión no es un porcentaje.

`127(386−q) − (201+k−q)(195+q) = 9827 − 328q − (195+q)(k−q)`

Para 0 ≤ q ≤ k ≤ 30 el mínimo se alcanza con q=k. Basta trasladar solo solicitudes I no incorporadas a S sin incorporarlas. Con un límite de 29 el mínimo es +315 y con 30 es −13. Si cambian exactamente 30 y al menos una estaba incorporada, el mínimo es +212. Bajo esa condición, si solo cambia la clasificación, es +568. No estimamos frecuencias ni probabilidades de error.

## CR-M · Un contraejemplo por manuscrito

Supongamos que cada uno de 7 manuscritos distintos recibió una única solicitud, una I no incorporada. Trasladar esas siete a S sin incorporarlas da tasas condicionales de 72/101 y 102/142 e invierte el signo. Si todos los traslados ocurren en un solo artículo que ya tenía ambos tipos y queda una I, los denominadores no cambian. Desconocemos la ubicación real de los errores, las intenciones y la posible coacción.

## Reproducción y revisión

Ejecute los comandos aquí con las bibliotecas estándar de Python 3.12 y Node.js 24. Python comprueba la cota y las entradas inválidas. JavaScript enumera aparte las combinaciones de traslados e incorporaciones. Abajo figura la salida esperada.

```sh
python -B check.py
node crosscheck.mjs
```

```text
CR-U 9827 72/94 102/149 -30/373
CR-S 315 -13 212 568
CR-M 72/101 102/142 -78
CR-U CR-S CR-M OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

El índice vincula cada id con fuente y ubicación, condición y unidad, salida ordenada (expected) y dato no observado (unknown). El esquema comprueba la estructura. El artículo se publicó bajo CC BY 4.0. No verificamos ni incluimos registros individuales ni suplementos. Las licencias del repositorio se aplican aquí a nuestro texto y código. No se requieren servicios de pago.

La persona responsable definió la dirección de la investigación. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la fuente, diseñó las correcciones hipotéticas, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes verificó CR01.1 y RC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis previo de la fuente y los cálculos. RC01.3 precisa las unidades de solicitud y manuscrito, los límites de cambios y la dirección de las omisiones. La comprobación separada de Codex abarca los cinco textos, los vínculos a las fuentes y el código. No ha habido revisión académica ni lingüística humana.
