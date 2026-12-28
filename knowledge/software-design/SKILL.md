---
name: software-design
description: >-
  Use when designing or refactoring software and deciding whether a block
  should become a function, especially when it has only one caller. Compare
  the caller's understanding, the helper's contract and observable effects.
  Evaluate interacting flags, local state and responsibilities when judging complexity.
  Trace stale names, docstrings and tests against behaviour and caller contracts.
license: MIT
metadata:
  version: "0.3.0"
---

# Software design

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

[Version history](./version-history.md)
