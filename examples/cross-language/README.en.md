# Comparing implementations across languages

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

The [published edition](edition-321f5eb.json) fixes the inputs, answers, rule counts and index for the comparison below. The [registry](registry.json) lists the topics, commands and implementations used by each batch. A new batch may use a different set.

## 157 rules in nine programming languages

**What happens when two variables are almost perfectly correlated?** Consider a hypothetical study of inequality, distrust and mortality. Suppose the correlation between inequality and distrust is 0.9999999999999999 and each has a correlation of 0.3 with mortality. In [case 734](batch05/cases.jsonl), the two standardized regression coefficients both round to **0.15**. Rounding the first correlation to 1 before fitting the model makes it impossible to separate the two coefficients.

[The calculation](batch05/cases.py) uses the decimal values to solve two equations before rounding. It illustrates how precision affects an estimate. The correlations alone cannot establish that inequality affects mortality through distrust.

| Topic | Batches | Rules | Scored cases | Expected rejections |
|---|---|---:|---:|---:|
| [Social networks](../../references/social-capital/README.md) | 01–23 | 116 | 26805 | 16119 |
| [Relationships and health](../../references/health-networks/README.md) | 24–25 | 22 | 9762 | 4545 |
| [Citations and research evaluation](../../INDEX.md#topic-3) | 26 | 19 | 10211 | 4804 |

[Rule index](index.tsv) · [check.py](check.py) · [Research record](../../RESEARCH.md#en-nine-languages) · [Licensing](../../LICENSING.md#en)

## Reproducing the comparison

From the repository root, use Python 3.12 to regenerate one batch in memory and compare it byte for byte with the published cases. Omit `--batch batch05` to check all 26 batches. The second command runs the Python implementation on the same examples.

```sh
python -B examples/cross-language/check.py --batch batch05
python -I -B -X utf8 examples/cross-language/kit/harness.py run batch05 Python
```

On Windows the original comparison used the versions below. Python supplies SQLite. The [runner](kit/registry.py) checks runtime settings and `PATH` before looking in standard Windows locations.

Python 3.12.10 · JavaScript (Node.js 24.14.0) · R 4.6.2 · Julia 1.13.6 · SQL (SQLite 3.49.1) · Rust 1.97.0 · Java (OpenJDK 21) · C# (.NET Framework 4) · Perl 5.38.2

```sh
python -B examples/cross-language/check.py --run
```

Keep [the study files](../../references) from the same revision. Set `WOM_INPUT` only if they are in another checkout, pointing it at that repository’s root. The [additional inputs](regression/inputs.jsonl) contain no answer key.

## Reading the results

Each implementation receives the same raw JSON. The [runner](kit/harness.py) compares fresh returns with independently calculated targets in each batch’s `cases.py`. In `compare.tsv`, `same` means an exact match or an expected rejection, `kind` means equal numbers represented as integers and floats, and `near` allows a difference of up to `1e-12 × max(1, |target|)` for a floating-point target. `summary.json` gives totals. `Python+` and `JavaScript+` identify the versions with input checks.

All nine implementations met the criteria for **46,778 cases each**, including 25,468 expected rejections. We report 23 more cases separately (`look:`). Twenty probe numerical precision and three use U+0000 in a name, which R cannot store in a string. The examples use synthetic inputs or published numbers. Agreement covers these calculations and says nothing about whether the studies established a causal effect.

The [boundary checks](regression/boundary.py) verify that `1/C09.pathway` accepts an input when the determinant is exactly −10⁻¹². [R13.adjusted](batch22/cases.py) rounds a percentage to six decimal places, with exact ties going toward the greater value (−0.1953125 → −0.195312). For these two rules, decimal precision matters. SQLite may interpret long decimal literals differently. In R, SQL, Rust and Perl, percentages with a magnitude over nine billion use floating-point arithmetic.

In a count field, `1.0` can represent one. Neither `true` nor `"1"` can. An undefined mean for an empty group is `null`. Some rules also impose implementation limits, including 1,000,000 people for `1/C09` and a list of 50 entries for `R30.losses`. The input contracts in each `cases.py` specify the remaining constraints.

<a id="replay"></a>

## Execution and coverage

```sh
python -B ci/check.py core
python -B ci/check.py core --language Python
```

Run the first command to regenerate every batch and compare fresh results for every registered implementation. The second selects Python alone. With `--available`, an unavailable tool is reported separately and an incomplete run exits with code 2. A wrong answer or unexpected error fails the check. Add `--reports` to `check.py --run` to keep the tables. `freeze` cannot replace released cases.

The [CI profiles](../../ci/checks.json) require all nine implementations of this edition on Ubuntu, Windows and macOS. Windows uses the .NET Framework compiler. The other systems use a local .NET SDK (8 or later) with matching reference assemblies. The profiles specify requirements. Only the logs for a given revision show which checks ran.

Batches 22 and 23 have no embedded targets from the original programs. A [separate comparison](kit/source_checks.py) links one field in each of 3 of the 173 reference inputs in batch 22 and the complete results of all 80 in batch 23, with changes of representation. The other 170 inputs in batch 22 have no direct comparison here. We check all 274 `R13.adjusted` cases from decimal inputs, including 74 exact midpoints and 17 expected rejections. The rounded field must match exactly. An internal exception or a failure to serialize a result cannot count as an expected rejection.

<a id="design"></a>

## What the comparison tells us about designing wom

In case 734, the point at which we rounded the numbers determined whether we could estimate the two coefficients separately. Another researcher could use the same equations and still fail to reproduce the calculation if the software rounded the correlation to 1 as it read the data.

How should researchers record in [wom](https://github.com/Metasociology/wom/blob/main/README.md) the precision used to read the inputs and the step at which they rounded the values? If either changes, which estimates need another look? Questions like these shape the language as we work through more studies.
