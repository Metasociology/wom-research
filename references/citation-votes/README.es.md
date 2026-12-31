# ¿Cambia la elección del modelo con el coste de omitir una cita?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primera línea de investigación · wom-research](../../README.es.md#topics) › [Tema 3 · Citas y evaluación de la investigación](../../INDEX.es.md#topic-3)

Aunque una omisión cueste la mitad que un falso positivo, las métricas publicadas no determinan el mejor modelo. Si votan seis modelos, también importa en qué oraciones coinciden sus errores.

## V-L · Decisiones distintas con las mismas métricas publicadas

Usamos la p. 4541 y las seis filas de ACL-cite de la tabla 2 de la p. 4542 de Gosangi et al. (2021). Tras dividir por documentos, se predicen etiquetas obtenidas de marcas de cita en 542081 oraciones de prueba. La etiqueta no establece la obligación académica de citar. Excluimos otros conjuntos de datos, estudios anteriores y agregados por sección. A la suma de las particiones le faltan 2 documentos y 358 oraciones respecto de la tabla 3. Se desconoce la causa. Conservamos el tamaño publicado de la prueba.

El orden es SC, SPC, los SSM de 4, 8 y 16 oraciones y el SSM de 16 con títulos de sección (H, p. 4543). Con etiquetas comunes restringimos el número de positivos m a 60932–61041. Enumeramos matrices de confusión enteras dentro de ±0.0005, incluidos los extremos, de la precisión, la exhaustividad y la F1 de la clase positiva y de la F1 ponderada por la frecuencia real de cada clase. No examinamos valores fuera de ese intervalo.

Si un falso positivo cuesta 1 y una omisión x≥0, la pérdida es FP+x·FN. H supera en verdaderos positivos a cada competidor i. Tiene la menor pérdida en solitario si y solo si x supera el valor T de abajo. Al variar las matrices con un mismo m, esa victoria estricta es posible si y solo si x > 797/1706 y está garantizada si y solo si x > 896/1621. Se excluyen los empates en los límites. Con m=60945 y x=1/2 la pérdida del modelo de cuatro oraciones menos la de H puede ser +111/2 o −171/2.

`F1_weighted = (m·F1₊ + (542081−m)·F1₋)/542081`

`T = maxᵢ (FP_H − FPᵢ)/(TP_H − TPᵢ)`

## V-K · ¿Cuántos votos bastan?

Fijamos los verdaderos y falsos positivos de cada modelo en el ejemplo de +111/2. En cada clase real de n oraciones, cᵢ cuenta las predicciones positivas del modelo i. Las dos desigualdades de abajo son necesarias y suficientes para que exactamente y oraciones reciban al menos k votos. Se asigna al grupo ganador el máximo posible de votos de cada modelo y el resto al otro grupo. En cada grupo se recorren posiciones consecutivas en círculo para que los totales por oración difieran a lo sumo en uno.

La pérdida de H es 39083/2. Con al menos 4 votos los extremos de la pérdida son 2650 y 73705/2. Con al menos 3 son 0 y 70451/2. Solo la segunda regla acepta el empate a tres.

`Σ min(cᵢ,y) ≥ k·y`

`Σ max(cᵢ−y,0) ≤ (k−1)(n−y)`

## V-J · ¿Bastan todas las tablas conjuntas de cinco modelos?

Dos ejemplos sintéticos coinciden en cada clase real para cualquier subconjunto de hasta cinco modelos. A las oraciones positivas añadimos una vez cada patrón de seis bits con un número impar de unos en un caso y par en el otro. Al omitir cualquier bit desaparece la diferencia. Los seis identifican conjuntamente 21851 y 21852 positivos reales. Con al menos 4 votos hay 21857 y 21867 verdaderos positivos y 0 falsos positivos en ambos casos. La pérdida del voto menos la de H es +5/2 y −5/2. Desconocemos las predicciones conjuntas y los costes reales. No reentrenamos los modelos ni estimamos un efecto causal del contexto.

## Reproducción y alcance

Ejecute desde la raíz del repositorio con la biblioteca estándar de Python 3.10 o posterior. Se usa el punto decimal. Se rechazan los recuentos fuera de rango y los valores no enteros. El rendimiento real requiere predicciones conjuntas por oración.

Python comprueba todos los ejemplos y entradas inválidas. Node.js 18 o posterior verifica por separado los umbrales de coste, los límites de la votación y ambas tablas conjuntas.

```sh
python -B references/citation-votes/check.py
node references/citation-votes/crosscheck.cjs
```

Salida esperada (Python) — `V-L 797/1706 896/1621 | V-K 4 and 3 | V-J +5/2 -5/2 | tiny 1059`

[loss.py](loss.py) · [vote.py](vote.py) · [overlap.py](overlap.py) · [results.json](results.json) · [check.py](check.py) · [crosscheck.cjs](crosscheck.cjs)

## Fuentes

Gosangi, R., Arora, R., Gheisarieha, M., Mahata, D., & Zhang, H. (2021). [On the Use of Context for Predicting Citation Worthiness of Sentences in Scholarly Articles](https://doi.org/10.18653/v1/2021.naacl-main.359). *NAACL-HLT*, 4539–4545. [ACL-cite](https://doi.org/10.5281/zenodo.4651554) (p. 4541, n. 5).

V1.0 · [Afirmaciones](claims.json) · [Esquema](schema.json) · [Registro](../../RESEARCH.md#es-17) · [Condiciones](../../LICENSING.md#es)
