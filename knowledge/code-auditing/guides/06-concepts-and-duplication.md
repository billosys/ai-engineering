# Concepts and duplication

A resume log shows the same note starting twice. No function is named
`duplicate_start`. If no anomaly is known, start at resume anyway because it
combines two sources of events. What owns the instant at the cursor?

## Follow the effect

Search literal names and patterns such as `restore|active_at|start.*cursor`.
Open definitions and references, including aliases and wrappers. Follow the
score through construction, deserialisation, validation, conversion, comparison
and the event sink. Record units, identity and snapshot at each boundary.
Then follow consumers, docs and tests. Search the stored keys and emitted
operations when the comparison has a different name. Inspect bounded useful
history with `git log -S`, `git log -G` or `git blame` if available. History
can explain a migration, but a shared edit alone does not prove shared policy.

Compare textual copies, similar control flow and different implementations of
the same promised decision. Ask what must change together and why. A parser
and a restore path may both validate identity yet own different failures.
A test may repeat a production predicate to provide an independent oracle.
Inspect the expected values and the reason for the repetition before removing it.

## Decide what to share

Suppose restore and schedule both emit starts at the cursor. Trace each
condition to the same immutable score and tick units. Their overlap can expose
a missed common partition even though one compares absolute ticks and the
other uses offsets. A shared helper accepting `include_start` still lets
callers choose ownership. The decision belongs to the owner of the partition.
Keep the display query inclusive because its promise is sounding at the cursor.
The [resume trace](../examples/01-resume-note-trace.md) shows the witness.

Compare competing abstractions by their callers and change reasons. A helper
with growing caller-specific flags may hide fragmented policy. A universal
predicate may conflate a historical record with current admission, or a
presentation order with priority. Keep legitimate variation and independently
derived test expectations. Consolidation becomes plausible when the same
contract, owner and change reason are evidenced. Withdraw it if the inputs
refer to different snapshots, the consumers promise different observations,
or a compatibility requirement demands distinct behavior.

Map each concept to its aliases, owner, representations, validation, effects
and consumers. Record uncertain links as hypotheses. Search beyond one module
or language when the effect crosses a boundary. Use
[software design](../../software-design/guides/06-finding-shared-rules.md)
for the sharing decision and
[boundaries](../../software-design/guides/08-boundaries-and-knowledge.md)
for policy ownership. Read the selected passages before the pass.
