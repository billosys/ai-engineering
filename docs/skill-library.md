# Skill Library

The skill library is the collection of Markdown skill packages and guide
material in [`knowledge/`](../knowledge/), plus the
[`collaboration-framework`](../knowledge/collaboration-framework/SKILL.md) entrypoint. Each installable skill has
a skill entrypoint file and package target; the detailed guide content stays
with the owning knowledge root.

Skill kind and topology are separate. Kind says what a skill is about:
domain/tooling, framework/operational, or method work. Topology says how a
skill composes: an atomic skill has one bounded load reason, while a
composite skill exists to select, sequence, route, govern, or compose multiple
loadable components.

## Current Installable Skills

Skills may appear in more than one grouping when their use crosses domains.
Every package listed below is produced by `make all`, included in
`make print-skill-zips`, and uploaded by the release skill-zips workflow.

### Programming Languages

| Skill package | Source entrypoint | Use when |
|---|---|---|
| `rust-guidelines.zip` | [`knowledge/rust/SKILL.md`](../knowledge/rust/SKILL.md) | Writing, reviewing, or refactoring Rust. |
| `fennel-guidelines.zip` | [`knowledge/fennel/SKILL.md`](../knowledge/fennel/SKILL.md) | Writing, reviewing and debugging Fennel; Lua semantics, macros, modules, fnlfmt and AOT/embedded distribution. Adapted prose uses CC BY-NC-SA. |
| `go-guidelines.zip` | [`knowledge/go/SKILL.md`](../knowledge/go/SKILL.md) | Writing, reviewing, or refactoring Go. |
| `cpp-guidelines.zip` | [`knowledge/cpp/SKILL.md`](../knowledge/cpp/SKILL.md) | Working with modern C++ and C++ Core Guidelines material. |
| `javascript-deno-guidelines.zip` | [`knowledge/js/SKILL.md`](../knowledge/js/SKILL.md) | Writing JavaScript with Deno-first conventions. |
| `erlang-guidelines.zip` | [`knowledge/erlang/SKILL.md`](../knowledge/erlang/SKILL.md) | Writing Erlang/OTP systems. |

### Frontend

| Skill package | Source entrypoint | Use when |
|---|---|---|
| `javascript-deno-guidelines.zip` | [`knowledge/js/SKILL.md`](../knowledge/js/SKILL.md) | Writing JavaScript with Deno-first conventions. |
| `cobalt-guidelines.zip` | [`knowledge/cobalt/SKILL.md`](../knowledge/cobalt/SKILL.md) | Building or extending Cobalt static sites. |
| `visual-design-system.zip` | [`knowledge/design/SKILL.md`](../knowledge/design/SKILL.md) | Framing and revising designs; contextual pattern adoption; connected content, task and recovery methods; language, direction and visual craft. The package contains Markdown methods and text cases; runnable specimens are in the repository's `examples/design/` directory. |
| `tailwindcss.zip` | [`knowledge/tailwindcss/SKILL.md`](../knowledge/tailwindcss/SKILL.md) | Styling with Tailwind CSS v4. |
| `deno-js-linter.zip` | [`knowledge/deno/SKILL-js-linter.md`](../knowledge/deno/SKILL-js-linter.md) | Applying Deno lint rules to JavaScript. |
| `biome-js-linter.zip` | [`knowledge/biome/SKILL-js-linter.md`](../knowledge/biome/SKILL-js-linter.md) | Applying Biome JavaScript lint rules. |
| `biome-linter.zip` | [`knowledge/biome/SKILL-web-linter.md`](../knowledge/biome/SKILL-web-linter.md) | Applying broader Biome web lint rules. |

### Software Engineering

