# Runtime and boundary checks

Choose a consequential operation even when no failure is reported. For each
applicable concern, follow a warning sign to a reachable path, ask what the
caller can observe, and seek a witness that could overturn the suspicion.
Read the selected domain guidance before the pass. The design chapters help
judge ownership and alternatives. Runtime facts come from the actual platform
and its domain guidance. Record unavailable specialist evidence.

## Correctness, APIs and errors

A successful return after a failed operation suggests a lost error. Trace
catch paths, result conversions, public callers and their next effects. Can a
library caller trigger a panic or receive success with missing state? A
best-effort diagnostic may legitimately fail without aborting. Check its
contract and whether the caller has another way to observe failure. An API
that promises persistence needs a different outcome. Consider a typed failure
or explicit partial result. Compare [Names](../../software-design/guides/03-names-as-promises.md).

A catch that logs and continues can make a failed write look successful.
Follow the returned status to a caller that retries or displays success.
A best-effort logging failure may be harmless if the promised write succeeds.
Inspect caller-reachable panic, throw and non-null assertions against actual
inputs. A proven internal invariant can justify a fail-fast path. Search
catch-all branches over variants and add a hypothetical new variant to the
trace. A default can suppress exhaustiveness checks, while an intentionally
forward-compatible unknown variant may be required. Check what reaches the
consumer before recommending explicit cases.

## Resource lifetime

A handle acquired before an early return may leak. Follow ownership through
normal, error and cancellation paths, including listeners, timers and
connections. Does every owner release or transfer it? An intentionally shared
pool may retain a handle. Inspect its shutdown and ownership contract before
calling that a leak. A scoped owner or explicit transfer may make cleanup
reliable. Check the real failure path, not just successful disposal.

## Concurrency, state and retry

A check followed by a write can admit competing requests. Follow all writers
and the actual isolation boundary. Interleave distinct requests and replay one
ID after a lost reply. Could two effects occur, or could a stale read win?
A single exclusive owner can make the sequence safe. Verify exclusivity,
including restart and failover. An atomic admission operation may be needed.
For delivery, follow the crash after recipient acceptance and before local
acknowledgement. A local outbox can leave external outcome unknown. Check
recipient identity and retention before asserting deduplication. Read
[Atomic admission](../../software-design/guides/09-atomic-admission.md) and
[Delivery and recovery](../../software-design/guides/10-delivery-and-recovery.md).

## Persistence and evolution

A backfill that writes an old snapshot can overwrite a newer projection.
Trace old and new writers, schema readers, migrations and restore procedures.
Interleave an old write between read and backfill. A fenced offline migration
can avoid this race. Verify the fence and rollback boundary, including delayed
jobs. A conditional revision check or compatible projection may help.
[Mixed-version evolution](../../software-design/guides/11-evolving-under-overlap.md)
sets the reasoning route.

## Trust and security

An externally supplied path or identifier reaching a privileged operation
without validation deserves tracing. Follow parsing, canonicalisation,
authorization and the final sink. Can a different identity or representation
cross the boundary? An already validated immutable value may be safe within
a trusted boundary. Check every constructor and deserialisation path.
Recommend validation at the owner and contextual handling at the sink.
Use authorised, non-destructive witnesses.

## Performance and portability

Repeated scans in a loop can multiply work with input size. Follow realistic
bounds and callers, then inspect measurements or propose a bounded check.
A small fixed collection may make the simpler scan preferable. Verify the
bound before suggesting an index with its own update cost. For platform
assumptions, trace time zones, encoding, case sensitivity and line endings
through parsing and storage. A format explicitly fixed by contract can be
valid. Check the supported platform and configuration rather than assuming
every difference is a bug.

## Operations and observability

A worker heartbeat can continue while pending work stops advancing. Trace
queue age, last outcome, retry schedule, shutdown and operator-facing status.
Can an operator distinguish a fresh burst from stalled delivery? An external
monitor may already provide that distinction. Inspect its actual signal and
failure behavior. Consider bounded retries and an actionable stalled-work
signal when the gap is real.

## Tests, builds, packages and release

A green test using a fake may bypass the real public boundary. Trace fixtures,
test selection, build flags, CI and packaged entrypoints. Does the shipped
path run under the supported configuration? An isolated unit test can prove a
local rule while integration is checked elsewhere. Locate that check before
calling the suite incomplete. Consider a targeted integration witness.
An assertion accepting a range may miss a wrong exact count. Derive the
expected count from the contract and choose input that makes the wrong value
fall inside the accepted range. A range remains appropriate for a genuinely
variable outcome. Follow the actual observation point before tightening it.

Compare error, log, configuration, serialization and dependency direction
across units implementing one concept. Trace both paths to their callers and
ask which divergence changes recovery or interoperability. Separate
presentation and protocol formats may be intentional. Check the consumer
contract before consolidating them.

Compare release and workspace members for incompatible schemas, toolchains,
dependency policies and missing gates. Record the actual selected population
and any unavailable checks.

For example, a preview and an export may both call a serializer. Follow their
outputs and effects. A preview can legitimately format a temporary view.
If export writes a file, a preview that also writes needs an explicit contract.
Check the filesystem after preview and the exported bytes after export.
If the preview writes only an isolated temporary buffer, the suspected
persistent write disappears. Keep useful shared formatting while examining
ownership of the effect.
