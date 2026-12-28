# Names as promises

Which promise changed, and who relies on it? A name helps a caller choose an
operation. The signature, description and examples tell the caller what it may
assume. When behaviour changes, inspect those assumptions alongside the code
and tests. The implementation, description and tests can agree with one
another and still break a caller.

The sketches here are illustrative, uncompiled pseudocode. Work through the
observations before deciding which surface needs repair.

## The default route moved

A library's approved `deduplicate_routes(routes)` contract accepts an immutable
list of valid records. Each record has an opaque ID and a target key. The first
record for each target wins, survivors retain their input order, and the input
stays unchanged. List position expresses caller priority. IDs carry no rank.
A consumer uses the first survivor as its default route, or absence when there
are none.

The implementation once walked the list in order. A later change sorts the
survivors by target, and its tests now expect alphabetical output. Consider
this input, in order.

| Record | Target |
| --- | --- |
| R8 | z |
| R3 | a |
| R5 | z |

The approved result is R8, R3. R8 wins for z because it occurs first. The
consumer chooses R8. Sorting the survivors produces R3, R8 and changes the
default to R3. The new tests would pass while the caller loses its priority.
Sorting the raw input by ID before deduplication could instead choose R5 for
z. That is a different failure, even if a later sort makes the output look
orderly.

One implementation of the approved rule is the following.

```text
deduplicate_routes(routes):
    seen = empty set
    survivors = []
    for route in routes:
        if route.target not in seen:
            add route.target to seen
            append route to survivors
    return survivors
```

The set answers only whether a target has appeared. The list records the
winning records in encounter order. The caller can choose the first without
knowing how membership is checked. Neither operation changes the input.

Check the promises separately. A distinct-key input R8/z, R3/a must remain
R8, R3 and exposes a sort by target. It cannot reveal a wrong duplicate winner.
For R8/z, R3/a, R5/z, check the identity R8 as the z winner and the complete
ordered result R8, R3. A check of target keys alone misses substitution of
R5. Check the consumer's default R8, empty input yielding an empty list and
absence, and the original input remaining unchanged. Derive expectations from
the approved contract and examples. Calling the implementation again to
compute the expected result would repeat its mistake.

## Decide what to change

Read the approved contract and its history where available. Trace actual
callers and examples, and compare independent observations with the tests.
A description can be stale after an authorised change. Here the documented
rule remains sound and the default still depends on it. Restore stable order
and first-winner selection, and repair the tests that followed the regression.
The generic name still fits. Renaming it alone would leave the default wrong.

Suppose the library owner instead authorises alphabetical survivor output and
callers have been deliberately migrated. Keep first-winner selection in input
order unless that rule is separately changed. The example now yields R3, R8,
with R8 still the z winner. An approved caller that formerly selected the
first result needs an explicit priority source if it still requires the old
default. Change the order expectation and verify the migrated caller's choice.

Inspect the name, signature, parameters, comments, docstring, examples, tests,
errors and callers. A description promising priority order is now misleading.
Update it and examples that demonstrate the old order. A generic name may
remain useful if the contract states the order clearly. The signature can
remain unchanged when its inputs and result type still express the operation.
For valid records the existing error behaviour may also remain sound. Check
whether the change introduces a new failure before rewriting error guidance.
A comment explaining why the first occurrence wins remains useful if that
rule still holds.

If only the UI needs alphabetical display, sort a separate presentation copy
after stable deduplication. Keep the priority-bearing result for default
selection. Sorting it in place would move the decision into the UI and could
change a later caller's default. The smaller change avoids a library migration.

If the approved description, callers and stakeholder accounts conflict, record
the competing observations and affected consumers. Ask the owner of the
library contract to resolve the disputed requirement. Preserve the evidence
and hold the disputed change until that decision is recorded. A green suite
cannot establish who authorised a policy change.

## The same value, new work

`read_preferences(path)` returns defaults when the file is missing. Its
original contract performs no writes. A new version creates the parent
directory and writes a defaults file, then returns the same defaults. A caller
using it for a preview can now alter the filesystem. A read-only directory
may introduce a write error where the old call succeeded.

Check both the returned value and the filesystem after a missing-file call.
Use an unwritable location to examine the new failure path under the actual
filesystem permissions. Return-only tests cannot establish the old promise.
Restore read-only behaviour if creation was unauthorised. If creation is
approved, make it explicit with an operation such as
`load_or_create_preferences`, document its writes and failures, and migrate
callers that need a read-only operation to one that preserves that promise.
Test creation and read-only use independently.

Names let callers trust a boundary when effects, failure behaviour, ordering
and assumptions agree with the contract. A short name cannot carry every
detail. A precise comment or docstring can supply the missing conditions, and
can itself become stale. Keep a coherent operation together when its state and
effects are clearer there. Extract a helper when its stable promise lets the
caller safely forget details. In either case, check the consequence at the
caller before choosing a new name.
