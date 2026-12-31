# Can the cost of missing a citation marker change model choice?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../README.md#topics) › [Topic 3 · Citations and research evaluation](../../INDEX.md#topic-3)

Even when a miss costs half as much as a false alarm, the reported scores leave the best model undetermined. For a vote across six models, it also matters which sentences they misclassify together.

## V-L · Different decisions at the same reported scores

We use p. 4541 and the six ACL-cite rows of Table 2 on p. 4542 in Gosangi et al. (2021). The document split yields 542081 test sentences labelled from citation strings. The label cannot establish a scholarly obligation to cite. We exclude other datasets, earlier studies and section aggregates. The split totals fall short of Table 3 by 2 documents and 358 sentences. The cause is unknown. We retain the printed test size.

Model order is SC, SPC, the 4-, 8- and 16-sentence SSMs and the 16-sentence SSM with section headings (H, p. 4543). For shared labels we restrict the positive count m to 60932–61041. We enumerate integer confusion tables within ±0.0005 inclusive of the printed positive precision, recall and F1 and the F1 weighted by true class counts. We do not search beyond this range.

With false alarms costing 1 and misses costing x≥0, loss is FP+x·FN. H has more true positives than each competitor i, so it wins outright exactly when x exceeds T below. Varying the tables subject to a common m, a strict win is possible iff x > 797/1706 and guaranteed iff x > 896/1621. Ties at the boundaries do not count. At m=60945 and x=1/2 the loss of the four-sentence model minus H can be +111/2 or −171/2.

`F1_weighted = (m·F1₊ + (542081−m)·F1₋)/542081`

`T = maxᵢ (FP_H − FPᵢ)/(TP_H − TPᵢ)`

## V-K · How many votes suffice?

Fix each model’s true positives and false positives in the +111/2 example. Within each true class of n sentences let cᵢ be model i’s positive predictions. Exactly y sentences can collect at least k votes iff both inequalities below hold. Give the winning group as many votes per model as possible and allocate the rest to the other group. In each group, filling consecutive positions around a circle keeps vote totals within one of each other.

H has loss 39083/2. With at least 4 votes the loss endpoints are 2650 and 73705/2. With at least 3 they are 0 and 70451/2. Only the latter rule accepts a three-to-three tie.

`Σ min(cᵢ,y) ≥ k·y`

`Σ max(cᵢ−y,0) ≤ (k−1)(n−y)`

## V-J · Do all five-model margins suffice?

Two synthetic tables agree within each true class on the joint predictions of every subset of up to five models. For positive sentences, add one of each six-bit pattern with odd parity in one case and even parity in the other. Dropping any bit erases the difference. All six identify 21851 versus 21852 actual positives. At least 4 votes yield 21857 versus 21867 true positives and 0 false positives in both cases. Voting loss minus H is +5/2 versus −5/2. Actual joint predictions and costs are unknown. We did not retrain models or estimate a causal effect of context.

## Reproduction and scope

Run from the repository root with the Python 3.10+ standard library. A point marks decimals. Invalid vote counts and nonintegers are rejected. Actual voting performance requires joint sentence-level predictions.

Python checks the full examples and invalid inputs. Node.js 18+ independently checks the cost thresholds, voting bounds and both joint tables.

```sh
python -B references/citation-votes/check.py
node references/citation-votes/crosscheck.cjs
```

Expected output (Python) — `V-L 797/1706 896/1621 | V-K 4 and 3 | V-J +5/2 -5/2 | tiny 1059`

[loss.py](loss.py) · [vote.py](vote.py) · [overlap.py](overlap.py) · [results.json](results.json) · [check.py](check.py) · [crosscheck.cjs](crosscheck.cjs)

## Sources

Gosangi, R., Arora, R., Gheisarieha, M., Mahata, D., & Zhang, H. (2021). [On the Use of Context for Predicting Citation Worthiness of Sentences in Scholarly Articles](https://doi.org/10.18653/v1/2021.naacl-main.359). *NAACL-HLT*, 4539–4545. [ACL-cite](https://doi.org/10.5281/zenodo.4651554) (p. 4541, n. 5).

V1.0 · [Claims](claims.json) · [Schema](schema.json) · [Research record](../../RESEARCH.md#en-17) · [Terms](../../LICENSING.md#en)
