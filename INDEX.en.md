# wom-research · Full index

[English](INDEX.md) · [한국어](INDEX.ko.md) · [日本語](INDEX.ja.md) · [Español](INDEX.es.md) · [Português (Brasil)](INDEX.pt-BR.md)

First line of research · [wom-research](README.md) · [documents.tsv](documents.tsv) · [Bibliography](references/social-capital/CATALOGUE.md) · [RIS](references/social-capital/references.ris) · [Networks and health](references/health-networks/STUDIES.md)

[The wom problem](references/wom-problem/README.md) · [Part I · Connections](#theme-connections) · [Part II · Simulation](#theme-simulation) · [Part III · Actors and objects](#theme-actors-objects) · [Examples of survey responses and measurement](#survey-responses-and-measurement)

<a id="theme-connections"></a>

<a id="connections"></a>

## Part I · Connections

[157 rules in nine programming languages](examples/nine-languages/README.md) · [index.tsv](examples/nine-languages/index.tsv) · [check.py](examples/nine-languages/check.py)

<a id="network-theory-and-measurement"></a>
<a id="topic-1"></a>

### Topic 1 · Measurement and inference in social networks

- [Study overview](references/social-capital/README.md)
- [Brokerage, mobility and health](references/social-capital/studies/applied/README.md)
- [Arguments of 28 works as rules and cases](references/social-capital/studies/arguments/README.md) · [check.py](references/social-capital/studies/arguments/check.py)
- [Nomination direction and roster turnover](references/social-capital/studies/bridges/README.md) · [check.py](references/social-capital/studies/bridges/check.py)
- [Arguments and executable counterexamples](references/social-capital/studies/claims/README.md) · [index.tsv](references/social-capital/studies/claims/index.tsv) · [check.py](references/social-capital/studies/claims/check.py)
- [Measuring brokerage opportunities, status and mobility](references/social-capital/studies/claims/networks/README.md) · [check.py](references/social-capital/studies/claims/networks/check.py)
- [Ten arguments about ties and resources](references/social-capital/studies/claims/theory/README.md) · [check.py](references/social-capital/studies/claims/theory/check.py)
- [Processes compatible with the same observations](references/social-capital/studies/comparisons/README.md) · [check.py](references/social-capital/studies/comparisons/check.py)
- [Tie strength, constraint, resources and opportunities for contact](references/social-capital/studies/core/README.md) · [check.py](references/social-capital/studies/core/check.py)
- [Corrections and interpretation of estimates](references/social-capital/studies/corrections/README.md) · [check.py](references/social-capital/studies/corrections/check.py)
- [Measuring social capital and social networks](references/social-capital/studies/theory/README.md)

<a id="networks-and-health"></a>
<a id="topic-2"></a>

### Topic 2 · Social relationships and health

- [Study overview](references/health-networks/README.md) · [works.tsv](references/health-networks/works.tsv) · [check.py](references/health-networks/check.py)
- [Place, social relations and health](references/social-capital/studies/claims/health/README.md) · [check.py](references/social-capital/studies/claims/health/check.py)

<a id="citations-and-research-evaluation"></a>
<a id="topic-3"></a>

### Topic 3 · Citations and research evaluation

This topic checks what conclusions follow from the observations and assumptions in studies of citation and peer review. The third line of research, [Black Box et al.](https://github.com/Metasociology/black-box-et-al/blob/main/README.md), compares two ways of linking papers in a network. One links papers through citations. The other links them by similarities in meaning.

#### Peer review

- [Are papers by prominent authors more likely to be accepted?](references/prestige-review/README.md) · [Research record 11](RESEARCH.md#en-11) · [claims.json](references/prestige-review/claims.json) · [check.py](references/prestige-review/check.py)
- [Does a blank confidential field mean that comments agree?](references/editor-comments/README.md) · [Research record 12](RESEARCH.md#en-12) · [claims.json](references/editor-comments/claims.json) · [check.py](references/editor-comments/check.py)
- [Are requests to cite the reviewer’s own work incorporated more often?](references/citation-requests/README.md) · [Research record 13](RESEARCH.md#en-13) · [claims.json](references/citation-requests/claims.json) · [check.py](references/citation-requests/check.py)
- [Do reviewers agree less when the bibliometric rating is inconclusive?](references/review-agreement/README.md) · [Research record 15](RESEARCH.md#en-15) · [claims.json](references/review-agreement/claims.json) · [check.py](references/review-agreement/check.py)

#### Measuring and predicting citations

- [Can more papers receive citations while the gap among cited papers is also wider?](references/citation-opportunities/README.md) · [Research record 09](RESEARCH.md#en-09)
- [Can discovering citations later change which prediction does better?](references/citation-window/README.md) · [Research record 16](RESEARCH.md#en-16) · [claims.json](references/citation-window/claims.json) · [check.py](references/citation-window/check.py)
- [Can the cost of missing a citation marker change model choice?](references/citation-votes/README.md) · [Research record 17](RESEARCH.md#en-17) · [claims.json](references/citation-votes/claims.json) · [check.py](references/citation-votes/check.py)
- [How early can we identify the papers that finish near the top?](references/citation-ranks/README.md) · [Research record 18](RESEARCH.md#en-18) · [claims.json](references/citation-ranks/claims.json) · [check.py](references/citation-ranks/check.py)

#### Authors and readers

- [Can lists of authors and references tell us who read which papers?](references/citation-networks/README.md) · [Research record 10](RESEARCH.md#en-10) · [claims.json](references/citation-networks/claims.json) · [check.py](references/citation-networks/check.py)
- [Are teams smaller on papers with alphabetical bylines within the same field?](references/author-order/README.md) · [Research record 14](RESEARCH.md#en-14) · [claims.json](references/author-order/claims.json) · [check.py](references/author-order/check.py)

<a id="theme-simulation"></a>

<a id="simulation"></a>

## Part II · Simulation

Part I uses records of who is connected to whom and code that checks the reasoning in published studies. Now consider what travels along those ties. Who can see the choices others make and the consequences? Parts II and III set out the research questions that grow out of this example and suggest readings for each.

<a id="game-theory-and-social-interaction"></a>
<a id="topic-4"></a>

### Topic 4 · Game theory and social interaction

- [Scenario and research questions](references/game-theory/README.md) · [Research record](RESEARCH.md#en-game-theory)

<a id="topic-5"></a>

### Topic 5 · Power, punishment and the institution of avowal

If the person deciding on punishment can choose what counts as evidence, that person is a player too. If two people commit the same wrong and only one admits it and apologizes, what does the decision maker know about each of them? Drawing on [Michel Foucault’s Louvain lectures](https://press.uchicago.edu/ucp/books/book/chicago/W/bo8479677.html), we ask how an admission of wrongdoing comes to count as grounds for punishment.

<a id="topic-6"></a>

### Topic 6 · Agent-based social simulation

Imagine an [agent-based model](https://www.brookings.edu/books/growing-artificial-societies/) that specifies who is connected to whom and how people respond to what they see. Suppose we start by treating the people who decide on punishment, the procedures they follow and the records they consult as a single agent. [Topic 9](#topic-9) revisits that assumption.

Suppose members of a community see that only the person who admitted fault was punished. If fewer people admit fault over time, how could we distinguish the effect of changes in the behavior of those who stayed from the effect of losing members who used to speak openly?

<a id="theme-actors-objects"></a>

## Part III · Actors and objects

First we trace how someone’s words become part of a record. Then we ask how much the record’s relationships with people can tell us about the record itself. Finally, we consider when people, rules and records can act together as a single actor.

<a id="topic-7"></a>

### Topic 7 · Actor-network theory

[Bruno Latour’s](https://academic.oup.com/book/52349) actor-network theory offers a way to trace who did what as someone’s words entered a record and became grounds for punishment. What difference might the way those words were recorded have made to the decision?

<a id="topic-8"></a>

### Topic 8 · Object-oriented ontology

A document written simply to record what happened may later serve as grounds for punishment. Would knowing every use of that document tell us everything about what it is? We turn to [Graham Harman’s](https://philosophynow.org/issues/139/Graham_Harman) distinction between an object and its relations.

<a id="topic-9"></a>

### Topic 9 · Assemblage theory

If the people who decide whom to punish change, is it still the same institution? [Manuel DeLanda’s](https://edinburghuniversitypress.com/book-assemblage-theory.html) assemblage theory gives us a way to ask when several elements working together can be treated as a single actor. Returning to the model in [Topic 6](#topic-6), we can then reconsider whether one agent can represent the people, procedures and records involved in deciding on punishment.

<a id="survey-responses-and-measurement"></a>

## Examples of survey responses and measurement

- [Survey nonresponse and explicit non-nomination](examples/01-advice/README.md) · [responses.tsv](examples/01-advice/responses.tsv) · [check.py](examples/01-advice/check.py)
- [Reported attempts to mediate and betweenness centrality](examples/02-third-party/README.md) · [check.py](examples/02-third-party/check.py)
- [How often did we count the same input?](references/input-checks/README.md) · [results.json](references/input-checks/results.json) · [check.py](references/input-checks/check.py)

[Research record and AI contributions](RESEARCH.md#en) · [Citation](CITATION.cff) · [Contributing](CONTRIBUTING.md#en) · [Licensing](LICENSING.md#en) · [Agent instructions](AGENTS.md)
