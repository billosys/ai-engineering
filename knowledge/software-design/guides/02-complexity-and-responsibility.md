# Complexity and responsibility

## The call that started an argument

Two readers see `publish_draft(draft, true, false, true)`. One expects a
validation preview with no effects. The other expects an announcement after
validation. The signature names the arguments `validate_only`,
`replace_existing` and `announce`. Even with those names, does preview suppress
the announcement, or does `announce` win? Before moving code, decide what the
call promises.

Complexity is the set of decisions and relationships a reader must hold in mind
to understand or change an operation. A short body can conceal a large
contract. Consider this tempting implementation, in illustrative, uncompiled
pseudocode. The sketches in this chapter are not production implementations.

```text
publish_draft(draft, validate_only, replace_existing, announce):
    if replace_existing:
        delete_if_present(draft.key)
    errors = validate(draft)
    if not validate_only and empty(errors):
        id = save(draft)
    if announce:
        send_announcement(draft.key)
    return errors
```

The shallow branches look manageable individually. Together they allow a
preview to delete the existing document and send an announcement. Invalid
replacement can destroy the document before validation rejects the draft.
Even a successful save's identity disappears from the result. A green test of
a valid new draft with announcement enabled says little about these
interactions.

## Decide the effects first

Assume one owner, an immutable draft and an existing document with opaque ID
D7 at the requested key. Replacement permission applies only to that target.
For this example, storage supports one atomic write that leaves the previous
document intact on write failure. Real storage APIs need their own failure
contract.

| Input or outcome | Required observation |
| --- | --- |
| Valid preview, replacement allowed, announce requested | Return a plan to replace D7 with announcement requested. D7 stays unchanged and no message is sent. |
| Invalid preview or invalid commit | Return validation errors. D7 retains its ID and contents. No announcement. |
| Valid draft, replacement forbidden | Report the conflict with D7. Neither preview nor commit changes it. |
| Valid commit, replacement allowed | Write only the intended target after validation. Report the saved ID. Announce only if requested. |
| Valid commit, no announcement requested | Save the target and report the ID without sending. |
| Atomic write fails | Report the write failure. D7 remains intact and no announcement is attempted. |
| Save succeeds, announcement fails | Report the saved ID and the announcement failure or pending work. The document has been saved. |

For a missing target, preparation can instead describe creation. Preview never
allocates a permanent stored document. Under the chosen contract, the opening call validates first. With valid input
and D7 present, `replace_existing=false` returns a conflict with D7. With no
target it returns a creation plan with announcement requested. Neither case
performs an effect. With replacement allowed instead, a valid preview of D7
returns a replacement plan and still sends nothing.

The following sketches replace the flag-driven interface. The new publishing
call has different arguments, so migrate callers deliberately. The old
positional call cannot be carried over. A caller can now choose an operation
and name the remaining policy choices.

```text
preview_draft(draft, target_snapshot, replace_existing=false, announce=true)
```

Give preparation a pure contract over the draft and an immutable view of the
target. Its named result carries either errors, a conflict, or the action and
target. This keeps policy decisions inspectable without pretending execution is
pure.

```text
prepare(draft, target_snapshot, replace_existing, announce):
    errors = validate(draft)
    if not empty(errors):
        return Invalid(errors)
    if target_snapshot exists and not replace_existing:
        return Conflict(target_snapshot.id)
    action = Replace(target_snapshot.id) if target_snapshot exists else Create(draft.key)
    return Ready(draft, action, announce)

preview_draft(draft, target_snapshot, replace_existing, announce):
    return prepare(draft, target_snapshot, replace_existing, announce)

publish_draft(draft, target_snapshot, replace_existing, announce):
    plan = prepare(draft, target_snapshot, replace_existing, announce)
    if plan is not Ready:
        return plan
    saved = store.write_atomically(plan.draft, plan.action)
    if saved failed:
        return WriteFailed(saved.error)
    if not plan.announce:
        return Saved(saved.id)
    sent = send_announcement(saved.id)
    if sent failed:
        return SavedAnnouncementFailed(saved.id, sent.error)
    return SavedAndAnnounced(saved.id)
```

Here the snapshot and write belong to the single owner. Creation and replacement
are distinct storage actions, and the write must enforce the intended target.
The preparation step moves validation, conflict and action selection out of
the effectful sequence. The caller still chooses preview or publication and
must handle a saved document whose announcement failed. The sequence keeps
the write and send visible. A named result is useful because the caller can
recover the ID without guessing whether a write happened.

The guard for a failed plan belongs beside the write it prevents. A local
`should_announce` expression may be enough if its meaning is obvious at the
send. Extract a private preparation helper when its stable promise makes the
preview and commit agree. Splitting each branch into a tiny function would
leave the reader opening several definitions to learn whether D7 survives.
Likewise, moving all three flags into an options object shortens the call while
leaving the interaction unresolved. A long parameter list can reveal that one
function owns several decisions. Group parameters only when the grouping
expresses a coherent concept and its constraints.