| Skill package | Source entrypoint | Use when |
|---|---|---|
| `engineering-methods.zip` | [`knowledge/engineering-methods/SKILL.md`](../knowledge/engineering-methods/SKILL.md) | Applying design reasoning across development, review, audit diagnosis and follow-up, and turning approved slices into source-grounded implementation prompts. |
| `software-design.zip` | [`knowledge/software-design/SKILL.md`](../knowledge/software-design/SKILL.md) | Choosing boundaries and shared policies, and reasoning about state, failure and evolution alongside local function and model decisions. |
| `testing.zip` | [`knowledge/testing/SKILL.md`](../knowledge/testing/SKILL.md) | Applying testing discipline, coverage hardening, and validation gates. |
| `code-review.zip` | [`knowledge/code-review/SKILL.md`](../knowledge/code-review/SKILL.md) | Reviewing proposed changes across functions, modules, libraries, and system effects; preparing GitHub reviews and inline comments with verified evidence. |
| `code-auditing.zip` | [`knowledge/code-auditing/SKILL.md`](../knowledge/code-auditing/SKILL.md) | Conducting diagnosis-only audits with progressive guidance, concept discovery, bounded evidence and resumable passes. |
| `contribution-style.zip` | [`knowledge/contribution-style/SKILL.md`](../knowledge/contribution-style/SKILL.md) | Drafting maintainer-friendly upstream issues, feature requests, doc fixes, and questions. |
| `agent-coordination.zip` | [`knowledge/agent-coordination/SKILL.md`](../knowledge/agent-coordination/SKILL.md) | Deciding what stays in the main context and what can be delegated to subagents. |
| `collaboration-framework.zip` | [`knowledge/collaboration-framework/SKILL.md`](../knowledge/collaboration-framework/SKILL.md) | Running sustained planning, implementation, review, and verification work. |

### Project Management

| Skill package | Source entrypoint | Use when |
|---|---|---|
| `project-management.zip` | [`knowledge/project-management/SKILL.md`](../knowledge/project-management/SKILL.md) | Planning or closing projects, arcs, and slices. |
| `methodology-stewardship.zip` | [`knowledge/methodology-stewardship/SKILL.md`](../knowledge/methodology-stewardship/SKILL.md) | CDC closing retrospectives, recurring collaboration difficulties, and recommendation follow-through. |
| `work-verification.zip` | [`knowledge/work-verification/SKILL.md`](../knowledge/work-verification/SKILL.md) | Applying ledger discipline, row closure, evidence strength, and independent verification. |
| `collaboration-framework.zip` | [`knowledge/collaboration-framework/SKILL.md`](../knowledge/collaboration-framework/SKILL.md) | Running sustained planning, implementation, review, and verification work. |

### Analysis And Inquiry

| Skill package | Source entrypoint | Use when |
|---|---|---|
| `software-design.zip` | [`knowledge/software-design/SKILL.md`](../knowledge/software-design/SKILL.md) | Comparing alternatives and tracing policy ownership, caller promises and effects across local and architectural decisions. |
| `code-review.zip` | [`knowledge/code-review/SKILL.md`](../knowledge/code-review/SKILL.md) | Reviewing proposed changes across functions, modules, libraries, and system effects; preparing GitHub reviews and inline comments with verified evidence. |
| `collaboration-framework.zip` | [`knowledge/collaboration-framework/SKILL.md`](../knowledge/collaboration-framework/SKILL.md) | Structuring long-lived inquiry, implementation, review, and verification work. |
| `methodology-stewardship.zip` | [`knowledge/methodology-stewardship/SKILL.md`](../knowledge/methodology-stewardship/SKILL.md) | Analyzing collaboration difficulties and successes across slices, arcs, and projects; tracking recommendations and their outcomes. |
| `scientific-methods.zip` | [`knowledge/scientific-methods/SKILL.md`](../knowledge/scientific-methods/SKILL.md) | Designing controlled comparisons, experiments, evaluation rubrics, evidence capture, and regression analysis. |
| `laboratory-recordkeeping.zip` | [`knowledge/laboratory-recordkeeping/SKILL.md`](../knowledge/laboratory-recordkeeping/SKILL.md) | Organizing research collections, notebooks, experiments, runs, provenance, preservation, and reconstruction. |
| `engineering-methods.zip` | [`knowledge/engineering-methods/SKILL.md`](../knowledge/engineering-methods/SKILL.md) | Reasoning about knowledge substrate, process rigor and design choices across lifecycle occasions, including audit diagnosis and follow-up. |

