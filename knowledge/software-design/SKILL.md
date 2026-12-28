---
name: software-design
description: >-
  Use when designing or refactoring software. Decide when to extract a
  function, manage complexity and responsibility, check names against caller
  contracts, descriptions, docstrings and tests, or model identity, equivalence,
  units and valid values across consumers.
license: MIT
metadata:
  version: "0.5.0"
---

# Software design

## Which decision are you facing?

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

Read [Identity and equivalence](./guides/04-identity-and-equivalence.md) when
equal values, repeated events or ordering suggest a shared model. Trace the
caller’s observation and ownership before choosing a key or abstraction.

Read [Units and valid models](./guides/05-units-and-valid-models.md) when
numbers cross unit boundaries, precision can be lost, or individually valid
fields may form an invalid combination. Trace conversion and confirmation
before choosing a representation.

[Version history](./version-history.md)