Early guards keep rejected paths away from effects. Nested branches can be
useful when an inner decision applies only after an outer one succeeds. Here a
conflict guard after the write would be too late, however shallow the body looked. If the same function also formats an HTTP response and knows
storage column names, a caller checking publication policy must switch between
transport, domain and storage details. Put response formatting at the transport
boundary and the storage representation behind the store interface when those
details change independently. Keep the ordering of validation, write and send
visible in the publishing operation. Tests can then distinguish a rejected
draft, an untouched D7, a saved ID and a send failure without interpreting
an HTTP response to infer whether the write happened.

If preview is a separate task and every successful save always announces, one
guard followed by a cohesive publish body may be clearest. There is little
reason to introduce a plan object or a state machine solely to satisfy a
length rule. Conversely, when callers must distinguish a saved document from
pending announcement work, an explicit result earns its interface cost.

Martin Fowler's [Flag Argument](https://martinfowler.com/bliki/FlagArgument.html)
favours separate operations when callers choose their intention. He also
allows a private flagged implementation to share tangled work, deriving policy
from inputs when callers need not choose it, and Boolean setters when callers
already have Boolean data. Ask who owns the choice before replacing every
Boolean with a pair of methods.

### A retry cannot undo uncertainty

Suppose a durable pending flag is set, the receiver accepts the announcement,
and the process dies before recording success. A retry makes another attempt
and may cause another observable delivery. The flag records local work still
owed. It cannot establish exactly-once outward delivery. Retrying the entire
publication could also repeat the write. Preserve the saved ID and retry only
the pending work under the delivery contract. If the receiver supports a stable
idempotency key, state that contract and its limits explicitly. Otherwise
surface the ambiguity to the caller.

## Let a longer reader stay whole

A bounded byte record consists of one unsigned length byte n in 0..32, exactly n
payload bytes, then newline byte 10. Empty payloads are valid. One owner
holds the stream. The reader below keeps the cursor and remaining count in
view together.

```text
read_record(stream):
    n = stream.read_byte()
    if n is EOF:
        return End
    if n > 32:
        return InvalidLength(n)
    payload = []
    remaining = n
    while remaining > 0:
        byte = stream.read_byte()
        if byte is EOF:
            return Truncated(expected=n, actual=length(payload))
        append byte to payload
        remaining = remaining - 1
    terminator = stream.read_byte()
    if terminator is EOF:
        return MissingTerminator
    if terminator != 10:
        return BadTerminator(terminator)
    return Record(payload)
```

At the loop head, `length(payload) + remaining == n`. Each iteration consumes
one byte and decreases the remaining count by one. The terminator is consumed
only after the payload. The successful path consumes exactly n+2 bytes and
leaves the next record untouched.

| Bytes available | Result and consumption |
| --- | --- |
| `[2,65,66,10,0,10]` | First call returns `[65,66]` and consumes 4. Second returns an empty payload and consumes 2. The next returns End and consumes nothing. |
| `[33,65,10]` | InvalidLength consumes only 33. The remaining bytes have no established record boundary. |
| `[3,65,66]` then EOF | Truncated with expected 3 and actual 2 consumes all 3 available bytes. |
| `[1,65]` then EOF | MissingTerminator consumes 2 bytes. |
| `[1,65,9,0,10]` | BadTerminator consumes 3 bytes, including 9. The next byte remains unread. |

Errors do not roll the stream back. The caller cannot safely resume arbitrary
malformed input without a separate framing contract that establishes how to
resynchronise. A helper that silently reads ahead or shares a mutable cursor
could break the next record even if the first payload looked right. Test
returned results together with the stream position.

The guards are early exits from a single framing operation. The loop has local
state and the same abstraction level as the framing reads. Splitting each
byte read, count update and terminator test into separate helpers would make
the invariant harder to check. Length alone offers little reason to split.
If logging, persistence or retry policy were inserted in this loop, the
reader would also have to reason about their failures and effects on the
cursor. Keep framing independent of those unrelated responsibilities.

Now suppose the payload uses escapes to encode logical bytes. Keep n as
the wire-byte count. For this example, 27 followed by 0 represents byte 27,
and 27 followed by 1 represents byte 10. Other escape pairs are invalid.
A private payload reader can consume exactly n wire bytes on success and
return decoded logical bytes. It must never read the terminator to complete
an escape. On EOF it reports how many wire bytes it consumed. On an invalid
pair it consumes both bytes and reports the error and count. An escape at the
wire bound consumes that final byte and reports an incomplete escape. The
outer reader owns the terminator and decides what the error permits next.
That nontrivial decoding contract can be checked through the outer reader
even with one caller.

The benefit of that boundary is a stable decoding promise the framing reader
can use. Its cost is another interface and a second place to inspect when
checking consumption. Prefer a named local for a single expression whose
meaning is clear beside its use. Extract when a coherent operation lets the
caller safely rely on a promise. Keep the body together when its state and
decisions are easier to understand in one view.
