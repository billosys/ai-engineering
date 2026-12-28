# Findings and severity

Use one report per audited language and link it from the index. Summarise what
is solid, the dominant evidenced risks and the architecture context used or
missing. Include the source map, scale and concern coverage, findings by
applicable category, highest severity first, coherence observations, cross-cutting links and bounded negative
evidence. See [scope](./01-audit-scope-and-map.md) for output paths.

## Decide what the evidence supports

An observation says what was seen. A hypothesis proposes an explanation. A
finding connects a demonstrated consequence to a violated contract or concrete
burden. A disputed requirement remains a question for its owner. Preserve
competing accounts and identify the observation that would decide between them.
A green test establishes only the behavior it actually checks.

For each finding record a stable ID such as ENGINE-001, severity, specific
`path:line` or range, scale, category, trigger, consequence, evidence and a
plausible alternative. State the check that could disprove the finding and a
concrete repair direction. For architectural findings cite the defining boundary
and representative sites. Assign one root ID where a cause crosses languages.
File it with the root cause and cross-reference it from other reports.
The index links each language report, its severity counts and root IDs.
Link the concrete witness and its limits from each finding.

Use Blocker for a shipped bug, unsoundness, data loss, security exposure or
unrecoverable failure. High denotes realistic correctness risk. Medium covers
demonstrated reliability, observability, understanding, testing or change
burden. Low covers small local maintainability or wording costs. Explain the
choice by consequence and exposure. Do not use severity to hide uncertainty.

Coherence observations name the differing rules and representative lines.
Promote them to findings when a concrete consequence is supported. Similarity
alone cannot establish shared ownership. See
[concept discovery](./06-concepts-and-duplication.md).

## Negative evidence

Record the check, source bounds, result and remaining unknowns. For example,
checking every restore caller at a pinned revision may show no second restore
path in that scope. It says nothing about an uninspected scheduler. Include
negative evidence that protects useful code from churn. No minimum count is
required. A generic assurance that everything looks fine carries little weight.
