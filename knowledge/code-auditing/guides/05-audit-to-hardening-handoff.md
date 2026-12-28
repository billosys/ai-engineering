# Audit to hardening handoff

Diagnosis ends with evidence and a proposed direction. Do not modify, stage
or commit source during the audit. A separately authorised design or hardening
round owns repairs and its own validation gates.

In the index or an existing planning record, link the dated index, language
reports and synthesis. Group work by root cause and implementation owner, with
Blocker and High first. Keep unrelated causes separate. Each item cites the
finding ID, file and line, severity, scale, proposed direction, affected
boundaries and required validation. Identify tests needed before a change,
compatibility work and behavior changes needing approval. Carry negative
evidence that argues against unnecessary changes.

Load [testing discipline](../../testing/guides/01-testing-discipline.md) for
behavioral proof and [validation gates](../../testing/guides/03-validation-gates.md)
for repository-native checks. Use coverage hardening when an agreed threshold
or identified coverage task calls for it. Prefer independent expected values
and real integration paths. Do not weaken tests or hide failures.

Before handoff, reconcile source, concept and concern coverage. Verify IDs,
locations, root links, limits and compatibility classification. Name gaps and
their owners. Preserve the diagnosis and the authority boundary even when a
repair seems obvious.
