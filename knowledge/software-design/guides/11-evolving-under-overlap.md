# Evolving under overlap

Old and new depot readers and writers are active together. Extracting the
same admission rule while preserving ordering, errors and effects is a
refactoring. Allowing half-slot loads changes behaviour. Agree when that
change may begin and which versions can read its results.

## Keep the representations consistent

Old stored integer slots range from 0 to 255. New half-slot units must cover
0 to 510 to preserve that domain. During overlap keep legacy slots canonical,
the new projection exactly twice the slots, and fractional loads disabled.
A naïve backfill reads 7 slots, an old writer commits 8, and the backfill
writes 14 units. New readers now see stale occupancy.

Before backfill, install storage-side compatibility for the actual old
writers. Every legacy write must atomically maintain or invalidate the
projection and advance a revision. Backfill writes only if the source revision
still matches, then retries after a stale read. New compatibility writers
maintain both exact values too. Readers must use the canonical value or
recompute when the projection is invalid. These operations require storage
that enforces the revision check and update atomically.

Check the real old-writer path between backfill read and write. The stale
write must fail or be superseded, and the result must be 8 slots and 16 units.
A new-only round trip can pass while the old path leaves stale data.
The boundary check 255 slots to 510 units catches a representation too small
for the old domain. If downtime is acceptable, stopping all writers for a
brief migration can be cheaper.

## Name the rollback boundary

Before enabling odd half-slot values, fence or retire old readers and writers,
including delayed jobs and replay consumers. Account for backup and restore
procedures. Keep old columns present and current for as long as rollback to
the old binary is claimed safe. Never round a one-unit value into old slots.

Under this protocol the first committed odd value ends safe old-binary
rollback because the old binary cannot represent the state. If old columns
stop being maintained or are removed earlier, rollback becomes unsafe earlier
even with even values. Disabling the feature stops future odd values.
Removing columns is a separate schema change with its own rollback boundary.

An old backup can discard accepted loads and effect identities. Restoring it
requires reconciliation of those facts and any external effects. Prefer
forward recovery of accepted data when old code cannot represent it safely.

The transition phase in Sadalage and Fowler's
[Evolutionary Database Design](https://martinfowler.com/articles/evodb.html)
motivates supporting multiple versions during migration. The revision
protocol and precise rollback boundary here follow from this example's
assumptions.
