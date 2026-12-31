# How early can we identify the papers that finish near the top?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

Knowing how many eventual leaders were found early leaves the accuracy comparison open. It also depends on how many papers were initially selected. We ask whether synthetic histories matching annual totals and top-group overlaps also reproduce rank correlations across all papers.

## R-G · The top 20% and correct predictions

We follow Stern (2014), pp. 3–4 and 8–9, Tables 11 and 12. The 2006 cohorts comprise 8715 economics articles in 184 journals and 2983 political science articles in 79 journals. We retain the study’s journal indicator requirements and article type, excluding reviews and the 1999 cohort. Cumulative citations in 2006–2012 include the first year.

Of D leaders in 2012, K were among the E early leaders. The reported share is K/D. The gain in correct predictions over always predicting outside the top group is 2K−E. Break citation ties by fixed synthetic journal priority, including everyone still tied. Round nominal sizes for the top 1, 2, 5, 10 and 20% and three-decimal shares half up. Keep final sizes nominal and use the smallest compatible K.

We preserve nondecreasing counts per paper, annual totals and 60 shares. Three cases vary citations around the 2006 top 20% cutoff. Three more spread citations over a leading subset. For economics, D=1743 and K=889 give gains of +35, 0, −1 papers. For political science, D=597 and K=302 give +7, 0, −1 papers. For economics in 2009, 37586/95771 rounds to 39.2% while Table 1 prints 39.5%. We retain the totals. The cause is unknown.

## R-F · Fixed assignments and two printed sources

We assign midranks to tied citation counts and compute Pearson correlations of ranks. In each field we compare each year from 2006–2011 with 2012 in six synthetic panels. The paper supplies 12 comparison values. For 2007, in economics and political science respectively, Table 1 on p. 4 gives 0.729 and 0.723, while the text on p. 5 gives 0.723 and 0.724. The original assignments match 0/72 under either reading. The interval for a printed value p is [p−0.0005, p+0.0005).

## R-P · Matching two years at a time

We preserve each year’s frequency distribution and prohibit decreases. Sorting both lists alike maximizes correlation. For the minimum, process final counts from smallest up and take the largest eligible early count. If a smaller early count was assigned first, swapping those partners preserves eligibility and cannot increase the dot product.

With midranks the maximum falls short in 36 cases across 2006, 2010 and 2011. The two political science minima for 2007, 0.723990995865 and 0.723553827515, lie above the table interval but inside the text interval. Separate constructions reach 34/72 table targets or 36/72 text targets. They do not establish one history satisfying several years or preserving top-group shares as well.

The 46 pairings indexed by history, year and target use 30 distinct calculation inputs. The 34 matches to Table 1 represent 18 inputs. The 36 matches using the 2007 values in the text represent 20. [How often did we count the same input?](../input-checks/README.md#ranks)

## R-B · Ties and lower bounds

In ascending order, use midranks, the first tied slot, the last tied slot or dense ranks. Maxima fall short in 36, 48, 12, 12 cases respectively. Minima overshoot in 2, 12, 0, 0 cases for the table and 0, 12, 0, 0 for the text. Reversing both sorts interchanges first and last. This check verifies individual constructions only for midranks.

The z initially uncited papers tie. For centered final midranks let B be the sum of squares and C and Q the sum and sum of squares of the lowest z scores. Averaging that block preserves the maximum dot product. The Cauchy–Schwarz bound below requires at least 244 cited economics papers and 92 cited political science papers in 2006 for these fixed synthetic final distributions. This condition is insufficient by itself. Actual assignments and the author’s tie function remain unknown.

`ρ ≤ √((B−Q+C²/z)/B)   (B>0, z>0)`

## Reproduction and scope

Run from the repository root with the Python 3.10+ standard library. A point marks decimals. Decreases and changed margins are rejected. Each match records early count, final count and number of papers. Empirical verification needs paper histories and the author’s tie rules.

Python checks the full examples and invalid inputs. Node.js 18+ checks the original rank comparisons, pairings and exclusions by score on the same synthetic histories.

```sh
python -B references/citation-ranks/check.py
node references/citation-ranks/crosscheck.cjs
```

Expected output (Python) — `R-G +35/+7 0 -1 | R-F 0/72 | R-P [34, 36] | R-B … | tiny 276`

[panels.py](panels.py) · [extrema.py](extrema.py) · [inputs.json](inputs.json) · [histories.json](histories.json) · [pairs.json](pairs.json) · [check.py](check.py) · [crosscheck.cjs](crosscheck.cjs)

## Sources

Stern, D. I. (2014). [High-Ranked Social Science Journal Articles Can Be Identified from Early Citation Information](https://doi.org/10.1371/journal.pone.0112520). *PLOS ONE*, 9(11), e112520.

R1.0 · [Claims](claims.json) · [Schema](schema.json) · [Research record](../../RESEARCH.md#en-18) · [Terms](../../LICENSING.md#en)
