# wom-research · 공동 연구 규칙 / Working agreement

Browse [the index](INDEX.md) or read [documents.tsv](documents.tsv) at the same revision. Each row identifies one entry by its repository-relative directory. Follow the language column for the guide or, for a code-only example, the program. Optional columns point to a claim table or input and a check script. A blank field makes no assertion about coverage. Read the guide and dependencies before running code. Preserve document IDs and check all five routes after moving a file.

[English](CONTRIBUTING.md#en) · [한국어](CONTRIBUTING.md#ko) · [日本語](CONTRIBUTING.md#ja) · [Español](CONTRIBUTING.md#es) · [Português (Brasil)](CONTRIBUTING.md#pt-br)

Codex and Claude use this one agreement. Keep the project name lowercase. Explain reasoning and uncertainty in the researcher's language. Read the relevant README, [research record](RESEARCH.md), [license scope](LICENSING.md) and latest task handoff first. For owner sessions, consult `private/next.md` if present locally. Keep its contents private.

### 역할 전환 / Role assignment

- The researcher's latest assignment controls this task. Either tool can implement or review. A new assignment supersedes an old handoff. “역할 교대” swaps the last confirmed pair. Without a known pair, ask only which role is missing. A topic alone starts source mapping and analysis. Never assume another model participated or send material to it without authorization.
- Check the worktree, branch, outstanding changes and existing PR before edits. Preserve other sessions' work. State scope, owner, plan and acceptance test. Coordinate one writer per file. Record changes of plan and what evidence prompted them.
- **Implementer** translates the claim and prepares reproducible examples. **Reviewer** works read-only on an identified revision, derives expectations independently, looks for counterexamples and reports evidence. Keep self-checks distinct from separate review. Reproduce findings before fixing. Human decisions and unresolved differences stay visible.
- At handoff give the topic, target commit, assigned roles, relevant files, commands, results, known limits and next question. Put public evidence in the research record or PR and keep unpublished notes outside Git. Never infer completion or approval.

### 주제 하나를 받았을 때 / One research topic

1. Break the topic into specific claims. Distinguish primary sources, later interpretations, the researcher's own reading and AI proposals. Check exact editions and pages. A citation alone does not establish a derivation.
2. List units, relations, time, direction, boundary, assumptions, missing values, measurement choices and rival readings. Mark which parts can be calculated, proven conditionally, tested empirically or require interpretation.
3. Inspect existing research software and statistical libraries first. Record versions, defaults, licensing and source links. Use synthetic inputs. Compare multiple languages under the same assumptions with a worked example, boundary case and counterexample. Explain mismatches. Never treat majority agreement as proof.
4. Keep each study's explanation, fixtures, implementations and checks together. The current repository hosts comparative research. Keep comparative cases here. Language design belongs in [wom](https://github.com/Metasociology/wom) and citation-network experiments in [Black Box et al.](https://github.com/Metasociology/black-box-et-al). Check the target repository and assigned role before making changes.
5. Keep Korean, English, Japanese, Spanish and Brazilian Portuguese public explanations aligned. Lead with the research question and a readable example. Disclose who proposed, chose, implemented, translated, reviewed and verified the work. For every public batch or change, record the revision, provider, tool, exact model ID and reasoning effort for each lead, supporting and reviewing session, with roles, work actually performed, evidence and review status. Split entries when assignments or settings change. Verify against run metadata or the reviewer's report. Never infer settings from a plan name, request or another session. If evidence is unavailable, name the missing field and the reason. Never publish private logs or identifiers. Keep model IDs and effort values identical across locales. Check each translated attribution and the linked research record before publishing. For academic translations, check domain usage in sources from each language community, align definitions, units, direction, uncertainty and claims, and identify any review still pending. Distinguish AI review from human review.
6. Before publication verify source rights, all tracked files, author metadata, rendered links, test results and the public diff. Never publish private course records, raw notes, identifiers, correspondence, machine paths, prompts or secrets. Do not publish someone else's work under our license. Use the existing branch/PR where applicable, avoid redundant CI, respect repository protections and verify the delivered revision.

## Coauthorship and bibliographic coupling

Start with the [study](references/citation-networks/README.md), [claims](references/citation-networks/claims.json) and [schema](references/citation-networks/schema.json). Use N4.2 and preserve the distinction between synthetic networks and the conditional bound. Unknown exposure is never zero by default. From the repository root run `python -B references/citation-networks/check.py` and `node references/citation-networks/crosscheck.mjs`. Expect N4-D 1606 1561 and the JavaScript confirmation for N4-B and N4-D. The Python checks reject disconnected closeness and infeasible citation totals. Do not infer the original figure’s time window or reader behavior from these tests.

## Prestige and peer review

Use [PV01.2](references/prestige-review/README.md) and its [claim index](references/prestige-review/claims.json) and [schema](references/prestige-review/schema.json). Run `python -B references/prestige-review/check.py` and `node references/prestige-review/crosscheck.mjs`. The independent check reports PV-A PV-B PV-C OK. Python also tests invalid counts, flags and scores. Keep recognition events distinct from people. All assignments and scores in these examples are synthetic.

## Confidential reviewer comments

Read [EC01.2](references/editor-comments/README.md), its [index](references/editor-comments/claims.json) and [schema](references/editor-comments/schema.json). Run `python -B references/editor-comments/check.py` and `node references/editor-comments/crosscheck.mjs` for EC-U, EC-C and EC-M. The bounds are attainable under the stated margins. The two assignments are synthetic. The Python checks reject infeasible counts and categories. Do not equate a blank field with an observed second text or a recommendation with a decision.

## Citation requests in peer review

Use [RC01.3](references/citation-requests/README.md), its [index](references/citation-requests/claims.json) and [schema](references/citation-requests/schema.json). Run `python -B references/citation-requests/check.py` and `node references/citation-requests/crosscheck.mjs` for CR-U, CR-S and CR-M. Keep S minus I, reports, requests and manuscripts distinct. Python rejects invalid budgets and zero denominators. The change limits are hypothetical and do not estimate the number of errors.

## Alphabetical order and team size

Read [FC01.3](references/author-order/README.md), its [index](references/author-order/claims.json) and [schema](references/author-order/schema.json). Run `python -B references/author-order/check.py` and `node references/author-order/crosscheck.mjs`. FC-Q assumes distinct ranks and uniform permutations. FC-P requires a single complete partition and positive residual variances. FC-W uses synthetic counts. A negative pooled correlation does not determine each field's sign. The checks reject a negative cell and a constant residual. The original article and data deposit have distinct citations.

## Agreement between reviewers

Read [AM01.3](references/review-agreement/README.md), the [index](references/review-agreement/claims.json) and its [schema](references/review-agreement/schema.json). Run `python -B references/review-agreement/check.py` and `node references/review-agreement/crosscheck.mjs`. AM-N separates a totals discrepancy from missing peer grades. AM-R compares two reviewers within each rating group. AM-K switches to two evaluation methods with binary synthetic grades. Undefined kappa is distinct from zero. Python rejects negative and fractional counts. The checks do not reconstruct individual assessments.

## Citation windows and delayed discovery

Read [CT01.3](references/citation-window/README.md), [claims](references/citation-window/claims.json) and the [schema](references/citation-window/schema.json). Run `python -B references/citation-window/check.py` and `node references/citation-window/crosscheck.mjs`. CT-W keeps the citation event within three years even if evidence arrives later. CT-J assumes fixed predictions and only newly documented positives. CT-P changes 13 labels in each of two synthetic 200-paper cases. Expect 125 or 151 model successes against 125 for always cited. Reject infeasible counts and noninteger inputs. The threshold does not estimate actual omissions.

## Citation markers and voting

Read [V1.0](references/citation-votes/README.md), [claims](references/citation-votes/claims.json) and the [schema](references/citation-votes/schema.json). From the root run `python -B references/citation-votes/check.py` and `node references/citation-votes/crosscheck.cjs`. V-L assumes a shared positive count and a strict win. V-K fixes one compatible set of margins. V-J compares two synthetic joint tables. Expect opposite loss gaps of +5/2 and −5/2. Python rejects invalid margins. Joint predictions on the actual test are unknown.

## Early identification and rank correlations

Read [R1.0](references/citation-ranks/README.md), [claims](references/citation-ranks/claims.json) and the [schema](references/citation-ranks/schema.json). From the root run `python -B references/citation-ranks/check.py` and `node references/citation-ranks/crosscheck.cjs`. R-G compares correct classifications against predicting outside the top group. R-F keeps assignments fixed. R-P checks two years at a time with fixed marginals. Expect 0/72 fixed and 34/72 or 36/72 after separate matches. R-B distinguishes two exclusion directions. Python rejects decreases and changed margins. The examples are synthetic.

## Reproducing and extending a comparison

- Read [the comparison](examples/cross-language/README.md#replay), its [registration schema](examples/cross-language/registry.schema.json) and [execution profiles](ci/checks.json). The old [design link](examples/nine-languages/README.md#design) is a compatibility route. Keep the original edition, fixture hashes and index intact.
- Use `python -B ci/check.py core` for live comparisons. Repeat `--language NAME` for an explicit subset. `--ci` requires the host profile. Missing implementations, interpreter failures and mismatches are distinct from expected domain rejections. Observation-only cases do not enter the scored denominator.
- Register each new topic by its full positive decimal ID. Supply a batch generator, cases and one or more implementations. Extend the [rule index](examples/cross-language/index.tsv), registration and profiles together. Each source must be registered. A new batch needs only the languages it uses. Preserve released denominators when extending studies.
- Add checks to [documents.tsv](documents.tsv). Standalone check scripts, crosschecks and test modules are discovered under examples and references. Register auxiliary scripts in [checks.json](ci/checks.json). Run `python -B ci/check.py studies` and `python -B ci/check.py documents` with the documented dependencies. The combined `examples` command covers core and studies. The Lean invocation remains separate.
- `edition-321f5eb.json` freezes data for the original comparison. [The study baseline](ci/edition-e1075d5.json) records its predecessors' required routes and delegated checks under the current paths. A fixed count in a health or network study or a study schema belongs to that particular edition. Register a new study version separately rather than weakening those assertions. Optional mutation scripts and their historical samples are not registry-wide checks.
- The exchange format is one JSON array `["topic/rule", arguments]` per line. Return an object with `s` equal to `ok` and a value `v`, or `s` equal to `reject` for an explicit input violation. Python and JavaScript resolve a short name only under the module's declared `TOPIC` string. For new code, define a distinct `DomainError` subclass. Older adapters recognize only documented error types and messages. Use an exit failure or `error` for internal failures.
