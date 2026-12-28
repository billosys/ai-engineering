# Modernization synthesis

After the language reports, write
`workbench/<DATE>-audit-modernization-synthesis.md` using the date from
[scope](./01-audit-scope-and-map.md). Summarise supported pressure, useful
existing code and work to defer. Cite stable finding IDs for every proposed move.

For each move name the owner, smallest useful change, preserved behavior,
dependencies and verification. Classify it as a local refactor when observable
behavior stays the same, a compatibility layer when old and new callers or data
must coexist, or an explicit behavior change when a contract owner must approve
the new promise. Follow actual callers and stored data before choosing.

Protect independent test oracles and historical views. A shared helper that
still lets callers choose policy may leave the original drift intact. Defer
when the contract is disputed, tests cannot protect it, or novelty supplies the
only motivation. Record what evidence would reopen the decision. Reapply
software-design judgment to a proposed repair and pass accepted findings to
[hardening](./05-audit-to-hardening-handoff.md) for separate authorization.
