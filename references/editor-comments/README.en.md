# Does a blank confidential field mean that comments agree?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

Of 86 reports recommending rejection, 48 had comments for both authors and editors. Counting the 38 blank editor fields as agreement gives 69/86. Restricting comparison to two existing texts gives 31/48. The two rates answer different questions.

**EC01.2** · [12](../../RESEARCH.md#en-12) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Which reviews were observed?

**E** · Bridget C. O’Brien, Anthony R. Artino Jr, Joseph A. Costello, Erik Driessen & Lauren A. Maggio (2021-11-29). [Transparency in peer review: Exploring the content and tone of reviewers’ confidential comments to editors](https://doi.org/10.1371/journal.pone.0260558). *PLOS ONE* 16(11), e0260558. `sec007–013`, `sec018`.

Journal studied · *Perspectives on Medical Education*.

We chose this study because it recorded comments unavailable to authors separately. In one journal’s single-anonymous review, reviewers saw author names while authors could not see reviewer names. The study included first external reviews of original research, descriptions of educational innovations and reviews submitted from 2019-01-01 through 2020-08-24. It excluded rereviews after revision. Comments for editors were optional.

In sec011 paragraph 3, four people independently coded the first 15 reports and discussed differences to revise the codebook. Two independently applied it to the next 35 and discussed their decisions. Two people per remaining report reconciled their coding. Consensus does not reveal initial agreement.

## EC-U · Changing the denominator

Tables 1–2 and sec012–013 show editor comments in 176 of 358 reports. Of 233 reviewers, 136 used the field at least once and 29 both used it and left it blank on different occasions. Of 168 manuscripts, 25 had one report. The fraction 25/168 is about 14.88%. The table prints 14.8%, whereas rounding to one decimal gives 14.9%. The reason is unknown.

## EC-C · Agreement in content

In sec011 and sec018 the comparison covers rejection recommendations only. Disagreement centers on manuscript concerns expressed to editors alone. With 17 disagreements, agreement is 80.23% including blanks and 64.58% excluding them. The first measures absence of an identified additional concern and the second measures agreement given both texts. A recommendation does not establish final rejection. Neither measure gives textual identity, tone or the rate of missed citation requests.

## EC-M · Two attainable manuscript counts

In Table 1 the numbers of manuscripts with 1–5 reports are 25, 106, 28, 8 and 1. Even the 64 manuscripts with the most reports can hold only 175, so at least 65 manuscripts had an editor comment. Spreading comments over as many manuscripts as possible within each type gives an upper bound of 106 + 50 + 6 = 162.

We compare synthetic assignments holding both type and status margins fixed at observation. The last two columns count reports. Type and status codes each start at 0 in table order. Type and status classify the same manuscripts twice. Do not add their totals.

|Group|Manuscripts|With comments|Blank|
|---|---:|---:|---:|
|Original research|109|106|120|
|Educational innovations|50|64|50|
|Reviews|9|6|12|
|Accepted|56|57|64|
|Rejected|88|99|94|
|In progress|23|18|24|
|Withdrawn|1|2|0|

Each groups row gives type, status, reports, reports with comments and number of identical manuscripts. roster_shifts gives the rotations of synthetic reviewer labels. Of 233 reviewers, 75 review more than once, with 1–9 reports per person and no repeated reviewer on a manuscript. Both examples satisfy these constraints. The bounds 65 and 162 do not form a confidence interval. We did not verify every intermediate value or the actual manuscript links.

## Reproduction and review

Run here with the standard libraries of Python 3.12 and Node.js 24. Python checks both assignments and invalid counts and categories. JavaScript expands the input to individual reports for comparison. The index maps each id to a source and locator, condition and unit, ordered results (expected) and an unobserved quantity (unknown). The schema checks the index structure. Expected output follows.

```sh
python -B check.py
node crosscheck.mjs
```

```text
EC-U 176/358 136/233 14.9
EC-C 69/86 31/48
EC-M 65 162
EC-U EC-C EC-M OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [examples.json](examples.json) · [arrangements.py](arrangements.py) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

Data listed by the article · [10.5281/zenodo.5128723](https://doi.org/10.5281/zenodo.5128723). The published paper carries CC0 1.0. We cite the data named in the paper separately and did not verify their files, rights or individual rows. No paid service or original data file is needed to run the examples. Repository licenses here cover our text and code.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the article, designed synthetic assignments, implemented the programs, wrote all five texts and ran self-checks. A separate Codex reviewer with the same settings checked the counts and bounds in EC01.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed the earlier calculations and source analysis. EC01.2 incorporates the coding stages and the discrepancy in printed percentages. The separate Codex check for this version covers the five texts, evidence and code. No human academic or translation review has been performed.
