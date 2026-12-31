# Are papers by prominent authors more likely to be accepted?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

Suppose prominent authors appear on 6 of 10 accepted papers under single-anonymous review and 4 of 10 under double-anonymous review. Changing only the submission denominators can reverse the order of the acceptance rates for those same 6 and 4 papers.

**PV01.2** · [11](../../RESEARCH.md#en-11) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Why compare these studies?

F classifies author prestige among accepted papers. S relates citations of a reviewer’s work to initial scores. We chose them to distinguish a visible author name, a reference to the reviewer’s work and recognition of either cue before scoring. We do not pool the estimates.

- **F** · Eitan Frachtenberg & Kelly S. McConville (2022-02-25). [Metrics and methods in the evaluation of prestige bias in peer review: A case study in computer systems conferences](https://doi.org/10.1371/journal.pone.0264131). *PLOS ONE* 17(2), e0264131.
- **S** · Ivan Stelmakh, Charvi Rastogi, Ryan Liu, Shuchi Chawla, Federico Echenique & Nihar B. Shah (2023-07-07). [Cite-seeing and reviewing: A study on citation bias in peer review](https://doi.org/10.1371/journal.pone.0283980). *PLOS ONE* 18(7), e0283980.

### F

F, Table 1 and Figures 5–6, compares 2439 accepted papers at 56 conferences in 2017. Single-anonymous review (SB) conceals reviewer identity. Double-anonymous review (DB) also conceals author identity. When any coauthor’s publication count met or exceeded a threshold above about 100 papers, SB had the larger share. When the h-index had to exceed a threshold, DB was ahead by about 5–10 percentage points. Prestige among rejected submissions is unknown.

F, sec004 and sec019, and the captions to Figures 3–4 differ on Welch versus Student for means and on a Wilcoxon signed-rank test versus a two-sided unpaired test for another comparison. With pairwise available rows in Table 1, two-sided Pearson tests for 2 of 6 pairs fail to meet p < 0.01. The original rows and commands are unknown. We set aside the claim of significance for every pair.

The pairs are submissions with conference age (54 venues, p ≈ 0.0479) and submissions with historical citations per paper (40 venues, p ≈ 0.2804). We applied `pearsonr` in SciPy 1.17.1 to complete rows for each pair among acceptance rate, submissions, age and historical citations per paper in Table 1.

### S · EC 2021 / ICML 2020

S, sec009–016 and Tables 1–2, starts from submissions still active at the end of initial review at two conferences. EC increased assignments to cited reviewers. ICML did not adjust assignments on that basis. Citations were not randomized. With 283 submissions and 840 reviewer–submission pairs, the EC parametric analysis estimated an initial score difference of +0.23 on a 5-point scale, cited minus uncited. Retained submissions had higher scores than those excluded (sec021). Generalization to low-scoring work or final acceptance is uncertain.

If an uncited reviewer deducts points for a justified omission complaint, the gap may widen. A cited reviewer penalizing another omission can reverse this direction. The ICML parametric analysis made no separate adjustment for this channel. The 3/63 observation belongs to the nonparametric comparison. In sec020 the 1/50 errors among matches and 0/50 among nonmatches came from separate samples conditioned on the observed classification.

## PV-A · Changing the denominator

Each policy receives 20 papers and accepts 10. Across policies 20 submissions have a prominent author. If x of these enter SB, feasible integers run from 6 to 16. The share gap among accepted papers is 1/5. The acceptance rate gap among submissions with a prominent author is 6/x − 4/(20−x). At x equal to 10, 12 and 14 the gaps are 1/5, 0 and −5/21. We do not estimate actual conference composition.

|x|SB|DB|SB − DB|
|---:|---:|---:|---:|
|10|6/10|4/10|1/5|
|12|6/12|4/8|0|
|14|6/14|4/6|−5/21|

## PV-B · Which match is wrong?

For each of 50 submissions we pair the scores from a reviewer classified as cited and one classified as uncited. The first two pairs are (5,1) and (1,3). The remaining 48 are (3,3). The mean gap is 1/25. Correcting one false match leaves that submission without a cited reviewer, removing it from the comparison. Dropping the first, second or any other paper yields −2/49, 4/49 or 2/49. The separate samples in S do not establish this pairing.

## PV-C · What if only the count of noticed citations is known?

A flag of 1 means the reviewer noticed the citation and 0 means they did not.

Keep the same scores with all links correct. The 25 instances of a reviewer noticing a citation need not involve 25 different people. Compare mean within-submission gaps for the 25 noticed and 25 other instances. With flags 00, 01, 10 and 11 for the first two cases, the differences are −2/25, −6/25, 6/25 and 2/25. There are 126410606437752 assignments. Estimating an effect requires evidence on recognition before scoring and on competing explanations such as expertise.

## Reproduction and review

All three examples are synthetic. Run in this directory with the standard libraries of Python 3.12 and Node.js 24. Python also rejects infeasible counts, invalid flags and invalid scores. JavaScript independently counts assignments by group size and score sum. Expected output follows.

```sh
python -B check.py
node crosscheck.mjs
```

```text
PV-A 1/5 0 -5/21
PV-B 1/25 -2/49 4/49 2/49
PV-C -2/25 -6/25 6/25 2/25 126410606437752
PV-A PV-B PV-C OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

For each id the index gives source and locator, condition and unit, ordered output in expected and the unobserved quantity in unknown. The schema checks structure and identifiers. We did not collect the raw records or refit the models. The published articles F and S are CC BY 4.0. Repository licenses here apply to our text and code. No paid services are needed.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) compared sources, calculated examples, designed counterexamples, drafted all five texts and ran self-checks. A separate Codex reviewer with the same settings checked the tables and calculations in PV01.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed the earlier source analysis and examples. PV01.2 clarifies conflicting test descriptions, exclusions, the direction of omission bias and the unit of recognition. The separate Codex check of this version covers the five texts and links to evidence and code. No human academic or translation review has been performed.
