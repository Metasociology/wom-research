# wom-research

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**When two situations look identical on paper, what else would we need to observe to tell them apart?**

We read social science papers to trace how researchers draw conclusions from their observations. We turn their methods of measurement and the steps in their reasoning into code and run it in several programming languages. With the data held constant, we check whether changing an assumption changes the conclusion.

[Full index](INDEX.md) · [documents.tsv](documents.tsv)

<a id="metasociology-research-programme--14"></a>

## Metasociology · First line of research

[Metasociology](https://github.com/Metasociology) · [The wom problem](references/wom-problem/README.md)

**wom-research** · [wom](https://github.com/Metasociology/wom/blob/main/README.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.md)

[Connections between studies and scope of editorial review](RESEARCH.md#en)

<a id="research"></a>
<a id="four-topics-in-wom-research"></a>
<a id="topics"></a>

## Research topics

<a id="connections"></a>

### Part I · Connections

Social ties link people. Citations link papers. What can we learn by mapping these connections?

- **Topic 1** · [Measurement and inference in social networks](references/social-capital/README.md)
- **Topic 2** · [Social relationships and health](references/health-networks/README.md)
- **Topic 3** · [Citations and research evaluation](INDEX.md#topic-3)

<a id="simulation"></a>

### Part II · Simulation

Suppose people change how they act after seeing the choices others make and what happens as a result. How might that pattern reshape a community over time?

- **Topic 4** · [Game theory and social interaction](references/game-theory/README.md)
- **Topic 5** · [Power, punishment and the institution of avowal](INDEX.md#topic-5)
- **Topic 6** · [Agent-based social simulation](INDEX.md#topic-6)

### Part III · Actors and objects

Suppose a simulation represents the decision to punish as the act of a single agent. If several people, rules and records shape the decision, where should we draw the boundary around that agent?

- **Topic 7** · [Actor-network theory](INDEX.md#topic-7)
- **Topic 8** · [Object-oriented ontology](INDEX.md#topic-8)
- **Topic 9** · [Assemblage theory](INDEX.md#topic-9)

[Research material · An unfinished capstone portfolio](INDEX.md#capstone-2024)

## Examples and checks

- [Empty rosters and indeterminate responses](references/health-networks/README.md#input-boundaries)
- [Early identification of highly cited papers](references/citation-ranks/README.md)
- [How often did we count the same input?](references/input-checks/README.md) · [Research record and AI contributions](RESEARCH.md#en-input-checks)
- [Reported attempts to mediate and betweenness centrality](examples/02-third-party/README.md)

<details>
<summary>Introductory example</summary>

In a simulated survey about seeking advice, B named no one and C did not respond. A named both of them.

Run from the repository root with Python 3.12.

PowerShell

```powershell
Get-Content examples/01-advice/responses.tsv | python -B examples/01-advice/advice.py
```

Bash

```sh
python -B examples/01-advice/advice.py < examples/01-advice/responses.tsv
```

B made zero nominations. The number C made is unknown (`UNKNOWN`). C received one nomination.

[Survey nonresponse and explicit non-nomination](examples/01-advice/README.md) · [responses.tsv](examples/01-advice/responses.tsv)

</details>

## Credits and contributions

[Research record and AI contributions](RESEARCH.md#en) · [Citation](CITATION.cff) · [Contributing](CONTRIBUTING.md#en) · [Licensing](LICENSING.md#en) · [Agent instructions](AGENTS.md)

<details>
<summary>All research records</summary>

[01](RESEARCH.md#en-01) · [02](RESEARCH.md#en-02) · [03](RESEARCH.md#en-03) · [04](RESEARCH.md#en-04) · [05](RESEARCH.md#en-05) · [06](RESEARCH.md#en-06) · [07](RESEARCH.md#en-07) · [08](RESEARCH.md#en-08) · [09](RESEARCH.md#en-09) · [10](RESEARCH.md#en-10) · [11](RESEARCH.md#en-11) · [12](RESEARCH.md#en-12) · [13](RESEARCH.md#en-13) · [14](RESEARCH.md#en-14) · [15](RESEARCH.md#en-15) · [16](RESEARCH.md#en-16) · [17](RESEARCH.md#en-17) · [18](RESEARCH.md#en-18) · [Repository transfer](RESEARCH.md#en-transfer)

[Apache-2.0](LICENSE) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

</details>

<details>
<summary>AI contributions to prior work</summary>

[AI contributions to prior work](RESEARCH.md#en) · OpenAI Codex `gpt-6.3-astra` (`high`, `ultra`) · Anthropic Claude Code `claude-fable-5-2` (`max`, `medium`¹) · `claude-opus-5-6` (`high`)

¹ Only for summarizing interrupted work.

[README and index](RESEARCH.md#en) · OpenAI Codex `gpt-6.3-astra` (`high`) · No independent review

The researcher chose to move this repository to Metasociology. OpenAI Codex `gpt-6.3-astra` (`ultra`) handled the transfer, link and citation updates, edits in five languages and self-checks. A supporting session with the same settings inspected the links before the move. Research results are unchanged.

</details>
