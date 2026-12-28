# Boundaries and knowledge

The depot uses a local admission owner. A developer extracts a shared
`fits(ceiling, occupied, reserve, requested)` helper. The terminal reads the
registry and chooses a reserve of two. The importer does the same. When
emergency vehicles need three reserved slots, the terminal changes its
argument and the importer continues admitting loads under the old policy.
The shared comparison has concealed two policy decisions.

## Put the decision with its owner

Give both callers an admission operation, illustrated here in uncompiled,
language-independent pseudocode.

```text
admit(vehicle_id, request_id, measured_load) -> admission_result
```

The owner obtains capacity, occupancy and reserve from its own state and policy.
It validates the request, checks the policy and records the result and effect
together. Assume one active sequential owner and an atomic registry transaction
for the decision and its effect. Repeated IDs with the same contents return the
recorded result, and conflicting contents are rejected. A lost reply can leave
the caller uncertain. It can ask about the same ID. The snapshot check in
[Finding shared rules](./06-finding-shared-rules.md) followed by a later write
alone cannot protect against concurrent writers.

Accepted means the load was recorded. Full and invalid requests create no
load. An unknown outcome requires follow-up with the same ID and contents.
The terminal may display a warning and the importer may record a row error.
Those presentation choices belong to the callers. Neither supplies a reserve,
lock order or column name, or coordinates separate check and write calls.

## Follow calls and knowledge separately

| View | Direction | What it means |
| --- | --- | --- |
| Runtime calls | Terminal or importer → admission owner → registry adapter | The owner invokes storage while deciding and recording. |
| Source knowledge | Terminal and importer → admission command and result | Callers know the public promise and their own presentation policy. |
| Source knowledge | Admission owner → its policy and owned storage operation contract | The owner specifies the storage operations it needs. |
| Source knowledge | Registry adapter → owner’s storage contract and storage schema | The adapter implements the contract and knows the driver and columns. |

The owner can call an adapter without importing the adapter's driver or
schema. The source dependency points towards the contract it implements.
A module can be a cohesive part of one process. It need not be a class,
package or network service. If policy and the private concrete registry change
and deploy together, keeping them in one cohesive module may cost less than
introducing an interface. Add a seam when independent change or a useful test
requires it, and specify the operation's atomicity and failure behaviour.

Parnas proposes decomposing around difficult or changeable design decisions
that a module can hide, instead of simply following processing steps.
His [Criteria and Conclusion](https://john.cs.olemiss.edu/~hcc/csci658/notes/localcopy/Parnas_Criteria_Decomposing.pdf)
also examine how an interface can reveal unnecessary ordering. Applying that
idea to depot admission is our example. Here the decision worth hiding is
the reserve policy, while the public result and its effects remain visible.

## Change one policy

Let the owner select reserve by vehicle class from its policy. Ordinary
vehicles reserve two slots and emergency vehicles reserve three. With capacity
10, occupancy 7 and a request for 1, ordinary admission reaches the effective
ceiling of 8. Emergency admission has no available slot and returns Full.
Reset the state before each terminal and importer probe. Each ordinary probe
must record exactly one load, and each emergency probe must record zero.
Derive these expectations from the stated policy and the observed registry
writes, independently of the production helper.

A caller still supplying reserve two would admit the emergency load. With the
wide helper, each caller and its tests must change when class policy changes.
With the owned operation, change the owner's policy and its policy tests once.
Both public callers continue to supply identity and measured load. Exercise
both paths to catch a caller bypassing the owner. Historical reporting still
includes existing loads, even when the new policy would refuse another load.

A pure rule can be tested with explicit snapshots to expose arithmetic and
policy boundaries. Public-path tests check which policy the owner actually
uses and what it writes. A fake registry can help observe calls, but cannot
establish driver behaviour, durability or concurrent safety. Probe the real
storage boundary for those claims. If another writer can change occupancy,
revisit the sequential assumption and enforce the decision at the storage
boundary.

If the registry is a private detail with no independent change or testing
need, keep the concrete implementation behind the module. If another depot
must independently deploy the owner, the boundary now needs a communication
and failure contract. Reconsider the shape in [Choosing a shape](./07-choosing-a-shape.md)
before turning a local call into a remote one.
