# Atomic admission

Two terminals each request one slot for a depot vehicle. Capacity is 10,
occupancy is 7 and the reserve is 2. Both read the same snapshot, both see
one admissible slot, and both write. Occupancy reaches 9 when the policy
permits 8. A shared comparison cannot protect the state it inspected.

## Own the decision and the write

For this example assume a durable registry that can serialize each admission
against all changes to the vehicle's policy and occupancy, and atomically
commit the load and decision record. All writers must use this boundary.
The owner obtains the reserve from policy. Neither caller supplies it.
The following sketch is language-independent and uncompiled.

```text
admit(producer, depot, request_id, contents):
    within serialized durable registry operation:
        key = (producer, depot, request_id)
        if key has a recorded decision:
            if recorded contents != contents:
                return Conflict
            return recorded decision
        validate contents and current policy and state
        if invalid:
            return Invalid without a load
        if requested slots exceed currently admissible slots:
            record key, immutable contents, Full
            commit
            return Full
        record load and key, immutable contents, Accepted
        commit
        return Accepted
```

The operation must protect the read, identity lookup and write together,
including against a second writer using the same key. A transaction name
alone does not establish this isolation. The sketch assumes valid positive
slot counts and a policy that validates the physical bounds before computing
available slots. Invalid input creates no load. Storage or lock failure is
an operational failure, and a caller unable to establish the outcome receives
Unknown. No network call runs under this boundary.

## Try the competing requests

Interleave distinct IDs X and Y against the initial state. Exactly one can
be Accepted, the other Full, and occupancy ends at 8. Either may win.
Now start again and submit X twice with identical contents. Both receive the
same recorded decision and only one load is added. Changed contents for X
produce Conflict without changing the original. A unique ID alone cannot
protect capacity across distinct IDs. A capacity lock alone cannot prevent
a repeated ID from consuming a second slot.

A crash before commit leaves no committed decision. A crash after commit
but before reply leaves the caller uncertain. A timeout does not stop the
owner. An absent status while the first request is in flight gives no
permission to invent a new ID. Query or retry the same key and contents.
Replay Accepted even if the vehicle is now full. Replay a recorded Full
even after space frees. A new intention requires an explicit business
decision and a fresh ID.

The guarantee lasts within the producer and depot namespace and the retained
decision period. Forgetting X lets a late retry look new. A shorter retention
period needs enforced expiry or reconciliation before accepting old requests.
The registry and its lifecycle cost storage and maintenance.

One active sequential process with a durable atomic registry can be cheaper
than a distributed lock. A mailbox alone loses restart evidence. A second
writer or failover owner changes the assumption and requires a boundary that
also excludes competing owners. See [Delivery and recovery](./10-delivery-and-recovery.md)
for work owed after admission.

AWS's [Making retries safe with idempotent APIs](https://aws.amazon.com/builders-library/making-retries-safe-with-idempotent-APIs/)
describes recording a request token with its mutation and handling late
requests. The depot's retention and replay policy is the example's contract.
SQLite's [atomic commit](https://www.sqlite.org/atomiccommit.html) and
[isolation](https://www.sqlite.org/isolation.html) explain distinct storage
properties to check when choosing an actual registry implementation.
