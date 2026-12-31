# Are teams smaller on papers with alphabetical bylines within the same field?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

The pooled correlation remains negative after subtracting field means. Yet the same published summaries allow either a positive or a negative correlation within accounting.

**FC01.3** · [14](../../RESEARCH.md#en-14) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## FC-Q · Alphabetical order by chance

Steven T. Joanis & Vivek H. Patil (2021-05-05). [Alphabetical ordering of author surnames in academic publishing: A detriment to teamwork](https://doi.org/10.1371/journal.pone.0251176). *PLOS ONE* 16(5), e0251176. `sec009–011, sec013–014`.

We selected a study that reports both team size and byline order alongside field composition. The authors sampled journals ranked 1–4 and 11–14 by SJR each year in four business fields in 1999–2018, substituting the next journal when no eligible articles appeared. Filtering 31,512 records by document type and size left 26,720 papers. Removing 5,358 single-author papers left 21,362 coauthored papers. The exclusion threshold differs between sec009 (more than eight coauthors) and sec013 (61 papers with more than seven). We use the final sample in Table 1 without subtracting 61 again.

A equals 1 if the entire byline is alphabetized by surname and 0 otherwise. The observed share is 56.0%. Since single-author papers were excluded and the coauthor count C ranges from 1 to 7 in Table 1, we interpret C as team size minus one. The original variable coding is unverified. With distinct name ranks and equiprobable permutations, the probability of alphabetical order for C=c is 1/(c+1)!, giving 1/2 for two authors and 1/6 for three.

We weight the probabilities by paper counts. We enumerate integer counts compatible with the Table 1 means and standard deviations of the size indicators and C within ±0.0005, using n and n−1 in turn as variance divisors. The expected share is about 30.7421–30.7652% in this model. Even though 30.8% is a rough summary, the low end rounds to 30.7% at one decimal. The fraction of observed alphabetical bylines produced by chance is unknown.

## FC-P · Removing four field means

Table 2 reports a simple correlation r(A,C) of −0.307. Here p is the final sample share and a and c correlate the field indicator with A and C respectively. Assume the same equally weighted papers, each in exactly one field. Both variables must retain variation after field means are removed.

|Field|p|a|c|
|---|---:|---:|---:|
|Accounting|0.284|0.454|−0.067|
|Organizational behavior|0.188|−0.129|0.056|
|Business technology|0.268|−0.150|0.015|
|Marketing|0.260|−0.200|0.003|

The field mean of globally standardized A is a√((1−p)/p) because its covariance with the field indicator equals p times that mean. Repeat for C. Subtract B, the sum of products of the two means weighted by p, and divide by the product of the residual standard deviations.

`B = Σ(1−p)ac`

`ρ = (r−B) / √[(1−Σ(1−p)a²)(1−Σ(1−p)c²)]`

The printed inputs give ρ ≈ −0.312315. Allowing ±0.0005 separately for p, a, c and r and bounding each term at the interval corners gives the conservative enclosure −0.314 < ρ < −0.311. It supplies neither a sampling confidence interval nor sharp extrema. The field correlations are not averaged. In Table 3, Model 2, the year-adjusted Poisson regression uses C−1 as the response. Its coefficient of −0.731 for A is on a different scale from ρ.

## FC-W · Two synthetic tables with opposite signs in accounting

We construct two tables of 21,362 papers each. Going from I to II in accounting, we change 200 unsorted bylines at C=1 to sorted and 200 sorted bylines at C=2 to unsorted. We reverse both changes in organizational behavior. Both tables fit selected summaries in Table 1 and all 15 correlations among six variables in Table 2 at printed precision. The pooled residual correlation stays at −0.31232433 while the accounting correlation moves from +0.04364 to −0.16462.

A cross-tabulation of size and order by field suffices to compute the field correlations. With positive variances, comparing the mean coauthor counts of sorted and unsorted papers in a field suffices for the sign. Even within a field, smaller teams are more likely to be alphabetized by chance. To infer that ordering rules deter collaboration, we would need further evidence about rules and participation decisions before bylines were finalized.

## Reproduction and review

Run in this directory with standard Python 3.12 and Node.js 24. Python uses rational bounds and constructs the two integer tables. JavaScript enumerates the size distributions again and checks correlations from frequency-weighted differences between cells. Both reject examples with negative counts or zero residual variation.

```sh
python -B check.py
node crosscheck.mjs
```

```text
FC-Q 30.7421 30.7652
FC-P -0.312315 -0.314 -0.311
FC-W +0.04364 -0.16462 -0.31232433
FC-Q FC-P FC-W OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

The index links each id to source locations, conditions, units, ordered outputs (expected) and gaps (unknown). The schema checks version, structure and designated outputs. The article is under CC BY 4.0. We neither examined nor included the [dataset cited in the paper](https://doi.org/10.17026/dans-z72-4qp3). Repository terms cover our commentary and code. No paid services are needed.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the source, constructed examples, implemented the calculations, wrote the five texts and ran self-checks. A separate Codex reviewer with the same settings checked FC01.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed earlier analysis. FC01.3 combines the team size interpretation, chance range and residual variation condition. The separate Codex check for this version covers the five texts, evidence links and code. There has been no human academic or translation review.
