# Can discovering citations later change which prediction does better?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

Imagine 200 papers from 2004. Citations come to light for 13 papers previously counted as uncited. Depending on which 13 they are, the model can tie the rule that labels every paper cited or get 26 more papers right. What matters is how the model originally classified those papers.

**CT01.3** · [16](../../RESEARCH.md#en-16) · [CITATION.cff](../../CITATION.cff) · [LICENSING.md](../../LICENSING.md)

## CT-W · When a citation occurred and when it was found

Dani Yogatama, Michael Heilman, Brendan O’Connor, Chris Dyer, Bryan R. Routledge & Noah A. Smith (2011). [Predicting a Scientific Community’s Response to an Article](https://aclanthology.org/D11-1055/). *Proceedings of EMNLP*, 594–604. D11-1055. §2.2 (595), Fig. 3 (599), §5.3 (600).

Table 1 and §2.2 cover 4026 papers from ACL, EACL, HLT and NAACL in 1980–2006. The authors included short papers, demonstrations and student research in companion volumes and excluded journals, workshops and EMNLP in this collection. A paper counted as cited if it received at least one citation from these conferences within three years of publication, excluding self-citations. The overall uncited share of 54% does not identify each year’s majority class.

§2.2 → D. R. Radev, M. T. Joseph, B. Gibson & P. Muthukrishnan (2009a). *A bibliometric and network analysis of the field of computational linguistics*. JASIST. D. R. Radev, P. Muthukrishnan & V. Qazvinian (2009b). *The ACL Anthology Network corpus*. ACL Workshop on Natural Language Processing and Information Retrieval for Digital Libraries.

In Figure 3 and §5.3 the authors extrapolated incomplete outcomes for recent training years. After reading their annual forecasting scores in Table 4, we examined the sensitivity of the test labels. A citation made within three years counts even if found later. A citation made after that window is excluded. We have no evidence that citations were actually missed.

## CT-J · When the model loses its lead

Hold predictions fixed for the same n equally weighted test papers in one year. Initially P papers are cited and the time series model using text and metadata gets T right. Assume T > max(P, n−P). Change only k uncited labels to cited. The model loses j correct predictions on papers it had rightly labeled uncited and gains k−j on the rest.

The updated model score in papers is T+k−2j. The margins over always predicting cited and always predicting uncited are T−P−2j and T−(n−P)+2(k−j), respectively. The latter cannot fall. The first loss of a strict lead over the better constant after correction occurs at j=⌈(T−P)/2⌉. At least T−P uncited papers were correctly classified, so that many corrections are feasible in a hypothetical allocation. The result is a tie for even T−P and a one-paper deficit for odd T−P.

M is the accuracy of predicting the training majority for every paper. If that class was cited, P/n=M. If it was uncited, P/n=1−M. Allow ±0.5 percentage points around each printed accuracy. The two ranges give (T−P)/(2n) as a percentage before the integer ceiling under the two assumptions. The last column gives j for 200 synthetic papers at the printed scores.

| Year | M | T/n | Cited majority in training | Uncited majority in training | j in that order |
|---|---:|---:|---:|---:|---:|
|2004|56%|69%|6–7%|12–13%|13 · 25|
|2005|60%|70%|4.5–5.5%|14.5–15.5%|10 · 30|
|2006|50%|72%|10.5–11.5%|10.5–11.5%|22 · 22|

Conservative lower bounds on the required share of all test papers are 6%, 4.5% and 10.5%, respectively. Actual correction rates are unknown. Against a fixed rule that continues to predict uncited because this was the training majority, the model’s margin cannot shrink.

## CT-P · Same number corrected, different outcomes

In the synthetic 2004 example the model correctly classifies all 112 cited papers and 26 of 88 uncited papers, for 138 correct. Change 13 labels among those 26 and the counts are 125, 125 and 75. Change 13 among the 62 errors instead and the counts are 151, 125 and 75. The order is model, always cited, always uncited.

These results require a fixed test set, fixed predictions and only uncited-to-cited corrections. Adding or removing papers, allowing corrections in the opposite direction or retraining calls for a new calculation. An empirical comparison requires article-level predictions, citation dates, discovery dates, the end of observation and the training majority class.

## Reproduction and limits

`check.py` does not read or verify the text or tables in this README. Run both commands here with standard Python 3.12 and Node.js 24. Python checks the formulas, the integer thresholds, one paper on either side and four invalid inputs. JavaScript constructs labels and predictions for 200 individual papers. Output follows in command order.

```sh
python -B check.py
node crosscheck.mjs
```

```text
CT-W 6-7 12-13 4.5-5.5 14.5-15.5 10.5-11.5 10.5-11.5
CT-J 13 25 10 30 22 22
CT-P 125 125 75 / 151 125 75
CT-J 13 25 10 30 22 22 OK
```

[claims.json](claims.json) · [schema.json](schema.json) · [check.py](check.py) · [crosscheck.mjs](crosscheck.mjs)

The index lists forecast rows as year, M and T/n, with both scores in percent. The fields entry describes units and output order. The unknown field records missing information. The schema fixes the structure and specified values for this edition. Reported scores and hypothetical examples are separate. We did not verify the original data release or individual predictions or retrain the models. Rights to the article and corpus remain with their respective holders.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the literature, derived the formulas, built the examples and code, wrote the five language versions and ran internal checks. A separate Codex with the same settings reviewed CT01.1 and the timing clarification CT01.2. Anthropic Claude Code `claude-opus-5-6` (high) reviewed the preceding analyses. CT01.3 links the observation window and both benchmarks in one example. The preparing Codex checked this edition’s editing, translations and implementations. There was no human academic or translation review.
