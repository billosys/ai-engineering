# Function decomposition

All code sketches here are illustrative pseudocode and have not been compiled.

## The note that sounded twice

You press Play at the bassoon's entrance. The score shows one note. The event
log shows two starts for that note at the same tick. Resume has restored every
note sounding at the cursor. The scheduler has started every note due in the
first block. Read either description on its own and it sounds reasonable.

Which operation owns the note that starts *now*?

Consider a discrete score with unique event identities and positive durations.
There are no pedals or ties. We resume once, moving forward into a nonempty
block of integer ticks. A note occupies the half-open interval from its start
to its end. Both passes visit the same immutable score.

The general `is_sounding` query asks whether `start <= cursor < end`. It includes
a note attacked at the cursor. Resume needs to restore notes already under
way, while the scheduler owns every attack in `[cursor, limit)`. The old
restore loop used the general sounding comparison, so an attack at the cursor
belonged to both passes. The log exposes the overlap. What the instrument
makes of two starts is a separate question.

The intended partition is simple. Restore when the start is strictly before
the cursor and the end is strictly after it. Schedule when the start is at or
after the cursor and before the limit. Notes ending at the cursor belong to
neither pass. Notes starting at the limit wait for the next block.

## Name the decision

Here is the old restore test inline. The scheduler runs after this loop.

```text
for note in score:
    if note.start <= cursor and cursor < note.end:
        restore(note)
schedule_attacks(score, cursor, limit)
```

A faithful extraction first gives that *same* comparison a private name:

```text
_sounding_at(note, cursor):
    return note.start <= cursor and cursor < note.end

for note in score:
    if _sounding_at(note, cursor):
        restore(note)
schedule_attacks(score, cursor, limit)
```

This makes the query visible but leaves the duplicate start in place. It
would be a poor name for a helper advertised as deciding what to restore.
Keep the general sounding query's inclusive start for its other callers.
Changing that shared query would lose the note at the cursor in a display
or any other caller asking what is sounding.

Now repair the restore boundary. A private predicate can express the narrower
decision even with one caller.

```text
_continues_across(note, cursor):
    return note.start < cursor and cursor < note.end

resume(score, cursor, limit):
    for note in score:
        if _continues_across(note, cursor):
            restore(note)
    schedule_attacks(score, cursor, limit)
```

The repaired inline form uses exactly the same comparisons.

```text
resume(score, cursor, limit):
    for note in score:
        if note.start < cursor and cursor < note.end:
            restore(note)
    schedule_attacks(score, cursor, limit)
```

The caller can trust `_continues_across` to mean that the note crosses the
cursor strictly. The word *across* matters. A maintainer might reach for
`is_sounding` because both names seem to describe an active note. That
substitution admits B again. The narrower name keeps the distinction between
displaying a sounding note and restoring one already under way in view.
The loop still shows who restores and when scheduling begins.

There is a cost. Someone checking the partition must open the helper to see
both inequalities together. A named local expression such as
`continues = note.start < cursor and cursor < note.end` keeps the boundary
beside the action. I would use the private predicate when the caller reads
more clearly as a sequence of restoration decisions and the scheduling step.
When the caller is itself explaining the boundary, the inline form or named
local can make the check easier. A change to pedals, ties or the resume
direction would reopen the helper's meaning and its contract with scheduling.

Check the extraction with the old comparisons and the same event log on both
versions. Then check the repair against the intended ownership. These are
separate changes with separate expectations.

## Follow the events

At cursor 8 and limit 12 the score contains A `[4,10)`, B `[8,11)`,
C `[3,8)`, D `[12,14)` and E `[9,13)`.

| Event | Old restore | Schedule in [8,12) | Repaired restore |
|---|---|---|---|
| A | once | none | once |
| B | once | once | none |
| C | none | none | none |
| D | none | none | none |
| E | none | once | none |

The old inline and extracted versions both start B twice, once per owner.
The repair starts A once through restore and B and E once through scheduling.
A set of started identities would erase the evidence of B's second start.
Record identity, count and owner. No order is specified for equal attacks.

