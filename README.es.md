# wom-research

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**¿Qué más tendríamos que observar para distinguir dos situaciones que parecen idénticas en los registros?**

Leemos artículos de ciencias sociales para reconstruir cómo pasan los investigadores de sus observaciones a sus conclusiones. Traducimos sus métodos de medición y los pasos de su razonamiento a código y lo ejecutamos en varios lenguajes de programación. Así comprobamos si, con los mismos datos, la conclusión cambia al modificar un supuesto.

[Índice completo](INDEX.es.md) · [documents.tsv](documents.tsv)

<a id="programa-de-investigación-metasociology--14"></a>

## Primera línea de investigación de Metasociology

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.es.md) · [El problema wom](references/wom-problem/README.es.md)

**wom-research** · [wom](https://github.com/Metasociology/wom/blob/main/README.es.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.es.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.es.md)

[Relación entre los estudios y alcance de la revisión editorial](RESEARCH.md#es)

<a id="estudios"></a>
<a id="los-cuatro-temas-de-wom-research"></a>
<a id="topics"></a>

## Temas de investigación

<a id="conexiones"></a>

### Parte I · Conexiones

Podemos representar en forma de red tanto las relaciones entre personas como las citas que vinculan unos artículos con otros. ¿Qué podemos aprender de esas redes?

- **Tema 1** · [Medición e inferencia en redes sociales](references/social-capital/README.es.md)
- **Tema 2** · [Relaciones sociales y salud](references/health-networks/README.es.md)
- **Tema 3** · [Citas y evaluación de la investigación](INDEX.es.md#topic-3)

<a id="simulación"></a>

### Parte II · Simulación

Supongamos que las personas cambian su forma de actuar al observar las decisiones de los demás y sus consecuencias. ¿Cómo cambiaría una comunidad si esto se repitiera una y otra vez?

- **Tema 4** · [Teoría de juegos e interacción social](references/game-theory/README.es.md)
- **Tema 5** · [Poder, castigo y la confesión como institución](INDEX.es.md#topic-5)
- **Tema 6** · [Simulación social basada en agentes](INDEX.es.md#topic-6)

### Parte III · Actores y objetos

Supongamos que en una simulación un solo agente decide a quién castigar. Si en la decisión intervienen varias personas, normas y registros, ¿dónde trazamos los límites de ese agente?

- **Tema 7** · [Teoría del actor-red](INDEX.es.md#topic-7)
- **Tema 8** · [Ontología orientada a objetos](INDEX.es.md#topic-8)
- **Tema 9** · [Teoría de los ensamblajes](INDEX.es.md#topic-9)

[Material de investigación · Portafolio inconcluso del proyecto de fin de estudios](INDEX.es.md#capstone-2024)

## Ejemplos y comprobaciones

- [Listas vacías y respuestas indeterminadas](references/health-networks/README.es.md#input-boundaries)
- [Identificación temprana de artículos muy citados](references/citation-ranks/README.es.md)
- [¿Cuántas veces contamos la misma entrada?](references/input-checks/README.es.md) · [Registro de investigación y aportes de la IA](RESEARCH.md#es-input-checks)
- [Intentos de mediación declarados y centralidad de intermediación](examples/02-third-party/README.es.md)

<details>
<summary>Ejemplo introductorio</summary>

En una encuesta simulada sobre a quién se pide consejo, B indicó que no había recurrido a nadie. C no respondió. A mencionó a ambos.

Ejecuta el ejemplo desde la raíz del repositorio con Python 3.12.

PowerShell

```powershell
Get-Content examples/01-advice/responses.tsv | python -B examples/01-advice/advice.py
```

Bash

```sh
python -B examples/01-advice/advice.py < examples/01-advice/responses.tsv
```

B no hizo ninguna nominación. Se desconoce cuántas hizo C (`UNKNOWN`). C recibió una nominación.

[Falta de respuesta y declaración explícita de que no se nominó a nadie](examples/01-advice/README.es.md) · [responses.tsv](examples/01-advice/responses.tsv)

</details>

## Créditos y contribuciones

[Registro de investigación y contribuciones de la IA](RESEARCH.md#es) · [Cómo citar](CITATION.cff) · [Cómo contribuir](CONTRIBUTING.md#es) · [Licencias](LICENSING.md#es) · [Instrucciones para agentes](AGENTS.md)

<details>
<summary>Registro completo</summary>

[01](RESEARCH.md#es-01) · [02](RESEARCH.md#es-02) · [03](RESEARCH.md#es-03) · [04](RESEARCH.md#es-04) · [05](RESEARCH.md#es-05) · [06](RESEARCH.md#es-06) · [07](RESEARCH.md#es-07) · [08](RESEARCH.md#es-08) · [09](RESEARCH.md#es-09) · [10](RESEARCH.md#es-10) · [11](RESEARCH.md#es-11) · [12](RESEARCH.md#es-12) · [13](RESEARCH.md#es-13) · [14](RESEARCH.md#es-14) · [15](RESEARCH.md#es-15) · [16](RESEARCH.md#es-16) · [17](RESEARCH.md#es-17) · [18](RESEARCH.md#es-18) · [Traslado del repositorio](RESEARCH.md#es-transfer)

[Apache-2.0](LICENSE) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

</details>

<details>
<summary>Contribuciones de la IA a los estudios previos</summary>

[Contribuciones de la IA a los estudios previos](RESEARCH.md#es) · OpenAI Codex `gpt-6.3-astra` (`high`, `ultra`) · Anthropic Claude Code `claude-fable-5-2` (`max`, `medium`¹) · `claude-opus-5-6` (`high`)

¹ Solo para resumir el trabajo interrumpido.

[Página de inicio e índice](RESEARCH.md#es) · OpenAI Codex `gpt-6.3-astra` (`high`) · Sin revisión independiente

Por decisión de la persona responsable de la investigación, se transfirió el repositorio a Metasociology. OpenAI Codex `gpt-6.3-astra` (`ultra`) realizó la transferencia, actualizó los enlaces y los datos de citación, editó las cinco versiones y efectuó comprobaciones propias. Una sesión de apoyo con la misma configuración examinó los enlaces antes del traslado. Los resultados de investigación no han cambiado.

</details>
