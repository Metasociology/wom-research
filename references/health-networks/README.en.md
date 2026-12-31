# Social relationships and health

**English** · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 2](../../INDEX.md#topic-2)

Can living alone establish social isolation? A household roster, a list of discussion partners and a question about whom one can ask for help measure different relationships. This collection compares whom each study counts and which inferences it suspends when an answer is missing.

[Questions and rules by study](STUDIES.md) · [34 sources](works.tsv) · [Citation checks](citation-map.tsv) · [08](../../RESEARCH.md#en-08)

We checked the text or relevant pages of 32 of 34 works. H17 illustrates a limit of inference from an abstract. H32 is a bibliographic record only. H28, H29 and H32 have no separate citation tally here. Replicating empirical findings would also require the underlying data and estimation procedures.

<a name="input-boundaries"></a>

## Empty rosters and indeterminate responses

Suppose a respondent lives with one other person, lists no discussion partners and reports no further nominations. The count of discussion partners outside the household is **zero**. If a name consists entirely of blank characters, the count is unknown. Counting that entry as one person or dropping it would change what the response means.

| Input | Decision |
|---|---|
| An array or object for the change in health | If the other conditions hold, only the fifth result is `null`. Age 779 months is below 65 years. The threshold is 780 months. |
| A blank name among support providers | With valid family and household rosters, retain both set differences and leave the three support counts unknown. |
| An unidentified family member, household member, daily contact or discussion partner | The entire result of that rule is `null`. |

An empty string or a string consisting solely of the [30 listed code points](rules/input-boundaries.json) counts as a blank name. The list includes U+FEFF, U+0085 and U+001C. It excludes U+200B. If any other character occurs, the original string is preserved. For instance, `"p"` and `" p"` count separately. This convention serves the comparison. It cannot establish a person's identity or recover missing responses.

The measures draw on [health insurance and self-rated health](STUDIES.md#h25), pp. 127–132 and Table 5 on p. 137, the [book review on families](STUDIES.md#h27), pp. 208–213, [daily contacts](STUDIES.md#h28), p. 388, Figure XII-19, note 2, and [ties outside the household](STUDIES.md#h30), p. 69, note 5 and pp. 95 and 110. See the [bibliography](works.tsv) and [locations by rule](rules/coverage.tsv).

Run from the repository root with Python and Node.js. Both implementations check 573 existing synthetic cases across 87 rules and 192 separate boundary cases. The latter comprise 186 checks of the empty string and 30 characters in six positions, three health response cases and three cases covering a character outside the list and preservation of identifiers.

```sh
python -B references/health-networks/rules/check.py
```

Each example gives the rule name, argument array and expected result, in that order. [Input schema](rules/input-boundaries.schema.json) · [Check script](rules/check.py) · [Python](rules/c/rules.py) · [JavaScript](rules/c/rules.mjs) · [Reason for the change and review scope](../../RESEARCH.md#en-input-boundaries)

## [H29](STUDIES.md#h29) · When a response about rest is missing

H29 takes an indicator of sufficient rest, an indicator of interference with rest and two item responses about the capacity to rest. The items use printed response codes 1 through 5. Zero denotes an unanswered item.

```python
from runpy import run_path

h29 = run_path("references/health-networks/portable/spec.py")["h29"]
assert h29(1, 0, 0, 3) == 1
assert h29(0, 1, 0, 3) == 0
assert h29(1, 0, 6, 3) == 99
```

The first case is classified from the report of sufficient rest. The second lacks a required response. The third is rejected before classification because a response is out of range. If the interference indicator itself is unknown, the input diagnostic reports missing data, while the published classification can still use a report of sufficient rest.

[`printed`](contrasts/trends/contrasts.py) · [`diagnose`](portable/validation.py)

## [H20](STUDIES.md#h20) · A change in coefficients across models

For the year immediately preceding spousal loss, the coefficient is 0.334 in model 1 and −0.040 in model 2. The authors report a significant change. A change in the significance markers alone cannot establish this. In 32 of 40 comparisons, the expression under the square root in the printed formula stays negative even after allowing for rounding. For women three to seven years before spousal loss, the exclusion in the prose conflicts with the parenthetical p-value.

[H20-tests.tsv](contrasts/limits/H20-tests.tsv) · [check.py](contrasts/limits/check.py)

## Run the checks on the same inputs

Run these commands from the repository root with Python 3.10 or later and Node.js 18 or later. The default checks run Python, JavaScript and SQLite. Some checks for additional tools compare stored results.

```sh
python -B references/health-networks/check.py
python -B references/health-networks/contrasts/limits/check.py --study H20
```

## Programs and scope of verification

- [Python, JavaScript, SQL, R, Julia, Rust, C#, Java](portable/) · One rule from each of 33 works is implemented in eight languages. Of the 1,171 cases per language, 281 have hand-specified expectations. The translations share a source expression, so agreement alone cannot validate the interpretation of a study. [281](portable/examples.txt) · [check.py](portable/check.py) · [run.json](portable/run.json)
- [Python, JavaScript](rules/coverage.tsv) · Separate Python and JavaScript implementations cover 87 rules and 573 shared cases. The evidence used to develop a rule can differ from the edition checked later. Further comparisons cover study-specific models and boundary cases for individual responses. [573](rules/examples.jsonl) · [H01–H34](STUDIES.md)
- [Rattle](ports/) · [Lean](proofs/) · The default check verifies stored Rattle runs. An optional check executes the Rust-compatible subset. The Lean theorems hold under the stated definitions and assumptions. `python -B references/health-networks/check.py --rust`

### Optional runs and prerequisites

Run each command separately from this directory. Replace the placeholders in angle brackets with paths to existing tools.

| Command | Tested environment |
|---|---|
| `python -B portable/check.py --julia <julia>` | Julia 1.10.14 executable |
| `python -B portable/check.py --webr <npm-project>` | An npm project containing webR 0.6.1 and Node.js 24 |
| `python -B portable/check.py --native` | Rust stable and the .NET Framework 4 C# compiler on Windows |
| `python -B portable/check.py --java` | Docker with the exact local JDK 21 image specified by the checker |
| `python -B proofs/check.py --lean <lean>` | Lean 4.8.0 executable. Checks 26 theorems, 566 computations and five deliberately incorrect variants. |
| `python -B ports/check.py --stage0 <rattle> --program main.rt` | Linux with the specified source revision and a built AnTT. This compiles and runs 148 cases without proving contracts. |

[Lean](proofs/run.json) · [Rattle](ports/run.json) · [stage0](ports/check.py) `--unproved`

## Citation locations and work identity

The 1,545 printed entries yield 1,543 keys after two duplicate pairs within a study are merged. The 137 entries without a confirmed use include nine tentative matches. Each ID identifies a position within a list. Missing identifiers or notes do not establish that a work was never cited.

H01-001 is the first item in the list for H01. A DOI or PMID is available for 653 entries. The same work can occur in different studies even after duplicates are merged within each study.

[citation-map.tsv](citation-map.tsv) · [citation-counts.tsv](citation-counts.tsv)

## [wom · 08](../../RESEARCH.md#en-08)

- Implementation, translation and internal checks · OpenAI Codex · `gpt-6.3-astra` · `ultra`
- Three independent reviews before release · Anthropic Claude Code · `claude-opus-5-6` · `high`

We added reported tests and counterexamples after the third review. The release package and translations received internal checks. No human scholarly or translation review is on record.
