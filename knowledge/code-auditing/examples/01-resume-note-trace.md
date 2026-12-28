# Resume at a block boundary

This is an imagined mixed-language system. All sketches are illustrative,
uncompiled pseudocode, not a runtime benchmark. The Rust-owned engine and
TypeScript-owned client use integer score ticks, unique note IDs, positive
durations and forward playback. One resume uses one immutable score snapshot,
with no ties or pedals. A block is nonempty. Arithmetic below uses mathematical
integers. A bounded implementation must establish representable differences.

## Follow the source

In imagined `restore.rs` and `scheduler.rs`, the operations are

```text
resume(score, cursor, limit):
    for note in score:
        if active_at(note, cursor):       # alias of is_sounding
            emit_restore(note.id)
    schedule_attacks(score, cursor, limit)

is_sounding(note, cursor):
    return note.start <= cursor and cursor < note.end

schedule_attacks(score, block_start, limit):
    for note in score:
        if note.start < block_start: continue
        relative_frame = note.start - block_start
        if relative_frame < limit - block_start:
            emit_attack(note.id, relative_frame)
```

The client `cursor.ts` converts the score position to an absolute tick and
sends one resume request. Its display uses the inclusive sounding query.
Check conversion and identity on both sides. The scheduler's relative frame
here is a tick offset within the block, despite the alias. Verify the unit
at the actual sink before equating it to a hardware frame.

At t=8, block [8,12), restore should own start < 8 < end. Scheduling owns
8 <= start < 12, with offset start minus 8. Display owns start <= 8 < end.

| ID | Interval | Intended restore | Schedule |
| --- | --- | --- | --- |
| A | [4,10) | once | none |
| B | [8,11) | none | offset 0 |
| C | [3,8) | none | none |
| D | [12,14) | none | none |
| E | [9,13) | none | offset 1 |

The alias in `resume` instead admits B. Both engine paths emit B. A faithful
extraction of the old inclusive comparison preserves that duplicate. A separate
behavior correction gives restore its strict crossing predicate. A private
one-caller predicate can own that promise. A shared
`active_at(note, cursor, include_start)` still lets callers choose the
partition. Keep the display query inclusive. A historical event view can
include past notes independently of either rule.

## Try to disprove it

Record ID, owner and count at the engine sink. Give A and B the same pitch
with distinct IDs. A set of pitches loses the distinction. Control for two
client requests by observing exactly one accepted request and one snapshot.
Compare an ordinary block without resume and move the cursor away from B's
attack. If the engine emits B once for that controlled resume, withdraw the
duplicate-start finding and inspect the client or downstream sink instead.
A different tick conversion would require revising the diagnosis.

## Resume the audit

These are illustrative record fragments, not executed evidence. File names
refer to the imagined system. Link the [record template](../templates/audit-record.md).

| Before interruption | Recorded state |
| --- | --- |
| Source | Snapshot R, restore.rs resume and cursor.ts conversion inspected. scheduler.rs comparison pending. |
| Concept | Start ownership: active_at → is_sounding; relative_frame alias unresolved. Display inclusive by contract. |
| Pass | Identity and equivalence guidance, “Ask what equality means here”, read. Units, “Follow the quantity”, read. Next inspect scheduler.rs offset and sink with runtime boundary guidance. |

On return recheck revision R and the immutable snapshot assumption. Reload the
selected identity, units and boundary passages. If the source changed,
reopen the affected trace before reusing its evidence. Inspect the scheduler
comparison above, including the guard before subtraction.

| After resumption | Recorded state |
| --- | --- |
| Source | scheduler.rs comparison and emit_attack inspected for [8,12); cursor.ts conversion checked for one request. |
| Concept | relative_frame = start − block_start; start at 8 gives offset 0. Both engine paths emit B under the old restore rule. |
| Pass | ENGINE-001, engine root at restore.rs resume, with scheduler.rs witness. Client report cross-references ENGINE-001 and retains inclusive display. Check ID/owner/count for one request; withdraw if B emits once. |
| Remaining | Runtime-specific behavior and other source bounds remain unknown. Read the available language guidance and inspect those paths before a full-audit claim. |

In a real report cite actual file lines and record severity from the observed
consequence. A fresh case without an anomaly can start at resume because it
combines consequential event sources. The same trace may establish no defect.
