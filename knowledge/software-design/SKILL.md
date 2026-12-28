---
name: software-design
description: >-
  Use when designing or refactoring software and deciding whether a block
  should become a function, especially when it has only one caller. Compare
  the caller's understanding, the helper's contract and observable effects.
license: MIT
metadata:
  version: "0.1.0"
---

# Software design

When considering extraction, ask what the caller can safely forget after
naming the block, and what it must still know to call it correctly.

Read [Function decomposition](./guides/01-function-decomposition.md) for a
worked choice about a private helper, a behaviour change at a boundary, and a
counterexample involving a consuming operation. A local refactoring question
can be answered locally without opening an audit or project.

[Version history](./version-history.md)
