# Resume at a block boundary

This is an imagined mixed-language system. All sketches are illustrative,
uncompiled pseudocode, not a runtime benchmark. The Rust-owned engine and
TypeScript-owned client use integer score ticks, unique note IDs, positive
durations and forward playback. One resume uses one immutable score snapshot,
with no ties or pedals. A block is nonempty.

## Follow the source

In the imagined engine `restore.rs`, `resume` calls `active_at`, an alias
of the inclusive sounding query. Its result goes to `emit_restore`.
`scheduler.rs` compares `relative_frame` against the block length, where
`relative_frame = note.start - block_start` for eligible future starts.
It calls `emit_attack`. The client `cursor.ts` converts the score position
to an absolute tick and sends one resume request. Its display uses the
inclusive sounding query. Check conversion and identity on both sides.

At t=8, block [8,12), restore owns start < 8 < end. Scheduling owns
8 <= start < 12, with offset start minus 8. Display owns start <= 8 < end.

| ID | Interval | Restore | Schedule |
| --- | --- | --- | --- |
| A | [4,10) | once | none |
| B | [8,11) | none | offset 0 |
| C | [3,8) | none | none |
| D | [12,14) | none | none |
| E | [9,13) | none | offset 1 |

The alias in `resume` instead admits B. Both engine paths emit B. The client
can correctly display B at tick 8. A shared `active_at(include_start)` helper
leaves the choice in callers. An owned strict-crossing decision for restore
can be a private single-caller predicate. Keep the display query intact.
A historical event view can include past notes independently of either rule.

## Try to disprove it

Record ID, owner and count at the engine sink. Give A and B the same pitch
with distinct IDs. A set of pitches loses the distinction. Control for two
client requests by observing exactly one accepted request and one snapshot.
Compare an ordinary block without resume and move the cursor away from B's
attack. If the engine emits B once for that controlled resume, withdraw the
duplicate-start finding and inspect the client or downstream sink instead.
A different tick conversion would require revising the diagnosis.

For this imagined evidence, put ENGINE-001 at `restore.rs` in the engine
report with the defining line and scheduler witness when real locations
are available. Cross-reference it from the client report. Keep the client
conversion unchanged if its trace establishes the correct absolute tick.
A fresh case without an anomaly can begin at the resume operation and use
the same trace to decide whether any finding exists.

## Resume the audit

Suppose source inventory and concept aliases are recorded, but the scheduler
comparison remains untraced. Record that gap. On return check the revision
and snapshot assumptions, reread the selected identity, units and boundary
passages, then inspect the scheduler's offset and sink. The engine finding
requires the witness above. Record the remaining runtime-specific checks as
unknown until the relevant language guidance and code are inspected.
