# Units and valid models

A worker imports a timeout from an API in seconds. The configuration screen
shows the same raw number beside the label “minutes”. At zero both paths mean
no wait. Change only the value to 90. The worker waits 90 seconds, while the
screen promises 90 minutes, or 5,400 seconds. If the operator saves the number
as minutes, the next worker waits sixty times as long.

Before choosing a type, name the quantity and its domain. For this worker a
bounded duration is a finite integer number of seconds from 0 through 86,400
inclusive. The timeout uses zero to mean no wait. A validated duration is
immutable. Choose a numeric representation that can hold 86,400 and the
conversion result after the range check. The range is a rule of this example,
and a different worker may need a different range or resolution.

## Follow the quantity

The API supplies a tagged value. The boundary checks its tag, numeric form
and range before constructing the canonical value. The screen may accept
whole minutes under the same duration limit. Check the minute range before
multiplying, so an oversized input cannot overflow during conversion. A
wrapper around a number alone cannot establish any of these checks.

The sketches are illustrative, uncompiled pseudocode. Numeric checks below
reject malformed values, nonfinite values and fractions without coercion.

```text
parse_duration(tag, raw):
    if tag not in {seconds, whole_minutes}:
        return InvalidUnit
    if not finite_integer(raw):
        return InvalidNumber
    if tag == seconds:
        if raw < 0 or raw > 86400:
            return OutOfRange
        return ValidDuration(seconds=raw)
    if raw < 0 or raw > 1440:
        return OutOfRange
    return ValidDuration(seconds=raw * 60)
```

Only the validating constructor can create a ValidDuration. Its stored seconds
cannot be changed after construction. If a language permits direct construction
or mutation, enforce the invariant at every available construction or mutation
boundary instead of relying on the name of the wrapper.

Trace 90 seconds through the system. The API supplies (seconds, 90), validation
creates a duration of 90 seconds, storage records the schema and unit with 90,
and reload validates that record before recreating 90 seconds. The timer
receives 90 seconds. The display formats the value as 1m30s without changing
it. The display is a view and need not be a valid input to the whole-minute
editor. Keep the exact value available when editing would otherwise lose it.

For example, storage might use a record with schema `timeout-v1`, unit
`seconds` and value 90. The reader checks the schema and unit, then uses the
same validating boundary on the deserialised value. Reject an unknown schema,
missing unit or invalid value before starting the timer. A successful write
does not make arbitrary bytes safe to read.

A consumer accepting only integer minutes has a narrower interface. Check
divisibility before writing or sending.

```text
export_whole_minutes(timeout, destination):
    seconds = timeout.seconds
    if seconds mod 60 != 0:
        return PrecisionLoss
    return destination.write_or_send(seconds / 60)
```

120 seconds exports as 2 minutes. 90 seconds returns PrecisionLoss and the
destination receives nothing. Zero exports as zero minutes, so that case alone
cannot distinguish conversion from copying. Truncating 1.5 minutes to 1 would
lose 30 seconds. Keep exact seconds where the consumer can support them, or
choose another representation that preserves the value. If the product later
authorises rounding, specify the direction and when it occurs. Callers must
then know that the exported duration can differ from the original.

## Valid fields can form an invalid window

A RetryWindow has an earliest and latest delay. Each is a valid duration, and
the earliest must be no greater than the latest. The scheduling owner accepts
only a confirmed window. Its constructor checks both fields and their relation.

```text
confirm_window(draft):
    if either field is missing:
        return Incomplete
    earliest = parse_duration(draft.earliest.unit, draft.earliest.value)
    latest = parse_duration(draft.latest.unit, draft.latest.value)
    if either parse failed:
        return InvalidDuration
    if earliest.seconds > latest.seconds:
        return InvalidWindow
    return ValidWindow(earliest, latest)
```

Earliest 120 seconds and latest 90 seconds each pass the duration check.
Together they fail the window check. The pair (90, 120) succeeds.
The editor may temporarily hold a missing latest or reversed fields while
someone types. That draft is useful editing state. On confirmation, return
Incomplete or InvalidWindow as appropriate without committing or scheduling.
The owner creates the immutable confirmed value only after validation succeeds.

The window proves the relationship between its own values. It does not prove
that a changing deadline, capacity or policy still permits a retry. The
scheduling owner checks those facts against the relevant snapshot and applies
its own policy before scheduling. A valid window can still be refused.

Timeout and retry delay share the bounded duration representation here.
Their meanings belong to their callers. If retry policy later requires a
positive minimum delay, apply that check at window confirmation. Zero can
still mean no wait for a timeout. A shared duration validator that banned zero
would change the timeout contract as well.

## Choose the representation at the boundary

A raw transport record with explicit unit tags preserves what arrived and
makes malformed input available for a useful error. An editor can retain
partial text and missing fields. Every consumer of such a record must remember
to validate it and interpret its tag. Passing it directly to the timer makes
the unit mistake easy to repeat.

A validated record or constructor lets internal callers rely on bounded
seconds and ordered windows. It costs a conversion at each entry point,
including deserialisation, and the interface must prevent bypassing the
checks. Boundary adapters keep the conversion and the consumer's precision
limit visible. They also add failure cases callers must handle. Keep raw
drafts separate from confirmed values when editing requires incomplete state.
If the domain instead permits fractional seconds, reconsider the canonical
resolution and every conversion that currently depends on integer seconds.

As with [Identity and equivalence](./04-identity-and-equivalence.md), ask which
observation the caller needs. Two differently tagged inputs can denote the
same duration after validation. A raw record can still differ in its original
tag and spelling. Compare canonical durations for scheduling and retain raw
input separately when its exact form matters to the editor or an audit.
