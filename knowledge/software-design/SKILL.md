---
name: software-design
description: >-
  Use when designing or refactoring software. Decide on function extraction,
  complexity, responsibilities, names, descriptions, docstrings and tests,
  identity, equality, units and valid models, shared rules, architecture
  and boundaries. Reason about atomic state, retries, delivery recovery
  and mixed-version evolution. Compare policies and caller promises.
license: MIT
metadata:
  version: "1.0.0"
---

# Software design

## Local function decisions

When considering extraction, ask what the caller can safely forget after
naming the block, and what it must still know to call it correctly.

Read [Function decomposition](./guides/01-function-decomposition.md) for a
worked choice about a private helper, a behaviour change at a boundary, and a
counterexample involving a consuming operation. A local refactoring question
can be answered locally without opening an audit or project.

Read [Complexity and responsibility](./guides/02-complexity-and-responsibility.md)
when branches, flags or mixed effects make a function hard to reason about.
Compare guards, explicit operations and private helpers with keeping a
cohesive reader together.

Read [Names as promises](./guides/03-names-as-promises.md) when names,
descriptions, tests or callers may have drifted from a function's behaviour.
Trace the approved contract and observable effects before deciding what to
repair.

## Models and shared rules

Read [Identity and equivalence](./guides/04-identity-and-equivalence.md) when
equal values, repeated events or ordering suggest a shared model. Trace the
caller’s observation and ownership before choosing a key or abstraction.

Read [Units and valid models](./guides/05-units-and-valid-models.md) when
numbers cross unit boundaries, precision can be lost, or individually valid
fields may form an invalid combination. Trace conversion and confirmation
before choosing a representation.

Read [Finding shared rules](./guides/06-finding-shared-rules.md) when a policy
change may affect differently named code, or similar implementations may
express separate rules. Trace the effects and owners before choosing what to
share.

Read [Choosing a shape](./guides/07-choosing-a-shape.md) when comparing
local decisions with durable intake and delayed work. Which promise must
the caller receive, and what evidence would change the choice?

Read [Boundaries and knowledge](./guides/08-boundaries-and-knowledge.md) when
a module exposes policy or storage details. Who owns the decision, and which
knowledge must callers retain?

## Failure and evolution

Read [Atomic admission](./guides/09-atomic-admission.md) when concurrent
requests, retries or lost replies put state and identity promises at risk.

Read [Delivery and recovery](./guides/10-delivery-and-recovery.md) when a
committed operation owes an external effect or pending work may stall.

Read [Evolving under overlap](./guides/11-evolving-under-overlap.md) when
old and new versions share data and rollback depends on what they can read.

[Version history](./version-history.md)
