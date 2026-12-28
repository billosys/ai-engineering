# Audit scope and map

Start with an ordinary anomaly, such as a doubled event, or choose a
consequential operation such as restoring state when no symptom is known.
Ask what a caller observes and what would make that observation wrong.
Trace backwards to inputs and policy, then forwards through effects and
consumers. Search hits are leads. Follow the code before calling them defects.

## Establish the population

Pin the revision and record local changes, scope, authority and available
evidence. Capture the actual date with `date +%Y.%m.%d`. Read the root README,
current instructions and referenced current architecture or design material.
Record where you looked and what was missing. Missing architecture limits the
map or leaves a question. Report a defect only when a consequence is evidenced.

Inventory actual files, manifests, build targets, test and CI configuration.
Use tracked and relevant untracked source, including hidden configuration.
Inspect content and manifest dialects and runtimes rather than inferring them
from extensions. Identify first-party source, generated and vendored material,
dependencies, fixtures and outputs. Record exclusions and inspect the boundaries
where first-party code consumes generated or external material.

Discover available language and tool skills from the current catalog or
resolvable source entrypoints, including multiple dialects and multiple
entrypoints in one directory. Do not restrict discovery to a fixed language
list. A language without specialist guidance still receives common correctness,
boundary, test and system checks. Record the specialist questions left open.

## Select and read before each pass

Map packages, executables, modules, tests and cross-language contracts.
Separately map concepts, their owners, aliases, representations and consumers.
For each pass select the applicable concerns and exact design and domain
passages. Read those passages before examining the pass. Follow the actual
skill entrypoints and anti-pattern routes. If a sibling is absent, look for a
resolvable source checkout or framework copy. If none is available, obtain the
guidance or disclose the uncovered work before claiming guidance-grounded
completeness. Required assignment reads remain binding.

Use [concept discovery](./06-concepts-and-duplication.md),
[local design and tests](./07-complexity-contracts-and-tests.md) and
[runtime checks](./08-runtime-and-boundary-checks.md) as needed. Use
[scale coverage](./03-scale-aware-auditing.md) for a full audit. A small local
diagnosis can stay local and need not produce repository-wide reports.

## Record and resume

Keep source, concept and concern coverage separately. The
[record](../templates/audit-record.md) links them without requiring a cell for
every combination. Record pinned scope, inspected bounds, exact guidance read,
alias paths, decisions, evidence, exclusions and next action. Split large work
into named passes. A pass can cover several concepts and a concept can cross
several passes.

On resume recheck revision and local changes, reopen affected evidence and
reload the precise selected passages. If the scheduler alias remains untraced,
keep that pass open even if its source files were visited. Reconcile source
bounds, concepts and applicable concerns before claiming completion. Unknowns
remain visible and an incomplete audit is labelled incomplete.

For a full audit write `workbench/<DATE>-audit-index.md`,
`workbench/<DATE>-audit-results-<slug>.md` per audited language and
`workbench/<DATE>-audit-modernization-synthesis.md`. Use the captured date and
language or tool slug. The index links reports, maps boundaries and coverage,
lists detected languages and specialist gaps, records architecture sources and
counts findings by severity. See [report shape](./02-findings-and-severity.md).

Keep source unchanged during diagnosis. Run only authorised checks with
understood effects. Record commands, scope and limits, including failed or
unavailable checks. Findings and repair recommendations do not authorise edits.
