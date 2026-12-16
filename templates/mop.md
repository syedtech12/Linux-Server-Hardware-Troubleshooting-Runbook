# Blank Method of Procedure

[Home](../README.md) · [MOP guide](../docs/01-mop.md)

**Blank template.** Obtain approval separately. Keep completed records private.

## Scope and authorization

| Field | Value |
| --- | --- |
| MOP / ticket / version | |
| Symptom, impact, severity rationale | |
| Intended outcome and exact intervention | |
| Target asset, serial, rack/bay/interface | |
| Included dependencies and excluded scope | |
| Platform service procedure and revision | |
| Operator, reviewer, approver, service owner | |
| UTC window and observation duration | |
| Escalation contacts and decision deadline | |

## Readiness gate

- [ ] Asset identity independently matched to ticket and inventory.
- [ ] Safe work boundary, required qualification, isolation, ESD, lifting or laser precautions confirmed.
- [ ] Workload drain/failover accepted. Affected users/services covered by the change.
- [ ] Surviving capacity, feed/path independence, and remaining fault tolerance verified.
- [ ] Backups/recovery path verified where needed. Spare compatibility confirmed.
- [ ] Before-state, logs, inventory, counters and configuration preserved privately.
- [ ] Rollback feasibility, stop conditions, and escalation owner accepted.
- [ ] Required approval recorded. Window still valid.

## Six-step execution record

| Step | Exact planned action or evidence | Actual UTC time / result |
| --- | --- | --- |
| 1. Asset and safety verification | | |
| 2. Fault isolation | | |
| 3. Evidence collection | | |
| 4. Approved intervention | | |
| 5. Recovery verification | | |
| 6. Documentation | | |

## Stop and recovery decisions

| Field | Value |
| --- | --- |
| Specific stop conditions | |
| Safe rollback steps, trigger and expected time | |
| Changes that cannot be rolled back | |
| Escalation when rollback is unsafe or fails | |
| Before/after evidence locations and integrity records | |
| Required inventory, service, redundancy and error-delta checks | |
| Observation window start/end and results | |
| Deviations and authorization | |
| Remaining risks and accountable owner | |
| Closure or continued escalation. Service-owner acceptance | |

Do not close merely because a part was installed or a command returned successfully.
