# Comparación de implementaciones en varios lenguajes

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

La [edición publicada](edition-321f5eb.json) conserva las entradas, los resultados esperados, los recuentos de reglas y el índice de esta comparación. El [registro](registry.json) identifica los temas, los comandos y las implementaciones que corresponden a cada lote. Cada lote nuevo puede utilizar un conjunto distinto.

## 157 reglas en nueve lenguajes de programación

**¿Cómo se distinguen dos variables cuya correlación es casi perfecta?** Supongamos que la correlación entre desigualdad y desconfianza es 0,9999999999999999 y que cada una tiene una correlación de 0,3 con la mortalidad. En el [caso 734](batch05/cases.jsonl), ambos coeficientes de regresión estandarizados dan **0,15** al redondearlos. Si se redondea la primera correlación a 1 antes del cálculo, ya no se pueden estimar los dos coeficientes por separado.

[El cálculo](batch05/cases.py) resuelve dos ecuaciones con los valores decimales y redondea al final. El ejemplo ilustra cómo la precisión afecta a una estimación. Las correlaciones por sí solas no permiten concluir que la desigualdad influya en la mortalidad a través de la desconfianza.

| Tema | Lotes | Reglas | Casos evaluados | Rechazos esperados |
|---|---|---:|---:|---:|
| [Redes sociales](../../references/social-capital/README.es.md) | 01–23 | 116 | 26805 | 16119 |
| [Relaciones sociales y salud](../../references/health-networks/README.es.md) | 24–25 | 22 | 9762 | 4545 |
| [Citas y evaluación de la investigación](../../INDEX.es.md#topic-3) | 26 | 19 | 10211 | 4804 |

[Índice de reglas](index.tsv) · [check.py](check.py) · [Registro de investigación](../../RESEARCH.md#es-nine-languages) · [Licencias](../../LICENSING.md#es)

## Cómo reproducir la comparación

Desde la raíz del repositorio, usa Python 3.12. El primer comando regenera un lote en memoria y lo compara byte a byte con los casos publicados. Si omites `--batch batch05`, se comprueban los 26 lotes. El segundo comando ejecuta la implementación en Python con los mismos casos.

```sh
python -B examples/cross-language/check.py --batch batch05
python -I -B -X utf8 examples/cross-language/kit/harness.py run batch05 Python
```

La comparación original en Windows utilizó las versiones que se indican a continuación. Python incluye SQLite. El [programa de ejecución](kit/registry.py) consulta las variables de entorno y `PATH` antes de buscar en las ubicaciones habituales de Windows.

Python 3.12.10 · JavaScript (Node.js 24.14.0) · R 4.6.2 · Julia 1.13.6 · SQL (SQLite 3.49.1) · Rust 1.97.0 · Java (OpenJDK 21) · C# (.NET Framework 4) · Perl 5.38.2

```sh
python -B examples/cross-language/check.py --run
```

Usa los [materiales del estudio](../../references) de la misma revisión. Solo si están en otra copia, indica la raíz de ese repositorio en `WOM_INPUT`. Las [entradas adicionales](regression/inputs.jsonl) no contienen las respuestas.

## Cómo interpretar los resultados

Las implementaciones reciben el mismo texto JSON. El [programa](kit/harness.py) compara las respuestas de cada ejecución con los valores que calcula por separado el archivo `cases.py` de cada lote. En `compare.tsv`, `same` indica coincidencia exacta o rechazo previsto. Con `kind`, el valor coincide y solo cambia su representación como entero o número de coma flotante. Para valores esperados de coma flotante, `near` permite una diferencia de hasta `1e-12 × max(1, |valor esperado|)`. Los totales se guardan en `summary.json`. `Python+` y `JavaScript+` identifican las versiones con validación de las entradas.

Las nueve implementaciones cumplieron los criterios en **46 778 casos cada una**, incluidos 25 468 rechazos previstos. Se observaron por separado 23 casos (`look:`). Veinte exploran la precisión numérica y tres incluyen en un nombre el carácter U+0000, que R no puede almacenar en una cadena. Estos cálculos usan datos ficticios o cifras publicadas. Su coincidencia no permite concluir que los estudios hayan demostrado un efecto causal.

Las [pruebas de frontera](regression/boundary.py) comprueban que `1/C09.pathway` acepta un determinante igual a −10⁻¹². [R13.adjusted](batch22/cases.py) redondea el porcentaje a seis decimales y en caso de empate elige el valor mayor (−0,1953125 → −0,195312). En ambas reglas importa la precisión decimal. SQLite puede leer de otra forma los decimales largos. R, SQL, Rust y Perl usan aritmética de coma flotante para porcentajes cuyo valor absoluto supera los nueve mil millones.

Un recuento admite `1.0` y excluye `true` y `"1"`. Una media indefinida para un grupo vacío se representa con `null`. La implementación limita `1/C09` a un millón de personas y `R30.losses` a una lista de 50 elementos. Las reglas de entrada de cada `cases.py` detallan las demás condiciones.

<a id="replay"></a>

## Ejecución y alcance de las verificaciones

```sh
python -B ci/check.py core
python -B ci/check.py core --language Python
```

El primer comando regenera todos los lotes y compara los resultados de una ejecución de cada implementación registrada. El segundo selecciona solo Python. Con `--available`, el programa señala las herramientas que faltan y devuelve el código 2 si la ejecución queda incompleta. Una respuesta incorrecta o un error inesperado hacen fallar la verificación. Para guardar las tablas, añade `--reports` a `check.py --run`. `freeze` impide sobrescribir los casos publicados.

Los [perfiles de integración continua](../../ci/checks.json) exigen los nueve lenguajes de esta edición en Ubuntu, Windows y macOS. Windows utiliza el compilador de .NET Framework. Los otros dos sistemas utilizan el SDK de .NET 8 o posterior con los ensamblados de referencia correspondientes. Los registros de ejecución de cada revisión permiten determinar qué pruebas se realizaron.

Los lotes 22 y 23 no incluyen los resultados esperados de los programas originales. En una [verificación aparte](kit/source_checks.py) se coteja un campo de cada una de 3 entradas entre las 173 de referencia del lote 22. Las otras 170 quedan sin cotejo directo. En el lote 23 se comparan los resultados completos de las 80 entradas tras armonizar su representación. Los 274 casos de `R13.adjusted` se comprueban a partir de los valores decimales e incluyen 74 puntos medios exactos y 17 rechazos previstos. El valor redondeado debe coincidir exactamente. Una excepción interna o un fallo de serialización no cuentan como rechazo previsto.

<a id="design"></a>

## Qué aporta esta comparación al diseño de wom

En el caso 734, la posibilidad de estimar los dos coeficientes por separado dependía del momento en que redondeábamos los valores. Aunque otra persona usara las mismas ecuaciones, no podría reproducir el cálculo si el programa redondeara la correlación a 1 al leer los datos.

¿Cómo indicar en [wom](https://github.com/Metasociology/wom/blob/main/README.es.md) con qué precisión se leyeron los datos y en qué paso se redondearon los valores? Si cambia una de esas decisiones, ¿qué estimaciones habrá que revisar? El lenguaje va tomando forma a medida que cada estudio plantea preguntas como estas.
