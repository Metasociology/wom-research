# Processes compatible with the same observations

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[First line of research · wom-research](../../../../README.md#topics) › [Topic 1 · Measurement and inference in social networks](../../../../INDEX.md#topic-1)

[← Measurement and inference in social networks](../../README.md)

We invented these examples to test how conclusions depend on assumptions.

<a name="f04"></a>

## [F04](../../CATALOGUE.md#f04)

The occupational attainment abstract covers 399 employed men. Imagine a second list of the same size. Without knowing the overlap we count between 399 and 798 distinct people. Equal counts establish neither identical membership nor independent samples.

<a name="r28"></a>

## [R28](../../CATALOGUE.md#r28) · Which came first, making a friend or feeling safe enough to speak up?

Schulte and colleagues studied people who lived and worked together on community service projects in the United States. We drew on the topic of their study to construct the following hypothetical example. [Schulte, Cohen & Klein (2012)](https://doi.org/10.1287/orsc.1100.0582)

Suppose we ask a participant the same two questions on two occasions. Is anyone in your group a friend? Do you feel you can admit a mistake or disagree with others without it being held against you? The second question illustrates what we mean by psychological safety.

We record the answers in that order, using 0 for no and 1 for yes. Both answers are no at first, `(0, 0)`, and yes by the second survey, `(1, 1)`. If each answer changed once, at a different time, there are two possible sequences.

- `(0, 0) → (1, 0) → (1, 1)` The participant made a friend but was still hesitant to speak up.
- `(0, 0) → (0, 1) → (1, 1)` The participant felt safe speaking up but had yet to make a friend.

The surveys give us only the endpoints. The missing observation in the middle would distinguish the two sequences. Even if we knew which change came first, that alone would not tell us whether it caused the other.

<a name="r29"></a>

## [R29](../../CATALOGUE.md#r29)

An income unit may include several people. For each unit, take the mean of its share of combined income across pairings with every other unit. Square the difference between that mean and 0.5, then average across units to obtain Q. The authors explicitly assign Q = 0.25 when one unit earns all the income (section on intrahousehold income distribution).

**Hypothetical case** · Q is about 0.03630 for incomes of (10, 20, 40) and remains the same if all incomes double. For (0, 0, 10), Q = 0.25. If any income is positive, a unit with no income has a mean share of 0 whether we omit pairs that yield 0/0 or assign both units a share of 0 in those pairs. We leave Q undefined when all incomes are 0. The index alone cannot establish whether care was exchanged for housing.

<a name="r30"></a>

## [R30](../../CATALOGUE.md#r30)

The abstract reports better predictions of social competence when motivation is added to personality traits. For the same three people, change illustrative errors from (1,−1,1) to (0,0,2.5). Total absolute error falls from 3 to 2.5 while total squared error rises from 3 to 6.25. We chose these scoring rules.

### [Python](check.py) · [JavaScript](claims.mjs)

Compare both implementations against the same expectations. Run in this folder.

```sh
python -B check.py
```

[OpenAI Codex · `gpt-6.3-astra` · `ultra` · Review scope and AI contributions](../../../../RESEARCH.md#en)

[Review stages for revision 05 as a whole](../../../../RESEARCH.md#en-05) · Anthropic Claude Code · `claude-fable-5-2` · `max` (initial comparison), `medium` (stopping work and recording progress) · `claude-opus-5-6` · `high` (further comparisons and final assessment)
