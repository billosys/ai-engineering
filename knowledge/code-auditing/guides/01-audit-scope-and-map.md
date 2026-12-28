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

For a full audit read [scales](./03-scale-aware-auditing.md),
[concept discovery](./06-concepts-and-duplication.md) and
[local design and tests](./07-complexity-contracts-and-tests.md). Scan every
heading in [runtime checks](./08-runtime-and-boundary-checks.md) for
applicability before deep passes. Examine scattered decisions and tangled
functions even without a reported anomaly. A local question can use only its
relevant passages without producing repository-wide reports.

Choose a consequential effect, such as restoring state, and trace backwards to
suppliers and forwards to consumers. Select alternate entrypoints and failure
boundaries from the map. For each pass identify applicable concerns and exact
design, domain idiom/anti-pattern and testing passages. Read the selected
runtime concern section and those passages before examining that pass. Carry each applicable required specialist hunt to a
bounded pass or record its remaining work. Follow the actual skill entrypoints
and assignment requirements. Progressive selection does not waive required
reads. Reopen applicability when a new boundary or concern appears.

If a sibling is absent, look for a resolvable source checkout or framework
copy. If none is available, obtain the guidance or disclose uncovered work
before claiming guidance-grounded completeness. Unsupported languages still
receive common checks. Record the specialist questions left open.

## Record and resume

Keep source, concept and concern coverage separately. The
[record](../templates/audit-record.md) links them without requiring a cell for
every combination. Record pinned scope, inspected bounds, exact guidance read,
alias paths, decisions, evidence, exclusions and next action. Split large work
into named passes. A pass can cover several concepts and a concept can cross
several passes. Mark checked only with inspected bounds and evidence, absent
only with the reason the concern cannot apply, and unknown when evidence is
missing. Name the remaining question, next source or location, guidance and
owner/action. Stop a bounded pass when its promised questions have evidence
or named gaps. Full completion reconciles all applicable source, concepts
and concerns. A sample, file count or Cartesian table cannot establish it.

On resume recheck revision and local changes, reopen affected evidence and
reload the precise selected passages. If the scheduler alias remains untraced,
keep that pass open even if its source files were visited. Reconcile source
bounds, concepts and applicable concerns before claiming completion. Unknowns
remain visible and an incomplete audit is labelled incomplete.

For a full audit write `workbench/<DATE>-audit-index.md`,
`workbench/<DATE>-audit-results-<slug>.md` per audited language and
`workbench/<DATE>-audit-modernization-synthesis.md`. Use the captured date and
language or tool slug. For an unsupported language use a stable
project/dialect-derived slug instead of a nonexistent skill name. The index links reports, maps boundaries and coverage,
lists detected languages and specialist gaps, records architecture sources and
counts findings by severity. See [report shape](./02-findings-and-severity.md).

Keep source unchanged during diagnosis. Run only authorised checks with
understood effects. Record commands, scope and limits, including failed or
unavailable checks. Findings and repair recommendations do not authorise edits.
