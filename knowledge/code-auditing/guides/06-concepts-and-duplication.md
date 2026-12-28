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
A separately derived expectation may resemble production code. Calling or
copying the production predicate does not establish an independent oracle.
Inspect the derivation before removing an apparently repeated test.

## Compare a differently named rule

A temporary-upload sweeper tests `deadline <= now`. A storage worker tests
`age >= retention` before deleting the same upload. Search the delete sink
and follow each caller backwards through `deadline = created + retention`
and `age = now - created`. Assume integer seconds, one snapshot, nonnegative
age and arithmetic wide enough for the sum and difference. At created 100,
retention 30, now 129, deadline 130 is not due and age 29 is below 30.
At now 130 both are due. The expressions describe the same decision under
those assumptions. Agreement alone does not establish the same policy.

Now follow the retention supplier and legal-hold check. If the sweeper reads
the current retention and hold while the worker uses a cached default and
never checks hold, an upload on hold can be deleted. Trace both writes to
the same object identity and verify the policy snapshot at deletion. A
single owner for expiry and hold can remove the competing decision. A
shared `expired(age, retention)` helper still lets callers choose stale
retention or omit hold. Withdraw the finding if the worker cannot delete,
or an authoritative delete boundary enforces hold for both paths. That
withdraws only the hold concern. Separately trace the current retention
value to the deletion decision before withdrawing the stale-retention concern.

An archive view may show age and the original retention for historical
reporting. Its different policy is legitimate when it never authorises
deletion. Trace consumers and change reasons before sharing. Textual copies,
similar control flow and semantically equivalent rules are distinct leads.
Repeated representation, validation, policy, tests and architectural
knowledge each need their own owner and consequence.

## Look before the common parser

Inventory accepted vocabularies at recognition guards, aliases and defaults as
well as at the parser. Try a less usual accepted value through direct
construction and each public path. Does a guard silently substitute a default?
Distinguish omitted input from supplied and rejected input. An intentionally
narrower public subset can be valid if its boundary makes that promise clear.

For example, a storage size parser accepts "kilobyte" while an import guard
recognises only "byte" and "megabyte". Trace "kilobyte" through both paths.
If import promises the parser's vocabulary, falling back to bytes changes the
stored size. If import explicitly accepts a subset, check that it reports the
unsupported unit rather than treating it as absent.

Search for second calculators even when names differ. Compare at the same
units and resolution around a rounding boundary. Trace actual callers before
claiming production harm. A display estimate may intentionally round up
while allocation rounds down. An unused public helper can still promise
different results to external callers, but does not prove a second live path.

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
