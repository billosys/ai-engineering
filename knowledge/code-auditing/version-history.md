# Code Auditing Version History

## Version 2.0.0 - 2026-12-28

Replace quota-based, language-restricted passes with progressive source, concept and concern coverage. Teach discovery, falsification, reporting and resumable handoff across scales, with a mixed-language trace and reusable record.

Add discovery probes for competing vocabularies, defaults, calculators and
test populations. Separate hold enforcement from current retention.

## Version 1.1.1 - 2026-09-06

Placed the skill version inside entrypoint metadata for compatibility with the skill-creator frontmatter validator.

Updated the component entrypoint to reflect that code-auditing now ships both
inside `collaboration-framework.zip` and as standalone `code-auditing.zip`.

## Version 1.1.0 - 2026-09-05

Split the former CODE-AUDIT guide into five focused guides:
`01-audit-scope-and-map.md`, `02-findings-and-severity.md`,
`03-scale-aware-auditing.md`, `04-modernization-synthesis.md`, and
`05-audit-to-hardening-handoff.md`. The old CODE-AUDIT path was renamed with
Git history to `01-audit-scope-and-map.md` and is no longer a live route or
package entry.

## Version 1.0.1 - 2026-09-04

Normalized the component history into this sibling file for Arc08 Slice05.
The audit guide remains unsplit in this slice; its former embedded history is
preserved below as component lineage. Future changes to `SKILL.md`, `guides/`,
`templates/`, or `examples/` for this component should be recorded here.

## Code Audit Lineage

### Version 1.1 - 2026-08-27

Added the multi-scale audit model: audit mapping, explicit scale coverage from
line/function through workspace/monorepo, stable finding IDs, scale labels on
findings, architecture/coherence and modernization categories, coherence
observations, and the evidence-backed modernization synthesis.

### Version 1.0 - 2026-04-23

Initial version. Added the whole-repo, per-language code audit prompt with
language detection, skill-backed review, severity-graded file:line findings,
top-level index, and diagnosis-only stance.
