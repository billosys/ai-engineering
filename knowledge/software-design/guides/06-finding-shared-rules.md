# Finding shared rules

The depot adds a two-slot reserve to its planner. At eight occupied slots on a
ten-slot vehicle, the planner returns FULL for one more item. An importer still
creates a manifest for that item. Where else must the reserve change?

Searching for FULL finds the planner. The manifest constructor rejects with an
error when occupied plus incoming exceeds its ceiling. It never says FULL.
Before merging the checks, ask whether both paths admit new loads to the same
vehicle or merely happen to compare similar numbers.

## Follow the load

Start at the effect. The planner calls `plan_load`, which writes a reservation
through `record_load`. The importer calls `import_row`, which calls
`Manifest.new` before `save_manifest` writes the load. Both writes add a new
load to the same vehicle. Follow their inputs back to the vehicle record and
forward to the readers of those writes.

In this example the planner's `free_bays` is computed from stored
`vehicle.limit - vehicle.used`. The constructor's `ceiling` comes from
`vehicle.limit`, its `occupied` from `vehicle.used`, and its `incoming` from
the imported row's item count. The planner's requested count comes from its
selected items. Both counts mean slots because each item occupies one slot.
The same sequential owner reads a stable snapshot for either admission.
The stored aliases and the write paths give us a reason to compare the rules.

Follow the constructor's validation, any conversion of row fields, and the
comparison itself. Check the readers of the reservation and manifest, the
caller contracts, tests and documentation. Where history is available, inspect
which changes to capacity policy touched each path. A search for a sentinel or
one field name can miss a caller that expresses the same decision differently.
If the fields refer to different vehicles or snapshots, the apparent match
needs further evidence.

## Compare the promises

Under the old zero-reserve policy, for a physically valid snapshot, the
planner's intended check is
`request <= ceiling - occupied`. The constructor's intended check is
`occupied + request <= ceiling`. Over mathematical integers, adding
occupied to both sides gives the second from the first. Here all quantities
are finite integers from 0 through 255 and are measured in slots. The
physical state must satisfy `occupied <= ceiling`. These assumptions matter
when the machine uses bounded unsigned arithmetic.

| Ceiling | Occupied | Request | What the comparison reveals |
| --- | --- | --- | --- |
| 10 | 8 | 2 | Both intended forms admit exactly two slots. |
| 255 | 250 | 10 | Only five slots remain. Wrapping 260 to 4 can make the addition check admit an oversized load. |
| 10 | 11 | 0 | Subtraction can underflow. Saturating at zero can conceal the invalid physical state and allow a zero request. |

Validate the state before subtracting. For valid physical state, compare the
request with the remaining capacity. A counterexample can disprove a proposed
implementation; several agreeing examples cannot establish the common contract.

Change one fact. An incoming item now occupies two slots. Counting one item as
one slot at nine occupied out of ten would admit it incorrectly. The slot rule
can remain, but each adapter must obtain the actual slot cost. If one path
counts items and another measures slots, matching integers provide too little
evidence to share their comparisons as written.

## Change the policy once

The owner now reserves two slots for emergencies. If only the planner changes,
the importer still admits one slot at eight occupied of ten. Both paths govern
new admission, so put the reserve decision behind one operation owned by the
admission policy. Keep FULL for the planner and the constructor's error for
the importer. Their callers can keep handling their existing result shapes.

A shared function still fails if each caller supplies the reserve. The planner
could pass two while the importer passes zero. Give one admission owner the
vehicle's capacity, occupancy and reserve policy. Both public paths ask that
owner using the vehicle identity and measured request. Only the owner reads
the policy and state together.

The following uncompiled pseudocode shows the owner and its callers. The
owner holds a stable snapshot throughout each sequential admission. Scalar
validation rejects nonintegers and values outside 0..255.

