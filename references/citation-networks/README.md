# Can lists of authors and references tell us who read which papers?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

A **coauthorship network** shows who wrote papers together. A **bibliographic coupling network** shows which papers cite the same sources.

In the first network, each dot represents a person. A line joins two people if they wrote a paper together. In the second, each dot represents a paper. A line joins two papers if they have at least one reference in common.

Two papers might cite the same book even if neither author knows about the other paper. Did someone have a chance to see the paper? Did they read it? Did they agree with it? Each question requires evidence of its own.

Paper H keeps the same references and the same four neighbors, yet its betweenness falls from 1/2 to 0. The neighbors need only cite the same work. They need never read one another. What can network ties tell us about readership or individual credit?

**N4.2** · [10](../../RESEARCH.md#en-10) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## Reproduction and citation

Run in this directory with the standard libraries of Python 3.12 and Node.js 24. The first command checks all four cases, a disconnected graph and infeasible totals. The second independently checks N4-B and N4-D. Expected output follows. We did not collect the underlying records, refit regressions or reconstruct figures or equations supplied as images.

```sh
python -B check.py
node crosscheck.mjs
```

```text
N4-A 3 6/11 9
N4-B 1 3 3 1
N4-T 1 0
N4-D 1606 1561
N4-B N4-D OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [networks.py](networks.py) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

Look up each case by id. The index gives the source and locator, condition and unit, expected outputs in order and the unmeasured quantity under unknown. The schema checks structure and identifiers. Run the programs to check numbers and counterexamples.

## Why read these studies together?

We selected B because it connects an author network and a paper network for the same publications. We followed its reference 9 to Z. This case study compares the maxima and reputation control in B with the citation rates of earlier work in Z. It is not a systematic review.

- **B** · Claudio Biscaro & Carlo Giupponi (2014-06-09). [Co-Authorship and Bibliographic Coupling Network Effects on Citations](https://doi.org/10.1371/journal.pone.0099502). *PLOS ONE* 9(6), e99502. `s2a–b`, `s2c1`, `s2d7`, `s3a–c`.
- **Z** · Amin Mazloumian, Young-Ho Eom, Dirk Helbing, Sergi Lozano & Santo Fortunato (2011-05-04). [How Citation Boosts Promote Scientific Paradigm Shifts and Nobel Prizes](https://doi.org/10.1371/journal.pone.0018975). *PLOS ONE* 6(5), e18975. `s1`, `s2`, `s4`.

B, Methods and Tables 1–3, analyzes 3343 of 5585 papers on vulnerability, covering 1989–2010. The authors used 75 topics derived from titles and abstracts for selection and adjustment. They excluded later papers, papers outside the field and those lacking references. We could identify 270 topic exclusions but could not allocate every exclusion to a step. Links accumulate through the end of each publication year. Citations are counted in the next two calendar years. Removing three outliers left 3340 papers for regression. For the later subset the text reports 1683 and Table 3 gives 1684. Author betweenness has a rank correlation of 0.31 with citations and an adjusted coefficient of −51.98 in model 2. Their magnitudes cannot be compared directly across scales and adjustment sets.

B assigns each paper the maximum across its authors separately for each measure. We distinguish Spearman rank correlations from negative binomial regression for overdispersed counts. Model 3 covers 2008–2010.

In Z, Results and Figures 1–4 compare citations per article per year before and after a focal date for a fixed set of earlier works, including work by 124 laureates. Citing Z does not establish that the most central coauthor’s position transfers to the paper.

In Z’s introduction, references 4–7 include Merton’s 1968 work as 4 and his 1988 work as 5. We trace this link to Z and do not count it as a direct citation by B.

## What changes in the synthetic networks?

In the table, capitals identify authors and lowercase letters identify cited works. Two people who coauthor a paper or two papers that share a reference form an undirected, unweighted edge in their respective networks. Degree counts neighbors. Closeness divides the number of other nodes by the sum of distances. Betweenness sums the share of shortest paths through a node over unordered pairs of other nodes. Normalize by the number of such pairs. Clustering is the share of neighbor pairs connected to each other.

|Paper|Authors|References I|References II|
|---|---|---|---|
|H|A, B|u, v|u, v|
|L|A, C, D|u, x|u, x|
|R|B, E|v, y|v, x|
|S|E, F|v, z|v, x|
|T|F, G|v, w|v, x|

Compare I with 0 replacements and II with 3. We specify betweenness and clustering conventions for this example.

### N4-A

In the coauthor graph, (degree, closeness, raw betweenness) is (3, 1/2, 8) for A and (2, 6/11, 9) for B. Neither has the combined maxima (3, 6/11, 9). Removing H disconnects the graph, so the example declines to calculate closeness.

### N4-B

In both versions of the bibliographic coupling network, H has four neighbors and two references. The ratio is 2. Each of R, S and T may replace its second reference with x. The four possible pairs of normalized betweenness and clustering appear below. Reading and agreement remain unobserved.

|Replacements|Normalized betweenness|Clustering|Configurations|
|---|---|---|---|
|0|1/2|1/2|1|
|1|1/6|2/3|3|
|2|1/18|5/6|3|
|3|0|1|1|

### N4-T

B identified 309 authors of 33 papers in the top 1% at the end of 2012 and flagged 199 other papers starting two years before the focal work. In a separate three-paper example, cumulative counts at the end of 2010 are H 8, K 1 and U 10. H and K share an author. If only K gains 11 citations or if nothing changes, the 2012 leader is K or U. The shared-author flag for H becomes 1 or 0 while its two-year count stays at 8. This illustrates retrospective information without replicating the top 1% selection.

## N4-D · Can the caption and the distribution describe the same counts?

In B, Figure 5, 1164 papers and 72.48% imply a denominator of 1606 under ordinary rounding. The caption uses both at least 10 and more than 10. For 3343 papers we use the first Results paragraph’s integer range 0–273, mean 4.95 and standard deviation 9.890 at the displayed precision.

The sum S ranges from 16532 to 16564. More than 10 for 1606 papers requires at least 17666. For the inclusive threshold, start 1562 papers at 10 and concentrate the remainder on the largest values up to 273. Moving one unit from a smaller value to a larger one increases the sum of squares. Even this maximum falls short of the requirement below for all 33 sums. The synthetic distribution below attains 1561 with the sample standard deviation. N4.2 tightens the conservative bound of 1567 in N4.1. The actual window and population of the figure remain unresolved.

`Σx² ≥ S²/3343 + 3342 × 9.8895²`

|Citations|Papers|
|---|---|
|0|1782|
|10|1556|
|13|1|
|172|1|
|273|3|

## Sources and review scope

The published article B links to CC BY 4.0. Z states CC BY without a version we could confirm. Repository licenses here cover our text and code only. These examples require no source records or paid services.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the papers, designed the counterexamples, implemented the calculations, wrote the five language versions and ran self-checks. A separate Codex reviewer using the same model and effort independently checked N4.1 and tightened the integer bound. Anthropic Claude Code `claude-opus-5-6` (high) checked the earlier source analysis and synthetic calculations. We assembled the full N4.2 text and programs after that review. No human academic or translation review has been performed. The separate Codex check for N4.2 covers the five texts, worked examples and source links.
