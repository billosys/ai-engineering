# Choosing a shape

The depot team proposes a queue for load admission. The terminal receives a
receipt immediately and displays Accepted. A driver starts loading. When the
worker finally reads the request, another load has consumed the remaining
capacity. The receipt was durable. The admission never happened.

Before choosing a queue or a service, ask what the person at the gate must
know. In this example the terminal and importer need a durable admission result.
The driver must know before loading, even during a 20-minute WAN outage. The
owner reserves some capacity for emergencies. The depot holds the policy and
current occupancy locally.

## Compare two promises

One choice is a local sequential admission owner with a transactional local
registry. It decides against current occupancy and records the result and any
load together. Assume one active owner, stable locally available policy and
state during the decision, and recovery from committed registry state after a
restart. Both callers receive Accepted or Full without a WAN round trip.
Invalid requests and unavailable or uncertain results need their own responses.

Another choice is a durable intake journal with a later admission worker.
A local journal can accept requests during the outage and return Pending with
a receipt ID. A worker decides against capacity later. The journal needs
recovery and replay, backlog monitoring, a way to communicate decisions and
a policy for stalled work. The worker still needs an authoritative capacity
decision. A receipt alone cannot reserve a slot.

For the first promise, choose the local owner. Consider illustrative design
inputs of 40 requests per second at peak and a decision within 250 ms of
submission at the depot. These are proposed requirements, and we have no
measured latency or throughput here. Receipt latency ends when durable intake
is acknowledged. Decision latency ends when the durable admission result is
available to the caller. A quick Pending response cannot meet a decision
deadline by itself.

Change the promise so that drivers can wait for a later decision and Pending
is acceptable during outages. Now compare both choices on the same stream
and decision outcome. If the measured local decision latency misses the agreed
budget, while durable intake meets its capture budget and the worker meets
the eventual decision service objective, the journal becomes competitive.
A separately operated worker can absorb bursts and run on its own schedule
when the business can tolerate that delay. Check the backlog during recovery
as well as the normal rate.

“We may need many services later” gives no present reason to split the
decision. A remote split introduces communication failures and interfaces
whose state and ownership both sides must understand. Separate deployment can
earn that cost when a worker needs independent scaling and its delayed result
is useful. During the original outage, a worker reachable only across the WAN
cannot decide for the gate. A local queue and
local worker can preserve intake and may also deliver a timely decision.
Measure the whole path against the same 250 ms deadline at 40 requests per
second. Queueing, worker scheduling and handoff add costs, along with backlog
and recovery work. A local worker can serialise ownership and absorb bursts.
Its decision latency and operating cost can justify it if it meets the gate's
promise. The receipt alone still establishes only durable intake.

## Try the distinction before committing

Propose a disposable registry and journal behind interchangeable intake
adapters. Replay the same prerecorded requests and record receipt and decision
times separately, along with each ID, result and committed load. Use the same
capacity, reserve, arrival schedule and outage in both runs. Check that an
Accepted result corresponds to one committed load and Full to none. Pending
must remain distinguishable from either result.

Stop the process after the durable write and before the reply, restart, and
retry the same request ID with the same contents. Under the proposed registry
contract the retry returns the recorded decision without another load.
Under the journal contract it finds the same intake record and can retrieve
the eventual decision without creating another request. A conflicting reuse
of the ID must be surfaced. If a result cannot be established, report the
uncertainty and preserve the ID for safe follow-up.

These are proposed observations, and the experiment has not been run.
Discard the disposable stores and adapters after the comparison. Once external
callers depend on Pending, reversing the decision also requires migrating
their status handling and draining or reconciling the journal. A fast receipt
with the wrong meaning is a failed experiment even if its timing looks good.

The next question is who should know the policy and storage details. Read
[Boundaries and knowledge](./08-boundaries-and-knowledge.md).