```text
admission_owner.decide(vehicle_id, request_slots):
    snapshot = own_vehicle_snapshot(vehicle_id)
    ceiling = snapshot.physical_ceiling
    occupied = snapshot.occupied_slots
    reserve = snapshot.reserve_policy
    if any scalar is outside the integer domain 0..255:
        return InvalidInput
    if reserve > ceiling:
        return InvalidPolicy
    if occupied > ceiling:
        return InvalidState
    if request_slots == 0:
        return NoChange
    effective = ceiling - reserve
    if occupied > effective:
        return Full
    if request_slots > effective - occupied:
        return Full
    return Allowed

plan_load(vehicle_id, items):
    decision = admission_owner.decide(vehicle_id, measured_slots(items))
    if decision == Allowed:
        return record_load(vehicle_id, items)
    if decision == Full:
        return FULL
    return planner_result_without_write(decision)

import_row(vehicle_id, row):
    manifest = Manifest.new(vehicle_id, row)
    if manifest is not a successful manifest:
        return manifest
    return save_manifest(manifest)

Manifest.new(vehicle_id, row):
    decision = admission_owner.decide(vehicle_id, measured_slots(row.items))
    if decision == Allowed:
        return create_manifest(vehicle_id, row)
    if decision == Full:
        return CapacityError
    return constructor_result_without_manifest(decision)
```

Neither adapter can choose the reserve. Only Allowed creates a load.
NoChange creates no manifest or reservation. InvalidPolicy and InvalidState
refuse new work and preserve the existing evidence. This sequential example
makes no concurrency guarantee. The actual state owner must enforce the check
against the state at final admission if other writers can change it.

Change the owner's reserve from zero to two once. Check the planner and
importer independently against the same initial state. At eight occupied of
ten, both reject a request for one and neither writes. At seven occupied, both
allow one, reaching the effective ceiling of eight. Reset the state between
these positive checks so the second caller sees the same occupancy. A helper
that accepts a caller's reserve could let the importer pass zero and fail
this public-path check.

The decision table uses the owner's snapshot and policy.

| Ceiling | Occupied | Reserve | Request | Result |
| --- | --- | --- | --- | --- |
| 10 | 7 | 2 | 1 | Allowed, exactly at the effective ceiling |
| 10 | 8 | 2 | 1 | Full, although physically possible |
| 10 | 9 | 2 | 1 | Full, with history retained |
| 10 | 9 | 2 | 0 | NoChange, with no new effect |
| 10 | 11 | 2 | 0 | InvalidState |
| 10 | 8 | 11 | 1 | InvalidPolicy |

The reserve can put existing loads above the new admission threshold.
They remain valid historical loads. The archive must report them, including
the nine occupied slots. Reusing the admission filter for reporting would hide
history. If a future requirement explicitly calls for a view of currently
admissible loads, name that view separately and keep the full archive.

## Decide what deserves sharing

A claim that every ceiling comparison governs new admission is false if an
archive uses a ceiling to describe past loads. If we have only seen two
comparisons and cannot trace their writes or owners, sharing remains a
hypothesis. If one path reserves emergency capacity while another reports
physical occupancy, both policies may be legitimate. Ask which decision each
caller needs before choosing a common operation. Here the two admission
paths share an owner and a reason to change.

Textual or structural resemblance can locate a candidate. The same knowledge
can also appear in different code, as the planner and constructor show.
Separate representation checks, validation and policy when they have different
owners or reasons to change. A common bounded number can serve several policies
without making those policies identical, as in
[Units and valid models](./05-units-and-valid-models.md).

Check expected results independently from the production helper. For example,
derive Full at eight of ten with reserve two from the two reserved slots,
then check each adapter's result and absence of writes. Calling
`admission_owner.decide` to compute the expected answer could make both test and
implementation accept the same mistake. An independent calculation in a test
can be worth keeping even when its shape resembles production code.

Parnas's [Criteria and Conclusion](https://john.cs.olemiss.edu/~hcc/csci658/notes/localcopy/Parnas_Criteria_Decomposing.pdf)
propose organising modules around design decisions they hide, including
decisions likely to change. In [The Wrong Abstraction](https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction),
Sandi Metz describes undoing an abstraction that has accumulated
caller-specific conditions and restoring the callers' code to reconsider the
relationship. Here the shared decision is admission to one physical capacity.
If the importer instead records past loads, that premise disappears. Keep its
policy separate and reconsider the boundary before adding a flag to the helper.
