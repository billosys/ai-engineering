---
name: agent-coordination
description: |
  Component framework/operational skill for deciding what to keep in the main
  context and what to delegate to subagents. Use when planning multi-agent work,
  installing a delegation policy into local instructions, or checking whether a
  lookup task can be delegated without outsourcing design judgment.
license: MIT
metadata:
  version: "2.0.1"
  hermes:
    tags: [ai-engineering, collaboration, subagents, delegation]
    category: meta-skills
---

# Agent Coordination

Use this component when a task may benefit from subagents, parallel lookup, or
explicit multi-agent coordination. It owns the boundary between lookup work,
which can be delegated, and thinking/edit/review judgment, which stays in the
main context outside explicitly authorized Autonomous Mode.

CDC co-authors the design with the Operator and turns it into worked implementation
guidance. CC independently evaluates that guidance, implements and may improve
recommended approaches within the agreed contract using source, constraints and
evidence. CDC also owns review by default. CRC owns routine review and subsequent
slice preparation in the Three-Contributor Workflow,
enabled explicitly by the Operator or selected by CDC within authorized
Autonomous Mode. These are assigned contributor contexts, not
permission to outsource judgment to lookup subagents. For canonical roles,
authority, and transitions, read the
[methodology](../engineering-methods/guides/01-engineering-methodology.md#roles-and-shared-invariants).
The Operator-selected One-Contributor Workflow keeps design, implementation,
and self-review in one context without fictional role handoffs or automatic
delegation. Existing independent-review requirements still apply.

In Operator-authorized [Autonomous Mode](../engineering-methods/guides/01-engineering-methodology.md#autonomous-mode),
CDC may assign implementation and independent review to contributor subagents,
select or change the arrangement, and retain integrated accountability. Load the
mode definition, mandatory Operator role/model/relevant-settings approval and the
contributor packet requirements below. Default to one implementer and one
independent reviewer, justify extra contexts and keep mutation ownership explicit.
This exception does not turn lookup returns into acceptance or waive independent
verification.

Read only the guide needed for the work:

- [When To Delegate](./guides/01-when-to-delegate.md) - the
  thinking-versus-lookup boundary, serial thinking, parallel lookup, and
  delegation decision rule.
- [Context Packets](./guides/02-context-packets.md) - self-contained lookup
  packets that gather evidence without smuggling design decisions into the
  delegated task.
- [Result Integration](./guides/03-result-integration.md) - parent-context
  inspection, evidence checking, contradiction handling, and final integration.
- [Anti-Patterns](./guides/04-anti-patterns.md) - thinking delegation, vague
  handoffs, summary trust, speed-over-quality pressure, buried boundaries,
  context starvation, and acceptance by formatting.

This is a component entrypoint for the collaboration framework. It is included
inside `collaboration-framework.zip` as routed dependency material and also
ships as the standalone `agent-coordination.zip` package.

Component history lives in [version-history.md](./version-history.md).
