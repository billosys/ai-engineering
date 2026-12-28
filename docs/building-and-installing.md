# Building And Installing

The repository uses [`Makefile`](../Makefile) targets for packaging,
validation, installation, and CCDP distribution work. Run commands from the
source checkout root.

Use `make help` for the current target list.

## Skill Package Commands

| Command | Purpose |
|---|---|
| `make all` | Build every installable skill zip, including the collaboration framework. |
| `make skills` | Build the installable skill zips except CCDP, including domain/tooling and method skills. |
| `make collab-framework` | Build `target/skills/collaboration-framework.zip`. |
| `make software-design` | Build `target/skills/software-design.zip` with the function decomposition, complexity and names as promises lessons. |
| `make code-review` | Build `target/skills/code-review.zip` with the review method and GitHub chapter. |
| `make methodology-stewardship` | Build `target/skills/methodology-stewardship.zip`. |
| `make scientific-methods` | Build `target/skills/scientific-methods.zip`. |
| `make laboratory-recordkeeping` | Build `target/skills/laboratory-recordkeeping.zip`. |
| `make document-extraction` | Build `target/skills/document-extraction.zip`. |
| `make concept-cards` | Build `target/skills/concept-cards.zip`. |
| `make rust`, `make go`, `make cpp`, `make js`, `make erlang` | Build one language skill package. |
| `make cobalt`, `make design`, `make tailwindcss`, `make deno`, `make biome` | Build one tooling or design package target. |
| `make print-skill-zips` | List the release-uploadable skill zip paths managed by the Makefile. |
| `make clean` | Remove `build/` and generated zips in `target/skills/`. |

Generated skill zips are named from the packaged skill entrypoint's
frontmatter, written under `target/skills/`, and contain a package-local
directory root. The source root can be larger than that package root. Generated
zips are artifacts, not hand-edited source.

Every installable skill zip contains exactly one root `SKILL.md`, with a
sibling `version-history.md` change record.
Standalone domain, method, and framework-component skills package their own
`guides/` plus local support directories such as `templates/` or `examples/`.
`document-extraction.zip` contains its entrypoint, sibling history, guides,
templates, and examples. `concept-cards.zip` contains the same support shape
plus its sibling `references/` review material.
`laboratory-recordkeeping.zip` includes guides, templates, worked examples,
and the source/adaptation register in `references/`.
`software-design.zip` contains the entrypoint, history and function
decomposition, complexity and names as promises lessons. The framework bundles the same lessons with an
`ENTRYPOINT.md` support copy.
`code-review.zip` contains its entrypoint, sibling history, review-method guide,
and GitHub review/inline-comment chapter. These files also ship inside the
collaboration-framework bundle.
`methodology-stewardship.zip` contains its entrypoint, sibling history, and
retrospective guide. Those files are also included in the collaboration-framework
bundle as routed component material.
The `collaboration-framework.zip` package is the only skill zip that bundles a
`knowledge/` support subtree, and embedded component entrypoints in that tree
are staged as `ENTRYPOINT.md` so loaders do not discover duplicate nested
skills.

## Validation Commands

| Command | Purpose |
|---|---|
| `make check-skills` | Validate packaged skill description lengths. |
| `make check-skill-versions` | Validate source skill versions and freshly built package copies. |
| `make check-package-paths` | Build skill zips and validate versions and package-context Markdown paths. |
| `git diff --check` | Check staged or unstaged text changes for whitespace issues. |
| `git status --short --untracked-files=all` | Confirm exactly what changed. |

Package-path validation checks generated skill zips. That is intentional: the
package surface is the installable artifact a loader sees. By default, the
checker prints hard failures, explicit exceptions, and a grouped warning
summary. Use `scripts/check-package-paths --show-warnings ...` when an audit
needs every warning row.

## Installing Skills

Use:

```sh
make install
```

By default, this builds all installable skill zips and unpacks them into
`~/.agents/skills`. Override the destination with `INSTALL_DIR=...` when you
need a different loader location.

`make install` uses the same managed skill-zip list as `make print-skill-zips`:
it includes `document-extraction.zip` and `concept-cards.zip`, as well as the
other installable skill packages. It does not install the separately managed
CCDP protocol package.

Use:

```sh
make uninstall
```

to remove installed skill directories from the selected install directory.

## CCDP Commands

CCDP is distributed separately from installable skills as a protocol
distribution and protocol package.

| Command | Purpose |
|---|---|
| `make ccdp` | Assemble `protocols/ccdp/composite-cognition-dispatch-protocol.md`. |
| `make ccdp-package` | Build `target/skills/ccdp.zip`. |
| `make check-ccdp-package` | Validate `target/skills/ccdp.zip`, package-local Markdown paths, and extracted-package rebuild. |

Do not expect `make all`, `make skills`, or `make install` to build or install
`target/skills/ccdp.zip`. Use the CCDP-specific targets for protocol package
work.

## Commit Discipline

When making source changes, stage and commit only the intended source files.
Packaging commands may refresh generated zips during validation; do not commit
those generated artifacts unless a release process explicitly calls for them.
