# wom-research · Research log / 연구 기록 · 2027-01-02

[English](#en) · [한국어](#ko) · [日本語](#ja) · [Español](#es) · [Português (Brasil)](#pt-br)

<a name="en"></a>

## English

<a id="en-part-vi"></a>

### [Part VI · Language and human interdependence](INDEX.md#theme-language-interdependence) · 2027-01-02

The researcher asked what role language barriers have played and approved the Korean text and the order of Topics 16–18. Topic 18 returns to the choice of five people in [Topic 13](INDEX.md#topic-13). All three topics present research questions.

The lead editor proposed the outline, wrote the Korean and English texts and checked all five editions and their links. One session drafted the Japanese translation and another the Spanish and Brazilian Portuguese translations. A fourth compared the drafts with the Korean text. All used OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`). We checked published usage of [*cultural evolution*](https://plato.stanford.edu/entries/evolution-cultural/) in each language. We did not compare five editions of a single work or obtain a native-speaker review.

<a id="en-part-order"></a>

### Terminology and editing for [Part IV](INDEX.md#theme-entrepreneurship) and [Part V](INDEX.md#theme-opportunities-rewards) · 2027-01-02

In Topic 14, *status attainment* includes the wider process of reaching a social position. A promotion is one example. See [Nan Lin’s review of social networks and status attainment](https://www.annualreviews.org/content/journals/10.1146/annurev.soc.25.1.467).

The researcher framed the questions and chose the order of the two parts. OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) compared the two outlines, drafted and translated the text, and checked the five editions and their links. Two other Codex reviewers using the same model and reasoning setting compared the drafts with the Korean text, one for Japanese and one for Spanish and Brazilian Portuguese. These were editorial checks. We consulted academic usage in each language without verifying a parallel set of published translations. No native-speaker review was conducted. The same Codex editor revised the introductions to all five parts in each language and checked the links. A second Codex editor with the same settings contributed to the Japanese draft.

<a id="en-meaning"></a>

### [Who stays and whose actions enter the record](README.md) · 2027-01-01

The organization profile and the wom problem distinguish a change in behavior from a change in who stays in a community. In the game theory example, the person deciding whether an admission warrants punishment is also a player. We ask what an apology tells us about remorse and what evidence would establish the cause of an observed change.

OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) edited and checked the five editions against the researcher’s comparisons. A separate reviewer using the same configuration checked the revised explanations and translations. The review covered the documentation only.

<a id="en-research-design"></a>

### Prior work and the scope of the nine-language comparison · 2027-01-01

The researcher chose to survey languages and tools developed for the social sciences and to implement the same studies in as many languages as possible to guide the design of wom. The comparison of [157 rules](examples/cross-language/README.md#design) covered nine languages already in use in this project.

We studied the literature on how [DeclareDesign](https://declaredesign.org/r/declaredesign/) expresses research designs in code. Although we implemented the rules in R, the comparison did not include an implementation using that package. Nor did we test the rules in [MIMOSE](https://www.jasss.org/4/3/1.html), [ML3](https://zenodo.org/records/5414747) and [SDML](https://cfpm.org/sdml/), all used in social simulation. The comparison leaves open which rules these tools can express.

The researcher emphasized that wom is being designed for research with AI. The first line of research supplies examples of assumptions whose origin matters when AI reproduces a study.

The researcher explained how the two lines of research fit together and why reducing the time needed for verification matters. Anthropic Claude Code `claude-fable-5-2` (`medium`, as reported by the researcher) identified gaps in the previous public text. OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) checked the research record and examples, wrote the five editions and reviewed its own work. The new text has had no independent review or native-speaker editing.

<a id="en-cross-language"></a>

### [Execution and coverage](examples/cross-language/README.md#replay) · 2027-01-02

The researcher requested broader coverage. The counts describe one edition. A separate registry lets each batch specify the implementations it uses. The maintenance work covers execution, rejection criteria, links and checks. OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) served in four roles. The adviser raised the design issue and coordinated the scope, the author implemented and checked the changes, a separate reviewer handles independent comparisons, and the coordinator manages integration and publication checks. The instructions describe required runs. They do not certify results on any host.

<a id="en-nine-languages"></a>

### [157 rules in nine programming languages](examples/cross-language/README.md) · 2027-01-01

The researcher asked for broad coverage across languages and for errors found during reproduction to be corrected. OpenAI Codex scoped this implementation task to the nine languages already used for the comparison. Anthropic Claude Code `claude-opus-5-6` (`high`) implemented the rules, wrote the reference calculations and tested both editions. An independent OpenAI Codex review with `gpt-6.3-astra` (`ultra`) identified precision loss in the path coefficients and incorrect rounding at a midpoint. The second edition corrected both. A separate Codex session with the same model and setting fixed the input paths for batches 24–26, stabilized the order of the site categories and prepared and checked all five guides.

All 26 sets of cases were regenerated and the nine implementations rerun locally. The comparison includes every input from 5,653 review rows (5,624 distinct rule and input pairs). Cases already present are counted once. The checks cover synthetic examples and published aggregates. They do not establish the empirical claims. The translations have had no human review.

<a id="en-dec31-edit"></a>

### [How the lines of research fit together](README.md) · 2026-12-31

The researcher chose *Modernity* to refer to the present age. [The wom problem](references/wom-problem/README.md#name-and-scope) explains the ambition to widen the spectrum of what sociology can observe in that age. The [organization profile](https://github.com/Metasociology/.github/blob/main/profile/README.md) follows a study of punishment records as it changes behavior and, in turn, the records themselves. We distinguish the examples readers can run in Part I from the questions posed in Parts II and III.

At the researcher’s request, we give each line its place in the sequence and leave room for more. Anthropic Claude Code `claude-opus-5-6` reviewed the earlier text (reported effort `8`, interface label unknown). OpenAI Codex `gpt-6.3-astra` (`ultra`) edited all five language editions and checked the links. A separate review with the same settings compared key passages and connections between the lines of research.

### [Nine topics in three parts](INDEX.md#theme-actors-objects) · 2026-12-31

The researcher organized the study in three parts. Part II follows individual choices and changes in the community. Part III revisits what counts as an actor in the model. An OpenAI Codex session acting as adviser proposed the order of the theories in Part III, and the researcher adopted it.

OpenAI Codex `gpt-6.3-astra` (`ultra`) edited the five language editions and checked the links. Separate Codex sessions using the same model and setting reviewed the wording and navigation. No human translator reviewed the editions.

### [Connections · Simulation](INDEX.md#theme-connections) · 2026-12-31

At the researcher’s request, the first three topics are grouped under Connections. Game theory and social interaction opens the section on Simulation. The index keeps worked examples in a separate section.

OpenAI Codex `gpt-6.3-astra` (`ultra`) edited the five editions and checked the links. A separate Codex session using the same model and setting reviewed the wording and navigation. The translations have not undergone human review.

### [Lines of research and topics](README.md) · 2026-12-31

The researcher described the four lines of research then under way at Metasociology. Each line can cover several topics. [The third topic](INDEX.md#topic-3) covers citations and research evaluation. How early we can identify highly cited papers is one question within it.

OpenAI Codex `gpt-6.3-astra` (`ultra`) edited the five editions and checked the links. A separate Codex session with the same model and settings reviewed the wording and links. The translations have not undergone human review.

<a name="en-game-theory"></a>

### [Game theory and social interaction](references/game-theory/README.md) · 2026-12-31

Taking the example of punishment in [The wom problem](references/wom-problem/README.md) as our starting point, we will study how individual choices, repeated across a community, might change that community. We plan to complete our work on this fourth topic before we begin developing the [wom](https://github.com/Metasociology/wom/blob/main/README.md) language in earnest.

The researcher proposed the topic and approved the Korean text. OpenAI Codex `gpt-6.3-astra` (`ultra`) drafted the Korean text, translated it into four languages and checked the links. A separate Codex session using the same model and settings compared the five editions. The translations have not yet undergone human review.

### Revised introduction · 2026-12-30

The introduction explains how we check the effect of changing an assumption while holding the data fixed. The closing question of *The wom problem* again asks how accurately we can understand a society we change by observing it.

At the researcher’s request, OpenAI Codex `gpt-6.3-astra` (`ultra`) edited, translated and checked the five editions. Anthropic Claude Code `claude-opus-5-6` (effort set to `high`) separately reviewed the revised passages for tone and meaning. This was an editorial review. Research findings are unchanged.

### Reading across the four projects · 2026-12-30

Each project opens with a different part of the research question. English is the default. Korean editions use `.ko.md` and existing `.en.md` addresses retain the same English text.

[Metasociology](https://github.com/Metasociology) · [The wom problem](references/wom-problem/README.md)

OpenAI Codex `gpt-6.3-astra` (`ultra`) contributed to editing, translation, comparison of the five editions and navigation checks in separate sessions. Separate sessions reviewed the copy and links. This edition reports no new empirical results and has had no human translation review.

<a id="metasociology-research-programme--2026-12-30"></a>

### [Metasociology research program](README.md) · 2026-12-30

Reproducing a measurement rule across languages requires stating which inputs are admissible and how responses are classified. The next design question is how to express these conditions alongside the result.

The researcher set the reading order. Separate OpenAI Codex `gpt-6.3-astra` (`ultra`) sessions outlined the connections, edited and versioned the five language editions, and independently checked the final text against the examples, translations and links. This editorial review did not validate new empirical results.

<a name="en-input-checks"></a>

### [How often did we count the same input?](references/input-checks/README.md) · 2026-12-30

The researcher requested follow-up on reviews of the three topics. We separated history labels from calculation inputs to correct the count of distinct examples. We fixed an exception in health change responses and retained the SQLite queries to show where they return values outside the domain. The findings about the cited studies are unchanged.

OpenAI Codex `gpt-6.3-astra` (`ultra`) wrote the code, recomputed the results, edited all five languages and performed the self-checks. A separate contributor with the same settings assembled the revisions. A reviewer with the same settings checked the earlier combined health changes, boundary examples and translations. Anthropic Claude Code `claude-opus-5-6` (`high`) identified duplicate inputs and differences in rejection and checked the combined Python version. That reviewer had seen earlier rounds, and the implementer used the findings. That review did not cover the new compilation or its translations. No new article reading or human review of the research or translations took place.

<a name="en-input-boundaries"></a>

### [Response formats and counts of people](references/health-networks/README.md#input-boundaries) · 2026-12-30

The researcher requested comparisons across languages on identical inputs. In Python, an array or object for the change in health could interrupt processing. The two languages also counted blank names differently. A type check now precedes the lookup, and three roster rules share a character list. All 573 existing results were preserved. The 192 new cases test response handling only.

OpenAI Codex `gpt-6.3-astra` (`ultra`) proposed the convention, implemented it, wrote the five language versions and checked the work. A separate reviewer using the same model and setting checked the earlier fixes and the combined Python version. Two reviews by Anthropic Claude Code `claude-opus-5-6` (`high`) addressed exceptions and gaps in the earlier implementations. The new examples and translations have undergone author checks. There was no human review. Prior results and review comments were available. These examples cannot reproduce the empirical estimates.

### Repository transfer · 2026-12-28

The researcher chose to move this repository to Metasociology. OpenAI Codex `gpt-6.3-astra` (`ultra`) handled the transfer, link and citation updates, edits in five languages and self-checks. A supporting session with the same settings inspected the links before the move. Research results are unchanged.

### Implementation coverage and research questions · 2026-12-28

We decided to use time saved by automating checks to express the same research question in different languages. Our aim is to implement each study’s core rules in every target language where feasible. For instance, when does nonresponse require a distinct type, and when might a default value conflate nonresponse with zero?

For each rule we plan to use common inputs and counterexamples, record implementation, execution, proof and review separately for each language, and explain any gaps. Agreement across implementations still leaves the interpretation of the source to be assessed.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (`high`) proposed the comparison, prepared all five language editions and checked its own work. The new comparison has not been run. This entry has had no independent review or human translation review.

### Verification and research productivity · 2026-12-28

One reason to encode repeatable research checks is to examine more questions rigorously with limited time and computing resources. We therefore decided to assess research productivity alongside the scope of verification and the ability to detect errors.

In the [advice network survey](examples/01-advice/README.md), a test with known expected values can detect when a missing response is coded as zero, the same value as an explicit “no one”. Assessing whether the nomination item measures the intended relationship requires examining the wording and survey context.

The proposed comparison applies the same criteria to questions of similar difficulty. It counts questions reviewed, records computing resources used and measures total time including independent review and revisions. It also measures how often deliberately introduced errors go undetected. Repeated runs of the same question count once.

Whether assigning different AI models and reasoning effort levels to different roles improves productivity remains an open question.

The researcher set the evaluation objective. OpenAI Codex `gpt-6.3-astra` (`high`) proposed the comparison procedure, prepared all five language editions and checked its own work. This entry has had no independent review or human translation review.

### Documentation and index · 2026-12-28

[README](README.md) · [INDEX](INDEX.md) · [documents.tsv](documents.tsv)

The researcher set the editorial scope. OpenAI Codex `gpt-6.3-astra` (`high`) edited the landing pages and topical indexes in five languages and checked file paths and example outputs. This documentation revision was self-checked. It received no independent review or human translation review. The entries below describe the review of each study. The existing checks now also verify index links.

<a name="en-01"></a>

### 01 · How do we count a nonresponse?

**Decision.** Count a member’s answers separately from the times others name them. C may select or skip each of A, B and D. That gives 2 × 2 × 2 = 8 possible answers, with no assumptions about their relative likelihood.

**Checks.** The [runner](examples/01-advice/check.py) compares the original, C explicitly choosing nobody, a duplicate A → B and an invalid self-nomination that must be rejected. All 16 checks passed across four languages. A separate read-only review tested all eight answers and three additional cases against expected results in all four implementations. These 44 checks were a one-time audit. We added the changes to A’s and D’s maxima to the explanation.

**Limits.** Every member of the fixed fictional group has at least one row. List other group members or give a single `NONE` or `UNKNOWN` marker. Mixtures of names and markers and names outside the group are rejected. Program agreement cannot establish real relationships.

**Roles.** The initiator set the research direction and publication rules. OpenAI Codex proposed the case, implemented, translated and tested it. A separate Codex session reviewed the reasoning and calculations. Claude did not participate. External scholarly review is pending.

OpenAI Codex · `gpt-6.3-astra` · The lead session switched from `high` to `ultra`. All three supporting sessions used `ultra`.

**Open question.** How should we record an unmentioned tie if only one choice is allowed? Compare original sources and existing statistical packages first.

<a name="en-02"></a>

### 02 · Can a network identify mediation attempts?

[The second case compares Simmel’s third party and betweenness centrality](examples/02-third-party/README.md). A person can be reported to have tried to mediate a dispute even when their score is zero. See why the same network can support different reports. [DOI · AI](examples/02-third-party/SOURCES.md#en)

OpenAI Codex · `gpt-6.3-astra` · `ultra` · the lead and five supporting sessions.

<a name="en-03"></a>

### 03 · [Social capital and networks](references/social-capital/README.md)

The researcher chose the scope. OpenAI Codex selected references, checked passages and abstracts, translated, implemented and ran self-checks. We distinguished two identically titled corrections by DOI and year. Python and SQLite agreed on six group scenarios. Python and JavaScript agreed on two explanations with identical observations. Independent review by Claude or external researchers remains open.

Next we need to check the data and units used to measure tie strength in the connection recommendation experiment. Our reading so far covers its abstract.

**03** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · the lead and three supporting sessions · Python 3.12.10 · SQLite 3.49.1 · Node.js 24.14.0

<a name="en-04"></a>

### 04 · [Four ways to read a relationship](references/social-capital/readings.md#en)

We added two book chapters and examined passages from two reviews previously covered by abstracts. We recorded two citations from a review as bibliographic evidence. The direction of nominations in an in-press version and a discrepancy in survey counts remain unresolved. OpenAI Codex checked the readings, implemented and translated the examples and ran self-checks. Independent review is pending.

**04** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · the lead and three supporting sessions · Python 3.12.10 / SQLite 3.49.1 · 32/32

<a name="en-05"></a>

### 05 · [Reading 28 studies alongside the calculations](references/social-capital/README.md)

The researcher defined the topic and scope. The lead OpenAI Codex session and three supporting sessions all used `gpt-6.3-astra` with reasoning effort set to `ultra`. They shared responsibility for selecting studies, checking claims against sources, designing examples, writing code, translating the text and checking their own work. The team compared calculations in Python and JavaScript for 28 studies and additional examples involving nominations and corrections. The catalogue identifies the passages checked. At the time of the initial release of 05, independent reviews by Claude and by external researchers were still pending.

After revision 05 was published, Anthropic Claude Code checked the implementation against the sources. `claude-fable-5-2` used `max` for the initial review and `medium` only to stop work and record progress. `claude-opus-5-6` used `high` for further comparisons, counterexamples and the final assessment.

Only some of the 45 supporting agents launched under Fable returned results. Their notes covered 17 works. Of the 28 core works, 19 were checked against the original text or another edition. Fable made the first comparison for 7 and Opus for 12. Opus also checked 3 of the 11 additional cases. [05 · TSV](references/social-capital/studies/review-05.tsv) · [770b0fd](https://github.com/Metasociology/wom-research/commit/770b0fd)

<a name="en-06"></a>

### 06 · [Do the claims change with the assumptions?](references/social-capital/studies/claims/README.md)

Units, relations, assumptions and counterexamples of 28 works were connected to executable rules. OpenAI Codex did the implementation, translation and internal checks. Anthropic Claude Code reviewed the revision independently.

OpenAI Codex · `gpt-6.3-astra` · `ultra` · the lead and six supporting sessions

Anthropic Claude Code · `claude-opus-5-6` · `high` · one session without supporting agents

<a name="en-07"></a>

### 07 · [120 arguments of 28 works](references/social-capital/studies/arguments/README.md)

We selected 120 arguments from 28 works. We wrote new rules in Python and JavaScript for 84 arguments, retained existing rules for 33, discussed one in prose only and deferred judgment on two. Anthropic Claude Code implemented the rules and translated the documentation. In its first review, OpenAI Codex assessed all 120 entries against the evidence available for each. Its second review addressed selected issues. Its third examined selected calculations and documentation in the published revision `ea0727d`. No human review of the scholarship or translations is on record.

Anthropic Claude Code · `claude-opus-5-6` · `high` · one session without supporting agents

OpenAI Codex · `gpt-6.3-astra` · `ultra` · Each of the three reviews of revision 07 involved a lead and three supporting sessions. The third continued the supporting sessions from the second.

After the third review, Opus made corrections and added the Rattle implementation of R08. On published revision `03535d7`, the lead Codex session and one supporting session checked selected calculations, documentation and the Rust-compatible code for R08. They did not recompile Rattle or repeat the full source review.

**Attribution correction** · 2026-12-26 · `gpt-6.3-astra` · `ultra`

The lead OpenAI Codex session and two supporting sessions checked the revision history, review reports and run settings. The lead corrected the attribution in all five languages.

<a name="en-08"></a>

### 08 · [Social relationships and health](references/health-networks/README.md)

OpenAI Codex · `gpt-6.3-astra` · `ultra`

The researcher selected the topic. The lead selected sources, checked evidence, designed and implemented rules, translated, revised and tested the release. Supporting sessions with the same settings checked citations, designed cases and compared implementations. Three sessions assisted with the final changes, respectively covering H20 model comparisons, Rattle and Lean checks and public file inspection, and the five editions of the study notes.

Anthropic Claude Code · `claude-opus-5-6` · `high`

One reviewer conducted three rounds without supporting sessions. Follow-up reviews confirmed that 14 findings from the first round and seven from the second had been addressed. In round two the reviewer consulted the text or relevant pages of 27 of 34 works. The main texts of H06, H11, H17, H19, H32, H33 and H34 remained unconfirmed by the reviewer. Only the appendix of H34 and selected pages of H31 were checked. Round three revisited the methods and results of H20 and tables from H02, H05 and H15.

After the last review, Codex separated the tests reported in H20 from calculations using the printed formula, added seven input cases and documented different treatments of missing values in H29. Each of the eight languages was tested on 1,171 cases across 33 rules. Stored Rattle runs were checked and the Rust-compatible subset and Lean proofs rerun. The revisions and translations received internal checks only. No human scholarly or translation review is on record.

<a name="en-09"></a>

### 09 · [Citation distributions and observation windows](references/citation-opportunities/README.md) · 2026-12-27

The researcher proposed distinguishing historical periods and conditions of access to the literature. The OpenAI Codex session leading the analysis (model gpt-6.3-astra, reasoning effort ultra), compared the sources, devised the hypothetical example and wrote and translated the five versions. It derived the identity by grouping pairs of papers and checked the calculation on all 3,900 ordered integer vectors of lengths 1–5 with entries from 0 to 4 and a positive sum. The integration lead, also OpenAI Codex with the same settings, was responsible for coordinating publication scope and integrated checks.

The same AI reviewer, Anthropic Claude Code 2.1.358 (model claude-opus-5-6, reasoning effort high), conducted both independent reviews. For CN-04 the reviewer checked the calculations, selected primary evidence and meaning across the five languages. For CN-04.1 the reviewer confirmed that all six earlier issues were resolved, reproduced the table and identity with separate calculations, revisited the relevant passages in the four sources, checked the translations and requested further changes to the interpretation and attribution.

For the public version CN-04.2 the research lead clarified both draft notes and the rates of growth and separated the source findings from our interpretation. Codex checked its revisions, translations and preparation of the public files. At publication, no further independent AI review or human scholarly or translation review had been conducted. We did not re-estimate the empirical results.

**CN-04.3** distinguishes the citing year in reference 4 from the publication year of the cited papers in reference 1. It clarifies partial coverage in 2014, the exception in health, the missing adjusted estimates for the humanities and the two curves in figure 3. For nonnegative real values, the criterion for inclusion in the positive subset is x > 0.

The OpenAI Codex session leading the analysis (gpt-6.3-astra, reasoning effort ultra), checked the sources, revised all five languages and checked the numbers and links. A separate Codex reviewer with the same settings rechecked the observation windows, figure 3 and the positivity criterion. Anthropic Claude Code 2.1.358 (claude-opus-5-6, reasoning effort high), which reviewed the two earlier drafts, also checked the revised draft against the sources. Following that review, we linked reference 4 to the public draft. We did not re-estimate the empirical results. There has been no human scholarly or translation review.

<a name="en-10"></a>

### 10 · [Do coauthorship and bibliographic coupling reveal reader exposure?](references/citation-networks/README.md) · 2026-12-27

**N4.2** · Maxima across coauthors need not describe one person’s contribution. With the same numbers of references and neighbors, betweenness in a coupling network can change. We checked synthetic networks and a conditional bound from published summary statistics.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the papers, designed the counterexamples, implemented the calculations, wrote the five language versions and ran self-checks. A separate Codex reviewer using the same model and effort independently checked N4.1 and tightened the integer bound. Anthropic Claude Code `claude-opus-5-6` (high) checked the earlier source analysis and synthetic calculations. We assembled the full N4.2 text and programs after that review. No human academic or translation review has been performed. The separate Codex check for N4.2 covers the five texts, worked examples and source links.

<a name="en-11"></a>

### 11 · [Are papers by prominent authors more likely to be accepted?](references/prestige-review/README.md) · 2026-12-27

**PV01.2** · Composition among accepted papers, acceptance rates among submissions and recognition before scoring are distinct observations. We varied denominators and the placement of recognition flags to check interpretations.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) compared sources, calculated examples, designed counterexamples, drafted all five texts and ran self-checks. A separate Codex reviewer with the same settings checked the tables and calculations in PV01.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed the earlier source analysis and examples. PV01.2 clarifies conflicting test descriptions, exclusions, the direction of omission bias and the unit of recognition. The separate Codex check of this version covers the five texts and links to evidence and code. No human academic or translation review has been performed.

<a name="en-12"></a>

### 12 · [Does a blank confidential field mean that comments agree?](references/editor-comments/README.md) · 2026-12-27

**EC01.2** · We separate denominators for field use from the treatment of blanks in content agreement and test manuscript bounds with synthetic assignments.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the article, designed synthetic assignments, implemented the programs, wrote all five texts and ran self-checks. A separate Codex reviewer with the same settings checked the counts and bounds in EC01.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed the earlier calculations and source analysis. EC01.2 incorporates the coding stages and the discrepancy in printed percentages. The separate Codex check for this version covers the five texts, evidence and code. No human academic or translation review has been performed.

<a name="en-13"></a>

### 13 · [Are requests to cite the reviewer’s own work incorporated more often?](references/citation-requests/README.md) · 2026-12-27

**RC01.3** · We checked when denominator and classification changes can reverse the gap in incorporation of requested citations.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) compared sources, designed hypothetical changes, implemented the calculations, wrote the five texts and ran self-checks. A separate Codex reviewer with the same settings checked CR01.1 and RC01.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed the earlier source analysis and calculations. RC01.3 specifies the request and manuscript units, change limits and direction of missed incorporations together. The separate Codex check for this version covers the five texts, evidence links and code. No human academic or translation review has been performed.

<a name="en-14"></a>

### 14 · [Are teams smaller on papers with alphabetical bylines within the same field?](references/author-order/README.md) · 2026-12-27

**FC01.3** · We checked bounds on the pooled residual correlation and a sign reversal within one field.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the source, constructed examples, implemented the calculations, wrote the five texts and ran self-checks. A separate Codex reviewer with the same settings checked FC01.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed earlier analysis. FC01.3 combines the team size interpretation, chance range and residual variation condition. The separate Codex check for this version covers the five texts, evidence links and code. There has been no human academic or translation review.

<a name="en-15"></a>

### 15 · [Do reviewers agree less when the bibliometric rating is inconclusive?](references/review-agreement/README.md) · 2026-12-27

**AM01.3** · We distinguished reviewer agreement by bibliometric rating status from the effect of missing final peer grades.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the source, designed examples, implemented calculations, wrote five texts and ran self-checks. A separate Codex reviewer with the same settings checked AM01.1 and AM01.A05.1. Anthropic Claude Code `claude-opus-5-6` (high) reviewed earlier analysis. AM01.3 separates the two reference groups from the synthetic missing-grade example. The separate Codex check for this version covers the five texts, evidence links and code. No human academic or translation review has been performed.

<a name="en-ci"></a>

### CI · Automated checks for public examples

The researcher requested automated checks of public examples. OpenAI Codex `gpt-6.3-astra` (ultra) chose the coverage, implemented it, wrote five language versions and performed local self-checks. Automation does not assess scholarly validity or translation meaning.

On standard Ubuntu 24.04 the [workflow](.github/workflows/reproduce.yml) and [checker](ci/check.py) check navigation in five languages, local links, claim indexes and schemas. Examples include comparisons using Python, JavaScript, SQLite, Perl, NetworkX and Rust. Separately from checking saved evidence, Lean 4.8.0 runs 26 theorems, 566 computations and 5 variants expected to fail. The [cross-language job](examples/cross-language/README.md#replay) requires fresh runs on Ubuntu, Windows and macOS, including R, Julia, C# and Java. The historical Rattle runs remain outside that job. External links are checked for format only. Check every step on the relevant commit to determine success.

A separate OpenAI Codex reviewer using `gpt-6.3-astra` (ultra) reran document checks and 30 example entry points on an isolated copy of the public files, tested rejection and failure propagation, and inspected the workflow configuration. This local review did not run the Linux workflow, actionlint or the Lean prover. Only the saved Lean evidence was checked. There was no human review.

[Python 3.12 · Linux x86-64](ci/requirements.txt) · `python3.12 -B ci/check.py documents` · `python3.12 -B ci/check.py studies` · `python3.12 -B ci/check.py core --ci` · `python3.12 -B references/health-networks/proofs/check.py --lean lean`

<a name="en-18"></a>

### 18 · [How early can we identify the papers that finish near the top?](references/citation-ranks/README.md)

**R1.0** · Separated early top-group accuracy from rank correlation and tested both printed readings for 2007.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the literature, designed and calculated the synthetic examples, implemented them, wrote five language versions and ran self-checks. A separate Codex reviewer with the same settings checked the earlier analyses and revisions. Anthropic Claude Code `claude-opus-5-6` (high) reviewed only the initial analyses. The author checked the integrated text and executable code. There was no human scholarly or translation review. A separate OpenAI Codex reviewer with the same settings checked the printed values and sources of both papers, synthetic calculations, five language versions, and the local CI document checks and 34 example entry points on the combined public files. The review excluded replication from original data and remote execution.

<a name="en-17"></a>

### 17 · [Can the cost of missing a citation marker change model choice?](references/citation-votes/README.md)

**V1.0** · Combined classification loss and voting bounds in one run.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the literature, designed and calculated the synthetic examples, implemented them, wrote five language versions and ran self-checks. A separate Codex reviewer with the same settings checked the earlier analyses and revisions. Anthropic Claude Code `claude-opus-5-6` (high) reviewed only the initial analyses. The author checked the integrated text and executable code. There was no human scholarly or translation review. A separate OpenAI Codex reviewer with the same settings checked the printed values and sources of both papers, synthetic calculations, five language versions, and the local CI document checks and 34 example entry points on the combined public files. The review excluded replication from original data and remote execution.

<a name="en-16"></a>

### 16 · [Can discovering citations later change which prediction does better?](references/citation-window/README.md) · 2026-12-27

**CT01.3** · For citations made within three years but found later, we distinguish the training majority rule from the best constant after correction.

The researcher set the direction. OpenAI Codex `gpt-6.3-astra` (ultra) checked the literature, derived the formulas, built the examples and code, wrote the five language versions and ran internal checks. A separate Codex with the same settings reviewed CT01.1 and the timing clarification CT01.2. Anthropic Claude Code `claude-opus-5-6` (high) reviewed the preceding analyses. CT01.3 links the observation window and both benchmarks in one example. The preparing Codex checked this edition’s editing, translations and implementations. There was no human academic or translation review.

<a name="en-transfer"></a>

### Repository transfer · 2026-12-26

OpenAI Codex · `gpt-6.3-astra` · `ultra`

The researcher chose to retain the research archive and its history here, with language design and citation network research in separate repositories. The lead session transferred this repository and revised citation metadata, navigation and links in five languages. Calculations and prior review scopes are unchanged. Transfer checks were internal.

[← wom-research](README.md)

<a name="ko"></a>

## 한국어

<a id="ko-part-vi"></a>

### [제6부 · 언어와 인류의 상호의존](INDEX.ko.md#theme-language-interdependence) · 2027-01-02

연구자가 언어의 장벽이 인류에게 어떤 기능을 해 왔는지 물었고, 한국어 원고와 세 꼭지의 순서를 확정했다. 열여덟 번째 꼭지에서는 [열세 번째 꼭지](INDEX.ko.md#topic-13)에서 함께 일할 다섯 사람을 고르던 사례로 돌아간다. 세 꼭지에는 연구 질문을 담았다.

주 담당은 구성을 제안하고 한국어와 영어 원고를 쓴 뒤 다섯 언어의 문안과 링크를 대조했다. 두 편집 세션이 각각 일본어 초안과 스페인어·브라질 포르투갈어 초안을 썼고, 별도 검토 세션이 번역문을 한국어 원고와 대조했다. 네 세션 모두 OpenAI Codex Desktop `gpt-6.3-astra`(`ultra`)을 사용했다. ‘[문화적 진화](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART001757847)’의 언어별 출판 용례를 확인했다. 동일 저작의 다섯 언어 번역본 대조와 원어민 감수는 거치지 않았다.

<a id="ko-part-order"></a>

### [제4부](INDEX.ko.md#theme-entrepreneurship)와 [제5부](INDEX.ko.md#theme-opportunities-rewards)의 용어와 문안 · 2027-01-02

열네 번째 꼭지에서 ‘지위 획득’은 한 사람이 사회적 지위를 얻는 과정을 가리킨다. 승진은 그 과정을 설명하는 한 가지 예다. 이 용어가 쓰인 맥락은 [김두환의 교육사회학 논문 초록](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART001162761)에서도 확인할 수 있다.

연구자가 두 부의 문제를 제기하고 순서를 정했다. OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`)가 두 가지 구성을 비교해 제안하고 다섯 언어의 문안을 작성·번역한 뒤 링크와 함께 점검했다. 같은 모델과 추론 설정을 사용한 별도의 Codex 검토자 두 명이 각각 일본어 초안과 스페인어·브라질 포르투갈어 초안을 한국어와 대조했다. 검토 범위는 문서에 한정했다. 언어별 학술 용례는 확인했으며 같은 논문의 번역본 대조나 원어민 감수는 거치지 않았다. 같은 Codex 편집자가 제1부의 출발점과 각 부를 잇는 설명을 다섯 언어로 다듬고 링크를 확인했다. 일본어 초안에는 같은 설정의 별도 Codex 편집자가 참여했다.

<a id="ko-meaning"></a>

### [누가 남고 어떤 행동이 기록되는가](README.ko.md) · 2027-01-01

조직 소개와 wom 문제에서 한 사람이 행동을 바꾼 경우와 공동체에 남은 사람이 달라진 경우를 구분했다. 게임이론에서는 잘못을 인정한 사실을 처벌의 근거로 삼을지 결정하는 사람도 참여자로 본다. 사과만으로 반성 여부를 판단할 수 있는지, 관측한 변화의 원인을 무엇으로 확인할지도 묻는다.

연구자가 정한 비교 조건과 다섯 언어의 뜻을 대조했다. OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`)가 문안을 편집하고 자체 점검했다. 같은 설정의 별도 검토자가 변경된 설명과 번역을 확인했다. 이번 검토는 문서에 한정했다.

<a id="ko-research-design"></a>

### 선행연구와 아홉 언어 비교의 범위 · 2027-01-01

연구자는 사회과학을 위해 개발된 언어와 도구를 먼저 조사하고, 같은 연구를 가능한 한 여러 언어로 구현해 wom의 설계에 반영하기로 했다. 이번 [157개 규칙](examples/cross-language/README.ko.md#design)의 비교 결과는 이 연구에서 이미 쓰던 아홉 언어에 한정된다.

연구 설계를 코드로 표현하는 [DeclareDesign](https://declaredesign.org/r/declaredesign/)의 방법론은 문헌으로 검토했다. R로도 규칙을 구현했지만 이때 DeclareDesign 패키지를 쓰지는 않았다. 사회 현상을 모의실험하는 데 쓰이는 [MIMOSE](https://www.jasss.org/4/3/1.html), [ML3](https://zenodo.org/records/5414747), [SDML](https://cfpm.org/sdml/)을 사용한 비교도 이번에는 하지 않았다. 따라서 이번 결과로 이 도구들이 어떤 규칙을 표현할 수 있는지 판단할 수 없다.

연구자는 처음부터 AI가 쓰기 쉽게 wom을 설계한다는 점을 강조했다. 첫 번째 갈래에서는 AI가 연구를 재현할 때 누가 가정을 보탰는지 확인해야 하는 사례를 모은다.

연구자가 두 갈래의 관계와 검증에 드는 시간을 줄이려는 목적을 설명했다. Anthropic Claude Code `claude-fable-5-2`(`medium`, 연구자 제공 정보)가 이전 공개본을 읽고 설명이 빠진 곳을 지적했다. OpenAI Codex Desktop `gpt-6.3-astra`(`ultra`)가 연구 기록과 사례를 대조하고 다섯 언어로 문안을 작성해 자체 점검했다. 이번 문안은 별도의 독립 검토나 원어민 감수를 받지 않았다.

<a id="ko-cross-language"></a>

### [실행과 검증 범위](examples/cross-language/README.ko.md#replay) · 2027-01-02

연구자는 비교 대상을 넓히도록 요청했다. 기존 수치는 해당 판에서 비교한 범위를 가리킨다. 새 묶음마다 적용할 구현을 정할 수 있도록 등록부를 분리하고 실행·거절 판정·링크·검사 경로를 정비했다. 네 역할 모두 OpenAI Codex Desktop `gpt-6.3-astra`(`ultra`)를 사용한다. 고문은 설계 문제 제기와 범위 조율, 작성자는 구현과 자체검사, 별도 검토자는 독립 대조, 총괄은 통합과 게시 검증을 맡는다. 운영체제별 검사 요건과 실제 실행 결과는 구분한다.

<a id="ko-nine-languages"></a>

### [아홉 프로그래밍 언어로 비교한 157개 규칙](examples/cross-language/README.ko.md) · 2027-01-01

연구자는 가능한 한 여러 언어로 구현하고 재현 과정에서 드러난 오류를 고치도록 요청했다. OpenAI Codex가 구현 의뢰서를 작성하면서 기존 비교에 쓰던 아홉 언어로 범위를 정했다. Anthropic Claude Code `claude-opus-5-6`(`high`)가 규칙과 별도 기준 계산을 구현하고 두 판을 자체 검사했다. OpenAI Codex `gpt-6.3-astra`(`ultra`)가 독립적으로 검토해 경로계수 계산의 정밀도 손실과 정확히 중간인 값의 반올림 오류를 찾았다. 두 오류는 2판에서 고쳤다. 같은 모델과 설정의 별도 Codex 세션이 24~26묶음의 자료 경로를 고치고 장소 분류의 출력 순서를 고정했으며 다섯 언어 안내를 작성하고 점검했다.

26묶음의 사례를 전부 재생성하고 아홉 언어 구현을 로컬에서 다시 실행했다. 검토 입력 5,653행의 규칙과 입력 조합 5,624개를 모두 포함하고 중복은 한 번만 셌다. 검사는 가상 사례와 공개 집계값을 다뤘다. 연구의 경험적 주장까지 검증하지 않았으며 번역은 사람의 감수를 거치지 않았다.

<a id="ko-dec31-edit"></a>

### [하나의 문제를 다루는 연구의 갈래](README.ko.md) · 2026-12-31

연구자는 *Modernity*를 자신이 살아가는 이 시대로 풀이했다. 그 시대에 사회학이 관측할 수 있는 스펙트럼을 넓히려는 뜻을 [wom 문제](references/wom-problem/README.ko.md#name-and-scope)에 담았다. [조직 소개](https://github.com/Metasociology/.github/blob/main/profile/README.ko.md)는 처벌 기록을 연구한 결과가 다시 사람들의 행동과 기록을 바꾸는 과정을 따라간다. 제1부에서 실행해 볼 수 있는 자료와 제2·3부가 제기하는 질문을 구분했다.

연구자의 요청에 따라 앞으로 갈래가 더 늘어날 수 있도록 각 갈래를 순서로 표시했다. Anthropic Claude Code `claude-opus-5-6`은 개정 전 문안을 검토했다(세션이 보고한 추론값 `8`, 화면의 설정명 미확인). OpenAI Codex `gpt-6.3-astra` (`ultra`)가 다섯 언어의 문안을 다듬고 링크를 확인했다. 같은 설정의 별도 세션이 주요 소개 문구와 갈래 간 연결을 대조했다.

### [세 부로 읽는 아홉 꼭지](INDEX.ko.md#theme-actors-objects) · 2026-12-31

연구자가 정한 세 부의 구성에 따라 제2부에서 사람들의 선택과 공동체의 변화를 다루고, 제3부에서 모형에 쓰인 행위자의 범위를 다시 묻는다. 제3부에서 이론을 다룰 순서는 자문을 맡은 OpenAI Codex 세션이 제안했고 연구자가 받아들였다.

OpenAI Codex `gpt-6.3-astra` (`ultra`)가 다섯 언어판을 편집하고 링크를 확인했다. 같은 모델과 설정을 사용한 별도 Codex 세션이 문구와 연결을 대조했다. 사람의 번역 감수는 받지 않았다.

### [연결 · 시뮬레이션](INDEX.ko.md#theme-connections) · 2026-12-31

연구자가 정한 주제에 따라 첫 세 꼭지를 ‘연결’로 묶었다. ‘시뮬레이션’은 네 번째 꼭지인 ‘게임이론과 사회적 상호작용’으로 시작한다. 전체 목록에서 예제는 별도로 모았다.

OpenAI Codex `gpt-6.3-astra` (`ultra`)가 다섯 언어판을 편집하고 링크를 확인했다. 같은 모델과 설정을 사용한 별도 Codex 세션이 문구와 이동 경로를 대조했다. 사람의 번역 감수는 받지 않았다.

### [네 갈래와 그 안의 꼭지](README.ko.md) · 2026-12-31

연구자가 정한 위계에 따라 당시 Metasociology의 네 연구를 ‘갈래’로, 한 갈래 안에서 다루는 연구 주제를 ‘꼭지’로 구분한다. [세 번째 꼭지](INDEX.ko.md#topic-3)는 인용과 학술 평가를 다룬다. 상위 논문을 얼마나 일찍 알아볼 수 있는지는 그 안에 포함된 질문 중 하나다.

OpenAI Codex `gpt-6.3-astra` (`ultra`)가 다섯 언어판의 문구와 연결을 정리하고 확인했다. 같은 모델과 설정을 사용한 별도 Codex 세션이 표현과 링크를 대조했다. 사람의 번역 감수는 받지 않았다.

<a name="ko-game-theory"></a>

### [게임이론과 사회적 상호작용](references/game-theory/README.ko.md) · 2026-12-31

[wom 문제](references/wom-problem/README.ko.md)의 처벌 사례에서 출발해, 개인의 선택이 공동체 전체에서 반복될 때 어떤 변화가 생기는지 살펴본다. 네 번째 꼭지까지 연구한 뒤 [wom](https://github.com/Metasociology/wom/blob/main/README.ko.md) 언어의 본격적인 개발에 들어갈 계획이다.

연구자가 주제를 제안하고 한국어 문안을 승인했다. OpenAI Codex `gpt-6.3-astra` (`ultra`)가 한국어 문안을 정리하고 네 언어로 번역한 뒤 문서 연결을 확인했다. 같은 모델과 설정을 사용한 별도 Codex 세션이 다섯 언어의 문안을 대조했다. 번역에 대한 사람의 감수는 아직 받지 않았다.

### 첫 문단 개정 · 2026-12-30

같은 자료를 두고 가정을 바꿨을 때 결론이 달라지는지 확인하는 과정을 풀어 썼다. 「wom 문제」의 맺음말에는 우리가 관측하면서 바꾸는 사회를 얼마나 정확히 이해할 수 있는지 묻는 질문을 복원했다.

연구자의 요청에 따라 OpenAI Codex `gpt-6.3-astra`(`ultra`)가 다섯 언어의 문안을 편집·번역하고 점검했다. Anthropic Claude Code `claude-opus-5-6`(설정 `high`)이 수정한 대목의 문체와 의미를 별도로 검토했다. 이번 검토는 문안에 한정했고 연구 결과는 그대로 유지했다.

### 네 연구를 이어 읽는 방법 · 2026-12-30

연구자가 제시한 질문을 따라 네 연구를 연결했다. 각 연구의 첫 화면은 서로 다른 질문에서 출발한다. 영어를 기본으로 표시하며 한국어는 `.ko.md`에서 읽을 수 있다. 기존 영문 주소도 같은 내용을 가리킨다.

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.ko.md) · [wom 문제](references/wom-problem/README.ko.md)

OpenAI Codex `gpt-6.3-astra` (`ultra`) 세션들이 편집, 초벌 번역, 다섯 언어 대조와 문서 경로 검사에 각각 참여했다. 별도 세션에서 편집안과 링크를 검토했다. 새 실증 결과나 사람의 번역 감수를 포함하지 않는다.

### [Metasociology 연구 프로그램](README.ko.md) · 2026-12-30

측정 규칙을 다른 언어로 옮길 때는 입력으로 허용하는 값과 응답을 판정하는 조건도 재현해야 한다. 이를 계산 결과와 함께 표현하는 방법이 다음 연구의 설계 과제다.

연구자가 읽는 순서를 정했다. OpenAI Codex `gpt-6.3-astra` (`ultra`)의 별도 세션들이 연구 간 질문 정리, 다섯 언어 편집과 판본 관리, 최종 문안의 독립 대조를 나누어 맡았다. 대조 범위는 예제와 설명의 대응, 언어 간 의미와 링크다. 이 편집으로 새로운 실증 결과를 검증하지 않았다.

<a name="ko-input-checks"></a>

### [같은 입력을 몇 번 셌는가](references/input-checks/README.ko.md) · 2026-12-30

연구자는 세 주제의 검토 의견을 반영하도록 했다. 가상 이력을 구별하는 표지와 실제 계산 입력을 구분해 중복을 바로잡았다. 건강 변화 응답의 중단을 고쳤고 SQLite가 범위 밖에서도 값을 내는 조건은 비교용으로 보존했다. 선행 연구에 대한 결론은 바꾸지 않았다.

OpenAI Codex `gpt-6.3-astra` (`ultra`)가 코드 작성, 직접 재계산, 다섯 언어 편집과 자체 검사를 맡았다. 같은 설정의 별도 담당자가 판본을 편성했다. 같은 설정의 검토자가 앞선 건강망 결합과 입력 경계 예시·번역을 확인했다. Anthropic Claude Code `claude-opus-5-6` (`high`)는 앞선 자료에서 계산 중복과 거절 조건 차이를 지적하고 Python 결합판을 대조했다. 앞선 검토에 참여했고 이번 구현자는 그 결과를 참고했다. 이 검토는 새 합본과 번역을 포함하지 않았다. 이번에는 원전을 새로 확인하지 않았으며 사람의 학술·번역 감수도 없었다.

<a name="ko-input-boundaries"></a>

### [응답 형식과 사람 수의 측정](references/health-networks/README.ko.md#input-boundaries) · 2026-12-30

연구자는 같은 입력을 여러 언어에서 비교하도록 했다. Python에서 건강 변화 답변이 배열이나 객체이면 계산이 중단될 수 있었고, 두 언어가 공백만 있는 이름을 다르게 셌다. 답변의 자료형을 먼저 확인하고 세 명단 규칙에 같은 문자 목록을 적용했다. 기존 573건의 결과는 유지됐다. 새 경계 192건은 응답 처리만 검증한다.

OpenAI Codex `gpt-6.3-astra` (`ultra`)가 처리 기준 제안, 구현, 다섯 언어 집필과 자체 검사를 맡았다. 같은 모델과 설정의 별도 검토자가 앞선 수정과 Python 결합판을 확인했다. Anthropic Claude Code `claude-opus-5-6` (`high`)의 두 차례 검토는 앞선 구현의 예외와 적용 누락을 다뤘다. 이번 예제와 번역은 자체 점검 범위이며 사람의 감수는 없었다. 먼저 작성한 답과 검토 의견을 참고했다. 이 예시로 논문의 추정 결과를 재현할 수는 없다.

### 저장소 이전 · 2026-12-28

연구자의 결정으로 저장소를 Metasociology로 옮겼다. OpenAI Codex `gpt-6.3-astra` (`ultra`)가 이전과 주소·인용 정보 갱신, 다섯 언어 문서 수정 및 자체 점검을 맡았다. 같은 설정의 보조 세션이 이전 전 링크를 조사했다. 연구 결과는 그대로다.

### 구현 범위와 연구 질문 · 2026-12-28

검증을 자동화해 확보한 시간을 같은 연구 질문을 여러 언어로 표현하는 데 쓰기로 했다. 각 연구의 핵심 규칙을 가능한 한 모든 대상 언어로 구현한다. 예를 들어 무응답을 표시하려면 어떤 언어에서 별도 자료형이 필요하고, 어떤 언어에서 기본값 때문에 무응답과 0이 섞이기 쉬운지 비교할 수 있다.

규칙별로 공통 입력과 반례를 정하고 언어별 구현, 실행, 증명, 검토 여부를 구분해 기록할 예정이다. 빠진 조합에는 이유를 남긴다. 여러 구현의 결과가 일치해도 원문 해석의 타당성은 별도로 검토해야 한다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (`high`)가 비교 방법을 제안하고 다섯 언어로 작성해 자체 점검했다. 새 비교는 실행 전이며 독립 검토와 사람의 번역 감수는 받지 않았다.

### 검증과 연구 생산성 · 2026-12-28

반복 가능한 검증 절차를 코드로 옮기는 목적 중 하나는 한정된 시간과 계산 자원으로 더 많은 연구 질문을 엄밀하게 검토하는 것이다. 이를 평가하기 위해 검토를 마친 질문 수와 함께 검증 범위와 오류 검출 능력을 기록하기로 했다.

[조언 관계 조사](examples/01-advice/README.ko.md)에서 ‘아무도 없음’이라고 답한 경우와 무응답을 모두 0으로 처리하는 오류는 코드로 검출할 수 있다. 지명 문항이 연구하려는 관계를 적절히 측정하는지는 질문 문구와 조사 맥락을 검토해야 한다.

제안한 비교 방법은 난이도가 비슷한 질문에 같은 판정 기준을 적용하는 것이다. 독립 검토와 수정에 든 시간을 포함한 총 소요 시간, 계산 자원 사용량, 검토를 마친 질문 수를 기록한다. 의도적으로 넣은 오류 중 검출하지 못한 비율도 비교한다. 같은 질문에 여러 번 답해도 한 건으로 센다.

AI 모델과 추론 수준을 역할별로 달리하면 생산성이 높아지는지는 아직 확인하지 않았다.

연구자가 평가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (`high`)가 비교 절차를 제안하고 다섯 언어로 작성해 자체 점검했다. 이 기록은 독립 검토와 사람의 번역 감수를 거치지 않았다.

### 문서와 색인 · 2026-12-28

[README](README.ko.md) · [INDEX](INDEX.ko.md) · [documents.tsv](documents.tsv)

연구자가 문서 개편 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (`high`)가 다섯 언어의 첫 화면과 주제별 목록을 편집하고, 자료 경로와 예제 출력을 대조했다. 이번 문서 변경은 자체 검사만 거쳤다. 독립 검토와 사람의 번역 감수는 받지 않았다. 기존 연구의 검토 범위는 아래 판본별 기록을 따른다. 기존 자동 검사에 색인 링크 대조를 추가했다.

<a name="ko-01"></a>

### 01 · 답하지 않은 사람을 어떻게 셀까?

**결정.** 응답자의 답과 다른 사람이 그 응답자를 지목한 기록을 따로 셉니다. C는 A·B·D 각각을 고르거나 고르지 않을 수 있어 가능한 답이 2 × 2 × 2 = 8가지입니다. 이 중 몇 가지가 더 그럴듯한지에 관한 가정은 두지 않습니다.

**확인.** [검사 코드](examples/01-advice/check.py)는 원래 표, C의 명시적 ‘없음’, A가 B를 두 번 지목한 경우, 자기 자신을 지목한 잘못된 경우를 대조합니다. 마지막 경우는 거부해야 합니다. 4개 언어에서 총 16건이 통과했습니다. 별도의 읽기 전용 검토에서 8가지 답과 추가 3가지 상황을 각 구현에 넣어 예상값과 비교했습니다. 이 추가 검사 44건은 일회성 검토입니다. 그 결과 A와 D의 최댓값 변화까지 설명에 넣었습니다.

**한계.** 가상의 닫힌 명단을 전제로 모든 회원이 한 줄 이상 등장합니다. 각자 명단 안의 다른 회원을 쓰거나, `NONE` 또는 `UNKNOWN` 하나만 씁니다. 형식이 섞이거나 명단 밖 이름이 있으면 거부합니다. 프로그램의 일치만으로 현실의 관계를 확인할 수 없습니다.

**역할.** 연구 방향과 공개 원칙은 프로젝트 제안자가 정했습니다. OpenAI Codex가 사례 제안·구현·번역·검사를 맡았습니다. 별도 Codex 세션이 계산과 설명을 재검토했습니다. 이번 작업에 Claude는 참여하지 않았고 외부 연구자 검토는 아직 없습니다.

OpenAI Codex · `gpt-6.3-astra` · 주 세션은 `high`에서 `ultra`로 바꿨다. 보조 세션 3개는 모두 `ultra`를 사용했다.

**남은 질문.** 한 사람만 고를 수 있게 바꾸면 지목되지 않은 관계를 어떻게 기록할까요? 먼저 같은 상황을 다룬 원문과 기존 통계 패키지의 규칙을 대조합니다.

<a name="ko-02"></a>

### 02 · 관계망으로 조정 시도를 알아낼 수 있을까?

[두 번째 사례에서는 짐멜의 제3자 논의와 매개중심성을 비교했습니다](examples/02-third-party/README.ko.md). 서로 아는 세 사람 중 한 명이 갈등을 조정하려 해도 매개중심성은 0일 수 있습니다. 같은 관계망에서 왜 서로 다른 보고가 가능한지 살펴보세요. [DOI · AI](examples/02-third-party/SOURCES.md#ko)

OpenAI Codex · `gpt-6.3-astra` · `ultra` · 주 세션과 보조 세션 5개.

<a name="ko-03"></a>

### 03 · [사회적 자본과 네트워크](references/social-capital/README.ko.md)

연구자가 범위를 정했고 OpenAI Codex가 서지 선정·원문 및 초록 대조·번역·구현·자체 검사를 맡았습니다. 같은 제목의 정정 공지 2건을 DOI와 연도로 구별했습니다. 모임과 친구 구성을 달리한 가상 사례 여섯 가지를 Python과 SQLite로, 관찰 기록이 같은 두 가지 설명을 Python과 JavaScript로 확인했습니다. 가상 사례의 계산이 일치했습니다. 외부 연구자와 Claude의 독립 검토는 남았습니다.

다음 확인 대상은 인맥 추천 실험에서 관계의 강도를 어떤 자료와 단위로 측정했는지입니다. 초록으로 확인한 범위를 본문까지 확대하겠습니다.

**03** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · 주 세션과 보조 세션 3개 · Python 3.12.10 · SQLite 3.49.1 · Node.js 24.14.0

<a name="ko-04"></a>

### 04 · [같은 관계를 다르게 읽는 네 가지 사례](references/social-capital/readings.md#ko)

두 장의 본문을 추가하고, 초록으로만 보던 두 종설의 본문을 확인했다. 종설에서 확인한 인용 두 건은 서지로 분리했다. 출판 전 판본의 지명 방향과 한 장 안의 조사 인원 차이는 판단을 보류했다. OpenAI Codex가 대조·구현·번역·자체 검사를 맡았고 독립 검토는 아직이다.

**04** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · 주 세션과 보조 세션 3개 · Python 3.12.10 / SQLite 3.49.1 · 32/32

<a name="ko-05"></a>

### 05 · [28편의 주장과 계산을 나란히 읽기](references/social-capital/README.ko.md)

연구자가 주제와 범위를 정했다. OpenAI Codex의 주 세션과 보조 세션 3개가 모두 `gpt-6.3-astra`(추론 수준 `ultra`)를 사용해 문헌 선정, 근거 대조, 사례 설계, 구현, 번역과 자체 검사를 분담했다. 28편의 문헌과 지명·정정에 관한 추가 사례를 Python과 JavaScript로 검산했다. 본문 확인 범위는 서지에 표시했다. 05 최초 공개 시점에는 Claude와 외부 연구자의 독립 검토가 완료되지 않았다.

05판 공개 후 Anthropic Claude Code가 원문과 구현을 대조했다. `claude-fable-5-2`는 `max`로 초기 검토를 맡았고 `medium`은 작업 중단과 진행 상황 정리에만 썼다. `claude-opus-5-6`는 `high`로 추가 대조와 반례 검사를 거쳐 최종 판정을 내렸다.

Fable 보조 에이전트 45개 중 일부가 원문 17편의 판독 기록을 남겼다. 핵심 28편 중 해설·코드를 원문이나 다른 판본과 대조한 19편의 최초 대조 담당은 Fable 7편, Opus 12편이다. Opus는 추가 사례 11건 가운데 3건도 대조했다. [05 · TSV](references/social-capital/studies/review-05.tsv) · [770b0fd](https://github.com/Metasociology/wom-research/commit/770b0fd)

<a name="ko-06"></a>

### 06 · [가정이 바뀌면 주장도 달라지는가](references/social-capital/studies/claims/README.ko.md)

28편마다 단위, 관계, 가정과 반례를 실행 규칙으로 연결했다. 구현, 번역과 자체 검사는 OpenAI Codex가 맡았고 Anthropic Claude Code가 독립적으로 검토했다.

OpenAI Codex · `gpt-6.3-astra` · `ultra` · 주 세션과 보조 세션 6개

Anthropic Claude Code · `claude-opus-5-6` · `high` · 보조 세션 없이 단독으로 진행

<a name="ko-07"></a>

### 07 · [28편의 논증 120개](references/social-capital/studies/arguments/README.ko.md)

28편에서 논증 120개를 선정했다. 84개에는 Python과 JavaScript 규칙을 새로 작성했고 33개에는 기존 규칙을 유지했다. 1개는 해설로만 다뤘고 2개는 판정을 보류했다. Anthropic Claude Code가 구현과 번역을 맡았다. OpenAI Codex는 첫 검토에서 원문을 확인할 수 있었던 범위에 따라 120개 항목을 분류했다. 두 번째 검토는 일부 쟁점을, 세 번째 검토는 공개판 `ea0727d`의 계산과 문서 일부를 확인했다. 사람의 학술 검토와 번역 감수는 기록되지 않았다.

Anthropic Claude Code · `claude-opus-5-6` · `high` · 보조 세션 없이 단독으로 진행

OpenAI Codex · `gpt-6.3-astra` · `ultra` · 07판 검토 세 차례에 각각 주 세션과 보조 세션 3개가 참여했다. 3차에는 2차의 보조 세션을 이어 썼다.

세 번째 검토 뒤 Opus가 수정하고 R08의 Rattle 구현을 추가했다. 공개판 `03535d7`에서 Codex 주 세션과 보조 세션 1개가 일부 계산과 문서, R08의 Rust 호환 코드를 점검했다. 이때 Rattle을 다시 컴파일하거나 원문 전체를 재검토하지 않았다.

**기여 기록 정정** · 2026-12-26 · `gpt-6.3-astra` · `ultra`

OpenAI Codex 주 세션과 보조 세션 2개가 공개 이력, 검토 보고서와 실행 설정을 대조했다. 주 세션이 다섯 언어의 기여 설명을 수정했다.

<a name="ko-08"></a>

### 08 · [사회적 관계와 건강](references/health-networks/README.ko.md)

OpenAI Codex · `gpt-6.3-astra` · `ultra`

연구자가 주제를 정했다. 주 세션이 문헌 선정과 근거 대조, 규칙 설계와 구현, 번역과 수정, 공개판 검사를 맡았다. 같은 설정의 보조 세션들이 인용 확인, 사례 설계, 언어별 구현과 대조를 분담했다. 마지막 단계에서는 보조 세션 셋이 각각 H20의 모형 비교, Rattle·Lean 검사와 공개 파일 점검, 다섯 언어의 연구별 해설을 맡았다.

Anthropic Claude Code · `claude-opus-5-6` · `high`

보조 세션 없이 세 차례 독립 검토했다. 1차 지적 14건과 2차 보완 사항 7건의 반영을 후속 검토에서 확인했다. 2차에 원문이나 해당 지면을 직접 본 범위는 34건 중 27건이다. H06·H11·H17·H19·H32·H33·H34의 본문 확인은 보류했다. H34는 부록만, H31은 일부 지면만 확인했다. 3차에는 H20의 방법과 결과, H02·H05·H15의 표를 다시 확인했다.

마지막 검토 뒤 Codex가 H20 저자 보고와 인쇄식으로 계산한 결과를 분리하고, 입력 사례 7개와 H29의 결측 처리 차이를 보완했다. 33개 규칙을 여덟 언어에서 각각 1,171건씩 검사했다. Rattle 실행 기록을 대조하고 Rust 호환 부분과 Lean 증명을 다시 실행했다. 수정본과 번역은 자체 검사만 마쳤다. 사람의 학술 검토와 번역 감수는 아직 없다.

<a name="ko-09"></a>

### 09 · [인용 분포와 관찰 기간](references/citation-opportunities/README.ko.md) · 2026-12-27

연구자가 시기와 문헌 접근 조건을 구분하자고 제안했다. OpenAI Codex(모델 gpt-6.3-astra, 추론 ultra) 연구 담당이 원전을 대조하고 가상 예시와 다섯 언어 해설을 작성·번역했다. 논문 쌍을 유형별로 나눠 식을 유도하고, 길이 1–5에 각 원소가 0–4인 순서 있는 정수 벡터 중 합이 양수인 3,900개로 계산을 확인했다. 같은 설정의 OpenAI Codex 통합 담당은 공개 범위 조율과 통합 검사를 맡았다.

Anthropic Claude Code 2.1.358(모델 claude-opus-5-6, 추론 high)의 같은 검토자가 두 차례 독립 검토했다. CN-04에서 계산과 원전 일부, 다섯 언어의 뜻을 대조했다. CN-04.1에서 기존 지적 6건의 해결을 확인하고 표와 식을 별도 계산으로 재현했으며 네 문헌의 관련 지면과 번역을 다시 확인했다. 두 번째 검토에서 해석과 근거 표시에 추가 수정을 요청했다.

공개용 CN-04.2에서는 연구 담당이 초고의 두 주석과 총수의 증가 속도를 보완하고 원전 보고와 해석을 분리했다. 이번 수정·번역과 공개 파일 구성은 Codex가 자체 검사했다. 공개 당시 이 최종 변경에 대한 별도 AI 검토와 사람의 학술·번역 감수는 없었다. 원자료 재추정은 이번에도 하지 않았다.

**CN-04.3**에서는 문헌 4의 인용 연도와 문헌 1의 피인용 논문 발행 연도를 구별했다. 2014년의 불완전한 관측, 보건 분야의 예외, 인문학 조정치의 공백과 그림 3의 두 곡선을 명시했다. 실수로 일반화한 예제에서 양수의 기준은 x > 0이다.

OpenAI Codex(gpt-6.3-astra, 추론 ultra) 연구 담당이 원전 대조와 다섯 언어 개정, 수치·링크 검사를 맡았다. 같은 설정의 별도 Codex 검토자가 관찰 기간, 그림 3, 양수 기준을 재검사했다. 앞선 두 판을 검토한 Anthropic Claude Code 2.1.358(claude-opus-5-6, 추론 high)도 보완 초안을 원전과 대조했다. 그 검토를 반영해 문헌 4에 공개 초고를 연결했다. 원자료 재추정과 사람의 학술·번역 감수는 하지 않았다.

<a name="ko-10"></a>

### 10 · [공저망과 서지결합망은 독자의 노출을 보여 주는가?](references/citation-networks/README.ko.md) · 2026-12-27

**N4.2** · 공저망의 지표별 최고점을 한 사람의 공로로 읽기 어렵다. 같은 참고문헌 수와 이웃 수에서도 서지결합망의 매개가 달라진다. 가상망과 보고된 요약값의 조건부 상한을 검산했다.

연구자가 연구 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 원전 대조, 반례 설계, 계산, 다섯 언어 작성과 자체검사를 맡았다. 같은 모델과 추론 수준의 별도 Codex 검토자가 N4.1의 계산을 독립 대조해 정수 상한을 좁혔다. Anthropic Claude Code `claude-opus-5-6` (high)는 앞선 원전 대조와 가상 계산을 다시 확인했다. N4.2의 전문과 실행 파일은 그 검토 뒤에 구성했다. 사람의 학술·번역 감수는 받지 않았다. N4.2의 별도 Codex 대조 범위는 다섯 언어 해설과 실행 예제, 근거 연결이다.

<a name="ko-11"></a>

### 11 · [유명 저자의 논문은 더 잘 채택되는가?](references/prestige-review/README.ko.md) · 2026-12-27

**PV01.2** · 채택된 논문의 구성, 투고 후 채택률과 평가 전 인지는 서로 다른 관측이다. 분모와 인지 사례의 배치를 바꿔 점수 차이의 해석을 검산했다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 문헌 대조·계산·반례·다섯 언어 작성과 자체검사를 맡았다. 같은 설정의 별도 Codex 검토자가 앞선 PV01.1의 표와 계산을 대조했고 Anthropic Claude Code `claude-opus-5-6` (high)가 앞선 원전·가상 사례를 검토했다. PV01.2는 검정 표기의 불일치, 제외군, 인용 누락의 방향과 인지 단위를 명시했다. 이번 별도 Codex 대조 범위는 다섯 언어와 근거·코드의 연결이다. 사람의 학술·번역 감수는 없었다.

<a name="ko-12"></a>

### 12 · [편집자 전용란이 비어 있으면 두 의견이 일치한 것인가?](references/editor-comments/README.ko.md) · 2026-12-27

**EC01.2** · 전용란 사용률의 분모와 공란 처리에 따른 내용 일치율을 구분하고, 원고 수의 경계를 가상 배치로 검산했다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 원전 대조·가상 배치·코드·다섯 언어와 자체검사를 맡았다. 같은 설정의 별도 Codex 검토자가 앞선 EC01.1의 집계와 경계를 확인했다. Anthropic Claude Code `claude-opus-5-6` (high)는 앞선 계산과 원전을 검토했다. EC01.2는 분류 단계와 표시값 차이를 본문에 반영했다. 이번 별도 Codex 대조 범위는 다섯 전문과 근거·코드다. 사람의 학술·번역 감수는 받지 않았다.

<a name="ko-13"></a>

### 13 · [심사자의 저작을 인용해 달라는 요청은 더 자주 반영되는가?](references/citation-requests/README.ko.md) · 2026-12-27

**RC01.3** · 인용 요청의 반영률 차이가 분모와 분류 변경에 따라 언제 반전되는지 확인했다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 원전 대조, 가상 정정, 계산, 다섯 언어와 자체검사를 맡았다. 같은 설정의 별도 Codex 검토자가 CR01.1과 RC01.1을 검산했다. Anthropic Claude Code `claude-opus-5-6` (high)는 앞선 원전과 계산을 검토했다. RC01.3는 요청 단위와 원고 단위, 변경 한도와 누락의 방향을 함께 명시한다. 이번 별도 Codex 대조 범위는 다섯 언어, 근거 연결과 코드다. 사람의 학술·번역 감수는 없었다.

<a name="ko-14"></a>

### 14 · [저자 이름이 알파벳순인 논문은 같은 분야에서도 팀이 작을까?](references/author-order/README.ko.md) · 2026-12-27

**FC01.3** · 네 분야를 합친 잔차 상관의 범위와 특정 분야 안에서 부호가 달라지는 예를 확인했다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 원전 대조, 가상 표, 구현, 다섯 언어와 자체검사를 맡았다. 같은 설정의 별도 Codex가 FC01.1을 검산했다. Anthropic Claude Code `claude-opus-5-6` (high)는 앞선 분석을 검토했다. FC01.3는 팀 크기 해석과 우연 정렬 범위, 잔차 변동 조건을 함께 제시한다. 이번 별도 Codex 대조 범위는 다섯 언어, 근거 연결과 코드다. 사람의 학술·번역 감수는 없었다.

<a name="ko-15"></a>

### 15 · [서지계량 판정이 보류된 논문에서 두 심사자의 의견은 덜 일치할까?](references/review-agreement/README.ko.md) · 2026-12-27

**AM01.3** · 서지계량 판정 집단별 두 심사자의 일치도와 최종 심사 등급 결측의 영향을 구분했다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 원전 대조, 가상 예, 구현, 다섯 언어 작성과 자체검사를 맡았다. 같은 설정의 별도 Codex가 AM01.1과 AM01.A05.1을 대조했다. Anthropic Claude Code `claude-opus-5-6` (high)는 선행 분석을 검토했다. AM01.3는 두 비교 기준과 가상 결측 예를 구분한다. 이번 별도 Codex 검토 범위는 다섯 언어, 근거 연결과 코드다. 사람의 학술·번역 감수는 없었다.

<a name="ko-ci"></a>

### CI · 공개 예제 자동 검사

연구자가 공개 예제의 자동 검사를 요청했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 검사 범위 선정, 구현, 다섯 언어 작성과 로컬 자체검사를 맡았다. 학술적 타당성과 번역의 의미는 자동으로 판정하지 않는다.

표준 Ubuntu 24.04에서 [설정](.github/workflows/reproduce.yml)과 [검사기](ci/check.py)는 다섯 언어의 탐색과 내부 링크, 주장 색인과 스키마를 확인한다. 예제에는 Python, JavaScript, SQLite, Perl, NetworkX와 Rust 비교가 포함된다. 저장 기록 검사와 별도로 Lean 4.8.0으로 정리 26개, 계산 566개, 거절해야 할 변형 5개를 실행한다. [언어 간 비교](examples/cross-language/README.ko.md#replay)는 Ubuntu·Windows·macOS에서 R·Julia·C#·Java를 포함한 구현을 직접 실행하도록 설정했다. 과거 Rattle 실행은 이 검사에서 제외한다. 외부 링크는 형식만 확인한다. 성공 여부는 해당 커밋의 모든 단계 결과로 확인한다.

별도 검토자 OpenAI Codex `gpt-6.3-astra` (ultra)는 격리한 공개 파일 사본에서 문서 검사와 예제 진입점 30개를 재실행하고, 잘못된 입력의 거절과 실패 전파, 워크플로 설정을 확인했다. 이 로컬 검토에서 Linux 워크플로, actionlint와 Lean 증명기는 실행하지 않았다. Lean은 저장 기록만 대조했다. 사람 감수는 없었다.

[Python 3.12 · Linux x86-64](ci/requirements.txt) · `python3.12 -B ci/check.py documents` · `python3.12 -B ci/check.py studies` · `python3.12 -B ci/check.py core --ci` · `python3.12 -B references/health-networks/proofs/check.py --lean lean`

<a name="ko-18"></a>

### 18 · [최종 상위 논문을 얼마나 일찍 알아볼 수 있을까?](references/citation-ranks/README.ko.md)

**R1.0** · 초기 상위권의 정확도와 순위상관을 구분하고 2007년 두 지면을 각각 검사했다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 문헌 대조, 가상 예의 설계와 계산, 구현, 다섯 언어 집필과 자체검사를 맡았다. 별도 Codex가 같은 설정으로 선행 분석과 보완을 검산했다. Anthropic Claude Code `claude-opus-5-6` (high)의 검토는 최초 분석까지다. 이번에 통합한 설명과 실행 코드는 작성자가 검사했다. 사람의 학술·번역 감수는 없었다. 같은 설정의 별도 OpenAI Codex 검토자가 두 논문의 인쇄값과 출처, 가상 계산, 다섯 언어의 설명, 공개 파일을 결합한 로컬 CI의 문서 검사와 예제 34개 진입점을 대조했다. 검토 범위에서 원자료 재현과 원격 실행은 제외했다.

<a name="ko-17"></a>

### 17 · [인용 표시를 놓칠 때의 비용이 모형 선택을 바꿀까?](references/citation-votes/README.ko.md)

**V1.0** · 문장 분류의 손실과 투표 범위를 한 실행으로 연결했다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 문헌 대조, 가상 예의 설계와 계산, 구현, 다섯 언어 집필과 자체검사를 맡았다. 별도 Codex가 같은 설정으로 선행 분석과 보완을 검산했다. Anthropic Claude Code `claude-opus-5-6` (high)의 검토는 최초 분석까지다. 이번에 통합한 설명과 실행 코드는 작성자가 검사했다. 사람의 학술·번역 감수는 없었다. 같은 설정의 별도 OpenAI Codex 검토자가 두 논문의 인쇄값과 출처, 가상 계산, 다섯 언어의 설명, 공개 파일을 결합한 로컬 CI의 문서 검사와 예제 34개 진입점을 대조했다. 검토 범위에서 원자료 재현과 원격 실행은 제외했다.

<a name="ko-16"></a>

### 16 · [뒤늦게 확인한 인용은 예측 성능의 비교를 바꿀까?](references/citation-window/README.ko.md) · 2026-12-27

**CT01.3** · 3년 안에 발생한 인용을 뒤늦게 확인한 경우에 한해, 학습 다수 예측과 정정 후 최선의 상수 예측을 구분했다.

연구자가 방향을 정했다. OpenAI Codex `gpt-6.3-astra` (ultra)가 문헌 대조·식 유도·예시·코드·다섯 언어 집필과 자체검사를 맡았다. 같은 설정의 별도 Codex는 CT01.1과 시점 한정 CT01.2를 검토했다. Anthropic Claude Code `claude-opus-5-6` (high)는 앞선 분석을 검토했다. CT01.3에서 관찰창과 두 비교 기준을 한 예제로 연결했다. 이번 편집·번역과 두 구현은 작성자가 검사했다. 사람의 학술·번역 감수는 없었다.

<a name="ko-transfer"></a>

### 저장소 이전 · 2026-12-26

OpenAI Codex · `gpt-6.3-astra` · `ultra`

연구자의 결정에 따라 기존 연구 자료와 이력을 보존하고 언어 설계와 인용 연결망 연구를 각각 별도 저장소에 두었다. 주 세션이 이전, 인용 정보 및 다섯 언어의 안내와 링크 수정을 담당했다. 기존 연구의 계산과 검토 범위는 그대로다. 이전 작업은 자체 검사했다.

[← wom-research](README.ko.md)

<a name="ja"></a>

## 日本語

<a id="ja-part-vi"></a>

### [第6部　言語と人類の相互依存](INDEX.ja.md#theme-language-interdependence) · 2027-01-02

研究者は言葉の壁が人類にとって果たしてきた役割を問い、韓国語の原稿と三つの研究テーマの順序を決めた。研究テーマ18では、[研究テーマ13](INDEX.ja.md#topic-13)で一緒に仕事をする相手を5人選ぶ例に戻る。いずれのテーマも研究の問いを示している。

主担当が構成を提案し、韓国語と英語の原稿を作成したうえで、5言語の文章とリンクを確認した。二つの編集セッションがそれぞれ日本語版とスペイン語・ブラジルポルトガル語版の草稿を作成し、別のセッションで各訳を韓国語の原稿と照合した。四つのセッションはいずれも OpenAI Codex Desktop `gpt-6.3-astra`（`ultra`） を使用した。「[文化進化](https://www.ai-gakkai.or.jp/resource/my-bookmark/my-bookmark_vol31-no6/)」に当たる語の用例を各言語の刊行物で確認した。同一著作の5言語版の照合と母語話者による校閲は行っていない。

<a id="ja-part-order"></a>

### [第4部](INDEX.ja.md#theme-entrepreneurship)と[第5部](INDEX.ja.md#theme-opportunities-rewards)の用語と編集 · 2027-01-02

研究テーマ14の「地位達成」は、ある人が社会的地位を得る過程を指す。昇進はその一例である。ネットワークとの関係でこの語を用いた例は、[関東社会学会第54回大会のテーマセッションの趣旨](https://www.kantohsociologicalsociety.jp/congress/54/points_theme-session.html)にも見られる。

研究者が二つの部の問いを提起し、順序を決めた。OpenAI Codex Desktop `gpt-6.3-astra`（`ultra`）が二つの構成案を比較・提案し、5言語の文面を執筆・翻訳してリンクとともに点検した。別の二つのCodexセッションでも同じモデルと推論設定を用い、一方で日本語の草稿を、もう一方でスペイン語とブラジルポルトガル語の草稿を韓国語と照合した。点検の対象は文書に限った。各言語の学術的な用例は確認したが、同一論文の翻訳との照合や母語話者による校閲は行っていない。同じ編集担当のCodexが、第1部の出発点を示す文章と各部をつなぐ説明を5言語で推敲し、リンクを確認した。日本語の草稿には、同じ設定の別のCodexも参加した。

<a id="ja-meaning"></a>

### [誰が残り、誰の行動が記録されるのか](README.ja.md) · 2027-01-01

組織紹介とwom問題では、同じ人の行動が変わる場合と、共同体に残る人の顔ぶれが変わる場合を区別した。ゲーム理論の例では、本人が過ちを認めたことを処罰の根拠とするかどうかを決める人も参加者とみなす。謝罪から反省の有無を判断できるのか、観測された変化の原因を何で確かめるのかも問う。

研究者が指定した比較条件をもとに、OpenAI Codex Desktop `gpt-6.3-astra`（`ultra`）が5言語の文面を編集し、自己点検した。同じ設定の別の担当が、変更した説明と翻訳を確認した。今回の検討は文書に限った。

<a id="ja-research-design"></a>

### 先行研究と9言語の比較範囲 · 2027-01-01

研究者は、社会科学のために開発された言語やツールをまず調べ、同じ研究をできるだけ多くの言語で実装し、wom の設計に生かす方針を立てた。[157の規則](examples/cross-language/README.ja.md#design)の比較結果は、このプロジェクトですでに使っていた9言語に限られる。

[DeclareDesign](https://declaredesign.org/r/declaredesign/) で研究計画をコードに記述する方法は文献で調べた。R で各規則を実装したが、このパッケージを使った実装は比較に含めていない。社会シミュレーションで使われる [MIMOSE](https://www.jasss.org/4/3/1.html)、[ML3](https://zenodo.org/records/5414747)、[SDML](https://cfpm.org/sdml/) でも照合していない。これらのツールでどの規則を表現できるかは、今回の比較からは判断できない。

研究者は当初から AI による利用を想定していることを明記するよう求めた。第一の柱では、AI が研究を再現する際に、誰が仮定を加えたのかを確かめる必要がある事例を集める。

研究者は、二つの柱がどうつながるか、検証にかかる時間をなぜ短縮したいのかを説明した。Anthropic Claude Code `claude-fable-5-2`（`medium`、研究者の申告による）が以前の公開版で説明が足りない箇所を指摘した。OpenAI Codex Desktop `gpt-6.3-astra`（`ultra`）が研究記録と事例を照合し、5言語の原稿を作成して自ら点検した。今回の原稿は独立した査読や母語話者による校閲を受けていない。

<a id="ja-cross-language"></a>

### [実行と検証の範囲](examples/cross-language/README.ja.md#replay) · 2027-01-02

研究者の要望は比較対象を広げることである。従来の件数は当該版の範囲を示す。各組で実装を選べるよう登録を分離し、実行、拒否の判定、リンク、検査経路を整備した。四つの役割はいずれも OpenAI Codex Desktop `gpt-6.3-astra`（`ultra`）を用いる。顧問は設計上の問題の指摘と範囲の調整、執筆担当は実装と自己点検、別の検討担当は独立した照合、統括担当は統合と公開時の検証を担う。各環境の検査要件と実行結果は区別する。

<a id="ja-nine-languages"></a>

### [9つのプログラミング言語で比べる157の規則](examples/cross-language/README.ja.md) · 2027-01-01

研究者は、できるだけ多くの言語で実装し、再現時に判明した不具合を修正するよう求めた。今回の実装を依頼する際、OpenAI Codex が従来の比較で使っていた9言語を対象に選んだ。Anthropic Claude Code `claude-opus-5-6`（`high`）が規則と独立した基準計算を実装し、両版を自己検査した。OpenAI Codex `gpt-6.3-astra`（`ultra`）の独立検証で、パス係数の計算における精度低下と中間値の丸めの誤りが判明し、第2版で修正した。同じモデルと設定の別の Codex セッションが、24〜26組の参照先と場所の区分の出力順を修正し、5言語の案内を作成して点検した。

全26組の事例を再生成し、9言語の実装をローカルで再実行した。検証用の5,653行に含まれる規則と入力の組み合わせ5,624通りをすべて含め、重複は一度だけ数えた。検査対象は架空の事例と公表済みの集計値である。研究の実証的な主張は検証しておらず、翻訳は人の校閲を受けていない。

<a id="ja-dec31-edit"></a>

### [研究の柱のつながり](README.ja.md) · 2026-12-31

研究者にとって *Modernity* は自分が生きるこの時代を指す。その時代に社会学が観測できる範囲を広げたいという思いを[「wom問題」](references/wom-problem/README.ja.md#name-and-scope)に記した。[組織紹介](https://github.com/Metasociology/.github/blob/main/profile/README.ja.md)では、処罰の記録を調べた研究が人の行動を変え、次の記録を変えていく過程をたどる。第1部で実行できる例と第2部・第3部で扱う問いを区別した。

今後も柱が増えることを見込み、研究者の意向に沿って各柱の順序を示した。Anthropic Claude Code `claude-opus-5-6` が改訂前の文面を検討した（セッションが報告した推論設定値は `8`、画面上の設定名は未確認）。OpenAI Codex `gpt-6.3-astra`（`ultra`）が5言語の文面を整え、リンクを確認した。同じ設定の別セッションで主要な記述と柱どうしのつながりを照合した。

### [三つの部と九つの研究テーマ](INDEX.ja.md#theme-actors-objects) · 2026-12-31

研究者が定めた三部構成に沿って、第2部では人々の選択と共同体の変化を扱い、第3部ではモデルで何を一つの行為者とみなすかを問い直す。第3部で理論を扱う順序は、助言を担当した OpenAI Codex のセッションが提案し、研究者が採用した。

OpenAI Codex `gpt-6.3-astra`（`ultra`）が5言語版を編集し、リンクを確認した。同じモデルと設定の別のCodexセッションが表現とリンク先を照合した。翻訳は人による校閲を受けていない。

### [つながり · シミュレーション](INDEX.ja.md#theme-connections) · 2026-12-31

研究責任者の方針に沿って、最初の三つの研究テーマを「つながり」にまとめた。「シミュレーション」は、四つ目の研究テーマ「ゲーム理論と社会的相互作用」から始まる。一覧では、例題を別の節にまとめた。

OpenAI Codex `gpt-6.3-astra`（`ultra`）が5言語版を編集し、リンクを確認した。同じモデルと設定を使った別のCodexセッションが表現とリンク先を照合した。人による翻訳の確認は受けていない。

### [研究の柱と個別のテーマ](README.ja.md) · 2026-12-31

研究責任者の方針に沿って、当時のMetasociologyの研究を四つの柱に分け、各柱の中に研究テーマを位置づけた。 [三つ目の研究テーマ](INDEX.ja.md#topic-3)は引用と研究評価を扱う。最終的に多く引用される論文をどれほど早く見分けられるかは、その中の一つの問いである。

OpenAI Codex `gpt-6.3-astra`（`ultra`）が5言語の文面を整え、リンクを確認した。同じモデルと設定を使った別のCodexセッションで表現とリンクを点検した。翻訳はまだ人による校閲を受けていない。

<a name="ja-game-theory"></a>

### [ゲーム理論と社会的相互作用](references/game-theory/README.ja.md) · 2026-12-31

[wom問題](references/wom-problem/README.ja.md)で取り上げた処罰の例を出発点に、個々人の選択が共同体の至るところで繰り返されると、どのような変化が起こるのかを考える。この四つ目のテーマの研究を終えてから、プログラミング言語[wom](https://github.com/Metasociology/wom/blob/main/README.ja.md)の本格的な開発に入る。

研究責任者がテーマを提案し、韓国語の文案を承認した。OpenAI Codex `gpt-6.3-astra`（`ultra`）が韓国語の原稿をまとめ、他の4言語に翻訳し、リンクを確認した。同じモデルと設定を使った別のCodexセッションで5言語の文面を照合した。翻訳はまだ人による校閲を受けていない。

### 導入文の改訂 · 2026-12-30

同じデータで仮定を変えたときに結論が変わるかを、どう確かめるのかを説明した。結びには、観測を通じて自ら変えていく社会をどこまで正確に理解できるのかという問いを戻した。

研究責任者の依頼で、OpenAI Codex `gpt-6.3-astra`（`ultra`）が5言語版を編集・翻訳し、点検した。Anthropic Claude Code `claude-opus-5-6`（設定は `high`）が改訂箇所の文体と意味を別途確認した。今回の確認は文章に限り、研究結果に変更はない。

### 四つの研究をつなぐ問い · 2026-12-30

四つの研究の入口に、それぞれの研究が受け持つ問いを置いた。英語を標準とし、韓国語版は `.ko.md` に移した。従来の `.en.md` でも同じ英語版を読める。

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.ja.md) · [wom問題](references/wom-problem/README.ja.md)

OpenAI Codex `gpt-6.3-astra` (`ultra`)が、編集、翻訳、五言語の照合、リンク検査を分担した。別のセッションで文面とリンクを確認した。新たな実証結果の報告や人による翻訳の監修は含まない。

### [Metasociology 研究プログラム](README.ja.md) · 2026-12-30

測定規則を別の言語で再現するには、入力として許容する値と回答の判定条件も明示する必要がある。これらの条件を計算結果とともにどう表すかが次の設計課題である。

研究者が読む順序を定めた。OpenAI Codex `gpt-6.3-astra`（`ultra`）の別々のセッションが、問いの関係の整理、5言語の編集と版管理、最終稿の独立した照合を分担した。照合の対象は事例と記述の対応、各言語の意味、リンクであり、新たな実証結果の検証は含まない。

<a name="ja-input-checks"></a>

### [同じ入力を何回数えたか](references/input-checks/README.ja.md) · 2026-12-30

研究者の要請により三つの主題の検討結果を反映した。仮想履歴の識別子と計算入力を区別して重複を訂正した。健康変化への回答で生じる例外を修正し、範囲外でも値を返す条件を示すために SQLite のクエリを残した。先行研究についての結論に変更はない。

OpenAI Codex `gpt-6.3-astra` (`ultra`) が実装・再計算・5言語の編集と自己点検を担当した。同設定の別担当が版を取りまとめ、同設定の検討者が先の健康研究の統合版、境界例と翻訳を確認した。Anthropic Claude Code `claude-opus-5-6` (`high`) は先の資料で入力の重複と棄却条件の違いを指摘し、Python 統合版を照合した。以前の検討にも参加しており、実装担当はその結果を参照した。この検討には今回の統合版と翻訳を含まない。原論文の再読および人による学術・翻訳の確認は行っていない。

<a name="ja-input-boundaries"></a>

### [回答形式と人数の測定](references/health-networks/README.ja.md#input-boundaries) · 2026-12-30

研究者の提案で同じ入力を言語間で比較した。健康状態の変化に配列やオブジェクトを入力すると、Pythonで計算が中断する場合があった。空白の氏名の扱いにも言語差があった。値の参照前に型を調べ、名簿に関する3規則で同じ文字一覧を使うようにした。既存573件の結果は変わらず、追加192件の検証範囲は回答処理に限られる。

OpenAI Codex `gpt-6.3-astra`（`ultra`）が処理基準の提案、実装、5言語での執筆と自己点検を担当した。同じモデルと設定の別の検討者が先行修正とPython統合版を確認した。Anthropic Claude Code `claude-opus-5-6`（`high`）による2回の検討は先行実装の例外と適用漏れを扱った。今回の例と翻訳は執筆者が点検した。人による監修は受けていない。 既存の回答と検討意見を参照した。この例から論文の推定結果を再現することはできない。

### リポジトリの移管 · 2026-12-28

研究者の決定により、リポジトリを Metasociology に移管した。OpenAI Codex `gpt-6.3-astra`（`ultra`）が移管、リンクと引用情報の更新、5言語版の編集、自己点検を担当した。同じ設定の補助セッションが移管前のリンクを調べた。研究結果に変更はない。

### 実装範囲と研究課題 · 2026-12-28

検証の自動化で得た時間を、同じ研究課題を複数の言語で表現するために使うことにした。各研究の中核となる規則を、可能な限りすべての対象言語で実装する。例えば、無回答を表すために独自の型が必要になるのはどのような場合か、既定値によって無回答とゼロを混同しやすいのはどのような場合かを比較できる。

規則ごとに共通の入力と反例を定め、言語別に実装・実行・証明・検証の状況を分けて記録する予定である。未対応の組み合わせには理由を記す。実装間で結果が一致しても、原著の解釈の妥当性は別途検討する必要がある。

研究者が方針を定めた。OpenAI Codex `gpt-6.3-astra`（`high`） が比較方法を提案し、5言語版を作成して自己点検した。新たな比較は未実施であり、本項は独立した検証と人による翻訳の校閲を受けていない。

### 検証と研究の生産性 · 2026-12-28

反復可能な検証手順をコードで記述する目的の一つは、限られた時間と計算資源で、より多くの研究課題を厳密に検討することにある。そこで、研究の生産性を評価する際には、検証範囲と誤りの検出能力も記録することにした。

[助言関係の調査](examples/01-advice/README.ja.md)では、「該当者なし」という回答と無回答をともにゼロとして処理する誤りを、期待値を定めたテストで検出できる。指名を求める設問が意図した関係を測定できているかを判断するには、設問の文言と調査の文脈を検討する必要がある。

比較案では、難易度の近い研究課題に同じ判定基準を適用する。独立した検証と修正を含む総所要時間、計算資源の使用量、検討を終えた課題数を記録する。意図的に混入させた誤りの見落とし率も比較する。同じ課題を繰り返し実行しても1件と数える。

役割に応じてAIモデルや推論レベルを変えると生産性が向上するかどうかは未検証である。

研究者が評価の目的を定めた。OpenAI Codex `gpt-6.3-astra`（`high`） が比較手順を提案し、5言語版を作成して自己点検した。本項は独立した検証と人による翻訳の校閲を受けていない。

### 文書と索引 · 2026-12-28

[README](README.ja.md) · [INDEX](INDEX.ja.md) · [documents.tsv](documents.tsv)

研究者が編集方針を定めた。OpenAI Codex `gpt-6.3-astra`（`high`）が5言語のトップページと主題別索引を編集し、参照先と実行例の出力を照合した。今回の文書改訂は自己点検のみで、独立した検証と人による翻訳の校閲は受けていない。各研究の検証範囲は以下の版別記録に示す。 既存の自動検証に索引のリンク確認を追加した。

<a name="ja-01"></a>

### 01 · 無回答をどう扱うか

**判断。** 本人の回答と、ほかの人がその人を挙げた回数を分けます。CさんはA・B・Dさんをそれぞれ選ぶか選ばないかの計8通りです。どの答えが出やすいかは仮定しません。

**確認。** [比較プログラム](examples/01-advice/check.py) では元の表、Cさんが「誰もいない」と回答、AさんからBさんへの重複、本人を挙げた無効な回答の拒否を確認しました。4言語で計16件が通りました。別の読み取り専用の検証では8通りと追加3例を各実装で照合しました。この44件は今回限りの検証です。AさんとDさんの上限の変化も説明に加えました。

**限界。** 架空の全会員に少なくとも1行が必要です。ほかの会員の名前を挙げるか、`NONE` または `UNKNOWN` を単独で記録します。名前と記号の混在や名簿外の名前は受け付けません。結果の一致だけでは実際の関係を確かめられません。

**分担。** 発案者が研究と公開の方針を決め、OpenAI Codex が事例の提案、実装、翻訳、検査を担当しました。別の Codex セッションで論理と計算を点検しました。Claude の参加はなく、外部研究者の査読はまだです。

OpenAI Codex · `gpt-6.3-astra` · 主セッションでは `high` から `ultra` に切り替えた。補助セッションは3件とも `ultra` を使用した。

**未解決の問い。** 1人しか選べないとき、挙がらなかった関係をどう記録するか。まず原典と既存の統計パッケージを比較します。

<a name="ja-02"></a>

### 02 · 仲介の試みを関係から読み取れるか

[第2の事例ではジンメルの第三者論と媒介中心性を比較しました](examples/02-third-party/README.ja.md)。媒介中心性が0でも、仲介を試みたという報告はあり得ます。同じネットワークでも報告が異なる理由を考えます。 [DOI · AI](examples/02-third-party/SOURCES.md#ja)

OpenAI Codex · `gpt-6.3-astra` · `ultra` · 主セッションと補助セッション5件。

<a name="ja-03"></a>

### 03 · [社会関係資本とネットワーク](references/social-capital/README.ja.md)

研究者が範囲を決め、OpenAI Codex が文献の選定、本文の該当箇所と要旨の照合、翻訳、実装、自己点検を担当しました。同じ表題の訂正記事2件は DOI と発行年で区別しました。仮想の集団の6例で Python と SQLite の値が、観察記録が同じ二つの説明で Python と JavaScript の値がそれぞれ一致しました。Claude と外部研究者による独立した検討はまだです。

次は、つながりの推薦実験で関係の強さを測ったデータと単位を本文で確認します。今の段階で確認したのは要旨です。

**03** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · 主セッションと補助セッション3件 · Python 3.12.10 · SQLite 3.49.1 · Node.js 24.14.0

<a name="ja-04"></a>

### 04 · [関係の読み方を問う四つの事例](references/social-capital/readings.md#ja)

本の2章を追加し、以前は要旨だけだった総説2本の本文を確認した。総説から特定した引用2件は書誌情報として記録した。刊行前の版での指名の向きと、章内の調査人数の差は未解決である。OpenAI Codex が照合・実装・翻訳・自己点検を担当した。独立した検討はまだである。

**04** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · 主セッションと補助セッション3件 · Python 3.12.10 / SQLite 3.49.1 · 32/32

<a name="ja-05"></a>

### 05 · [28編の研究と計算を照らし合わせる](references/social-capital/README.ja.md)

研究者が研究課題と対象範囲を定めた。OpenAI Codex の主セッションと3つの補助セッションは、いずれも `gpt-6.3-astra`（推論レベル `ultra`）を使用し、文献の選定、各主張と出典の照合、事例の設計、実装、翻訳および自己検証を分担した。 28編の文献と、指名や訂正に関する追加事例について、Python と JavaScript で計算結果を照合した。本文の確認範囲は文献目録に記載した。 05の初回公開時点では、Claude および外部の研究者による独立した検証は完了していなかった。

05版の初回公開後、Anthropic Claude Code が原文と実装を照合した。`claude-fable-5-2` は `max` で初期検証を担当し、`medium` は作業の中断と進捗の記録にのみ用いた。`claude-opus-5-6` は `high` で追加の照合と反例の検討を行い、最終判断を報告書にまとめた。

Fable で起動した45の補助エージェントのうち、結果を返したのは一部で、17件の文献について読解記録が残った。主要28文献のうち、解説・コードを原文または別の版と照合した19文献について、最初の照合を Fable が7件、Opus が12件担当した。追加11事例のうち3件も Opus が照合した。 [05 · TSV](references/social-capital/studies/review-05.tsv) · [770b0fd](https://github.com/Metasociology/wom-research/commit/770b0fd)

<a name="ja-06"></a>

### 06 · [仮定が変われば主張も変わるか](references/social-capital/studies/claims/README.ja.md)

28編の単位、関係、仮定、反例を実行できる規則に結びつけた。実装、翻訳、自己検証はOpenAI Codexが担当し、Anthropic Claude Codeが独立に検証した。

OpenAI Codex · `gpt-6.3-astra` · `ultra` · 主セッションと補助セッション6件

Anthropic Claude Code · `claude-opus-5-6` · `high` · 補助エージェントを使わず単独で担当

<a name="ja-07"></a>

### 07 · [28編の120の議論](references/social-capital/studies/arguments/README.ja.md)

28件の文献から120件の論証を選んだ。84件についてはPythonとJavaScriptで規則を新たに記述し、33件には既存の規則を用いた。1件は解説のみにとどめ、2件は判断を保留した。実装と翻訳はAnthropic Claude Codeが担当した。OpenAI Codexは初回の検討で、各項目について確認できた資料に基づき全120件を分類した。第2回は主要な論点に絞り、第3回は公開版 `ea0727d` の計算と記述の一部を再確認した。研究内容と翻訳について、人による査読・監修の記録はない。

Anthropic Claude Code · `claude-opus-5-6` · `high` · 補助エージェントを使わず単独で担当

OpenAI Codex · `gpt-6.3-astra` · `ultra` · 07版の検証は各回とも主セッションと補助セッション3件が担当した。第3回は第2回の補助セッションを引き継いだ。

第3回の検証後、Opus が修正を加え、R08 を Rattle で実装した。公開版 `03535d7` について、Codex の主セッションと補助セッション1件が計算と文書の一部、R08 の Rust 互換コードを確認した。Rattle の再コンパイルと全原文の再照合は行っていない。

**担当記録の訂正** · 2026-12-26 · `gpt-6.3-astra` · `ultra`

OpenAI Codex の主セッションと補助セッション2件が変更履歴、検証報告書、実行設定を照合し、主セッションが5言語の担当記録を訂正した。

<a name="ja-08"></a>

### 08 · [社会関係と健康](references/health-networks/README.ja.md)

OpenAI Codex · `gpt-6.3-astra` · `ultra`

研究者が主題を選定した。主セッションは文献の選定と根拠の照合、規則の設計と実装、翻訳、修正、公開版の検証を担当した。同じ設定の補助セッションが引用の照合、事例の設計、各言語での実装と比較を分担した。最終段階では三つの補助セッションがそれぞれ、H20のモデル間比較、RattleとLeanの検証および公開ファイルの点検、5言語の研究別解説を担当した。

Anthropic Claude Code · `claude-opus-5-6` · `high`

補助セッションを使わず、独立した立場から3回検証した。第1回の指摘14件と第2回の指摘7件への対応を、その後の検証で確認した。第2回に検証者が本文または該当箇所を直接確認したのは34件中27件である。H06・H11・H17・H19・H32・H33・H34の本文は未確認で、H34は付録のみ、H31は一部のページのみを確認した。第3回にはH20の方法と結果、H02・H05・H15の表を再確認した。

最終検証後、CodexはH20で著者が報告した検定結果と掲載式による計算を区別し、入力例を7件追加して、H29での欠測の扱いの違いを明記した。33の規則について8言語で各1,171件を検証した。Rattleの実行記録を照合し、Rust互換部分とLeanの証明を再実行した。修正と翻訳は内部で確認した。人による学術的な査読と翻訳監修はまだ行われていない。

<a name="ja-09"></a>

### 09 · [被引用数の分布と観察期間](references/citation-opportunities/README.ja.md) · 2026-12-27

研究者が時期と文献へのアクセス条件を区別することを提案した。研究担当の OpenAI Codex（モデル gpt-6.3-astra、推論レベル ultra）が原典を照合し、仮想例の作成と5言語の執筆・翻訳を担当した。論文の対を種類別に分けて式を導き、長さ1–5、各要素が0–4で総和が正となる整数ベクトルについて、順序の異なるものを区別して全3,900通りの計算を確認した。同じ設定の OpenAI Codex の統合担当が公開範囲の調整と全体の検査を担当した。

Anthropic Claude Code 2.1.358（モデル claude-opus-5-6、推論レベル high）による独立した検討は、2回とも同じAIが担当した。初回の CN-04 では計算、原典の一部、5言語の意味の一致を確認した。2回目の CN-04.1 では当初の指摘6件の解消を確認し、別の計算で表と式を再現した。さらに4文献の該当箇所と翻訳を再確認し、解釈と出典の示し方について修正を求めた。

公開用の CN-04.2 では研究担当が草稿の二つの注と総数の伸び率の説明を補い、原典の報告と私たちの解釈を分けた。今回の修正・翻訳と公開ファイルの構成は Codex が自己点検した。公開時点では、この最終変更に対する追加の独立したAI検証も、人による学術的な検討や翻訳の監修も行われていなかった。原データからの再推定は今回も行っていない。

**CN-04.3** では、文献4の引用する側の発表年と、文献1の引用される側の発表年を区別した。2014年のデータが年の途中までであること、保健分野の例外、人文学の調整値の欠落、図3の二つの曲線について明記した。非負の実数に拡張した場合、正の値の条件は x > 0 である。

研究担当の OpenAI Codex（gpt-6.3-astra、推論レベル ultra）が原典の照合、5言語の改訂、数値とリンクの確認を行った。同じ設定の別の Codex 検討者が観察期間、図3、正の値の条件を再確認した。先の二つの草稿を検討した Anthropic Claude Code 2.1.358（claude-opus-5-6、推論レベル high）も改訂草稿を原典と照合した。その指摘を受けて文献4に公開草稿へのリンクを付けた。原データからの再推定や人による学術的な検討・翻訳の監修は行っていない。

<a name="ja-10"></a>

### 10 · [共著関係と書誌結合から読者が論文に接したか分かるか](references/citation-networks/README.ja.md) · 2026-12-27

**N4.2** · 共著者の各指標の最大値から個人の功績は決められない。参考文献数と隣接論文数が同じでも書誌結合の媒介中心性は変わる。仮想ネットワークと報告値に基づく条件付き上限を検算した。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra`（ultra）が原典の照合、反例の設計、計算の実装、5言語の執筆と自己検査を担当した。別の対話で同じモデルと推論設定のCodexがN4.1を独立に検算し、整数の上限を絞り込んだ。Anthropic Claude Code `claude-opus-5-6`（high）は先行版の原典照合と仮想例の計算を検証した。その後にN4.2の全文と実行ファイルを構成した。人による学術面・翻訳の監修は未実施である。 N4.2の別のCodexによる照合範囲は5言語の解説、計算例、根拠へのリンクである。

<a name="ja-11"></a>

### 11 · [著名な著者の論文は採択されやすいか](references/prestige-review/README.ja.md) · 2026-12-27

**PV01.2** · 採択論文の構成、投稿後の採択率、採点前の認知は異なる観測である。分母と認知の配置を変えて評点差の解釈を検証した。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra`（ultra）が原典照合、計算、反例の設計、5言語の執筆と自己検査を担当した。同じ設定の別のCodexが先行版PV01.1の表と計算を照合し、Anthropic Claude Code `claude-opus-5-6`（high）が先行版の原典分析と仮想例を検証した。PV01.2で検定の記載の食い違い、除外群、引用漏れによる偏りの方向、認知の単位を明記した。今回の別のCodexによる照合範囲は5言語の解説と根拠・コードへの対応である。人による学術面・翻訳の監修は未実施である。

<a name="ja-12"></a>

### 12 · [編集者専用欄が空白なら意見は一致したといえるか](references/editor-comments/README.ja.md) · 2026-12-27

**EC01.2** · 専用欄の使用率の分母と内容の一致率における空欄の扱いを区別し、原稿数の境界を仮想配置で検算した。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra`（ultra）が原典照合、仮想配置の作成、実装、5言語の執筆と自己検査を担当した。同じ設定の別のCodexがEC01.1の集計と境界を検証した。Anthropic Claude Code `claude-opus-5-6`（high）は先行版の計算と原典分析を検証した。EC01.2で分類手順と表示値の違いを本文に反映した。今回の別のCodexによる照合範囲は5言語の解説、根拠、コードである。人による学術面・翻訳の監修は未実施である。

<a name="ja-13"></a>

### 13 · [査読者自身の著作を引用してほしいという要請は反映されやすいか](references/citation-requests/README.ja.md) · 2026-12-27

**RC01.3** · 分母や分類が変わると引用要請の反映率の差が逆転する条件を検証した。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra`（ultra）が原典照合、仮想訂正、実装、5言語の執筆と自己検査を担当した。同じ設定の別のCodexがCR01.1とRC01.1を検算した。Anthropic Claude Code `claude-opus-5-6`（high）は先行版の原典分析と計算を検証した。RC01.3で要請と原稿の単位、変更の上限と見落としの方向を併記した。今回の別のCodexによる照合範囲は5言語の解説、根拠への対応とコードである。人による学術面・翻訳の監修は未実施である。

<a name="ja-14"></a>

### 14 · [同じ分野でも著者名がアルファベット順の論文はチームが小さいか](references/author-order/README.ja.md) · 2026-12-27

**FC01.3** · 4分野をまとめた残差相関の範囲と、特定分野内で符号が変わる例を検証した。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra`（ultra）が原典照合、仮想表の作成、実装、5言語の執筆と自己検査を担当した。同じ設定の別のCodexがFC01.1を検算した。Anthropic Claude Code `claude-opus-5-6`（high）は先行分析を検証した。FC01.3はチーム規模の解釈、偶然の整列の範囲、残差の変動条件を併記した。今回の別のCodexによる照合範囲は5言語、根拠との対応、コードである。人による学術面・翻訳の監修は未実施である。

<a name="ja-15"></a>

### 15 · [計量書誌評価で判定を保留した論文では、査読者間の一致度が低いのか](references/review-agreement/README.ja.md) · 2026-12-27

**AM01.3** · 計量書誌評価の判定別の査読者間一致度と、最終査読評定の欠測の影響を区別した。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra`（ultra）が原典照合、仮想例、実装、5言語の執筆と自己検査を担当した。同じ設定の別のCodexがAM01.1とAM01.A05.1を照合した。Anthropic Claude Code `claude-opus-5-6`（high）は先行分析を検証した。AM01.3は2つの比較基準と欠測の仮想例を区別した。今回の別のCodexによる検証範囲は5言語、根拠との対応、コードである。人による学術面・翻訳の監修は未実施である。

<a name="ja-ci"></a>

### CI · 公開例の自動検査

研究者が公開例の自動検査を依頼した。OpenAI Codex `gpt-6.3-astra`（ultra）が範囲の選定、実装、5言語での執筆とローカルの自己検査を担当した。学術的妥当性と翻訳の意味は自動判定しない。

標準の Ubuntu 24.04 で[設定](.github/workflows/reproduce.yml)と[検査プログラム](ci/check.py)が5言語の案内、内部リンク、主張の索引とスキーマを確認する。例には Python、JavaScript、SQLite、Perl、NetworkX、Rust による比較を含む。保存記録の検査とは別に Lean 4.8.0 で定理26件、計算566件、拒否されるべき変形5件を実行する。[言語間の比較](examples/cross-language/README.ja.md#replay)では、Ubuntu、Windows、macOS で R、Julia、C#、Java を含む実装を実行する設定とした。過去の Rattle の実行は対象外である。外部リンクは形式のみ確認する。成否は対象コミットの全ステップで確認する。

別の検査担当 OpenAI Codex `gpt-6.3-astra`（ultra）は公開ファイルの隔離した複製で文書検査と例の実行項目30件を再実行し、不正な入力の拒否、失敗の伝播、ワークフローの設定を確認した。このローカル検査では Linux ワークフロー、actionlint、Lean 証明器を実行していない。Lean は保存記録のみ照合した。人による校閲は受けていない。

[Python 3.12 · Linux x86-64](ci/requirements.txt) · `python3.12 -B ci/check.py documents` · `python3.12 -B ci/check.py studies` · `python3.12 -B ci/check.py core --ci` · `python3.12 -B references/health-networks/proofs/check.py --lean lean`

<a name="ja-18"></a>

### 18 · [最終的な上位論文をどれほど早く見分けられるか](references/citation-ranks/README.ja.md)

**R1.0** · 早期上位群の正解率と順位相関を分け、2007年の二つの記載を個別に確認した。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra`（ultra）が文献照合、仮想例の設計と計算、実装、5言語での執筆と自己検査を担当した。同じ設定の別の Codex が先行分析と補足を検算した。Anthropic Claude Code `claude-opus-5-6`（high）の検討範囲は最初の分析までである。今回の統合原稿と実行コードは執筆者が検査した。人による学術・翻訳の校閲は受けていない。 同じ設定の別の OpenAI Codex 検査担当が、両論文の印刷値と出典、仮想計算、5言語の説明、公開ファイルを統合したローカル CI の文書検査と例の実行項目34件を照合した。原データからの再現とリモート実行は検討範囲外である。

<a name="ja-17"></a>

### 17 · [引用の見落としの費用でモデルの選択は変わるか](references/citation-votes/README.ja.md)

**V1.0** · 文分類の損失と投票範囲を一度の実行で検証できるようにした。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra`（ultra）が文献照合、仮想例の設計と計算、実装、5言語での執筆と自己検査を担当した。同じ設定の別の Codex が先行分析と補足を検算した。Anthropic Claude Code `claude-opus-5-6`（high）の検討範囲は最初の分析までである。今回の統合原稿と実行コードは執筆者が検査した。人による学術・翻訳の校閲は受けていない。 同じ設定の別の OpenAI Codex 検査担当が、両論文の印刷値と出典、仮想計算、5言語の説明、公開ファイルを統合したローカル CI の文書検査と例の実行項目34件を照合した。原データからの再現とリモート実行は検討範囲外である。

<a name="ja-16"></a>

### 16 · [後から判明した引用で予測精度の優劣は変わるか](references/citation-window/README.ja.md) · 2026-12-27

**CT01.3** · 3 年以内に発生し後から確認された引用に限り、訓練時の多数クラス予測と訂正後の最良の定数予測を区別した。

研究者が方向を定めた。OpenAI Codex `gpt-6.3-astra` (ultra) が文献照合、式の導出、例とコードの作成、5 言語での執筆と自己検査を担った。同じ設定の別の Codex が CT01.1 と時点を明確にした CT01.2 を検討した。Anthropic Claude Code `claude-opus-5-6` (high) は先行分析を検討した。CT01.3 では観測期間と二つの比較基準を一例で結び付けた。本版の編集・翻訳・実装は作成側で確認した。人による学術・翻訳監修は受けていない。

<a name="ja-transfer"></a>

### リポジトリの移行 · 2026-12-26

OpenAI Codex · `gpt-6.3-astra` · `ultra`

研究者の決定により既存の研究資料と履歴をここに保持し、言語設計と引用ネットワーク研究をそれぞれ別のリポジトリに分けた。主セッションが移行、引用情報と5言語の案内およびリンクの更新を担当した。計算内容と既存の検証範囲に変更はない。移行は内部で点検した。

[← wom-research](README.ja.md)

<a name="es"></a>

## Español

<a id="es-part-vi"></a>

### [Parte VI · Lenguas e interdependencia humana](INDEX.es.md#theme-language-interdependence) · 2027-01-02

El investigador planteó la pregunta sobre las funciones de las barreras lingüísticas y aprobó el texto en coreano y el orden de los temas 16 a 18. El último retoma el ejemplo del [tema 13](INDEX.es.md#topic-13), en el que había que elegir a cinco personas. Los tres temas presentan preguntas de investigación.

La sesión principal propuso la estructura, redactó los textos en coreano e inglés y revisó las cinco versiones y sus enlaces. Una sesión preparó el borrador en japonés y otra, los de español y portugués de Brasil. Una cuarta sesión cotejó las traducciones con el original coreano. Las cuatro usaron OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`). Se comprobó el uso de [*evolución cultural*](https://www.scielo.org.mx/scielo.php?pid=S2395-87822024000100257&script=sci_arttext) en publicaciones en cada lengua. No se cotejaron versiones de una misma obra en los cinco idiomas ni se contó con una revisión de hablantes nativos.

<a id="es-part-order"></a>

### Terminología y redacción de las partes [IV](INDEX.es.md#theme-entrepreneurship) y [V](INDEX.es.md#theme-opportunities-rewards) · 2027-01-02

En el tema 14, el *logro de estatus* se refiere al proceso por el que una persona alcanza una posición social. Un ascenso laboral es solo un ejemplo. Véase el apartado sobre [capital social, logro de estatus y acceso al empleo](https://memoria.fahce.unlp.edu.ar/trab_eventos/ev.11416/ev.11416.pdf) para un ejemplo de uso.

La persona responsable de la investigación planteó las preguntas y eligió el orden de las dos partes. OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) propuso y comparó las dos opciones, redactó y tradujo los textos y comprobó las cinco versiones y sus enlaces. En dos sesiones adicionales de Codex se compararon los borradores con el texto coreano, con el mismo modelo y nivel de razonamiento. En una se revisó la versión japonesa y en la otra, las versiones en español y portugués de Brasil. La revisión se limitó a los documentos. Se consultaron usos académicos en cada idioma, sin cotejar traducciones de un mismo artículo ni recurrir a una revisión por hablantes nativos. El mismo editor de Codex revisó las introducciones de las cinco partes en cada idioma y comprobó los enlaces. Otro editor de Codex con la misma configuración colaboró en el borrador en japonés.

<a id="es-meaning"></a>

### [Quién se queda y de quién quedan registradas las acciones](README.es.md) · 2027-01-01

En la presentación de la organización y en el problema wom distinguimos los cambios de conducta de los cambios en la composición de la comunidad. En el ejemplo de teoría de juegos también participa quien decide si reconocer la falta justifica una sanción. Preguntamos qué revela una disculpa sobre el arrepentimiento y cómo averiguar qué causó el cambio observado.

OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) editó y comprobó las cinco versiones a partir de las comparaciones que planteó el investigador. Una segunda instancia con la misma configuración revisó las explicaciones y las traducciones modificadas. La revisión se limitó a la documentación.

