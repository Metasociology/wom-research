# wom-research

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

**When two situations look identical on paper, what else would we need to observe to tell them apart?**

We turn the measurement methods and reasoning in social science papers into code and run it in several programming languages. We check whether the conclusions follow from the researchers’ observations and assumptions. Then we hold the data constant and see what changes when we vary one assumption.

[Full index](INDEX.md) · [documents.tsv](documents.tsv)

<a id="metasociology-research-programme--14"></a>

## Metasociology · First line of research

Writing out the steps in code can reveal assumptions a paper leaves unstated. If an AI system adds such an assumption while reproducing a study, other researchers need to see where its interpretation entered the analysis. The cases we collect in this first line of research guide the second. They help us decide what researchers and AI systems need to express in wom, the programming language we are designing for them to use together.

Implementing the same study in several languages helps us distinguish choices the researcher made from the effects of language defaults. As we identify those differences, we decide which rules researchers should be able to specify in wom. Our [comparison across nine languages](examples/cross-language/README.md#design) illustrates how this works.

[Metasociology](https://github.com/Metasociology) · [The wom problem](references/wom-problem/README.md) · [The meaning of the name](references/wom-problem/README.md#name-and-scope)

**wom-research** · [wom](https://github.com/Metasociology/wom/blob/main/README.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.md)

[Editorial and review record](RESEARCH.md#en-research-design)

<a id="research"></a>
<a id="four-topics-in-wom-research"></a>
<a id="topics"></a>

## Research topics

Part I includes examples you can run and code for checking the reasoning in published studies. Parts II through VI introduce the research questions for each topic. Parts II and III also include suggested readings.

<a id="connections"></a>

### Part I · Connections

To explain how a study influenced people’s behavior, we first need to know whom its findings reached and how. Social ties link people. Citations link papers. What can we learn by mapping these connections?

- **Topic 1** · [Measurement and inference in social networks](references/social-capital/README.md)
- **Topic 2** · [Social relationships and health](references/health-networks/README.md)
- **Topic 3** · [Citations and research evaluation](INDEX.md#topic-3)

[157 rules in nine programming languages](examples/cross-language/README.md) · [Execution and coverage](examples/cross-language/README.md#replay)

<a id="simulation"></a>

### Part II · Simulation

Suppose people in a network like those in Part I change how they act after seeing the choices others make and what happens as a result. How might that pattern reshape a community over time?

- **Topic 4** · [Game theory and social interaction](references/game-theory/README.md)
- **Topic 5** · [Power, punishment and the institution of avowal](INDEX.md#topic-5)
- **Topic 6** · [Agent-based social simulation](INDEX.md#topic-6)

### Part III · Actors and objects

Suppose a simulation in Part II uses a single agent to decide on punishment. If several people follow a set of rules to review the records and reach a decision, where should we draw the boundary around that agent?

- **Topic 7** · [Actor-network theory](INDEX.md#topic-7)
- **Topic 8** · [Object-oriented ontology](INDEX.md#topic-8)
- **Topic 9** · [Assemblage theory](INDEX.md#topic-9)

### Part IV · Entrepreneurship

Part III asks when we can treat several people as a single actor. Suppose one person saw a possibility and another found a way to make it a reality. When we credit a single entrepreneur with an innovation, how much did that person achieve on their own?

- **Topic 10** · [The nature and development of entrepreneurship](INDEX.md#topic-10)
- **Topic 11** · [Opportunity discovery, opportunity creation and innovation](INDEX.md#topic-11)
- **Topic 12** · [Entrepreneurship and social development](INDEX.md#topic-12)

### Part V · Opportunities and rewards

As [the example in Part IV](INDEX.md#topic-12) suggests, one person’s failure can open up an opportunity for someone else. Does the person who creates an opportunity also reap the greatest reward from it?

- **Topic 13** · [Social position and the formation of ties](INDEX.md#topic-13)
- **Topic 14** · [Social networks and status attainment](INDEX.md#topic-14)
- **Topic 15** · [Institutions and the structure of rewards](INDEX.md#topic-15)

### Part VI · Language and human interdependence

Imagine the story of the Tower of Babel in reverse. If people who had scattered across the world and come to speak different languages could once again understand one another, would they gather in one place to build the same tower?

- **Topic 16** · [Linguistic diversity and cultural evolution](INDEX.md#topic-16)
- **Topic 17** · [Translation and mutual understanding](INDEX.md#topic-17)
- **Topic 18** · [Global connections and group differentiation](INDEX.md#topic-18)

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

[Original README and index](RESEARCH.md#en) · OpenAI Codex `gpt-6.3-astra` (`high`) · No independent review

The researcher chose to move this repository to Metasociology. OpenAI Codex `gpt-6.3-astra` (`ultra`) handled the transfer, link and citation updates, edits in five languages and self-checks. A supporting session with the same settings inspected the links before the move. Research results are unchanged.

</details>
