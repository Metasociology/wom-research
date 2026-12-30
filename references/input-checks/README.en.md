# How often did we count the same input?

[한국어](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

Several synthetic histories can use the same pairing. Calls can therefore outnumber distinct inputs. Even when two implementations compute the same values, they may accept different inputs. These three checks cover the existing synthetic examples.

[Research record and AI contributions](../../RESEARCH.md#en-input-checks) · [results.json](results.json) · [results.schema.json](results.schema.json)

<a name="ranks"></a>

## Midranks and separate pairings

The 46 pairings indexed by history, year and target use 30 distinct calculation inputs. The 34 matches to Table 1 represent 18 inputs. The 36 matches using the 2007 values in the text represent 20.

Ties receive midranks. Two inputs coincide when both targets and the ordered triples of early citations, final citations and paper counts coincide. We check that yearly margins hold and cumulative citations never decrease. Integer comparisons then test whether the correlation of centered ranks lies in the rounding interval. Some inputs match both readings. The 72 distinct fixed inputs give 0/72 under either reading. For separate assignments, 34/72 and 36/72 still count attainable comparisons out of 72 each. The 30 inputs do not constitute independent samples. Joint attainment in one history across years remains unverified.

[Citation ranks and source](../citation-ranks/README.en.md) · [histories.json](../citation-ranks/histories.json) · [pairs.json](../citation-ranks/pairs.json)

## When the health change response is a list or an object

Ages 779 and 780 months bracket the age-65 threshold. After the other checks passed, the earlier Python code raised an exception 63 times each for `[]`, `[1]` and `{}` in the last field. Across 28,224 calls the exception count fell from 189 to 0. The earlier 28,035 returns were unchanged. In the other 189 calls the first four fields followed their existing rules and the fifth was set to unknown. The third and fourth fields can also be unknown if their inputs are not booleans. The grid combines 6×14×7×3×16 options across five arguments. The script reconstructs the previous decision on this grid. We also checked the earlier public code directly. The separate 192 boundary examples, including roster checks, are counted separately.

[Health inputs](../health-networks/README.en.md#input-boundaries) · [H25_cut](../health-networks/rules/c/rules.py)

## Agreement on values and differences in rejection

For 111 original examples covering 24 social network rules, both implementations agreed on 87 returns and 24 rejections. For each example we made 150 attempts, adding one of −1, 1, 2, −3 or 7 to one integer. Booleans were excluded. Of 16,650 attempts, 3,300 repeated the input because it contained no eligible integer.

Both implementations returned matching results in 8,615 calls and rejected 7,434. Python alone returned a value in 0 calls. In 601 calls SQLite returned a value that Python rejected. Those calls cover 101 of 2,303 distinct rule and argument combinations. These queries reproduce the discrepancy. A returned value cannot establish input validity. Agreement for the other 20 rules is limited to these cases. For example, with a participation threshold of −1, Python rejects the input and SQLite returns group shares.

|Rule|Attempts|SQLite only|Distinct SQLite-only inputs|Failed Python conditions and counts|
|---|---:|---:|---:|---|
|R13|600|356|47|Action 176 and report 180 outside {0, 1}|
|C02|750|144|14|Negative peer counts 70, writer counts 67, years elapsed 7|
|C10|750|12|3|Negative participation threshold 12|
|C16|750|89|37|Negative contacts 10 and symptom scores 11, loneliness outside 1–4 in 68|

[Theory](../social-capital/studies/claims/theory/README.en.md) · [Networks](../social-capital/studies/claims/networks/README.en.md) · [Health](../social-capital/studies/claims/health/README.en.md) · [Counts for all 24 rules](network_counts.tsv) · [diagnostic.sql](diagnostic.sql)

## Reproduction and evidence

Run from the repository root. Tested with Python 3.12.10 and SQLite 3.49.1. Input order follows the files in theory, networks and health, with seed 9. Objects are compared in field order and booleans as 0 or 1. The absolute numeric tolerance is 10⁻¹¹. No individual records or model refits are involved.

```sh
python -I -B references/input-checks/check.py
```

[check.py](check.py) · [Research record and AI contributions](../../RESEARCH.md#en-input-checks) · [LICENSING.md](../../LICENSING.md#en)