<a id="es-research-design"></a>

### Antecedentes y alcance de la comparación de nueve lenguajes · 2027-01-01

El investigador decidió estudiar primero los lenguajes y las herramientas que se desarrollaron para las ciencias sociales y reproducir cada estudio en tantos lenguajes como fuera posible para orientar el diseño de wom. La comparación de las [157 reglas](examples/cross-language/README.es.md#design) abarcó nueve lenguajes que ya se usaban en el proyecto.

Consultamos la bibliografía sobre el modo en que [DeclareDesign](https://declaredesign.org/r/declaredesign/) permite expresar en código el diseño de una investigación. Implementamos las reglas en R, pero la comparación no incluyó una implementación con ese paquete. Tampoco probamos las reglas en [MIMOSE](https://www.jasss.org/4/3/1.html), [ML3](https://zenodo.org/records/5414747) y [SDML](https://cfpm.org/sdml/), que se utilizan en simulación social. Los resultados no permiten determinar qué reglas se pueden expresar con esas herramientas.

El investigador pidió explicar que wom se diseña desde el principio para que lo use la IA. La primera línea aporta casos en los que importa saber quién introdujo un supuesto al reproducir un estudio con IA.

El investigador explicó cómo se relacionan las dos líneas de investigación y por qué se busca reducir el tiempo de verificación. Anthropic Claude Code `claude-fable-5-2` (`medium`, según el investigador) señaló lagunas en la versión pública anterior. OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) contrastó los ejemplos con el registro de investigación y redactó y revisó las cinco versiones. El nuevo texto no ha pasado por una revisión independiente ni por una corrección de hablantes nativos.

<a id="es-cross-language"></a>

### [Ejecución y alcance de las verificaciones](examples/cross-language/README.es.md#replay) · 2027-01-02

El investigador solicitó ampliar la cobertura. Las cifras describen una edición concreta. Un registro separado permite elegir las implementaciones de cada lote. El mantenimiento abarca la ejecución, los criterios de rechazo, los enlaces y las verificaciones. Las cuatro funciones corresponden a OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`). La asesoría señaló el problema de diseño y coordinó el alcance. La autoría se ocupa de la implementación y la comprobación propia, la revisión independiente se encarga del cotejo y la coordinación general gestiona la integración y las verificaciones de publicación. Se distinguen las pruebas exigidas en cada sistema de los resultados observados.

<a id="es-nine-languages"></a>

### [157 reglas en nueve lenguajes de programación](examples/cross-language/README.es.md) · 2027-01-01

El investigador pidió implementar las reglas en tantos lenguajes como fuera posible y corregir los errores detectados al reproducir los cálculos. Al preparar el encargo, OpenAI Codex seleccionó los nueve lenguajes que ya se usaban en la comparación. Anthropic Claude Code `claude-opus-5-6` (`high`) implementó las reglas, escribió los cálculos de referencia y comprobó ambas ediciones. Una revisión independiente de OpenAI Codex `gpt-6.3-astra` (`ultra`) detectó una pérdida de precisión en los coeficientes de trayectoria y un error al redondear valores equidistantes. La segunda edición corrigió ambos problemas. Otra sesión de Codex con el mismo modelo y configuración corrigió las rutas de los lotes 24 a 26, fijó el orden de las categorías de lugar y redactó y comprobó las cinco guías.

Se regeneraron los 26 lotes y se volvieron a ejecutar las nueve implementaciones en un equipo local. Se incluyeron las 5.624 combinaciones distintas de regla y entrada de las 5.653 filas de la revisión, sin contar dos veces los casos repetidos. Se comprobaron ejemplos ficticios y cifras agregadas publicadas. Los resultados no validan las afirmaciones empíricas de los estudios. Las traducciones no han pasado por una revisión humana.

<a id="es-dec31-edit"></a>

### [Cómo se relacionan las líneas de investigación](README.es.md) · 2026-12-31

Quien dirige la investigación usa *Modernity* para referirse a la época en que vive. [El problema wom](references/wom-problem/README.es.md#name-and-scope) recoge su aspiración de ampliar el espectro de lo que la sociología puede observar en esa época. El [perfil de la organización](https://github.com/Metasociology/.github/blob/main/profile/README.es.md) muestra cómo un estudio de los registros de sanciones puede cambiar la conducta y, con ella, los registros posteriores. Distinguimos los ejemplos ejecutables de la primera parte de las preguntas que plantean la segunda y la tercera.

A petición de quien dirige la investigación, indicamos el orden de las líneas y dejamos abierta la posibilidad de añadir otras. Anthropic Claude Code `claude-opus-5-6` revisó la versión anterior (nivel de razonamiento comunicado por la sesión, `8`, sin confirmar el nombre en la interfaz). OpenAI Codex `gpt-6.3-astra` (`ultra`) editó los textos en los cinco idiomas y comprobó los enlaces. En una revisión aparte, con la misma configuración, se cotejaron pasajes clave y las conexiones entre las líneas de investigación.

### [Nueve temas en tres partes](INDEX.es.md#theme-actors-objects) · 2026-12-31

La dirección de la investigación definió una estructura en tres partes. La segunda estudia las decisiones individuales y los cambios en la comunidad. La tercera retoma la pregunta de qué cuenta como actor en el modelo. Una sesión de OpenAI Codex en funciones de asesoría propuso el orden de las teorías en la tercera parte y la persona responsable de la investigación lo aceptó.

OpenAI Codex `gpt-6.3-astra` (`ultra`) editó las cinco versiones y comprobó los enlaces. Otras sesiones de Codex con el mismo modelo y la misma configuración revisaron la redacción y la navegación. Las traducciones no han pasado por una revisión humana.

### [Conexiones · Simulación](INDEX.es.md#theme-connections) · 2026-12-31

Siguiendo el criterio de quien dirige la investigación, agrupamos los tres primeros temas en «Conexiones». «Simulación» comienza con el cuarto tema, «Teoría de juegos e interacción social». El índice reúne los ejemplos en una sección aparte.

OpenAI Codex `gpt-6.3-astra` (`ultra`) editó las cinco versiones y comprobó los enlaces. En otra sesión de Codex, con el mismo modelo y la misma configuración, se revisaron la redacción y la navegación. Las traducciones no han pasado por una revisión humana.

### [Líneas de investigación y temas](README.es.md) · 2026-12-31

La persona responsable de la investigación agrupó los estudios que Metasociology tenía entonces en cuatro líneas, cada una de las cuales puede abarcar varios temas. [El tercer tema](INDEX.es.md#topic-3) abarca las citas y la evaluación de la investigación. Una de las preguntas es con cuánta antelación se pueden identificar los artículos que acabarán entre los más citados.

OpenAI Codex `gpt-6.3-astra` (`ultra`) editó las cinco versiones y comprobó los enlaces. En otra sesión de Codex, con el mismo modelo y la misma configuración, se revisaron la redacción y los enlaces. Las traducciones aún no han pasado por una revisión humana.

<a name="es-game-theory"></a>

### [Teoría de juegos e interacción social](references/game-theory/README.es.md) · 2026-12-31

A partir del ejemplo del castigo que se plantea en [El problema wom](references/wom-problem/README.es.md), estudiaremos cómo podría cambiar una comunidad si las decisiones individuales se repitieran en toda ella. Una vez concluido el estudio de este cuarto tema, iniciaremos la fase principal del desarrollo del lenguaje [wom](https://github.com/Metasociology/wom/blob/main/README.es.md).

La persona responsable de la investigación propuso el tema y aprobó el texto en coreano. OpenAI Codex `gpt-6.3-astra` (`ultra`) redactó el texto en coreano, lo tradujo a otros cuatro idiomas y comprobó los enlaces. En otra sesión de Codex, con el mismo modelo y la misma configuración, se cotejaron las cinco versiones. Las traducciones aún no han pasado por una revisión humana.

### Revisión de la introducción · 2026-12-30

Explicamos cómo comprobamos si la conclusión cambia al modificar un supuesto sin cambiar los datos. Recuperamos la pregunta final sobre la precisión con la que podemos comprender una sociedad que transformamos al observarla.

A petición del responsable de la investigación, OpenAI Codex `gpt-6.3-astra` (`ultra`) editó, tradujo y comprobó las cinco versiones. Anthropic Claude Code `claude-opus-5-6` (esfuerzo configurado en `high`) revisó por separado el tono y el sentido de los pasajes modificados. La revisión fue editorial. Los resultados de la investigación no cambiaron.

### Cómo se relacionan los cuatro proyectos · 2026-12-30

Cada proyecto parte de una pregunta distinta. El inglés es el idioma predeterminado. La versión coreana se encuentra en `.ko.md` y las direcciones anteriores con `.en.md` conservan el mismo texto en inglés.

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.es.md) · [El problema wom](references/wom-problem/README.es.md)

OpenAI Codex `gpt-6.3-astra` (`ultra`) participó en la edición, la traducción, el cotejo de las cinco versiones y las pruebas de navegación en sesiones separadas. Otras sesiones revisaron los textos y los enlaces. No se presentan nuevos resultados empíricos ni se ha realizado una revisión humana de las traducciones.

### [Programa de investigación Metasociology](README.es.md) · 2026-12-30

Para reproducir una regla de medición en otro lenguaje hay que especificar qué valores se admiten y cómo se clasifican las respuestas. El siguiente problema de diseño es cómo expresar esas condiciones junto con el resultado.

La persona responsable de la investigación fijó el orden de lectura. Distintas sesiones de OpenAI Codex `gpt-6.3-astra` (`ultra`) se repartieron la descripción de los vínculos, la edición en cinco idiomas y el control de versiones, y la revisión independiente del texto final. Se contrastaron los ejemplos, el sentido de las traducciones y los enlaces. Esta revisión editorial no validó resultados empíricos nuevos.

<a name="es-input-checks"></a>

### [¿Cuántas veces contamos la misma entrada?](references/input-checks/README.es.md) · 2026-12-30

A petición de la persona responsable de la investigación, se incorporaron las observaciones sobre los tres temas. Al distinguir las etiquetas de las trayectorias de las entradas de cálculo, corregimos el recuento de entradas distintas. Corregimos una excepción en la respuesta sobre el cambio de salud y conservamos las consultas SQLite para mostrar cuándo devuelven valores fuera del dominio. Se mantienen las conclusiones sobre los estudios citados.

OpenAI Codex `gpt-6.3-astra` (`ultra`) programó, repitió los cálculos, editó las cinco versiones lingüísticas y realizó las comprobaciones propias. Otra instancia con la misma configuración reunió las versiones. Una instancia revisora con la misma configuración comprobó la integración previa de salud, los ejemplos de límites y sus traducciones. Anthropic Claude Code `claude-opus-5-6` (`high`) señaló las entradas repetidas y las diferencias de rechazo y cotejó la versión integrada de Python. Había participado en revisiones anteriores y quien implementó el código conocía los resultados. Esa revisión no incluyó la nueva compilación ni sus traducciones. No hubo una nueva lectura de los artículos ni una revisión humana académica o lingüística.

<a name="es-input-boundaries"></a>

### [Formato de las respuestas y recuento de personas](references/health-networks/README.es.md#input-boundaries) · 2026-12-30

La persona responsable de la investigación pidió comparar los lenguajes con entradas idénticas. Un arreglo o un objeto en la respuesta sobre el cambio de salud podía interrumpir el cálculo en Python. Los dos lenguajes contaban de forma distinta los nombres en blanco. Ahora se comprueba el tipo antes de consultar el valor y tres reglas comparten la lista de caracteres. Los 573 resultados previos se mantuvieron. Los 192 casos nuevos solo evalúan el tratamiento de las respuestas.

OpenAI Codex `gpt-6.3-astra` (`ultra`) propuso la convención, la implementó, redactó las cinco versiones lingüísticas y realizó las comprobaciones propias. Otra instancia con el mismo modelo y ajuste revisó las correcciones previas y la versión integrada en Python. Dos revisiones de Anthropic Claude Code `claude-opus-5-6` (`high`) abordaron las excepciones y omisiones de las implementaciones previas. El equipo de redacción comprobó los nuevos ejemplos y las traducciones. No hubo revisión humana. Se consultaron los resultados y comentarios previos. Estos ejemplos no reproducen las estimaciones empíricas.

### Traslado del repositorio · 2026-12-28

Por decisión de la persona responsable de la investigación, se transfirió el repositorio a Metasociology. OpenAI Codex `gpt-6.3-astra` (`ultra`) realizó la transferencia, actualizó los enlaces y los datos de citación, editó las cinco versiones y efectuó comprobaciones propias. Una sesión de apoyo con la misma configuración examinó los enlaces antes del traslado. Los resultados de investigación no han cambiado.

### Alcance de la implementación y preguntas de investigación · 2026-12-28

Decidimos dedicar el tiempo que ahorramos al automatizar las verificaciones a expresar la misma pregunta de investigación en varios lenguajes. El objetivo es implementar las reglas centrales de cada estudio en todos los lenguajes previstos siempre que sea posible. Por ejemplo, ¿cuándo se necesita un tipo específico para representar la falta de respuesta y cuándo puede un valor predeterminado confundirla con un cero?

Para cada regla prevemos usar las mismas entradas y los mismos contraejemplos, registrar por separado la implementación, la ejecución, la demostración y la revisión en cada lenguaje y explicar las omisiones. Aunque coincidan los resultados, hay que evaluar por separado la interpretación de la fuente.

La persona responsable de la investigación fijó la orientación. OpenAI Codex `gpt-6.3-astra` (`high`) propuso el método de comparación, redactó las cinco versiones y revisó su propio trabajo. La nueva comparación está pendiente. Esta entrada no ha recibido una revisión independiente ni una revisión humana de las traducciones.

### Verificación y productividad de la investigación · 2026-12-28

Uno de los objetivos de expresar en código las comprobaciones repetibles es examinar con rigor más preguntas de investigación con tiempo y recursos de cómputo limitados. Por ello decidimos evaluar la productividad junto con el alcance de la verificación y la capacidad de detectar errores.

En la [encuesta sobre redes de asesoramiento](examples/01-advice/README.es.md), una prueba con valores esperados permite detectar si se han codificado como cero tanto la respuesta «nadie» como la falta de respuesta. Para evaluar si la pregunta de nominación mide la relación de interés hay que examinar su redacción y el contexto de la encuesta.

La comparación propuesta aplica los mismos criterios a preguntas de dificultad similar. Se registran el número de preguntas revisadas, los recursos de cómputo utilizados y el tiempo total, incluidas la revisión independiente y las correcciones. También se compara la proporción de errores introducidos deliberadamente que pasan inadvertidos. Cada pregunta se cuenta una sola vez aunque se repita el cálculo.

Aún no se ha comprobado si asignar distintos modelos de IA y niveles de esfuerzo de razonamiento según la función mejora la productividad.

La persona responsable de la investigación fijó el objetivo de la evaluación. OpenAI Codex `gpt-6.3-astra` (`high`) propuso el procedimiento de comparación, redactó las cinco versiones lingüísticas y revisó su propio trabajo. Esta entrada no ha recibido una revisión independiente ni una revisión humana de las traducciones.

### Documentación e índice · 2026-12-28

[README](README.es.md) · [INDEX](INDEX.es.md) · [documents.tsv](documents.tsv)

El investigador definió el alcance de la revisión editorial. OpenAI Codex `gpt-6.3-astra` (`high`) editó las páginas de inicio y los índices temáticos en cinco idiomas y comprobó las rutas y los resultados de los ejemplos. Solo se realizó una comprobación propia. Esta actualización no tuvo revisión independiente ni revisión humana de las traducciones. Las entradas siguientes detallan el alcance de la revisión de cada estudio. Las comprobaciones automáticas ahora también verifican los enlaces del índice.

<a name="es-01"></a>

### 01 · ¿Cómo contamos una respuesta ausente?

**Decisión.** Separamos las respuestas de cada persona de las menciones que recibe. C puede elegir o no a cada integrante entre A, B y D. Hay ocho respuestas posibles. No suponemos que unas sean más probables que otras.

**Pruebas.** El [programa](examples/01-advice/check.py) compara el caso original, la respuesta explícita «a nadie» de C, una mención duplicada de A a B y el rechazo de una automención. Pasaron las 16 pruebas en cuatro lenguajes. Otra revisión de solo lectura contrastó las ocho respuestas y tres casos más con los resultados esperados en cada implementación. Estas 44 comprobaciones fueron puntuales. Añadimos la explicación del cambio en los máximos de A y D.

**Límites.** Cada integrante del grupo ficticio debe tener al menos una fila. Se indican otras personas del grupo o un único marcador `NONE` o `UNKNOWN`. Se rechazan las mezclas de marcadores y nombres y los nombres ajenos al grupo. La coincidencia entre programas no demuestra relaciones reales.

**Participación.** Quien inició el proyecto definió el rumbo y las reglas de publicación. OpenAI Codex propuso el caso, lo implementó, lo tradujo y lo probó. Otra sesión de Codex revisó los cálculos y el razonamiento. Claude no participó. Falta una evaluación académica externa.

OpenAI Codex · `gpt-6.3-astra` · La sesión principal pasó de `high` a `ultra`. Las tres sesiones de apoyo utilizaron `ultra`.

**Pregunta pendiente.** Si solo se permite una elección, ¿cómo registrar un vínculo sin mención? Primero compararemos las fuentes originales y los paquetes estadísticos existentes.

<a name="es-02"></a>

### 02 · ¿Puede una red identificar intentos de mediación?

[El segundo caso compara la figura del tercero en Simmel con la centralidad de intermediación](examples/02-third-party/README.es.md). Alguien puede haber intentado mediar y tener una puntuación de cero. ¿Qué nos permite saber la red? [DOI · AI](examples/02-third-party/SOURCES.md#es)

OpenAI Codex · `gpt-6.3-astra` · `ultra` · la sesión principal y cinco sesiones de apoyo.

<a name="es-03"></a>

### 03 · [Capital social y redes](references/social-capital/README.es.md)

El investigador definió el alcance. OpenAI Codex seleccionó las referencias, cotejó pasajes y resúmenes, tradujo, programó y realizó comprobaciones internas. Distinguimos dos correcciones de título idéntico por DOI y año. Python y SQLite coincidieron en seis casos ficticios de grupos. Python y JavaScript coincidieron en dos explicaciones con observaciones idénticas. La revisión independiente de Claude y de investigadores externos sigue pendiente.

Queda por comprobar en el texto del experimento de recomendaciones de contactos con qué datos y unidades se midió la fuerza del vínculo. Por ahora se consultó el resumen.

**03** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · la sesión principal y tres sesiones de apoyo · Python 3.12.10 · SQLite 3.49.1 · Node.js 24.14.0

<a name="es-04"></a>

### 04 · [Cuatro formas de interpretar una relación](references/social-capital/readings.md#es)

Añadimos dos capítulos y verificamos pasajes de dos revisiones que antes conocíamos por sus resúmenes. Registramos dos citas de una revisión como datos bibliográficos. Quedan abiertas las discrepancias en la dirección de las nominaciones en una versión en prensa y en el número de encuestados. OpenAI Codex cotejó, programó, tradujo y realizó las comprobaciones internas. Falta una revisión independiente.

**04** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · la sesión principal y tres sesiones de apoyo · Python 3.12.10 / SQLite 3.49.1 · 32/32

<a name="es-05"></a>

### 05 · [28 estudios y sus cálculos](references/social-capital/README.es.md)

La persona responsable de la investigación definió el tema y delimitó el alcance del estudio. Tanto la sesión principal de OpenAI Codex como las tres sesiones de apoyo utilizaron `gpt-6.3-astra` con el nivel de razonamiento `ultra`. Se repartieron la selección de la bibliografía, el cotejo de las afirmaciones con las fuentes, el diseño de los ejemplos, la programación, la traducción y la revisión de su propio trabajo. Se compararon los resultados de los cálculos en Python y JavaScript para 28 estudios y otros ejemplos sobre nominaciones y correcciones. El catálogo indica los pasajes consultados. En el momento de la publicación inicial de la versión 05, las revisiones independientes de Claude y de especialistas externos seguían pendientes.

Tras la publicación de la versión 05, Anthropic Claude Code cotejó la implementación con las fuentes. `claude-fable-5-2` utilizó `max` para la revisión inicial y `medium` solo para interrumpir el trabajo y documentar su estado. `claude-opus-5-6` utilizó `high` para ampliar el cotejo, examinar contraejemplos y emitir el dictamen final.

De los 45 agentes auxiliares de Fable, solo algunos entregaron resultados. Sus notas de lectura abarcaron 17 obras. En 19 de las 28 obras principales se cotejaron las explicaciones y el código con el texto original u otra edición. Fable realizó el primer cotejo de 7 y Opus el de 12. Opus también cotejó 3 de los 11 casos adicionales. [05 · TSV](references/social-capital/studies/review-05.tsv) · [770b0fd](https://github.com/Metasociology/wom-research/commit/770b0fd)

<a name="es-06"></a>

### 06 · [¿Cambian las tesis con los supuestos?](references/social-capital/studies/claims/README.es.md)

Las unidades, relaciones, supuestos y contraejemplos de 28 obras se vincularon a reglas ejecutables. OpenAI Codex se encargó de la implementación, la traducción y las comprobaciones internas. Anthropic Claude Code revisó la versión de forma independiente.

OpenAI Codex · `gpt-6.3-astra` · `ultra` · la sesión principal y seis sesiones de apoyo

Anthropic Claude Code · `claude-opus-5-6` · `high` · una sesión sin agentes auxiliares

<a name="es-07"></a>

### 07 · [120 argumentos de 28 obras](references/social-capital/studies/arguments/README.es.md)

Se seleccionaron 120 argumentos de 28 obras. Se formularon nuevas reglas en Python y JavaScript para 84 argumentos y se conservaron las existentes para 33. Un argumento se abordó solo en el texto y en dos casos se dejó el dictamen en suspenso. Anthropic Claude Code se encargó de la implementación y de la traducción. En la primera revisión, OpenAI Codex evaluó las 120 entradas a partir de las fuentes disponibles para cada una. La segunda revisión se centró en cuestiones concretas. La tercera abarcó parte de los cálculos y de la documentación de la versión publicada `ea0727d`. No consta que una persona haya revisado el contenido académico ni las traducciones.

Anthropic Claude Code · `claude-opus-5-6` · `high` · una sesión sin agentes auxiliares

OpenAI Codex · `gpt-6.3-astra` · `ultra` · En cada una de las tres revisiones de la versión 07 participaron una sesión principal y tres de apoyo. La tercera retomó las sesiones de apoyo de la segunda.

Tras la tercera revisión, Opus introdujo correcciones y añadió la implementación de R08 en Rattle. En la versión publicada `03535d7`, la sesión principal de Codex y una sesión de apoyo comprobaron algunos cálculos, parte de la documentación y el código de R08 compatible con Rust. No recompilaron Rattle ni repitieron el cotejo íntegro de las fuentes.

**Corrección de las atribuciones** · 2026-12-26 · `gpt-6.3-astra` · `ultra`

La sesión principal de OpenAI Codex y dos sesiones de apoyo cotejaron el historial de versiones, los informes de revisión y la configuración de las sesiones. La sesión principal corrigió las atribuciones en los cinco idiomas.

<a name="es-08"></a>

### 08 · [Relaciones sociales y salud](references/health-networks/README.es.md)

OpenAI Codex · `gpt-6.3-astra` · `ultra`

La persona responsable de la investigación eligió el tema. La sesión principal seleccionó las fuentes, cotejó la evidencia, diseñó e implementó las reglas, tradujo, corrigió y verificó la versión pública. Las sesiones auxiliares, con la misma configuración, cotejaron citas, diseñaron casos y compararon implementaciones. En la fase final, tres sesiones se ocuparon respectivamente de comparar los modelos de H20, comprobar Rattle y Lean e inspeccionar los archivos públicos, y redactar las notas de cada estudio en cinco idiomas.

Anthropic Claude Code · `claude-opus-5-6` · `high`

La revisión independiente se realizó en tres rondas sin sesiones auxiliares. En las rondas posteriores se confirmó la atención a las 14 observaciones de la primera y las siete de la segunda. En la segunda se consultaron directamente los textos o las páginas pertinentes de 27 de las 34 obras. Quedó pendiente la comprobación del cuerpo del texto de H06, H11, H17, H19, H32, H33 y H34. De H34 solo se comprobó el apéndice y de H31, algunas páginas. En la tercera se volvieron a examinar los métodos y resultados de H20 y las tablas de H02, H05 y H15.

Tras la última revisión, Codex distinguió las pruebas descritas por los autores de H20 de los cálculos con la fórmula impresa, añadió siete casos y documentó las diferencias en el tratamiento de los datos faltantes en H29. Se probaron 33 reglas con 1.171 casos en cada uno de los ocho lenguajes. Se cotejaron las ejecuciones guardadas de Rattle y se volvieron a ejecutar el subconjunto compatible con Rust y las demostraciones de Lean. Las correcciones y traducciones solo pasaron comprobaciones internas. No consta una revisión académica ni lingüística por especialistas humanos.

<a name="es-09"></a>

### 09 · [Distribución de las citas y periodos de observación](references/citation-opportunities/README.es.md) · 2026-12-27

Quien planteó la investigación propuso distinguir las épocas y las condiciones de acceso a las publicaciones. OpenAI Codex (modelo gpt-6.3-astra, nivel de razonamiento ultra) se encargó de cotejar las fuentes, elaborar el ejemplo hipotético y redactar y traducir las cinco versiones. Dedujo la igualdad agrupando los pares de artículos y comprobó el cálculo con los 3.900 vectores ordenados de enteros de longitud 1–5 con elementos de 0 a 4 y suma positiva. La coordinación del alcance de la publicación y las comprobaciones de conjunto correspondieron a OpenAI Codex en su función de integración, con la misma configuración.

Las dos revisiones independientes estuvieron a cargo del mismo revisor de IA, Anthropic Claude Code 2.1.358 (modelo claude-opus-5-6, nivel de razonamiento high). En CN-04 comprobó los cálculos, una selección de fuentes primarias y la correspondencia de sentido en las cinco lenguas. En CN-04.1 confirmó que se habían resuelto las seis observaciones iniciales, reprodujo la tabla y la igualdad con cálculos propios, volvió a cotejar los pasajes pertinentes de las cuatro obras y las traducciones, y pidió cambios adicionales en la interpretación y la atribución.

Para la versión pública CN-04.2, Codex aclaró las dos notas del borrador y los ritmos de crecimiento, y separó los resultados de las fuentes de nuestra interpretación. Codex verificó sus propias correcciones, traducciones y la preparación de los archivos públicos. Cuando se publicó esta versión, no se había realizado otra revisión independiente de IA ni una revisión académica o de traducción por personas. No volvimos a estimar los resultados empíricos.

**CN-04.3** distingue el año del artículo que cita en la referencia 4 del año de publicación del artículo citado en la referencia 1. Aclara la cobertura parcial de 2014, la excepción del campo de la salud, la ausencia de estimaciones ajustadas en humanidades y las dos curvas de la figura 3. Para números reales no negativos, el criterio de inclusión en el subconjunto positivo es x > 0.

OpenAI Codex (gpt-6.3-astra, nivel de razonamiento ultra) se encargó de cotejar las fuentes, actualizar las cinco versiones lingüísticas y comprobar cifras y enlaces. Otra instancia de Codex con la misma configuración volvió a comprobar los periodos de observación, la figura 3 y el criterio de positividad. Anthropic Claude Code 2.1.358 (claude-opus-5-6, nivel de razonamiento high), responsable de la revisión de los dos borradores anteriores, también cotejó el borrador actualizado con las fuentes. A raíz de esa revisión se añadió el enlace al borrador público en la referencia 4. No se repitió la estimación con los datos originales. No ha habido revisión académica ni de traducción por personas.

<a name="es-10"></a>

### 10 · [¿Permiten la coautoría y el acoplamiento bibliográfico saber si los lectores vieron un artículo?](references/citation-networks/README.es.md) · 2026-12-27

**N4.2** · Los máximos de los coautores no permiten atribuir el mérito a una sola persona. Con igual número de referencias y vecinos, la intermediación en la red de acoplamiento puede cambiar. Verificamos redes simuladas y una cota condicionada a los estadísticos publicados.

La dirección de la investigación fue definida por la persona responsable del estudio. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó los artículos, diseñó los contraejemplos, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con el mismo modelo y nivel de razonamiento verificó N4.1 de forma independiente y afinó la cota entera. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis anterior de las fuentes y los cálculos simulados. El texto completo y los programas de N4.2 se prepararon después. No ha habido revisión académica ni lingüística humana. La comprobación separada de Codex para N4.2 abarca los cinco textos, los ejemplos y los enlaces a las fuentes.

<a name="es-11"></a>

### 11 · [¿Se aceptan con más frecuencia los artículos de autores de prestigio?](references/prestige-review/README.es.md) · 2026-12-27

**PV01.2** · La composición de los trabajos aceptados, la tasa de aceptación entre los envíos y la percepción antes de puntuar son observaciones distintas. Variamos los denominadores y los casos de percepción para comprobar las interpretaciones.

La persona responsable de la investigación fijó la dirección. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó las fuentes, calculó los ejemplos, diseñó los contraejemplos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes comprobó las tablas y los cálculos de PV01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis previo de las fuentes y los ejemplos. PV01.2 precisa las discrepancias en las pruebas, las exclusiones, la dirección del sesgo por omisión de citas y la unidad de percepción. La comprobación separada de Codex para esta versión abarca los cinco textos y la conexión con las fuentes y el código. No ha habido revisión académica ni lingüística humana.

<a name="es-12"></a>

### 12 · [¿Significa un campo confidencial en blanco que los comentarios coinciden?](references/editor-comments/README.es.md) · 2026-12-27

**EC01.2** · Distinguimos los denominadores del uso del campo y el tratamiento de los blancos en la concordancia del contenido. Verificamos los límites del número de manuscritos con asignaciones simuladas.

La persona responsable fijó la dirección de la investigación. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó el artículo, diseñó las asignaciones simuladas, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes verificó los recuentos y límites de EC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó los cálculos y el análisis previo de la fuente. EC01.2 incorpora las etapas de codificación y la discrepancia en los porcentajes publicados. La comprobación separada de Codex abarca los cinco textos, la evidencia y el código. No ha habido revisión académica ni lingüística humana.

<a name="es-13"></a>

### 13 · [¿Se incorporan con mayor frecuencia las citas solicitadas a trabajos del propio revisor?](references/citation-requests/README.es.md) · 2026-12-27

**RC01.3** · Comprobamos cuándo un cambio de denominador o clasificación puede invertir la diferencia de incorporación de citas solicitadas.

La persona responsable definió la dirección de la investigación. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la fuente, diseñó las correcciones hipotéticas, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes verificó CR01.1 y RC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis previo de la fuente y los cálculos. RC01.3 precisa las unidades de solicitud y manuscrito, los límites de cambios y la dirección de las omisiones. La comprobación separada de Codex abarca los cinco textos, los vínculos a las fuentes y el código. No ha habido revisión académica ni lingüística humana.

<a name="es-14"></a>

### 14 · [¿Son más pequeños los equipos que firman en orden alfabético dentro de un mismo campo?](references/author-order/README.es.md) · 2026-12-27

**FC01.3** · Comprobamos las cotas de la correlación residual conjunta y un cambio de signo dentro de un campo.

La persona responsable definió la dirección del estudio. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la fuente, construyó las tablas, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes verificó FC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis anterior. FC01.3 reúne la interpretación del tamaño del equipo, el intervalo bajo azar y la condición de variación residual. La revisión separada de Codex abarca los cinco textos, los vínculos a las fuentes y el código. No ha habido revisión académica ni lingüística humana.

<a name="es-15"></a>

### 15 · [¿Hay menos acuerdo entre revisores cuando la calificación bibliométrica no es concluyente?](references/review-agreement/README.es.md) · 2026-12-27

**AM01.3** · Distinguimos el acuerdo entre revisores según el estado de la calificación bibliométrica del efecto de las evaluaciones finales ausentes.

La persona responsable definió la dirección del estudio. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la fuente, diseñó ejemplos, programó los cálculos, redactó las cinco versiones y las comprobó. Otra instancia de Codex con los mismos ajustes verificó AM01.1 y AM01.A05.1. Anthropic Claude Code `claude-opus-5-6` (high) revisó el análisis anterior. AM01.3 distingue los dos grupos de referencia del ejemplo de datos ausentes. La revisión separada de Codex abarca los cinco textos, los vínculos a la fuente y el código. No ha habido revisión académica ni lingüística humana.

<a name="es-ci"></a>

### CI · Comprobaciones automáticas de los ejemplos públicos

El investigador pidió automatizar las comprobaciones de los ejemplos públicos. OpenAI Codex `gpt-6.3-astra` (ultra) eligió el alcance, implementó las pruebas, redactó cinco versiones e hizo comprobaciones locales propias. La automatización no evalúa la validez académica ni el sentido de las traducciones.

En Ubuntu 24.04 estándar, el [flujo](.github/workflows/reproduce.yml) y el [programa](ci/check.py) comprueban la navegación en cinco idiomas, los enlaces internos, los índices de afirmaciones y sus esquemas. Los ejemplos incluyen comparaciones con Python, JavaScript, SQLite, Perl, NetworkX y Rust. Además de comprobar los registros guardados, se ejecutan en Lean 4.8.0 un total de 26 teoremas, 566 cálculos y 5 variantes que deben rechazarse. La [comparación entre lenguajes](examples/cross-language/README.es.md#replay) exige nuevas ejecuciones en Ubuntu, Windows y macOS, incluidas las de R, Julia, C# y Java. Las ejecuciones anteriores de Rattle quedan fuera de esta verificación. Solo se comprueba el formato de los enlaces externos. Para determinar el éxito se consulta cada paso del commit correspondiente.

Otro revisor de OpenAI Codex con `gpt-6.3-astra` (ultra) repitió las comprobaciones documentales y los 30 puntos de entrada de los ejemplos en una copia aislada de los archivos públicos. Verificó el rechazo de entradas inválidas, la propagación de fallos y la configuración del flujo. Esta revisión local no ejecutó el flujo de Linux, actionlint ni el demostrador Lean. De Lean solo se cotejaron los registros guardados. No hubo revisión humana.

[Python 3.12 · Linux x86-64](ci/requirements.txt) · `python3.12 -B ci/check.py documents` · `python3.12 -B ci/check.py studies` · `python3.12 -B ci/check.py core --ci` · `python3.12 -B references/health-networks/proofs/check.py --lean lean`

<a name="es-18"></a>

### 18 · [¿Con cuánta antelación se pueden identificar los artículos que acabarán en cabeza?](references/citation-ranks/README.es.md)

**R1.0** · Se distinguió la exactitud del grupo superior inicial de la correlación de rangos y se comprobaron ambas versiones impresas de 2007.

El investigador fijó la orientación. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la bibliografía, diseñó y calculó los ejemplos sintéticos, los implementó, redactó las cinco versiones y realizó comprobaciones propias. Otro Codex con la misma configuración comprobó los análisis previos y sus revisiones. Anthropic Claude Code `claude-opus-5-6` (high) revisó solo los análisis iniciales. El autor comprobó el texto integrado y el código ejecutable. No hubo revisión académica ni de traducción por personas. Otro revisor de OpenAI Codex con la misma configuración comprobó los valores impresos y las fuentes de ambos artículos, los cálculos sintéticos y las cinco versiones lingüísticas. También verificó los documentos y los 34 puntos de entrada de los ejemplos mediante la CI local sobre los archivos públicos combinados. Quedaron fuera la reproducción con datos originales y la ejecución remota.

<a name="es-17"></a>

### 17 · [¿Cambia la elección del modelo con el coste de omitir una cita?](references/citation-votes/README.es.md)

**V1.0** · Se reunieron la pérdida de clasificación y los límites de la votación en una ejecución.

El investigador fijó la orientación. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la bibliografía, diseñó y calculó los ejemplos sintéticos, los implementó, redactó las cinco versiones y realizó comprobaciones propias. Otro Codex con la misma configuración comprobó los análisis previos y sus revisiones. Anthropic Claude Code `claude-opus-5-6` (high) revisó solo los análisis iniciales. El autor comprobó el texto integrado y el código ejecutable. No hubo revisión académica ni de traducción por personas. Otro revisor de OpenAI Codex con la misma configuración comprobó los valores impresos y las fuentes de ambos artículos, los cálculos sintéticos y las cinco versiones lingüísticas. También verificó los documentos y los 34 puntos de entrada de los ejemplos mediante la CI local sobre los archivos públicos combinados. Quedaron fuera la reproducción con datos originales y la ejecución remota.

<a name="es-16"></a>

### 16 · [¿Puede el hallazgo tardío de citas cambiar qué predicción acierta más?](references/citation-window/README.es.md) · 2026-12-27

**CT01.3** · Para las citas realizadas en tres años y detectadas después, se distingue la regla de la mayoría en el entrenamiento de la mejor predicción constante tras la corrección.

La persona responsable de la investigación fijó la orientación. OpenAI Codex `gpt-6.3-astra` (ultra) cotejó la bibliografía, derivó las fórmulas, preparó ejemplos y código, redactó las cinco versiones y realizó comprobaciones internas. Otro Codex con la misma configuración revisó CT01.1 y la precisión temporal CT01.2. Anthropic Claude Code `claude-opus-5-6` (high) revisó los análisis previos. CT01.3 vincula la ventana de observación y ambos criterios en un ejemplo. El Codex que preparó esta edición comprobó la edición, las traducciones y las implementaciones. No hubo revisión académica ni de traducción por una persona.

<a name="es-transfer"></a>

### Traslado del repositorio · 2026-12-26

OpenAI Codex · `gpt-6.3-astra` · `ultra`

Por decisión de la persona responsable de la investigación, se conservaron aquí el archivo y su historial. El diseño del lenguaje y la investigación sobre redes de citación tienen repositorios propios. La sesión principal trasladó el repositorio y actualizó los metadatos de citación, la navegación y los enlaces en cinco idiomas. Se mantienen los cálculos y el alcance de las revisiones anteriores. La comprobación del traslado fue interna.

[← wom-research](README.es.md)

<a name="pt-br"></a>

## Português (Brasil)

<a id="pt-br-part-vi"></a>

### [Parte VI · Línguas e interdependência humana](INDEX.pt-BR.md#theme-language-interdependence) · 2027-01-02

O pesquisador levantou a questão do papel das barreiras linguísticas e aprovou o texto em coreano e a ordem dos temas 16 a 18. O último retoma o exemplo do [tema 13](INDEX.pt-BR.md#topic-13), em que era preciso escolher cinco pessoas. Os três temas apresentam perguntas de pesquisa.

A sessão principal propôs a estrutura, redigiu os textos em coreano e inglês e conferiu as cinco versões e os links. Uma sessão preparou a versão preliminar em japonês e outra, as versões em espanhol e português do Brasil. Uma quarta sessão comparou as traduções com o original em coreano. As quatro usaram o OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`). Conferimos o uso de [*evolução cultural*](https://www.scielo.br/j/hcsm/a/RRSjpzGcrCvN4QjdBjJNkhm/?lang=pt) em publicações de cada idioma. Não comparamos versões de uma mesma obra nos cinco idiomas nem houve revisão por falantes nativos.

<a id="pt-br-part-order"></a>

### Terminologia e redação das partes [IV](INDEX.pt-BR.md#theme-entrepreneurship) e [V](INDEX.pt-BR.md#theme-opportunities-rewards) · 2027-01-02

No tema 14, a *aquisição de status* é o processo pelo qual uma pessoa alcança uma posição social. Uma promoção no trabalho é um exemplo. O termo também aparece na seção “A Análise da Realização de Êxito” do artigo [O Brasil que sobe e desce](https://www.scielo.br/j/dados/a/GLK96ZNyDjPpxfNz35MmXZs/?lang=pt).

A pessoa responsável pela pesquisa formulou as perguntas e escolheu a ordem das duas partes. OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) propôs e comparou as duas opções, redigiu e traduziu os textos e conferiu as cinco versões e seus links. Duas outras sessões do Codex, com o mesmo modelo e nível de raciocínio, compararam os rascunhos com o texto em coreano. Uma examinou a versão em japonês e a outra, as versões em espanhol e português do Brasil. A revisão se limitou aos documentos. Foram consultados usos acadêmicos em cada idioma, sem cotejo de traduções de um mesmo artigo nem revisão por falantes nativos. O mesmo editor do Codex revisou as introduções das cinco partes nos cinco idiomas e conferiu os links. Outro editor do Codex com a mesma configuração colaborou na versão preliminar em japonês.

<a id="pt-br-meaning"></a>

### [Quem fica e de quem são as ações registradas](README.pt-BR.md) · 2027-01-01

Na apresentação da organização e no problema wom, distinguimos mudanças de comportamento de mudanças na composição da comunidade. No exemplo da teoria dos jogos, quem decide se a admissão da falta justifica uma punição também participa do jogo. Perguntamos o que um pedido de desculpas revela sobre o arrependimento e como identificar a causa da mudança observada.

OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) editou e conferiu as cinco versões com base nas comparações propostas pelo pesquisador. Outra instância com a mesma configuração revisou as explicações e as traduções alteradas. A revisão se limitou à documentação.

