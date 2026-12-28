# Scale-aware auditing

Apply the selected passes at each relevant scale. A full audit accounts for all
applicable source and concerns even when several passes are needed. Record an
absent scale as absent, or a limit with its reason. A missing architecture
document alone does not establish a defect.

| Scale | Follow the consequence |
| --- | --- |
| Line, expression, function | Check input bounds, ownership, nullability, errors, panic paths, resource cleanup and local idiom. Trace the caller that can reach the path. |
| File, module | Compare names, invariants, effects and tests. Find decisions scattered among helpers or exposed in private details. |
| Logical unit | Follow a feature, parser or protocol across files. Compare vocabulary, error contracts, policy and dependency direction. |
| Package, crate, library, target | Inspect public entrypoints, features, build targets, library/binary separation and integration tests. |
| App, service, executable | Trace startup, shutdown, configuration, persistence, status, streams, observability and upgrades through the real entrypoint. |
| Whole codebase | Compare architecture, repeated policies, test pyramid, CI, release posture and change costs across units. |
| Workspace, monorepo, system of systems | Follow shared schemas, versions, toolchains, ownership, deployment and compatibility across members. |

Start at a concrete operation at any scale, then climb to its consumers and
boundary contracts. A local exception may be valid in a historical reader and
wrong in admission. Trace both before generalising. Use
[runtime checks](./08-runtime-and-boundary-checks.md) for system probes and
[local design](./07-complexity-contracts-and-tests.md) for function and test
probes. Record which concerns each pass covered and what remains.

Compare cross-language serialization, FFI, IPC and generated clients against
both sides of the contract. Inspect real entrypoints and configuration rather
than relying on a mock. Check workspace members for silently divergent
toolchains, dependency policies, CI gates and schema versions. Preserve
separate language reports and one root finding with cross-references.