On uninterrupted playback the next block `[12,16)` schedules D once. E
continues without another restore because ordinary block scheduling only
starts attacks. A general sounding query at 8 still includes B. Test that query
through its own caller as well as checking the resume log.

## The queue that lost its next note

Suppose a single owner has a time-ordered queue with attacks at 9 and 12.
The current exclusive limit is 12. Consider this tempting predicate.

```text
has_due_event(queue, limit):
    event = queue.pop_front()
    return event exists and event.time < limit
```

The first check removes 9 and returns true. If the caller then pops the event
to process it, it gets 12 instead. Even without that pop, a second check
removes 12 and returns false. The future event has vanished. A name that
sounds like an inspection has hidden the very state change the caller needs
to control.

A non-consuming peek can inspect the head and leave removal explicit. When
the caller always wants to take a due event, keeping the check and removal
together under a truthful name is clearer:

```text
take_if_due(queue, limit):
    event = queue.peek_front()
    if event is absent or event.time >= limit:
        return absent
    return queue.pop_front()
```

The first call returns 9 once. The next returns absence and leaves 12 queued.
The owner can test this through the returned values and the remaining queue.
The example assumes one owner. With concurrent consumers, the check and
removal need an atomic operation or an appropriate lock covering both.
Separating a peek from a later pop does not by itself guarantee the same
event will still be there.

## Try the decision away from music

A renderer is the sole caller of a page selection block. The input is an
immutable list, `0 <= start <= count`, and `size` is a positive integer.
The page is contiguous and half-open. With R0 through R4, start 2 and size 2
give end 4, records R2 and R3, and next offset 4.

```text
count = length(records)
end = min(start + size, count)
page = records[start:end]
next_offset = end if end < count else absent
render(page)
return next_offset
```

Keep the bounds beside the slice. A helper that only computes the end makes
the reader follow another call to check the relation between the bounds and
the slice. The renderer can see the whole choice locally.

Now change the requirement. The page skips records hidden by a pure
visibility policy and reports whether another eligible record exists. The
renderer is still the only caller. A separate pure selection operation now
has a useful promise. It returns the visible records and the index of the
first eligible record *not returned*, or absence if none remains. The next
request resumes inclusively at that index.

```text
select_visible_page(records, start, size, visible):
    count = length(records)
    page = []
    for index from start to count exclusive:
        if not visible(records[index]):
            continue
        if length(page) == size:
            return page, index
        append records[index] to page
    return page, absent

page, next_offset = select_visible_page(records, start, size, visible)
render(page)
return next_offset
```

The scan goes forward once. Lookahead inspects the next eligible record and
leaves it for the next request. With R0 visible, R1 hidden, R2 visible,
R3 hidden, R4 visible, R5 hidden and R6 visible, start 2 and size 2 return
R2 and R4 with next offset 6. Resuming at 6 returns R6 with no continuation.
Remove R6 and the first page still returns R2 and R4, with no continuation
despite the hidden R5. Slicing two consecutive records and filtering would
return only R2. Stopping at R4 cannot establish whether a continuation exists.

The interface now carries a visibility policy and a continuation contract.
That cost buys the renderer freedom from scan and lookahead details. Test the
rendered records and returned continuation through the renderer, including
both versions of the list. A second caller and a public test hook are
unnecessary.

Scope determines who can call a helper. Readability depends on what the
name lets a reader leave unexplored. A private helper can be tested through
the operation that uses it. Reuse may strengthen the case, but a second
caller is no requirement. Ask how stable the invariant is and whether another
interface adds more to remember than it removes. Line counts alone cannot
settle that question.

Martin Fowler's [Function Length](https://martinfowler.com/bliki/FunctionLength.html)
emphasises the distance between a function's intention and its implementation.
In the [Ousterhout and Martin exchange](https://github.com/johnousterhout/aposd-vs-clean-code/blob/main/README.md),
Ousterhout warns that small, entangled methods can make readers chase details
across interfaces. Martin favours meaningful, descriptive extractions and
also acknowledges that trivial wrappers can be poor choices. Our queue
example puts the question of hidden effects in concrete terms. Before extracting,
ask what the caller may safely forget and what it must still know.
