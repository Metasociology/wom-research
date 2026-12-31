# Are requests to cite the reviewer’s own work incorporated more often?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

Yes for individual requests. Counting separately across all 373 manuscripts reverses the comparison. Of these, 72 added at least one work by a reviewer (S) and 102 added at least one work classified as other (I).

**RC01.3** · [13](../../RESEARCH.md#en-13) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## CR-U · Source and units

Erin Peebles, Marissa Scandlyn & Blair R. Hesp (2020-08-20). [A retrospective study investigating requests for self-citation during open peer review in a general medicine journal](https://doi.org/10.1371/journal.pone.0237804). *PLOS ONE* 15(8), e0237804. `sec006–009`.

We selected a study that checked references requested during review against published versions and stated a rule for incomplete identification. Of 466 papers published in BMC Medicine in 2017–2018, 373 were included. The study excluded papers that had not undergone peer review, had been retracted after publication or had at least one inaccessible review report. Counts by reason for the 93 exclusions are unknown. The study did not follow all rejected submissions.

In sec006–007 and Table 1, multiple rounds by the same reviewer on one manuscript count as one report. Except for works already cited in the initial submission, every reference mentioned in a review report counts as a request, even without an explicit recommendation to cite it. S requests concern works written or coauthored by the reviewer. I covers those classified as other, including cases with insufficient identifying information. Of 932 reports, 241 contain requests and 107 of these contain S. Reports do not count distinct people.

|Unit|S|I|
|---|---:|---:|
|Individual requests|127/195|201/386|
|Manuscripts receiving that type|72/94|102/149|
|All included manuscripts|72/373|102/373|

We compare incorporation rates as S−I. Among 581 requests the difference is about +13.06 percentage points. For manuscripts, we count incorporation of at least one request of that type among those receiving it. The two denominators overlap by 59 papers. Using all 373 papers for each gives a difference of −30/373. The article’s test of association across three manuscript groups does not directly test the difference between the two conditional rates.

## CR-S · Hypothetical changes to requests

Keep the original S records fixed. Missing more true incorporations in I could depress the I rate and inflate S−I. Correcting one I from unincorporated to incorporated would reduce the gap by 1/386. Incomplete identification alone does not determine direction. The number, composition and outcomes of ambiguous cases remain unknown.

Suppose up to k original I records can change classification, incorporation or both, with unknown composition. Move q to S. The expression below bounds the difference from below after multiplication by the two positive denominators. S has at least 127 incorporations and I has at most 201+k−q. The expression is not a percentage.

`127(386−q) − (201+k−q)(195+q) = 9827 − 328q − (195+q)(k−q)`

For 0 ≤ q ≤ k ≤ 30 the minimum occurs at q=k. Move only unincorporated I to unincorporated S. With a limit of 29 the minimum is +315 and with 30 it is −13. If exactly 30 change and at least one was originally incorporated, the minimum is +212. Under that constraint with classification changes alone it is +568. We do not estimate error frequencies or probabilities.

## CR-M · A manuscript-level counterexample

Suppose each of 7 distinct manuscripts has just one request, an unincorporated I. Moving these seven to unincorporated S gives conditional rates of 72/101 and 102/142 and reverses the sign. If instead all moves occur on one paper already containing both types and an I remains, the denominators stay fixed. The actual location of errors, reviewer intent and possible coercion are unknown.

## Reproduction and review

Run here with the standard libraries of Python 3.12 and Node.js 24. Python checks the bound and invalid inputs. JavaScript separately enumerates transfers and incorporation outcomes. Expected output follows.

```sh
python -B check.py
node crosscheck.mjs
```

```text
CR-U 9827 72/94 102/149 -30/373
CR-S 315 -13 212 568
CR-M 72/101 102/142 -78
CR-U CR-S CR-M OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

The index links id to source and locator, condition and unit, ordered results (expected) and the unmeasured quantity (unknown). The schema checks structure. The published article is CC BY 4.0. We did not verify or include individual records or supplements. Repository licenses here apply to our text and code. No paid service is needed.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) compared sources, designed hypothetical changes, implemented the calculations, wrote the five texts and ran self-checks. A separate Codex reviewer with the same settings checked CR01.1 and RC01.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed the earlier source analysis and calculations. RC01.3 specifies the request and manuscript units, change limits and direction of missed incorporations together. The separate Codex check for this version covers the five texts, evidence links and code. No human academic or translation review has been performed.
