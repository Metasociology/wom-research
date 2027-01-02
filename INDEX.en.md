# wom-research · Full index

[English](INDEX.md) · [한국어](INDEX.ko.md) · [日本語](INDEX.ja.md) · [Español](INDEX.es.md) · [Português (Brasil)](INDEX.pt-BR.md)

First line of research · [wom-research](README.md) · [documents.tsv](documents.tsv) · [Bibliography](references/social-capital/CATALOGUE.md) · [RIS](references/social-capital/references.ris) · [Networks and health](references/health-networks/STUDIES.md)

[The wom problem](references/wom-problem/README.md) · [Part I · Connections](#theme-connections) · [Part II · Simulation](#theme-simulation) · [Part III · Actors and objects](#theme-actors-objects) · [Part IV · Entrepreneurship](#theme-entrepreneurship) · [Part V · Opportunities and rewards](#theme-opportunities-rewards) · [Part VI · Language and human interdependence](#theme-language-interdependence) · [Examples of survey responses and measurement](#survey-responses-and-measurement)

<a id="theme-connections"></a>

<a id="connections"></a>

## Part I · Connections

The [wom problem](references/wom-problem/README.md) starts from the idea that what we learn about a society can change it. To trace how that knowledge travels and whom it reaches, we look at ties between people and citations between papers.

If two people know each other, can we infer that one followed the other’s advice? If one paper cites another, does that mean its authors agree with the conclusions of the paper they cite?

[157 rules in nine programming languages](examples/cross-language/README.md) · [index.tsv](examples/cross-language/index.tsv) · [check.py](examples/cross-language/check.py) · [Execution and coverage](examples/cross-language/README.md#replay) · [Earlier address](examples/nine-languages/README.md)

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

Take a network from [Part I](#theme-connections) and change only what people can observe. Some see a person admit wrongdoing and face punishment. Others also see a second person persistently deny the same wrongdoing and escape punishment. How might that difference shape what each observer does next? How might those choices change the community over time?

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

Suppose we represent everyone who decides on a punishment as a single agent in [the simulation in Part II](#topic-6). If one person records a statement and another applies the rules to what was written down, what do we miss by treating them as one?

<a id="topic-7"></a>

### Topic 7 · Actor-network theory

[Bruno Latour’s](https://academic.oup.com/book/52349) actor-network theory offers a way to trace who did what as someone’s words entered a record and became grounds for punishment. What difference might the way those words were recorded have made to the decision?

<a id="topic-8"></a>

### Topic 8 · Object-oriented ontology

A document written simply to record what happened may later serve as grounds for punishment. Would knowing every use of that document tell us everything about what it is? We turn to [Graham Harman’s](https://philosophynow.org/issues/139/Graham_Harman) distinction between an object and its relations.

<a id="topic-9"></a>

### Topic 9 · Assemblage theory

If the people who decide whom to punish change, is it still the same institution? [Manuel DeLanda’s](https://edinburghuniversitypress.com/book-assemblage-theory.html) assemblage theory gives us a way to ask when several elements working together can be treated as a single actor. Returning to the model in [Topic 6](#topic-6), we can then reconsider whether one agent can represent the people, procedures and records involved in deciding on punishment.

<a id="theme-entrepreneurship"></a>

## Part IV · Entrepreneurship

In [Part III](#theme-actors-objects) we asked when we can treat several people as a single actor. When we credit one person with an innovation that many helped bring about, we need to examine what possibilities each person saw and what each created.

How do people who make the most of the opportunities their society offers differ from those who create opportunities that never existed there before?

<a id="topic-10"></a>

### Topic 10 · The nature and development of entrepreneurship

When several people launch a project together, whom would we describe as entrepreneurial? One person sees a possibility, another develops the technology it calls for, and a third brings the team together. What qualities did each bring to the venture, and what did they learn by working together?

We also ask how a willingness to take risks, achievement motivation, competitiveness and empathy combine in one person.

<a id="topic-11"></a>

### Topic 11 · Opportunity discovery, opportunity creation and innovation

How can we tell whether someone spotted an opportunity that others had missed or created an opportunity through their own initiative? The question applies to scientific research and the arts as well as to starting a business.

Defining entrepreneurship by the traits successful people share and then attributing their success to entrepreneurship would be circular. Could we recognize entrepreneurship before we knew whether the attempt would succeed?

Do encounters with people unlike us help us discover opportunities, while ties to people like us help us act on them? Under what conditions might the reverse hold?

<a id="topic-12"></a>

### Topic 12 · Entrepreneurship and social development

Suppose one person starts a venture that fails. Someone else builds on that attempt and makes a fortune.

Which of the two showed entrepreneurship?

The first venture may have opened up possibilities for others that outlasted the business itself. Whose subsequent work would we need to follow to understand how that first attempt changed society?

<a id="theme-opportunities-rewards"></a>

## Part V · Opportunities and rewards

In [the last example in Part IV](#topic-12), one person’s business failed and someone else built a fortune on that attempt. Who had the chance to build on it? Unless we know whom each person could meet and what resources they could draw on at the outset, we may attribute the difference in outcomes entirely to personal qualities.

Which traits helped people succeed in a given society, and which did they acquire only after they succeeded? Which of these traits does the community have reason to encourage?

<a id="topic-13"></a>

### Topic 13 · Social position and the formation of ties

Imagine an organization with fewer people at each successive level. As we move up, do we have to work more often with people who think differently? Counting the people at our level cannot tell us how many of them share our views.

Say we need to choose five people to work with, but only two of the candidates share our views. At least three of our partners must then hold different views. What changes if we can work with fewer people or look for partners in other organizations? Does working with someone who disagrees with us mean we respect their judgment?

Taking the [opportunities for contact discussed in Topic 1](references/social-capital/studies/core/README.md#r08) as our benchmark, we consider rank and opinion separately. Could the same person tend to form ties with people of similar rank (*homophily*) and with people who hold different views (*heterophily*)?

Online, we can track whose posts a recommendation algorithm shows us and which of those authors we start a conversation with. Whether our attitude toward people who disagree with us changes is a separate question.

<a id="topic-14"></a>

### Topic 14 · Social networks and status attainment

Do people who get along with those who disagree with them tend to attain higher social status? Or does a higher social position require them to get along with people who think differently?

Suppose two colleagues hold the same rank and one is promoted. We now count their relationship as a tie between ranks even if they remain just as close. We distinguish changes in ties from changes in rank by tracking when each occurred. We also distinguish [resources people could draw on through their contacts](references/social-capital/studies/core/README.md#f20) from help they actually received.

<a id="topic-15"></a>

### Topic 15 · Institutions and the structure of rewards

If one person creates an opportunity and someone else reaps the greatest reward, which institutions shaped that distribution? In the simulation proposed in [Topic 6](#topic-6), we could vary the rules for allocating rewards and compare the activities people choose.

Suppose a belief is widespread among wealthy people. Whom would we have to study to find out what proportion of those who hold that belief become wealthy? We would need separate evidence to tell whether the belief helped people build wealth, whether their beliefs changed after they became wealthy, and whether living standards rose across the community.

Even if a belief or practice contributed to someone's success, what further grounds would we need to entrust that person with leading a community? This brings us back to [the wom problem](references/wom-problem/README.md). Who needs to be able to live well for a community to flourish?

<a id="theme-language-interdependence"></a>

## Part VI · Language and human interdependence

Imagine the story of the Tower of Babel in reverse. If people who had scattered across the world and come to speak different languages could once again understand one another, would they gather in one place to build the same tower?

The growth of international trade and advances in communications technology have made us increasingly dependent on one another. Real-time AI translation is opening up the possibility of talking freely across language barriers while each of us speaks our own native language.

We have long asked how to overcome language barriers. We might also ask what role they have played throughout human history.

<a id="topic-16"></a>

### Topic 16 · Linguistic diversity and cultural evolution

Human communities living in different environments have developed distinct languages, cultures and ways of thinking. Has linguistic diversity helped people explore different solutions to the same problem? Has it slowed the spread of collective errors of judgment from one society to another?

<a id="topic-17"></a>

### Topic 17 · Translation and mutual understanding

Even a perfectly accurate translation of a sentence does not mean we share the historical experiences and cultural sensibilities that shaped the original expression.

How do advances in translation technology affect how well we understand one another and how sure we are that we do?

<a id="topic-18"></a>

### Topic 18 · Global connections and group differentiation

Think back to [Part V](#topic-13), where we had to choose five people to work with. Only two people around us shared our views. What if we could now look for people to work with anywhere in the world?

Once we can talk to anyone, we may no longer need to talk to people who think differently from us.

As the range of languages and nationalities within a group grows, could its members’ beliefs become more alike?

<a id="survey-responses-and-measurement"></a>

## Examples of survey responses and measurement

- [Survey nonresponse and explicit non-nomination](examples/01-advice/README.md) · [responses.tsv](examples/01-advice/responses.tsv) · [check.py](examples/01-advice/check.py)
- [Reported attempts to mediate and betweenness centrality](examples/02-third-party/README.md) · [check.py](examples/02-third-party/check.py)
- [How often did we count the same input?](references/input-checks/README.md) · [results.json](references/input-checks/results.json) · [check.py](references/input-checks/check.py)

[Research record and AI contributions](RESEARCH.md#en) · [Citation](CITATION.cff) · [Contributing](CONTRIBUTING.md#en) · [Licensing](LICENSING.md#en) · [Agent instructions](AGENTS.md)