<a id="pt-br-research-design"></a>

### Estudos anteriores e alcance da comparação entre nove linguagens · 2027-01-01

O pesquisador decidiu primeiro investigar as linguagens e ferramentas desenvolvidas para as ciências sociais e reproduzir cada estudo no maior número possível de linguagens para orientar o projeto de wom. A comparação das [157 regras](examples/cross-language/README.pt-BR.md#design) abrangeu nove linguagens já utilizadas no projeto.

Consultamos a literatura sobre como o pacote [DeclareDesign](https://declaredesign.org/r/declaredesign/) permite descrever o desenho de uma pesquisa em código. Implementamos as regras em R, mas a comparação não incluiu uma implementação com esse pacote. Também não testamos as regras em [MIMOSE](https://www.jasss.org/4/3/1.html), [ML3](https://zenodo.org/records/5414747) e [SDML](https://cfpm.org/sdml/), usados em simulações sociais. Os resultados não permitem determinar quais regras essas ferramentas conseguem expressar.

O pesquisador pediu que se explicasse que wom é uma linguagem pensada desde o início para uso pela IA. A primeira linha reúne casos em que é importante saber quem introduziu uma premissa ao reproduzir um estudo com IA.

O pesquisador explicou como as duas linhas de pesquisa se relacionam e por que é importante reduzir o tempo de verificação. O Anthropic Claude Code `claude-fable-5-2` (`medium`, segundo o pesquisador) apontou lacunas na versão pública anterior. O OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`) conferiu os exemplos e os registros da pesquisa, redigiu as cinco versões e fez a própria revisão. O novo texto ainda não passou por revisão independente nem por revisão de falantes nativos.

<a id="pt-br-cross-language"></a>

### [Execução e alcance das verificações](examples/cross-language/README.pt-BR.md#replay) · 2027-01-02

O pesquisador solicitou ampliar a cobertura. Os números descrevem uma edição específica. Um registro separado permite escolher as implementações de cada lote. A manutenção abrange a execução, os critérios de rejeição, os links e as verificações. As quatro funções utilizam OpenAI Codex Desktop `gpt-6.3-astra` (`ultra`). A assessoria apontou o problema de projeto e coordenou o escopo. A autoria responde pela implementação e pela verificação própria, a revisão independente confere os resultados e a coordenação geral cuida da integração e das verificações de publicação. Distinguem-se os testes exigidos em cada sistema dos resultados observados.

<a id="pt-br-nine-languages"></a>

### [157 regras em nove linguagens de programação](examples/cross-language/README.pt-BR.md) · 2027-01-01

O pesquisador pediu que as regras fossem implementadas no maior número possível de linguagens e que se corrigissem as falhas encontradas ao reproduzir os cálculos. Ao preparar a tarefa, o OpenAI Codex selecionou as nove linguagens já usadas na comparação. O Anthropic Claude Code `claude-opus-5-6` (`high`) implementou as regras, escreveu os cálculos de referência e verificou as duas edições. Uma revisão independente do OpenAI Codex `gpt-6.3-astra` (`ultra`) encontrou perda de precisão nos coeficientes de caminho e um erro no arredondamento de valores equidistantes. A segunda edição corrigiu os dois problemas. Outra sessão do Codex com o mesmo modelo e configuração corrigiu os caminhos de acesso aos dados dos lotes 24 a 26, fixou a ordem das categorias de local e redigiu e verificou os cinco guias.

Os 26 lotes foram gerados novamente e as nove implementações foram executadas de novo em um computador local. Incluímos todas as 5.624 combinações distintas de regra e entrada das 5.653 linhas da revisão, sem contar os casos repetidos duas vezes. Verificamos exemplos fictícios e números agregados publicados. Os resultados não validam as afirmações empíricas dos estudos. As traduções não passaram por revisão humana.

<a id="pt-br-dec31-edit"></a>

### [Como as linhas de pesquisa se articulam](README.pt-BR.md) · 2026-12-31

Quem conduz a pesquisa usa *Modernity* para se referir à época em que vive. [O problema wom](references/wom-problem/README.pt-BR.md#name-and-scope) expressa o desejo de ampliar o espectro do que a sociologia pode observar nessa época. O [perfil da organização](https://github.com/Metasociology/.github/blob/main/profile/README.pt-BR.md) mostra como um estudo dos registros de punição pode alterar a conduta das pessoas e, com isso, os registros seguintes. Distinguimos os exemplos que o leitor pode executar na primeira parte das questões levantadas na segunda e na terceira.

A pedido de quem conduz a pesquisa, indicamos a ordem das linhas e deixamos espaço para novas linhas. O Claude Code da Anthropic `claude-opus-5-6` revisou o texto anterior (a sessão informou o valor `8` para o esforço de raciocínio, sem confirmação do nome na interface). O Codex da OpenAI `gpt-6.3-astra` (`ultra`) editou as cinco versões e conferiu os links. Uma revisão em separado, com a mesma configuração, comparou os trechos principais e as conexões entre as linhas de pesquisa.

### [Nove temas em três partes](INDEX.pt-BR.md#theme-actors-objects) · 2026-12-31

Quem conduz a pesquisa definiu a divisão em três partes. A segunda trata das escolhas individuais e das mudanças na comunidade. A terceira retoma a questão do que conta como ator no modelo. Uma sessão do OpenAI Codex que prestou assessoria propôs a ordem das teorias na terceira parte. A pessoa responsável pela pesquisa aceitou a proposta.

O OpenAI Codex `gpt-6.3-astra` (`ultra`) editou as cinco versões e verificou os links. Outras sessões do Codex com o mesmo modelo e a mesma configuração revisaram a redação e a navegação. As traduções não passaram por revisão humana.

### [Conexões · Simulação](INDEX.pt-BR.md#theme-connections) · 2026-12-31

Por orientação de quem coordena a pesquisa, reunimos os três primeiros temas em “Conexões”. “Simulação” começa com o quarto tema, “Teoria dos jogos e interação social”. O índice reúne os exemplos em uma seção à parte.

O OpenAI Codex `gpt-6.3-astra` (`ultra`) editou as cinco versões e verificou os links. Outra sessão do Codex, com o mesmo modelo e a mesma configuração, revisou a redação e a navegação. As traduções não passaram por revisão humana.

### [Linhas de pesquisa e temas](README.pt-BR.md) · 2026-12-31

A pessoa responsável pela pesquisa organizou os estudos que a Metasociology conduzia na época em quatro linhas de pesquisa. Cada linha pode abranger vários temas. [O terceiro tema](INDEX.pt-BR.md#topic-3) abrange as citações e a avaliação da pesquisa. Uma das questões é com que antecedência podemos identificar os artigos que estarão entre os mais citados.

O OpenAI Codex `gpt-6.3-astra` (`ultra`) editou as cinco versões e verificou os links. Em outra sessão do Codex, com o mesmo modelo e as mesmas configurações, o texto e os links foram revisados. As traduções ainda não passaram por revisão humana.

<a name="pt-br-game-theory"></a>

### [Teoria dos jogos e interação social](references/game-theory/README.pt-BR.md) · 2026-12-31

A partir do exemplo de punição apresentado em [O problema wom](references/wom-problem/README.pt-BR.md), vamos estudar como as escolhas individuais, ao se repetirem em toda a comunidade, podem transformá-la. Planejamos concluir o estudo desse quarto tema antes de iniciar a etapa principal do desenvolvimento da linguagem [wom](https://github.com/Metasociology/wom/blob/main/README.pt-BR.md).

A pessoa responsável pela pesquisa propôs o tema e aprovou o texto em coreano. O OpenAI Codex `gpt-6.3-astra` (`ultra`) redigiu o texto em coreano, traduziu-o para outros quatro idiomas e verificou os links. Em uma sessão separada do Codex, com o mesmo modelo e as mesmas configurações, foram comparadas as cinco versões. As traduções ainda não passaram por revisão humana.

### Revisão da introdução · 2026-12-30

Explicamos como verificamos se a conclusão muda quando alteramos uma premissa sem mudar os dados. Retomamos a pergunta final sobre a precisão com que podemos compreender uma sociedade que transformamos ao observá-la.

A pedido da coordenação da pesquisa, o OpenAI Codex `gpt-6.3-astra` (`ultra`) editou, traduziu e conferiu as cinco versões. O Anthropic Claude Code `claude-opus-5-6` (nível de esforço configurado como `high`) fez uma revisão à parte do tom e do sentido dos trechos alterados. A revisão foi editorial. Os resultados da pesquisa permanecem os mesmos.

### Como os quatro projetos se relacionam · 2026-12-30

Cada projeto parte de uma pergunta diferente. O inglês é o idioma padrão. A versão em coreano está em `.ko.md` e os endereços anteriores com `.en.md` mantêm o mesmo texto em inglês.

[Metasociology](https://github.com/Metasociology/.github/blob/main/profile/README.pt-BR.md) · [O problema wom](references/wom-problem/README.pt-BR.md)

OpenAI Codex `gpt-6.3-astra` (`ultra`) participou da edição, da tradução, da comparação das cinco versões e dos testes de navegação em sessões distintas. Outras sessões revisaram os textos e os links. Esta edição não apresenta novos resultados empíricos. As traduções ainda não passaram por revisão humana.

### [Programa de pesquisa Metasociology](README.pt-BR.md) · 2026-12-30

Para reproduzir uma regra de mensuração em outra linguagem, é preciso explicitar quais valores são aceitos e como as respostas são classificadas. A questão de projeto seguinte é como expressar essas condições junto com o resultado.

A pessoa responsável pela pesquisa definiu a ordem de leitura. Sessões distintas do OpenAI Codex `gpt-6.3-astra` (`ultra`) dividiram a descrição dos vínculos, a edição nos cinco idiomas e o controle de versões, e a revisão independente do texto final. A revisão abrangeu a correspondência com os exemplos, o sentido das traduções e os links. Não houve validação de novos resultados empíricos nessa revisão editorial.

<a name="pt-br-input-checks"></a>

### [Quantas vezes contamos a mesma entrada?](references/input-checks/README.pt-BR.md) · 2026-12-30

A pedido da pessoa responsável pela pesquisa, incorporamos os pareceres sobre os três temas. Ao distinguir os identificadores das trajetórias das entradas de cálculo, corrigimos a contagem das entradas distintas. Corrigimos uma exceção nas respostas sobre mudança na saúde e mantivemos as consultas SQLite para mostrar quando retornam valores fora do domínio. As conclusões sobre os estudos citados não mudaram.

OpenAI Codex `gpt-6.3-astra` (`ultra`) implementou o código, refez os cálculos, editou as cinco versões linguísticas e realizou as verificações próprias. Outra instância com a mesma configuração reuniu as versões. Uma instância revisora com a mesma configuração verificou a integração anterior da pesquisa sobre saúde, os exemplos de limites e suas traduções. Anthropic Claude Code `claude-opus-5-6` (`high`) apontou as entradas repetidas e as diferenças de rejeição e conferiu a versão integrada em Python. Já havia participado de revisões anteriores e a implementação levou esses resultados em conta. Essa revisão não incluiu a nova coletânea nem suas traduções. Não houve nova leitura dos artigos nem revisão acadêmica ou linguística humana.

<a name="pt-br-input-boundaries"></a>

### [Formato das respostas e contagem de pessoas](references/health-networks/README.pt-BR.md#input-boundaries) · 2026-12-30

A pedido do pesquisador, compararam-se as linguagens com entradas idênticas. Um vetor ou objeto na resposta sobre a mudança no estado de saúde podia interromper o cálculo em Python. As duas linguagens também tratavam nomes em branco de maneiras diferentes. Agora o tipo é verificado antes da consulta ao valor, e três regras de listas usam os mesmos caracteres. Os 573 resultados anteriores foram preservados. Os 192 novos casos avaliam apenas o tratamento das respostas.

OpenAI Codex `gpt-6.3-astra` (`ultra`) propôs a convenção, implementou as mudanças, redigiu as cinco versões linguísticas e fez a própria verificação. Outra instância com o mesmo modelo e a mesma configuração revisou as correções anteriores e a versão integrada em Python. Duas revisões do Anthropic Claude Code `claude-opus-5-6` (`high`) abordaram exceções e omissões nas implementações anteriores. Os novos exemplos e as traduções passaram pela verificação de quem os elaborou. Não houve revisão humana. Os resultados e comentários anteriores estavam disponíveis. Esses exemplos não reproduzem as estimativas empíricas.

### Transferência do repositório · 2026-12-28

Por decisão da pessoa responsável pela pesquisa, o repositório foi transferido para Metasociology. O OpenAI Codex `gpt-6.3-astra` (`ultra`) realizou a transferência, atualizou os links e os dados de citação, editou as cinco versões e fez as próprias verificações. Uma sessão de apoio com a mesma configuração examinou os links antes da transferência. Os resultados da pesquisa permanecem os mesmos.

### Abrangência da implementação e perguntas de pesquisa · 2026-12-28

Decidimos usar o tempo economizado com a automação das verificações para expressar a mesma pergunta de pesquisa em várias linguagens. O objetivo é implementar as regras centrais de cada estudo em todas as linguagens previstas sempre que possível. Por exemplo, quando é preciso criar um tipo específico para representar a ausência de resposta e quando um valor padrão pode confundi-la com zero?

Para cada regra, planejamos usar as mesmas entradas e os mesmos contraexemplos, registrar separadamente a implementação, a execução, a demonstração e a revisão em cada linguagem e justificar as lacunas. Mesmo que os resultados coincidam, a interpretação da fonte exige uma avaliação própria.

A pessoa responsável pela pesquisa definiu a orientação. OpenAI Codex `gpt-6.3-astra` (`high`) propôs o método de comparação, redigiu as cinco versões e revisou o próprio trabalho. A nova comparação ainda não foi realizada. Este registro não passou por revisão independente nem por revisão humana das traduções.

### Verificação e produtividade da pesquisa · 2026-12-28

Um dos objetivos de expressar em código as verificações que podem ser repetidas é examinar com rigor mais perguntas de pesquisa com tempo e recursos computacionais limitados. Por isso, decidimos avaliar a produtividade em conjunto com o alcance da verificação e a capacidade de detectar erros.

Na [pesquisa sobre redes de aconselhamento](examples/01-advice/README.pt-BR.md), um teste com valores esperados permite detectar se a resposta “ninguém” e a ausência de resposta foram ambas codificadas como zero. Para avaliar se a pergunta de indicação mede a relação de interesse, é preciso examinar sua redação e o contexto da pesquisa.

A comparação proposta aplica os mesmos critérios a perguntas de dificuldade semelhante. Registram-se o número de perguntas revisadas, os recursos computacionais utilizados e o tempo total, incluindo a revisão independente e as correções. Compara-se também a proporção de erros introduzidos deliberadamente que passam despercebidos. Cada pergunta conta uma única vez, mesmo que o cálculo seja repetido.

Ainda não se verificou se a escolha de modelos de IA e de níveis de esforço de raciocínio de acordo com cada função aumenta a produtividade.

A pessoa responsável pela pesquisa definiu o objetivo da avaliação. OpenAI Codex `gpt-6.3-astra` (`high`) propôs o procedimento de comparação, redigiu as cinco versões linguísticas e revisou o próprio trabalho. Este registro não passou por revisão independente nem por revisão humana das traduções.

### Documentação e índice · 2026-12-28

[README](README.pt-BR.md) · [INDEX](INDEX.pt-BR.md) · [documents.tsv](documents.tsv)

O pesquisador definiu o escopo da revisão editorial. O OpenAI Codex `gpt-6.3-astra` (`high`) editou as páginas iniciais e os índices temáticos em cinco idiomas e conferiu os caminhos dos arquivos e os resultados dos exemplos. Esta atualização passou apenas por verificação própria, sem revisão independente nem revisão humana das traduções. Os registros abaixo indicam o alcance da revisão de cada estudo. As verificações automáticas agora também conferem os links do índice.

<a name="pt-br-01"></a>

### 01 · Como contar uma resposta ausente?

**Decisão.** Separamos as respostas de cada pessoa das menções que recebe. C pode escolher ou não cada integrante entre A, B e D. São oito respostas possíveis. Não fazemos suposições sobre a probabilidade de cada uma.

**Verificação.** O [programa](examples/01-advice/check.py) compara o caso original, a resposta explícita “ninguém” de C, uma menção repetida de A a B e a rejeição de uma pessoa que cita a si mesma. Os 16 testes passaram nas quatro linguagens. Uma revisão separada, somente para leitura, comparou as oito respostas e mais três casos com os resultados esperados em cada implementação. Essas 44 verificações foram pontuais. Incluímos a mudança dos máximos de A e D na explicação.

**Limites.** Cada integrante do grupo fictício precisa de pelo menos uma linha. Indique outras pessoas do grupo ou use um único marcador `NONE` ou `UNKNOWN`. Misturas de nomes e marcadores e nomes de fora do grupo são rejeitados. A concordância dos programas não comprova relações reais.

**Participação.** Quem iniciou o projeto definiu a direção da pesquisa e as regras de publicação. O OpenAI Codex propôs o caso, implementou, traduziu e testou. Outra sessão do Codex revisou o raciocínio e os cálculos. Claude não participou. Ainda falta avaliação acadêmica externa.

OpenAI Codex · `gpt-6.3-astra` · A sessão principal passou de `high` para `ultra`. As três sessões de apoio usaram `ultra`.

**Questão em aberto.** Se apenas uma escolha for permitida, como registrar um vínculo sem menção? Primeiro vamos comparar as fontes originais e os pacotes estatísticos existentes.

<a name="pt-br-02"></a>

### 02 · A rede identifica tentativas de mediação?

[O segundo caso compara a figura do terceiro em Simmel com a centralidade de intermediação](examples/02-third-party/README.pt-BR.md). Uma pessoa pode ter tentado mediar um conflito e ter pontuação zero. O que a rede nos permite saber? [DOI · AI](examples/02-third-party/SOURCES.md#pt-br)

OpenAI Codex · `gpt-6.3-astra` · `ultra` · a sessão principal e cinco sessões de apoio.

<a name="pt-br-03"></a>

### 03 · [Capital social e redes](references/social-capital/README.pt-BR.md)

O pesquisador definiu o escopo. O OpenAI Codex selecionou as referências, conferiu trechos e resumos, traduziu, implementou e fez as verificações internas. Distinguimos duas correções de mesmo título pelo DOI e pelo ano. Python e SQLite coincidiram em seis cenários fictícios de grupos. Python e JavaScript coincidiram em duas explicações com observações idênticas. A revisão independente pelo Claude e por pesquisadores externos está pendente.

Falta conferir no texto do experimento de recomendação de contatos quais dados e unidades foram usados para medir a força dos laços. Por enquanto, consultamos o resumo.

**03** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · a sessão principal e três sessões de apoio · Python 3.12.10 · SQLite 3.49.1 · Node.js 24.14.0

<a name="pt-br-04"></a>

### 04 · [Quatro maneiras de interpretar uma relação](references/social-capital/readings.md#pt-br)

Acrescentamos dois capítulos e conferimos trechos de duas revisões antes conhecidas pelos resumos. Registramos duas citações de uma revisão como dados bibliográficos. Continuam em aberto as divergências no sentido das indicações na versão no prelo e no número de participantes. O OpenAI Codex conferiu os textos, implementou, traduziu e fez verificações internas. A revisão independente está pendente.

**04** · OpenAI Codex · `gpt-6.3-astra` · `ultra` · a sessão principal e três sessões de apoio · Python 3.12.10 / SQLite 3.49.1 · 32/32

<a name="pt-br-05"></a>

### 05 · [28 estudos e seus cálculos](references/social-capital/README.pt-BR.md)

A pessoa responsável pela pesquisa definiu o tema e delimitou o escopo do estudo. A sessão principal do OpenAI Codex e as três sessões de apoio utilizaram `gpt-6.3-astra` com o nível de esforço de raciocínio definido como `ultra`. As tarefas foram distribuídas entre as quatro sessões e incluíram a seleção da bibliografia, o cotejo das afirmações com as fontes, a elaboração dos exemplos, a implementação do código, a tradução e a revisão do próprio trabalho. Foram comparados os resultados dos cálculos em Python e JavaScript para 28 estudos e exemplos adicionais sobre indicações e correções. O catálogo identifica os trechos consultados. Na data da publicação inicial da versão 05, as revisões independentes do Claude e de pesquisadores externos ainda estavam pendentes.

Após a publicação da versão 05, o Anthropic Claude Code comparou a implementação com as fontes. O modelo `claude-fable-5-2` usou `max` na revisão inicial e `medium` apenas para interromper o trabalho e registrar o andamento da revisão. O modelo `claude-opus-5-6` usou `high` para ampliar a comparação, examinar contraexemplos e emitir o parecer final.

Dos 45 agentes auxiliares do Fable, apenas alguns entregaram resultados. Seus registros de leitura abrangeram 17 obras. Em 19 das 28 obras principais, as explicações e o código foram comparados com o texto original ou outra edição. O Fable fez a primeira comparação em 7 obras e o Opus, em 12. O Opus também conferiu 3 dos 11 casos adicionais. [05 · TSV](references/social-capital/studies/review-05.tsv) · [770b0fd](https://github.com/Metasociology/wom-research/commit/770b0fd)

<a name="pt-br-06"></a>

### 06 · [As teses mudam com os pressupostos?](references/social-capital/studies/claims/README.pt-BR.md)

Unidades, relações, pressupostos e contraexemplos de 28 obras foram ligados a regras executáveis. O OpenAI Codex fez a implementação, a tradução e as verificações internas. O Anthropic Claude Code revisou a versão de forma independente.

OpenAI Codex · `gpt-6.3-astra` · `ultra` · a sessão principal e seis sessões de apoio

Anthropic Claude Code · `claude-opus-5-6` · `high` · uma sessão sem agentes auxiliares

<a name="pt-br-07"></a>

### 07 · [120 argumentos de 28 obras](references/social-capital/studies/arguments/README.pt-BR.md)

Foram selecionados 120 argumentos de 28 obras. Para 84 argumentos, foram elaboradas novas regras em Python e JavaScript. Para 33, foram mantidas as regras existentes. Um argumento recebeu apenas uma explicação textual e, em dois casos, a avaliação ficou em aberto. O Anthropic Claude Code realizou a implementação e a tradução. Na primeira revisão, o OpenAI Codex avaliou os 120 itens com base nas fontes disponíveis para cada um. A segunda revisão se concentrou em questões específicas. A terceira abrangeu parte dos cálculos e da documentação da versão publicada `ea0727d`. Não há registro de revisão do conteúdo acadêmico ou das traduções por uma pessoa.

Anthropic Claude Code · `claude-opus-5-6` · `high` · uma sessão sem agentes auxiliares

OpenAI Codex · `gpt-6.3-astra` · `ultra` · Cada uma das três revisões da versão 07 contou com uma sessão principal e três de apoio. A terceira deu continuidade às sessões de apoio da segunda.

Após a terceira revisão, o Opus fez correções e acrescentou a implementação de R08 em Rattle. Na versão publicada `03535d7`, a sessão principal do Codex e uma sessão de apoio verificaram alguns cálculos, parte da documentação e o código de R08 compatível com Rust. Não recompilaram o Rattle nem refizeram a conferência integral das fontes.

**Correção dos créditos** · 2026-12-26 · `gpt-6.3-astra` · `ultra`

A sessão principal do OpenAI Codex e duas sessões de apoio conferiram o histórico de versões, os relatórios de revisão e as configurações das sessões. A sessão principal corrigiu os créditos nos cinco idiomas.

<a name="pt-br-08"></a>

### 08 · [Relações sociais e saúde](references/health-networks/README.pt-BR.md)

OpenAI Codex · `gpt-6.3-astra` · `ultra`

A pessoa responsável pela pesquisa escolheu o tema. A sessão principal selecionou as fontes, conferiu as evidências, projetou e implementou as regras, traduziu, fez correções e verificou a versão pública. As sessões auxiliares, com a mesma configuração, conferiram citações, elaboraram casos e compararam implementações. Na etapa final, três sessões se dedicaram, respectivamente, à comparação dos modelos de H20, à verificação de Rattle e Lean e à inspeção dos arquivos públicos, e à elaboração das notas por estudo em cinco idiomas.

Anthropic Claude Code · `claude-opus-5-6` · `high`

A revisão independente ocorreu em três rodadas, sem sessões auxiliares. Nas rodadas seguintes, confirmou-se o atendimento às 14 observações da primeira e às sete da segunda. Na segunda, foram consultados diretamente os textos ou as páginas pertinentes de 27 das 34 obras. Ficou pendente a conferência do corpo do texto de H06, H11, H17, H19, H32, H33 e H34. De H34, conferiu-se apenas o apêndice e, de H31, algumas páginas. Na terceira, foram reexaminados os métodos e resultados de H20 e as tabelas de H02, H05 e H15.

Após a última revisão, o Codex separou os testes relatados pelos autores de H20 dos cálculos com a fórmula impressa, acrescentou sete casos e documentou as diferenças no tratamento dos dados ausentes em H29. Foram testadas 33 regras com 1.171 casos em cada uma das oito linguagens. Conferiram-se as execuções salvas de Rattle e executaram-se novamente o subconjunto compatível com Rust e as provas em Lean. As correções e traduções passaram apenas por verificações internas. Não há registro de revisão acadêmica ou linguística por especialistas humanos.

<a name="pt-br-09"></a>

### 09 · [Distribuição das citações e períodos de observação](references/citation-opportunities/README.pt-BR.md) · 2026-12-27

Quem formulou a pesquisa propôs distinguir épocas e condições de acesso às publicações. O OpenAI Codex (modelo gpt-6.3-astra, nível de raciocínio ultra) ficou responsável por conferir as fontes, elaborar o exemplo hipotético, redigir e traduzir as cinco versões. Deduziu a igualdade agrupando os pares de artigos e conferiu o cálculo com todos os 3.900 vetores ordenados de números inteiros de comprimento 1–5, com elementos de 0 a 4 e soma positiva. Na função de integração, o OpenAI Codex, com a mesma configuração, ficou responsável por coordenar o escopo da publicação e as verificações de conjunto.

O mesmo revisor de IA, Anthropic Claude Code 2.1.358 (modelo claude-opus-5-6, nível de raciocínio high), fez as duas revisões independentes. Na versão CN-04, conferiu os cálculos, uma seleção de fontes primárias e a equivalência de sentido nos cinco idiomas. Na CN-04.1, confirmou a resolução dos seis pontos iniciais, reproduziu a tabela e a igualdade com cálculos próprios, voltou a conferir os trechos pertinentes das quatro obras e as traduções e pediu novos ajustes na interpretação e na atribuição das conclusões.

Na versão pública CN-04.2, o Codex esclareceu as duas notas da versão preliminar e as taxas de crescimento e separou os resultados das fontes da nossa interpretação. O Codex verificou as próprias correções, as traduções e a preparação dos arquivos públicos. Na data da publicação, essas mudanças ainda não tinham passado por nova revisão independente de IA nem por avaliação acadêmica ou de tradução por pessoas. Não reestimamos os resultados empíricos.

**CN-04.3** distingue o ano do artigo que cita na referência 4 do ano de publicação do artigo citado na referência 1. Esclarece a cobertura parcial de 2014, a exceção na área da saúde, a ausência de estimativas ajustadas nas humanidades e as duas curvas da figura 3. Para números reais não negativos, o critério de inclusão no subconjunto positivo é x > 0.

O OpenAI Codex (gpt-6.3-astra, nível de raciocínio ultra) conferiu as fontes, revisou as versões nos cinco idiomas e verificou os números e os links. Outra instância do Codex com as mesmas configurações conferiu novamente os períodos de observação, a figura 3 e o critério de positividade. O Anthropic Claude Code 2.1.358 (claude-opus-5-6, nível de raciocínio high), responsável pela revisão das duas versões preliminares anteriores, também cotejou o texto revisado com as fontes. Após essa revisão, incluímos na referência 4 o link para a versão preliminar pública. Não refizemos a estimação com os dados originais. Não houve revisão acadêmica nem de tradução por pessoas.

<a name="pt-br-10"></a>

### 10 · [A coautoria e o acoplamento bibliográfico revelam se os leitores tiveram contato com um artigo?](references/citation-networks/README.pt-BR.md) · 2026-12-27

**N4.2** · Os máximos entre coautores não permitem atribuir o mérito a uma única pessoa. Mesmo com o mesmo número de referências e vizinhos, a intermediação na rede de acoplamento pode mudar. Verificamos redes simuladas e um limite condicionado às estatísticas publicadas.

A pessoa responsável pela pesquisa definiu a direção do estudo. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu os artigos, elaborou os contraexemplos, programou os cálculos, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com o mesmo modelo e nível de raciocínio verificou N4.1 de forma independente e refinou o limite inteiro. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior das fontes e os cálculos simulados. O texto completo e os programas de N4.2 foram preparados depois. Não houve revisão acadêmica ou linguística humana. A verificação separada do Codex para N4.2 abrange os cinco textos, os exemplos e os links para as fontes.

<a name="pt-br-11"></a>

### 11 · [Artigos de autores de prestígio têm maior probabilidade de aceitação?](references/prestige-review/README.pt-BR.md) · 2026-12-27

**PV01.2** · A composição dos trabalhos aceitos, a taxa de aceitação entre as submissões e a percepção antes da avaliação são observações distintas. Variamos os denominadores e os casos de percepção para verificar as interpretações.

A pessoa responsável pela pesquisa definiu a direção. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu as fontes, calculou os exemplos, elaborou os contraexemplos, redigiu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações conferiu as tabelas e os cálculos de PV01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior das fontes e os exemplos. PV01.2 esclarece as divergências nos testes, as exclusões, a direção do viés por omissão de citações e a unidade de percepção. A verificação separada do Codex nesta versão abrange os cinco textos e a ligação com as fontes e o código. Não houve revisão acadêmica ou linguística humana.

<a name="pt-br-12"></a>

### 12 · [Um campo confidencial em branco significa que os comentários concordam?](references/editor-comments/README.pt-BR.md) · 2026-12-27

**EC01.2** · Distinguimos os denominadores de uso do campo e o tratamento dos campos em branco na concordância de conteúdo. Conferimos os limites do número de manuscritos com distribuições simuladas.

A pessoa responsável definiu a direção da pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu o artigo, elaborou as distribuições simuladas, implementou os programas, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações conferiu as contagens e os limites de EC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou os cálculos e a análise anterior da fonte. EC01.2 incorpora as etapas de codificação e a divergência nos percentuais publicados. A verificação separada do Codex abrange os cinco textos, a evidência e o código. Não houve revisão acadêmica ou linguística humana.

<a name="pt-br-13"></a>

### 13 · [As citações solicitadas a trabalhos do próprio parecerista são incorporadas com mais frequência?](references/citation-requests/README.pt-BR.md) · 2026-12-27

**RC01.3** · Conferimos quando mudanças de denominador ou classificação podem inverter a diferença de incorporação de citações solicitadas.

A pessoa responsável definiu a direção da pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a fonte, elaborou correções hipotéticas, implementou os cálculos, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações verificou CR01.1 e RC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior da fonte e os cálculos. RC01.3 esclarece as unidades de pedido e manuscrito, os limites de alterações e a direção das omissões. A verificação separada do Codex abrange os cinco textos, a ligação com a fonte e o código. Não houve revisão acadêmica ou linguística humana.

<a name="pt-br-14"></a>

### 14 · [As equipes que assinam em ordem alfabética são menores dentro da mesma área?](references/author-order/README.pt-BR.md) · 2026-12-27

**FC01.3** · Conferimos os limites da correlação residual conjunta e uma inversão de sinal dentro de uma área.

A pessoa responsável definiu a direção da pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a fonte, construiu as tabelas, implementou os cálculos, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações verificou FC01.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior. FC01.3 reúne a interpretação do tamanho da equipe, o intervalo sob ordenação aleatória e a condição de variação residual. A revisão separada do Codex abrange os cinco textos, a ligação com a fonte e o código. Não houve revisão acadêmica ou linguística humana.

<a name="pt-br-15"></a>

### 15 · [Os pareceristas concordam menos quando a avaliação bibliométrica é inconclusiva?](references/review-agreement/README.pt-BR.md) · 2026-12-27

**AM01.3** · Distinguimos a concordância entre pareceristas conforme a situação da avaliação bibliométrica do efeito da ausência de notas finais.

A pessoa responsável definiu a direção da pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a fonte, construiu os exemplos, implementou os cálculos, escreveu as cinco versões e fez a autoverificação. Outra instância do Codex com as mesmas configurações verificou AM01.1 e AM01.A05.1. Anthropic Claude Code `claude-opus-5-6` (high) revisou a análise anterior. AM01.3 distingue os dois grupos de referência do exemplo de notas ausentes. A revisão separada do Codex abrange os cinco textos, a ligação com a fonte e o código. Não houve revisão acadêmica ou linguística humana.

<a name="pt-br-ci"></a>

### CI · Verificações automáticas dos exemplos públicos

O responsável pela pesquisa solicitou a verificação automática dos exemplos públicos. OpenAI Codex `gpt-6.3-astra` (ultra) definiu o alcance, implementou os testes, redigiu as cinco versões e fez verificações locais próprias. A automação não avalia a validade acadêmica nem o sentido das traduções.

No Ubuntu 24.04 padrão, o [fluxo](.github/workflows/reproduce.yml) e o [programa](ci/check.py) verificam a navegação em cinco idiomas, os links internos, os índices de afirmações e seus esquemas. Os exemplos incluem comparações com Python, JavaScript, SQLite, Perl, NetworkX e Rust. Além da conferência dos registros salvos, o Lean 4.8.0 executa 26 teoremas, 566 cálculos e 5 variantes que devem ser rejeitadas. A [comparação entre linguagens](examples/cross-language/README.pt-BR.md#replay) exige novas execuções no Ubuntu, no Windows e no macOS, inclusive de R, Julia, C# e Java. As execuções anteriores do Rattle ficam fora dessa verificação. Nos links externos verifica-se apenas o formato. O sucesso depende do resultado de cada etapa no commit correspondente.

Outro revisor do OpenAI Codex com `gpt-6.3-astra` (ultra) repetiu as verificações de documentos e os 30 pontos de entrada dos exemplos em uma cópia isolada dos arquivos públicos. Conferiu a rejeição de entradas inválidas, a propagação de falhas e a configuração do fluxo. Essa revisão local não executou o fluxo do Linux, o actionlint nem o provador Lean. Do Lean, só foram conferidos os registros salvos. Não houve revisão humana.

[Python 3.12 · Linux x86-64](ci/requirements.txt) · `python3.12 -B ci/check.py documents` · `python3.12 -B ci/check.py studies` · `python3.12 -B ci/check.py core --ci` · `python3.12 -B references/health-networks/proofs/check.py --lean lean`

<a name="pt-br-18"></a>

### 18 · [Com que antecedência é possível identificar os artigos que terminarão no topo?](references/citation-ranks/README.pt-BR.md)

**R1.0** · A acurácia do grupo superior inicial foi separada da correlação de postos e foram verificadas as duas leituras impressas de 2007.

A orientação veio do responsável pela pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a literatura, elaborou e calculou os exemplos sintéticos, implementou os cálculos, redigiu as cinco versões e fez as próprias verificações. Outro Codex com as mesmas configurações conferiu as análises anteriores e suas revisões. Anthropic Claude Code `claude-opus-5-6` (high) revisou apenas as análises iniciais. O autor conferiu o texto integrado e o código executável. Não houve revisão acadêmica nem de tradução por pessoas. Outro revisor do OpenAI Codex com as mesmas configurações conferiu os valores impressos e as fontes dos dois artigos, os cálculos sintéticos e as cinco versões linguísticas. Também verificou os documentos e os 34 pontos de entrada dos exemplos na CI local com os arquivos públicos combinados. A reprodução com os dados originais e a execução remota ficaram fora da revisão.

<a name="pt-br-17"></a>

### 17 · [O custo de deixar passar uma citação muda a escolha do modelo?](references/citation-votes/README.pt-BR.md)

**V1.0** · A perda de classificação e os limites da votação foram reunidos em uma execução.

A orientação veio do responsável pela pesquisa. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a literatura, elaborou e calculou os exemplos sintéticos, implementou os cálculos, redigiu as cinco versões e fez as próprias verificações. Outro Codex com as mesmas configurações conferiu as análises anteriores e suas revisões. Anthropic Claude Code `claude-opus-5-6` (high) revisou apenas as análises iniciais. O autor conferiu o texto integrado e o código executável. Não houve revisão acadêmica nem de tradução por pessoas. Outro revisor do OpenAI Codex com as mesmas configurações conferiu os valores impressos e as fontes dos dois artigos, os cálculos sintéticos e as cinco versões linguísticas. Também verificou os documentos e os 34 pontos de entrada dos exemplos na CI local com os arquivos públicos combinados. A reprodução com os dados originais e a execução remota ficaram fora da revisão.

<a name="pt-br-16"></a>

### 16 · [Descobrir citações mais tarde pode mudar qual previsão acerta mais?](references/citation-window/README.pt-BR.md) · 2026-12-27

**CT01.3** · Para citações feitas em até três anos e identificadas mais tarde, distinguimos a regra da maioria no treinamento da melhor previsão constante após a correção.

A pessoa responsável pela pesquisa definiu o rumo. OpenAI Codex `gpt-6.3-astra` (ultra) conferiu a literatura, deduziu as fórmulas, preparou exemplos e código, redigiu as cinco versões e realizou as verificações internas. Outro Codex com a mesma configuração revisou CT01.1 e o esclarecimento temporal CT01.2. Anthropic Claude Code `claude-opus-5-6` (high) revisou as análises anteriores. CT01.3 reúne a janela de observação e as duas referências em um exemplo. O Codex responsável por esta edição verificou a edição, as traduções e as implementações. Não houve revisão acadêmica nem de tradução por uma pessoa.

<a name="pt-br-transfer"></a>

### Transferência do repositório · 2026-12-26

OpenAI Codex · `gpt-6.3-astra` · `ultra`

Por decisão da pessoa responsável pela pesquisa, o acervo e seu histórico foram preservados aqui. O projeto da linguagem e a pesquisa sobre redes de citação têm repositórios próprios. A sessão principal transferiu o repositório e atualizou os metadados de citação, a navegação e os links em cinco idiomas. Os cálculos e o escopo das revisões anteriores permanecem inalterados. A transferência passou por verificação interna.

[← wom-research](README.pt-BR.md)

---

### 비교 자료 / Tools / 比較資料 / Herramientas / Ferramentas

- [NetworkX · directed adjacency matrix](https://networkx.org/documentation/stable/reference/generated/networkx.convert_matrix.to_numpy_array.html) · [centrality](https://networkx.org/documentation/stable/reference/algorithms/centrality.html) · [optional check](examples/01-advice/compare_networkx.py)
- [igraph for R · degree](https://r.igraph.org/reference/degree.html) · [UCINET · Analytic Technologies](https://sites.google.com/site/ucinetsoftware/home)

| | NetworkX 3.6.1 | igraph / UCINET |
| --- | --- | --- |
| 한국어 | C의 가능한 응답 8가지 검산 완료 | 공식 문서만 확인, 실행 전 |
| English | Checked all 8 possible responses by C | Documentation only, no runs |
| 日本語 | Cさんの回答8通りを検算済み | 公式資料のみ、未実行 |
| Español | Se comprobaron las 8 respuestas posibles de C | Solo documentación, sin ejecutar |
| Português | As 8 respostas possíveis de C foram verificadas | Apenas documentação, sem execução |

`python examples/01-advice/compare_networkx.py` (optional · requires NetworkX)

### 실행 기록 / Run record / 実行記録 / Registro de ejecución / Registro de execução

| Component | Observed |
| --- | --- |
| OpenAI Codex · 01 · lead | `gpt-6.3-astra` · reasoning effort `high` at the start, then `ultra` |
| OpenAI Codex · 01 · three supporting sessions | `gpt-6.3-astra` · reasoning effort `ultra` |
| OpenAI Codex · 02 · lead and five supporting sessions | `gpt-6.3-astra` · reasoning effort `ultra` |
| OpenAI Codex · 03, 04, 05 · lead and three supporting sessions in each period | `gpt-6.3-astra` · reasoning effort `ultra` |
| OpenAI Codex · 05 · source checks, examples, implementation, translation and internal checks | `gpt-6.3-astra` · reasoning effort `ultra` in all four sessions |
| Anthropic Claude Code · review of 05 after publication · lead and 45 supporting agents launched | `claude-fable-5-2` · `max` · sources, bibliography and initial checks. Some of the agents returned notes covering 17 works, including 7 comparisons with the explanations and code. |
| Anthropic Claude Code · 05 · stop and handoff | `claude-fable-5-2` · `medium` · stopping work and recording progress only |
| Anthropic Claude Code · 05 · completion of review | `claude-opus-5-6` · `high` · checked earlier findings, compared further texts, tested counterexamples and issued the report |
| OpenAI Codex · 06 · lead and six supporting sessions | `gpt-6.3-astra` · reasoning effort `ultra` |
| Anthropic Claude Code · 06 · independent review, no supporting agents | `claude-opus-5-6` · `high` |
| Anthropic Claude Code · 07 · single session | `claude-opus-5-6` · `high` · implementation, translations, proofs, corrections, R08 in Rattle, self-checks and publication |
| OpenAI Codex · 07 · three reviews, a lead and three supporting sessions in each | `gpt-6.3-astra` · reasoning effort `ultra` |
| OpenAI Codex · 07 · post-publication check of `03535d7`, lead and one supporting session | `gpt-6.3-astra` · `ultra` · selected calculations, documentation and Rust compatibility. No new Rattle compilation. |
| OpenAI Codex · attribution correction · 2026-12-26 | `gpt-6.3-astra` · `ultra` · lead edited and checked the five versions. Two supporting sessions checked the attribution evidence and language consistency. |
| OpenAI Codex · 08 · lead and supporting sessions | `gpt-6.3-astra` · `ultra` · source and citation checks, research design, programming, translations, corrections, testing and release. The three final support assignments covered H20, ports and public file checks, and the study notes. |
| Anthropic Claude Code · 08 · three independent review rounds in one session, no supporting agents | `claude-opus-5-6` · `high` · source checks and counterexamples before the final revisions. |
| Evidence | Session metadata, independent review reports and commit messages. Inherited records are excluded. Resumed sessions can appear in more than one review. |
| Python / SQLite | 3.12.10 / 3.49.1 |
| Node.js / Perl | 24.14.0 / 5.38.2 |
| Windows PowerShell · Git for Windows with bundled Perl | `python examples/01-advice/check.py --perl "C:\Program Files\Git\usr\bin\perl.exe"` |
