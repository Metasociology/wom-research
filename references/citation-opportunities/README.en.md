# Can more papers receive citations while the gap among cited papers is also wider?

[한국어](README.md) · [English](README.en.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português do Brasil](README.pt-BR.md)

Yes. Consider two hypothetical groups of four papers published in different years, each observed for the same length of time. Each group receives four citations in total. In the first group the two cited papers get two each. In the second the three cited papers get one, one and two. **The second group shows greater inequality among cited papers and less inequality across all four papers.** The share of a single most cited paper is one half in both groups.

|Citations received per paper|Share cited at least once p|Gini coefficient for all papers G|Gini coefficient for cited papers G+|
|---|---:|---:|---:|
|0, 0, 2, 2|1/2|1/2|0|
|0, 1, 1, 2|3/4|3/8|1/6|

We use the population Gini coefficient on a 0–1 scale. Sum the absolute differences in counts over all ordered pairs of papers. Divide by twice the product of the number of papers and the total number of citations. For nonnegative counts with a positive total, **G = (1 − p) + p × G+**. The first term comes from pairs with one zero and one positive count. We leave both coefficients undefined if every count is zero.

For G+, count only papers that received at least one citation. The total number of citations stays the same. Pairs of uncited papers contribute zero. Pairs of cited papers contribute p times G+ to G because the number of papers in the denominator changes by that proportion. The table shows one possibility. A higher p alone does not determine the direction of either change.

## What earlier studies found

The public draft in reference 4 reports a pattern in sociology and social work. The Gini coefficient rose among papers cited at least once (G+) and fell across all papers (G) (pp. 10–11, figures 2–3). In note 11 on p. 10 the authors say they were still checking whether changes in researchers’ behavior or growth in publication and citation counts could explain the pattern. In note 12 on the same page they argue that the rise in figure 2 was independent of rapid publication growth after 2005 because the Gini is a relative measure.

- In the data examined in reference 1, published in 2020, citations generally grew faster than the number of papers (p. 315). Using simulations and resampling to match both totals, the authors attribute most of the decline in citation inequality observed across four Web of Science fields in 1996–2014 to changes in these totals (pp. 314, 317–321, notes 11–13). The overall Gini includes uncited papers.
- Reference 2, sections 2.1–2.3, distinguishes posting a preprint from journal publication. A short interval leaves little time to attract citations before publication.
- The author version of reference 3 (pp. 4–5, 9) counts references made by publications from 1980–2012 by the year the cited works appeared, from 1650 to 2012.

## Our interpretation and its limits

Reference 1 does not discuss the draft directly. Its account of the decline in G cannot establish why G+ rose in the draft. In our view, the totals can affect the Gini, so calling it a relative measure, as note 12 does, is insufficient to rule out their influence. Nor does G necessarily fall whenever both totals grow.

Search results and subscription terms can differ even when totals match. Zero citations cannot establish that nobody read a paper. Later citations do not let us observe the search tools available when the cited work first appeared.

Compare like fields and observation windows. Record separately when references were selected, whether records were searchable, whether full text was online, whether access was free, what was actually read and what the database covered. Leave unknowns explicit. A file available today need not have been free in the past. A difference between periods alone cannot establish a causal effect of the internet.

## References

1. Lanu Kim, Christopher Adolph, Jevin D. West & Katherine Stovel (2020). [The Influence of Changing Marginals on Measures of Inequality in Scholarly Citations: Evidence of Bias and a Resampling Correction](https://doi.org/10.15195/v7.a13). *Sociological Science* 7, 314–341.
2. Lanu Kim, Jason H. Portenoy, Jevin D. West & Katherine W. Stovel (2020). [Scientific Journals Still Matter in the Era of Academic Search Engines and Preprint Archives](https://doi.org/10.1002/asi.24326). *Journal of the Association for Information Science and Technology* 71(10), 1218–1226.
3. Lutz Bornmann & Rüdiger Mutz (2015). [Growth rates of modern science: A bibliometric analysis based on the number of publications and cited references](https://doi.org/10.1002/asi.23329). *Journal of the Association for Information Science and Technology* 66(11), 2215–2222. [arXiv:1402.4578v3](https://arxiv.org/abs/1402.4578v3).
4. Lanu Kim, Jevin West & Katherine Stovel. [Echo Chambers in Science?](https://jevinwest.org/papers/Kim2017asa.pdf) Unfinished public draft. The cover says January 2016, but the bibliography includes a work dated 2017. The date of this version is unknown.

## Contributions and verification

The researcher proposed distinguishing historical periods and conditions of access to the literature. The research lead, OpenAI Codex (model gpt-6.3-astra, reasoning effort ultra), compared the sources, devised the hypothetical example and wrote and translated the five versions. It derived the identity by grouping pairs of papers and checked the calculation on all 3,900 ordered integer vectors of lengths 1–5 with entries from 0 to 4 and a positive sum. The integration lead, also OpenAI Codex with the same settings, was responsible for coordinating publication scope and integrated checks.

The same AI reviewer, Anthropic Claude Code 2.1.358 (model claude-opus-5-6, reasoning effort high), conducted both independent reviews. For CN-04 the reviewer checked the calculations, selected primary evidence and meaning across the five languages. For CN-04.1 the reviewer confirmed that all six earlier issues were resolved, reproduced the table and identity with separate calculations, revisited the relevant passages in the four sources, checked the translations and requested further changes to the interpretation and attribution.

For the public version CN-04.2 the research lead clarified both draft notes and the rates of growth and separated the source findings from our interpretation. Codex checked its revisions, translations and preparation of the public files. The final changes have had no further independent AI review. Human scholarly and translation reviews have not been carried out. Re-estimation from the original data and research software implementation are outside the scope.

[Research record](../../RESEARCH.md#en-09)