### Document Preparation And Knowledge Records

| Skill package | Source entrypoint | Use when |
|---|---|---|
| `document-extraction.zip` | [`knowledge/document-extraction/SKILL.md`](../knowledge/document-extraction/SKILL.md) | Preparing PDF, EPUB, HTML, converted Markdown, or converter-produced source bundles with preserved provenance, structure, media, locators, manifests, readiness, and caveats. |
| `concept-cards.zip` | [`knowledge/concept-cards/SKILL.md`](../knowledge/concept-cards/SKILL.md) | Creating, extracting, validating, verifying, reconciling, and preserving provenance-bearing concept cards, claims, relationships, competency questions, and memory-admission decisions. |

## Choosing What To Load

Load the domain/tooling skill that matches the code or artifact you are
working on. For example, Rust code should load Rust guidance, Erlang/OTP work
should load Erlang guidance, and Tailwind styling should load Tailwind
guidance.

Load the collaboration framework when the work itself needs structure: project
planning, ledgered implementation, code audit, coverage hardening, subagent
delegation decisions, or contribution-ticket writing. It is a composite
framework/operational skill: the "how we work" layer and daily-driver
composer, not a substitute for language or tooling expertise.

Load code review for a proposed change or PR: it follows affected contracts
through the system, loads applicable language/tooling guidance, and separates
confirmed findings from non-blocking suggestions and verification limits. Its
GitHub chapter covers Files changed comments and authorized review publication.
It ships standalone and inside collaboration-framework. Use code auditing for
repository-wide diagnosis and modernization; a PR review does not automatically
require that wider audit or its report set.

Load methodology stewardship for retrospectives and recurring process patterns.
It owns the analysis and recommendation follow-through; project management owns
closing mechanics and scientific methods owns controlled evaluation of a proposed
change. It ships standalone and inside the collaboration-framework bundle.

Load scientific methods when the work itself is an inquiry: comparing two
versions, testing whether a change improved behavior, detecting regressions,
creating a controlled prompt or tool trial, defining operational measures, or
capturing threats to validity.

Load laboratory recordkeeping to organize and preserve that inquiry's records:
lab entrypoints, journals, run identities, raw evidence, derived artifacts,
storage, corrections, and reconstruction paths. It is a standalone sibling
skill; scientific methods continues to own inquiry design and interpretation.

When a task crosses boundaries, load the smallest set that covers the work.
For example, an Erlang implementation slice in a ledgered project would use
the collaboration framework plus Erlang guidance. A framework A/B trial with a
Rust implementation task would use collaboration framework for the work shape,
scientific methods for the experiment design, and Rust guidance for the code.

Rust is the public example of an atomic domain/tooling skill. The Rust domain
is broad, but the load reason "work in Rust" is coherent. That example does
not mean every domain/tooling skill is atomic.

## Package And Source Distinction

The source roots under `knowledge/` can contain more than a packaged skill
loads: source material, extraction metadata, concept cards, workbench notes,
and other provenance-bearing files. The generated skill zips contain the
package surface needed by a skill loader. For the two document and
knowledge-record method skills, that package surface includes the entrypoint,
sibling `version-history.md`, `guides/`, `templates/`, and `examples/`; the
`concept-cards` package also includes sibling `references/` review material.

Use source paths when you are studying, maintaining, or auditing the repository.
Use generated zips when you are installing skills into a loader.
The generated `collaboration-framework.zip` still exposes package entrypoint
`collaboration-framework/SKILL.md`.

## Method-Skill Boundaries

`scientific-methods`, `laboratory-recordkeeping`, `document-extraction`, and
`concept-cards` are current installable method skills. Laboratory recordkeeping
ships its guides, templates, worked examples, and source references; it does
not require a hosted notebook service. `document-extraction` owns source preparation and
passes prepared provenance to `concept-cards` when concept-card work is
requested; `concept-cards` does not own document conversion or source cleanup.
These packages provide Markdown guidance and records, not executable
validators, runtime services, or memory-system writes.

Each installable skill includes its change record as `version-history.md`
beside the package-root `SKILL.md`.
