---
name: code-auditing
description: >-
  Diagnose code quality across concepts, languages and scales. Trace effects
  and dispersed policies, test competing explanations, record bounded coverage
  and actionable findings, and hand accepted diagnosis to separately authorised
  hardening work.
license: MIT
metadata:
  version: "2.0.0"
  hermes:
    tags: [ai-engineering, audit, code-review, verification]
    category: meta-skills
---

# Code auditing

Begin with an unexpected effect or a consequential operation whose risks you
have yet to establish. Trace its inputs and consumers. Keep the audit
diagnosis-only, and disclose the limits of the evidence.

- [Start or resume](./guides/01-audit-scope-and-map.md) to map source, concepts
  and selected guidance before each pass.
- [Find concepts and duplication](./guides/06-concepts-and-duplication.md) when
  rules may live under different names.
- [Inspect local design and tests](./guides/07-complexity-contracts-and-tests.md)
  for mixed effects, stale promises or weak oracles.
- [Trace runtime and boundaries](./guides/08-runtime-and-boundary-checks.md)
  for system consequences and operational risks.
- [Cover scales](./guides/03-scale-aware-auditing.md) and
  [report findings](./guides/02-findings-and-severity.md) with evidence.
- [Synthesise](./guides/04-modernization-synthesis.md) and
  [hand off](./guides/05-audit-to-hardening-handoff.md) accepted diagnosis.

For a local question, select the relevant passage and inspect the caller.
A full audit must account for all applicable source, concepts and concerns.
Software-design supplies judgment, domain skills supply language facts, and
testing supplies proof techniques. Resolve missing guidance or disclose gaps.

See the [resume trace](./examples/01-resume-note-trace.md) and
[record template](./templates/audit-record.md).
[Version history](./version-history.md)
