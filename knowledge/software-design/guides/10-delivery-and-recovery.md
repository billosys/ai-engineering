# Delivery and recovery

An accepted load now owes a dispatch notification. Sending first can announce
a load that never commits. Writing first and then sending can lose the
notification if the process crashes between the two.

## Record the obligation

Commit an outbox record with the admission and load in the same durable
operation. Give it a stable effect ID and immutable payload. Full creates
no outbox record. A relay reads committed records and attempts delivery.
A locally written record establishes an obligation to attempt delivery.
Transport acceptance establishes only what the transport promises. Recipient
acceptance depends on the recipient's own API. Record the relevant outcome
before marking the obligation complete.

Suppose the recipient accepts the notification and the relay crashes before
recording the acknowledgement. On restart it sees pending work and sends
again. Admission remains committed. Starting a new admission under a fresh ID would risk adding a
load. The outbox by itself cannot prove that an external effect occurred
exactly once.

## Follow the recipient

A cooperative recipient can atomically record the effect ID with its own
effect and replay the decision for the same payload. Conflicting reuse must
be rejected. That promise depends on its namespace and retention period.
The recipient can refuse invalid or obsolete work, or never recover.
A physical action or third-party effect outside its atomic boundary needs
a separate contract.

With an uncooperative recipient and a lost reply, another attempt may repeat
the effect. Report the external outcome as unknown when it cannot be
established. A status query may help if the recipient offers an authoritative
one. Changing the ID makes deduplication less useful and can duplicate work.

## Recognise stalled work

For an illustrative two-minute recipient-acceptance objective, inspect the
oldest pending age, retry-due time, last outcome and relay progress or
heartbeat. A fresh burst with advancing progress differs from overdue work
with no progress. A heartbeat alone does not establish delivery. Bound
retry frequency and concurrency so recovery does not overwhelm the recipient.
Permanent rejection needs review, not endless retries. Pending records and
backpressure consume capacity.

An operator can inspect the original ID and payload and the recipient's
status, restore service or configuration if authorised, then resume with
the same ID. Preserve unresolved work and its uncertainty. As a practical
check, walk the crash after recipient acceptance through both contracts.
A cooperative recipient replays its decision within its retention window.
An uncooperative one may repeat the effect, even though the local admission
appears only once.

If notification need not be durably owed, a synchronous send after saving can
report saved but not notified. That simpler choice leaves follow-up to the
caller. Use the outbox when durable eventual attempts are part of the
promise, and state the limits when recipient acceptance cannot be established.

The [Transactional outbox pattern](https://microservices.io/patterns/data/transactional-outbox.html)
describes the relay's duplicate-publication risk. The recipient contract here
is an additional design choice.
