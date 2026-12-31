# Procesos compatibles con las mismas observaciones

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../../../README.es.md#topics) › [Tema 1 · Medición e inferencia en redes sociales](../../../../INDEX.es.md#topic-1)

[← Medición e inferencia en redes sociales](../../README.es.md)

Usamos ejemplos ficticios para comprobar cómo afectan los supuestos a las conclusiones.

<a name="f04"></a>

## [F04](../../CATALOGUE.md#f04)

El resumen sobre logro ocupacional estudia a 399 hombres con empleo. Imaginemos otra lista del mismo tamaño. Sin conocer las coincidencias contamos entre 399 y 798 personas distintas. La igualdad de tamaños no demuestra identidad ni independencia de las muestras.

<a name="r28"></a>

## [R28](../../CATALOGUE.md#r28) · ¿Qué ocurrió primero, hacer una amistad o sentir la confianza necesaria para hablar?

Schulte y sus colegas estudiaron a personas que convivían y trabajaban juntas en proyectos de servicio comunitario en Estados Unidos. A partir del tema de su investigación construimos el siguiente ejemplo hipotético. [Schulte, Cohen & Klein (2012)](https://doi.org/10.1287/orsc.1100.0582)

Supongamos que en dos ocasiones hacemos las mismas dos preguntas a una persona del grupo. ¿Consideras que tienes algún amigo en el grupo? ¿Sientes que puedes admitir un error o expresar una opinión distinta sin que eso te perjudique? La segunda pregunta ilustra lo que entendemos por seguridad psicológica.

Anotamos las respuestas en ese orden, con un 0 para «no» y un 1 para «sí». Al principio las dos respuestas fueron negativas, `(0, 0)`, y en la segunda encuesta ambas fueron afirmativas, `(1, 1)`. Si cada respuesta cambió una sola vez y en momentos distintos, hay dos secuencias posibles.

- `(0, 0) → (1, 0) → (1, 1)` La persona ya tenía una amistad en el grupo, pero aún dudaba en hablar.
- `(0, 0) → (0, 1) → (1, 1)` Ya se sentía libre de hablar, pero todavía no tenía amigos en el grupo.

Las encuestas solo muestran el principio y el final. Falta la observación intermedia que permitiría distinguir las dos secuencias. Aun si supiéramos qué cambio ocurrió primero, eso no bastaría para demostrar que fue la causa del otro.

<a name="r29"></a>

## [R29](../../CATALOGUE.md#r29)

Una unidad de ingresos puede comprender a varias personas. Para cada unidad se calcula la proporción que le corresponde de los ingresos conjuntos al emparejarla con cada una de las demás unidades. Se promedian esas proporciones, se eleva al cuadrado la diferencia entre el promedio y 0,5 y se promedian los cuadrados entre todas las unidades para obtener Q. El apartado sobre la distribución de los ingresos dentro del hogar especifica que Q = 0,25 cuando una sola unidad percibe todos los ingresos.

**Caso hipotético** · Para los ingresos (10, 20, 40), Q vale aproximadamente 0,03630 y se mantiene al duplicar todos los ingresos. Para (0, 0, 10), Q = 0,25. Si alguna unidad tiene ingresos positivos, la proporción media de cada unidad sin ingresos es 0 tanto si se omiten los pares que dan 0/0 como si se asigna a ambas unidades de esos pares una proporción de 0. Cuando todos los ingresos son 0, en este ejemplo se deja Q sin definir. El índice por sí solo no permite determinar si se intercambiaron cuidados por alojamiento.

<a name="r30"></a>

## [R30](../../CATALOGUE.md#r30)

El resumen indica que incorporar la motivación a la personalidad mejoró la predicción de la competencia social. Para las mismas tres personas pasamos de errores ficticios (1,−1,1) a (0,0,2.5). La suma de errores absolutos baja de 3 a 2,5 y la de errores cuadrados sube de 3 a 6,25. Elegimos estos criterios para el ejemplo.

### [Python](check.py) · [JavaScript](claims.mjs)

Compara las dos implementaciones con los mismos valores esperados. Ejecuta el comando en esta carpeta.

```sh
python -B check.py
```

[OpenAI Codex · `gpt-6.3-astra` · `ultra` · Alcance de la revisión y participación de la IA](../../../../RESEARCH.md#es)

[Etapas de revisión del conjunto de la versión 05](../../../../RESEARCH.md#es-05) · Anthropic Claude Code · `claude-fable-5-2` · `max` (cotejo inicial), `medium` (interrupción y registro del estado del trabajo) · `claude-opus-5-6` · `high` (cotejo adicional y dictamen final)
