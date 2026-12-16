# Maintenance and media records

[Home](../README.md) · [Detailed maintenance plan](../templates/mop.md) · [Detailed media record](../templates/media-record.md)

Copy the relevant blank record into the approved ticket or evidence system. Store completed records with the incident evidence. Use UTC for handoffs and observations.

## Maintenance checklist

Use with the [six-step method of procedure](01-mop.md#the-six-steps).

```markdown
# Method of procedure

- Ticket, approved procedure, and service-manual revision:
- Asset hostname, serial, rack/U, and affected service:
- Scope, expected impact, and window (UTC):
- Technician, approver, and escalation contact:
- Preconditions and evidence: asset match, workload drain, backup and recovery
  access, spare compatibility, redundancy, and applicable ESD or isolation controls

| Step and action | Owner | Expected result and stop condition | Observed result, time, and evidence |
| --- | --- | --- | --- |
| 1. Verify asset and safety | | | |
| 2. Isolate the fault | | | |
| 3. Preserve baseline and confirm evidence is readable from the recovery location | | | |
| 4. Perform the approved intervention | | | |
| 5. Verify recovery through the agreed observation window | | | |
| 6. Update records and close, or escalate | | | |

- Fiber, if applicable: mapped endpoints and sources, isolation owner for each
  source, approved dark-fiber check and result, and restoration owner
- PSU, if applicable: mapped upstream feeds, supported swap procedure, current
  load versus surviving capacity, and compatible replacement part
- Recovery pass criteria: baseline, target inventory/counters, service check,
  observation duration, and escalation trigger
- Recovery or rollback: trigger, feasible action or escalation, and owner
- Closure: results, old/new replacement part serials, inventory and custody
  updates, and accepting owner and time
```

## Sanitization and disposition record

Use one record per device with the [controlled workflow](06-media-sanitization.md#decision-workflow). The fields are adapted from [NIST SP 800-88 Rev. 2, Section 4.6 and Appendix C](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-88r2.pdf).

```markdown
# Device sanitization and disposition

- Work order, approving owner, and authorization reference:
- Source asset and bay, media type, make/model, serial, and condition:
- Data classification and intended destination:
- Pre-execution check: ticket serial, physical serial, device-reported serial or
  approved physical identification path, exact target and operation scope,
  hold release, recovery obligations, checker, and time (UTC)
- Approved method (Clear, Purge, or Destroy), technique, and procedure revision:
- Execution: operator, tool/version or equipment, start/end (UTC), and evidence:
- Verification: checker, completion status, errors, inspection results, and evidence:
- Validation: authorized reviewer, accepted/rejected, rationale, and time (UTC):
- On rejection: retained custody, owner, and approved next action:
- Final disposition: reuse, transfer, recycling, or destruction destination,
  completion time (UTC), and receiving or destruction record reference

| Handoff time (UTC) | From | To | Secure location or container | Receiving acknowledgment |
| --- | --- | --- | --- | --- |
| | | | | |
```
