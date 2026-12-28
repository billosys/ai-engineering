# Identity and equivalence

An engineer sees two deliveries with equal payloads. Is there one event or two?
Start with what the caller must observe. The billing service charges once per
immutable occurrence. The delivery dashboard counts attempts, including retries.
The two services can inspect the same records and need different answers.

## Change one fact

Suppose each delivery contains an occurrence ID and an immutable payload.
For now the ID is global. One sequential owner processes stable input snapshots.
This example makes no distributed exactly-once guarantee.

| Deliveries in encounter order | Billing | Dashboard |
| --- | --- | --- |
| E7 / amount 12, E7 / amount 12 | One bill for E7 | Two attempts |
| E7 / amount 12, E8 / amount 12 | Two bills, one for each ID | Two attempts |
| E7 / amount 12, E7 / amount 15 | Conflict on the second delivery | Two attempts |

Only the second ID changes between the first two rows. A set of payloads has
one member in both cases. It gives the right billing count for the retry and
loses a real charge for the distinct occurrence. Deduplicating occurrences
before counting dashboard attempts loses a delivery in the first row.
The third row violates the immutable global-ID contract. Keep the original
record and report Conflict. Overwriting it would conceal the disagreement and
could change the amount used for billing.

One possible private billing operation records the first payload for each ID.
Here and below the sketches are uncompiled pseudocode.

```text
observe_for_billing(delivery, seen):
    if delivery.id in seen:
        if seen[delivery.id] != delivery.payload:
            return Conflict(delivery.id)
        return AlreadyBilled(delivery.id)
    record_bill(delivery.id, delivery.payload)
    seen[delivery.id] = delivery.payload
    return Billed(delivery.id)
```

Assume recording a bill succeeds in this small example and the owner retains
its state. A failure, crash or concurrent owner needs a separate persistence
and recovery contract. The dashboard observes each attempt independently,
including conflicting deliveries. Counting recorded bills would hide retries
and conflicts.

Now change only the identity scope. The producer assigns IDs locally, and P/E7
and Q/E7 are distinct occurrences. Billing must key its state by
`(producer, id)`. An ID-only map would conflate them or report a false conflict.
Find the namespace in the producer's ID allocation and event contract, then
check how the receiver validates and stores the producer. If that evidence is
missing, ask the contract owner before assuming global uniqueness.

## Ask what equality means here

Identity answers which occurrence a record refers to. Structural equality
compares the chosen values field by field. Equal values can belong to distinct
occurrences, and a conflicting record can claim the same identity while carrying
different values. A projection selects the fields relevant to a particular
question. A payload-normalised summary might group amounts after normalising
formatting, while retaining a count of deliveries in each group. That grouping
serves the summary's promise and cannot replace billing identity.

Multiplicity asks how many times something occurs. Encounter order asks which
came first. A set can answer membership while discarding both counts and order.
Two identical-looking equality checks may belong to different owners when one
compares immutable event contents and the other compares display labels. Ignore
a field only when the caller's promised observation permits that distinction
to disappear.

Consider a caller choosing the first eligible request in a priority-ordered
list. The requests arrive as R9, R2, R4, with R9 and R2 eligible for the same
slot. R9 wins. Sorting by opaque ID first makes R2 win. A set of eligible IDs
can establish membership and cannot establish that winner. Preserve the
sequence for selection and use a set only for membership checks. As in
[Names as promises](./03-names-as-promises.md), display sorting can use a
separate copy without changing the caller's priority. An opaque ID carries no
rank unless its contract explicitly says so.

## Discover the rule from the consequence

Start at the charge, count, log or selection that changes. Trace the caller's
assumptions and documentation back through construction, validation, storage
keys, transformations and comparison. Then follow the result to its consumers.
For each boundary, write down the concept, invariant, owner and context. The
producer may own ID allocation, billing may own the immutable occurrence check,
and the dashboard may own attempt counting. Check the same-ID/different-payload
case, distinct IDs with equal payloads, and a producer namespace collision
before choosing a data structure.

Separate confirmed shared knowledge from a plausible guess. A matching
comparison in two modules is a lead. Look for the same promised observation
and the same reason for changing it. When the documentation and consumers
disagree, preserve the witnesses and ask the owner which contract governs.

Conceptual integrity comes from coherent promises and meanings across
consumers. It does not require one universal model or identical names. A small
private operation for checking an immutable occurrence against stored state can
help when callers share that invariant and its failure result. Keeping
attempt counting and summary grouping local makes their policies visible.
If a second billing caller needs the same conflict handling, the case for the
private operation strengthens. If one caller gains permission to correct
historical payloads, revisit the contract before sharing its update policy.
