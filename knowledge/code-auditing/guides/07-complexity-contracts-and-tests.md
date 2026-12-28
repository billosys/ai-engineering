# Local design and test probes

A long function is a lead. Find the caller, list its decisions and effects,
and trace rejection, partial success and cleanup. Try combinations of flags
that change ordering. A preview that writes when announcement is enabled
reveals an interaction that a valid publish test can miss. Ask which caller
owns the choice and which effects must remain visible. Separate operations
may help when callers choose different promises. A local guard can be clearer
when the operation is cohesive.

For a possible extraction, follow the state before and after the candidate
block. A one-use decoder can promise to consume exactly the bounded payload
and report the consumed count on failure. The outer reader can rely on that
promise and test it through its public result and stream position. A helper
for each byte read merely scatters the framing invariant. Keep a bounded
reader whole when its cursor, count and error exits are clearer together.
Use a symbol outline or branch search to locate long or deeply nested
functions. Inspect the actual block boundaries and callers. Label each block
by its job and note the state a reader must hold across it. Where validation,
storage and response formatting alternate, follow the failure path through
each effect. Ask whether a single-purpose name lets the caller read at one
level, and which state would still cross the interface. Length and nesting
only select leads. A cohesive reader can remain clear at considerable length.

Read [Complexity](../../software-design/guides/02-complexity-and-responsibility.md)
under “Let a longer reader stay whole” for the decoder and framing boundary.

For a separate one-use selection, search a renderer's loop for visibility
checks and follow its continuation. A contiguous slice can keep
`end = min(start + size, count)` beside the slice. When hidden records
intervene, a private selection operation can return visible records and the
first eligible index not returned. With visible R2, R4 and R6, size 2 at 2
returns R2/R4 and continuation 6. Without R6 it returns no continuation.
Check rendered records and continuation through the sole renderer. A helper
that only computes the end adds little. Read
[Function decomposition](../../software-design/guides/01-function-decomposition.md)
under “Try the decision away from music” for the before and after.

## Compare promises with observations

Search names, signatures, comments, docstrings, examples and callers. Trace
errors and side effects as well as return values. A read that creates a default
file may break a preview even when the returned value stays unchanged. Check
the approved contract and history before deciding whether the implementation
or description should change. Where requirements conflict, record the dispute
and owner. See [Names](../../software-design/guides/03-names-as-promises.md).

Follow a number from parsing through conversion, storage and use. Check
resolution, bounds, overflow and precision loss. Inspect constructors,
deserialisers and mutation paths for invalid combinations. Two equal payloads
can be distinct events, and sorting can destroy caller priority. Trace
identity, multiplicity and order through consumers before proposing a key.
Read [Identity](../../software-design/guides/04-identity-and-equivalence.md)
and [Units](../../software-design/guides/05-units-and-valid-models.md) when
those decisions apply.

## Test the oracle

Read expected values and fixture construction. If the test calls the same
predicate to compute its expected result, both can agree on the bug. Derive
a small independent witness from the contract. For resume at tick 8, a note
starting at 8 must have one scheduler start and no restore start. Count by
identity and owner. A set of pitches can hide both a duplicate and two
distinct same-pitch notes.

Probe endpoints, empty and invalid inputs, failures and intermediate effects.
Check whether a fixture assumes ordering, a timezone or a shared snapshot.
An assertion on private call order can reject a valid implementation while
missing the public failure. Prefer real public paths and exact observations.
Use properties such as partitioning starts across adjacent nonempty blocks,
then check a concrete boundary independently. A property that both versions
share can still miss the wrong policy. State what each check cannot establish.

Compare names promising all fields, validation or a round trip with the
actual fixture and asserted population. Which fields are absent or never
compared? A test named "all settings round trip" that sets only the size
cannot establish that the label survives. Set a nondefault label and compare
it after decoding, or name the test for its subset. Follow the public path
and check its documented promise before calling a gap a defect.

When two public representations differ, identify the consumer and the
promised shape. A display name and a structured wire value may legitimately
differ. Show a concrete consumer failure or broken promise before reporting
the difference as a finding.
