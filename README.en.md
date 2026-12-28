# wom-research

[한국어](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

This archive translates measurement rules and assumptions from social science papers into code and compares implementations on the same inputs.

[Full index](INDEX.en.md) · [documents.tsv](documents.tsv) · [wom](https://github.com/Metasociology/wom/blob/main/README.en.md) · [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.en.md) · [Words & Conditions](https://github.com/Metasociology/words-and-conditions/blob/main/README.en.md)

## Example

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

[Survey nonresponse and explicit non-nomination](examples/01-advice/README.en.md) · [responses.tsv](examples/01-advice/responses.tsv)

## Research

- [Reported attempts to mediate and betweenness centrality](examples/02-third-party/README.en.md)
- [Measurement and inference in social networks](references/social-capital/README.en.md)
- [Social relationships and health](references/health-networks/README.en.md)
- [Early identification of highly cited papers](references/citation-ranks/README.en.md)

## Credits and contributions

[Distinguishing the researcher’s perspective from research evidence](RESEARCH.md#en-principles)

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

</details>

[README and index](RESEARCH.md#en) · OpenAI Codex `gpt-6.3-astra` (`high`) · No independent review

The researcher chose to move this repository to Metasociology. OpenAI Codex `gpt-6.3-astra` (`ultra`) handled the transfer, link and citation updates, edits in five languages and self-checks. A supporting session with the same settings inspected the links before the move. Research results are unchanged.
