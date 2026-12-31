# Do reviewers agree less when the bibliometric rating is inconclusive?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

The answer depends on the reference group. In the second exercise, reviewer agreement in the inconclusive group was higher in six of ten areas when compared with the definite group and in five when compared with the whole area.

**AM01.3** · [15](../../RESEARCH.md#en-15) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## AM-N · Samples and missing assessments

Alberto Baccini, Lucio Barabesi & Giuseppe De Nicolao (2020-11-18). [On the agreement between bibliometrics and peer review: Evidence from the Italian research assessment exercises](https://doi.org/10.1371/journal.pone.0242520). *PLOS ONE* 15(11), e0242520. § 1 ¶ 4, §§ 3–6. AM-K · § 5 ¶¶ 11–12 (3)–(4), ¶¶ 5, 8 (1)–(2).

We chose a study that applied bibliometrics and peer review to the same papers and also reported agreement between two reviewers. It used stratified samples by research area of journal articles submitted to the Italian research assessment exercises. EXP1 covers outputs from 2004–2010 and EXP2 from 2011–2014. These years alone do not tell us how long citations accumulated for each paper.

The first sample in Table 1 contains 9,199 papers. In Table 2, the second sample sums to 7,559 across areas but the printed total is 7,667. The reason for the difference of 108 is unknown. Separately, 503 papers lack a peer assessment. Period, grade scale, awareness of the experiment and missingness changed together, so we cannot attribute the difference between exercises to time alone.

## AM-R · Agreement between two reviewers

DBR denotes papers with definite ratings based on citations and journal indicators, IR those with inconclusive ratings and ALL the whole area. Area 13 relied on journal classification alone and has no IR, so we omit it from both comparisons. Reviewers also received bibliometric information when available. The individual reviewers’ grades are distinct from the final peer grade assigned later.

We compare point estimates of weighted kappa κ₁ for the two reviewers where both grades are available in Tables 5–6. Each cell counts areas with a higher IR estimate over eligible areas, with each area counted once. Neither column measures agreement between the two evaluation methods.

|Exercise|IR > DBR|IR > ALL|
|---|---:|---:|
|EXP1|2/9|2/9|
|EXP2|6/10|5/10|

In EXP2 area 2, DBR 19.50 < IR 20.29 < ALL 21.13. The numbers are 100 times κ₁, distinct from percentages of identical grades. Only this area changes classification between the two comparisons. We test neither statistical significance nor a causal effect of an inconclusive rating.

## AM-K · What missing grades leave open

We now compare the bibliometric and final peer grades. Among papers with both grades, let o denote observed agreement and e expected agreement under independent pairing of the margins. Then κ=(o−e)/(1−e), undefined if e=1 or there are no complete cases. We simplify the original partial agreement and sampling weights for a synthetic example with two grades, unit credit for an exact match only and equal paper weights.

Rows denote bibliometric grades. Columns denote the two final peer grades followed by missing. With rows (3,1,0) and (1,3,2), six of eight complete cases agree and κ=1/2. Assign the first peer grade to zero, one or two of the missing cases. For all ten papers κ becomes 7/12, 2/5 or 3/13 respectively. Completion can raise or lower the result. These examples do not estimate the actual missing grades.

## Reproduction and review

Run in this directory with standard Python 3.12 and Node.js 24. Python uses integers and fractions. JavaScript enumerates grade pairings and assignments of missing grades. Python rejects negative or fractional counts and malformed table shapes.

```sh
python -B check.py
node crosscheck.mjs
```

```text
AM-N 7559 7667 108 503
AM-R 2/9 2/9 6/10 5/10
AM-K 1/2 7/12 2/5 3/13
AM-N AM-R AM-K OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

The index links each id to source locations, conditions, units, ordered outputs (expected) and gaps (unknown). The inputs field contains Table 2 sample and missing counts by area, the printed sample total and two gaps per eligible area (IR−DBR, IR−ALL) in units of 1/10000 of κ. The schema checks the version, structure and specified values. The article is under CC BY 4.0. We did not verify the [cited data](https://doi.org/10.5281/zenodo.3727460) or replicate the original estimation. Repository terms cover our commentary and code. No paid services are needed.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the source, designed examples, implemented calculations, wrote five texts and ran self-checks. A separate Codex reviewer with the same settings checked AM01.1 and AM01.A05.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed earlier analysis. AM01.3 separates the two reference groups from the synthetic missing-grade example. The separate Codex check for this version covers the five texts, evidence links and code. No human academic or translation review has been performed.
