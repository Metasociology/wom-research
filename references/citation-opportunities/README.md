# Can more papers receive citations while the gap among cited papers is also wider?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português do Brasil](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

Yes. Consider two hypothetical groups of four papers published in different years, each observed for the same length of time. Each group receives four citations in total. In the first group the two cited papers get two each. In the second the three cited papers get one, one and two. **The second group shows greater inequality among cited papers and less inequality across all four papers.** The share of a single most cited paper is one half in both groups.

|Citations received per paper|Share cited at least once p|Gini coefficient for all papers G|Gini coefficient for cited papers G+|
|---|---:|---:|---:|
|0, 0, 2, 2|1/2|1/2|0|
|0, 1, 1, 2|3/4|3/8|1/6|

We use the population Gini coefficient on a 0–1 scale. Sum the absolute differences in counts over all ordered pairs of papers. Divide by twice the product of the number of papers and the total number of citations. For nonnegative counts with a positive total, **G = (1 − p) + p × G+**. The first term comes from pairs with one zero and one positive count. We leave both coefficients undefined if every count is zero. For integer counts, at least one means positive. With nonnegative real values, retain x > 0. An unknown count is missing.

Calculate G+ using only papers with a positive value (x > 0). Their share of all papers is p. Removing zeros leaves the sum unchanged. Pairs of zeros contribute nothing to G. Pairs of positive values contribute p × G+ to G. The table shows one possibility. A higher p alone does not determine the direction of either change.

## What earlier studies found

The main analysis in reference 4 groups citations by the year they were made. For each year in 1998–2014, the authors counted citations from sociology and social work papers to English-language articles in the same field from the preceding ten years (t−10 to t−1). Coverage ended in mid-2014, and journal coverage changed (p. 6, note 4, pp. 7–8). A target article could appear in several years. A separate check tracked citations from any field over two years to sociology papers published in 1998–2011.

The public draft in reference 4 reports a pattern in sociology and social work. The Gini coefficient rose among papers cited at least once (G+) and fell across all papers (G) (pp. 10–11, figures 2–3). In note 11 on p. 10 the authors say they were still checking whether changes in researchers’ behavior or growth in publication and citation counts could explain the pattern. In note 12 on the same page they argue that the rise in figure 2 was independent of rapid publication growth after 2005 because the Gini is a relative measure.

Here G and G+ distinguish the sets of papers included. The draft’s software and correction settings remain unknown. The authors also attributed part of the contrast to growth in the number of papers cited once or twice (pp. 11–12, figure 4).

Reference 1 groups articles by the year the cited articles were published. Research articles in English-language journals in health, social sciences, mathematics and computer science, and humanities were followed for two years of within-field citations. Publication years span 1996–2014. Nonresearch items and one exceptionally highly cited 2004 mathematics and computer science article were excluded (p. 317).

In the data examined in reference 1, published in 2020, citations generally grew faster than the number of papers (p. 315). Using simulations and resampling to match both totals, the authors attribute most of the decline in citation inequality observed across four Web of Science fields in 1996–2014 to changes in these totals (pp. 314, 317–321, notes 11–13). The overall Gini includes uncited papers.

The lower panel of figure 3 shows Gini coefficients calculated from observed data (Obs) alongside those calculated after resampling to match each field’s 1996 totals for articles and citations (Adj). Both curves are smoothed. In health, the authors reported that the drop in G appeared genuine even after adjustment, with little change after 2005. Limited citation counts led them to omit adjusted estimates for the humanities in 1997–2002 (pp. 323–324 and p. 337, note 12).

- Reference 2, sections 2.1–2.3, distinguishes posting a preprint from journal publication. A short interval leaves little time to attract citations before publication.
- The author version of reference 3 (pp. 4–5, 9) counts references made by publications from 1980–2012 by the year the cited works appeared, from 1650 to 2012.

## Our interpretation and its limits

The two studies index time and define their populations differently. Their trends cannot be joined into one time series. Reference 1 does not discuss the draft directly. Its account of the decline in G cannot establish why G+ rose in the draft. In our view, the totals can affect the Gini, so calling it a relative measure, as the draft in reference 4 does on p. 10, note 12, is insufficient to rule out their influence. Nor does G necessarily fall whenever both totals grow.

Search results and subscription terms can differ even when totals match. Zero citations cannot establish that nobody read a paper. Later citations do not let us observe the search tools available when the cited work first appeared.

Compare like fields and observation windows. Record separately when references were selected, whether records were searchable, whether full text was online, whether access was free, what was actually read and what the database covered. Leave unknowns explicit. A file available today need not have been free in the past. A difference between periods alone cannot establish a causal effect of the internet.

## References

1. Lanu Kim, Christopher Adolph, Jevin D. West & Katherine Stovel (2020). [The Influence of Changing Marginals on Measures of Inequality in Scholarly Citations: Evidence of Bias and a Resampling Correction](https://doi.org/10.15195/v7.a13). *Sociological Science* 7, 314–341.
2. Lanu Kim, Jason H. Portenoy, Jevin D. West & Katherine W. Stovel (2020). [Scientific Journals Still Matter in the Era of Academic Search Engines and Preprint Archives](https://doi.org/10.1002/asi.24326). *Journal of the Association for Information Science and Technology* 71(10), 1218–1226.
3. Lutz Bornmann & Rüdiger Mutz (2015). [Growth rates of modern science: A bibliometric analysis based on the number of publications and cited references](https://doi.org/10.1002/asi.23329). *Journal of the Association for Information Science and Technology* 66(11), 2215–2222. [arXiv:1402.4578v3](https://arxiv.org/abs/1402.4578v3).
4. Lanu Kim, Jevin West & Katherine Stovel. [Echo Chambers in Science?](https://jevinwest.org/papers/Kim2017asa.pdf) Unfinished public draft. The cover says January 2016, but the bibliography includes a work dated 2017. The date of this version is unknown.

Both studies used Clarivate’s Web of Science (reference 4, pp. 5–8, and reference 1, p. 317). The exact data releases are unknown. The examples here are synthetic.

## Contributions and verification

The researcher proposed separating historical periods from conditions of access. OpenAI Codex (gpt-6.3-astra, ultra) checked sources, constructed the example, wrote and translated the text and verified the calculations. A separate Codex reviewer with the same settings and Anthropic Claude Code 2.1.358 (claude-opus-5-6, high) reviewed the revised draft. See [evidence and review scope for CN-04.3](../../RESEARCH.md#en-09).
