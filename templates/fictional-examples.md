# Fictional worked examples

[Home](../README.md) · [Blank MOP](mop.md) · [Blank incident ticket](incident-fru-ticket.md) · [Blank media record](media-record.md)

**Training examples.** All identities, events, times and results here are fictional. Set observation periods for each actual service.

## Memory replacement and recovery

| Field | Fictional entry |
| --- | --- |
| Record | DEMO-INC-001 / DEMO-MOP-001 |
| Target | `srv-a.example`, chassis `DEMO-SERVER-01`, simulated slot map `A2` |
| Symptom | 2026-11-04T14:00:00Z: uncorrectable-memory event and unexpected restart reported |
| Evidence | Simulated controller event and kernel event refer to the same time. Simulated inventory maps slot A2 to `DEMO-MEM-OLD`. No actual logs attached. |
| Hypothesis | Suspect memory path. Exact DIMM attribution still depends on the platform's slot mapping |
| Readiness | Fictional service owner accepts workload drain, offline service, compatible spare and a 30-minute observation window |
| Stop condition | Any ambiguous slot/serial, incompatible spare, unsafe isolation or additional error domain |
| Intervention | Fictional approved offline replacement of one mapped DIMM after the platform's power-isolation procedure |
| Recovery | Simulated POST and expected memory inventory pass. Fictional service check passes. No unacceptable new events during the agreed window |
| Rollback/escalation | Do not reinstall a suspect DIMM just to restore the prior arrangement. Hold host out of service and escalate if recovery fails |
| Closure | Simulated service-owner acceptance, inventory update and controlled removed-part handling |

In an actual incident, link retained evidence and its collection times. Do not manufacture matching telemetry when an EDAC driver or controller feature is unavailable. A persistent-memory FRU needs a media assessment before release.

## Failed NVMe drive held for review

| Field | Fictional entry |
| --- | --- |
| Media record | DEMO-MEDIA-001, linked to DEMO-INC-002 |
| Identity | NVMe SSD `DEMO-SSD-01`, simulated firmware `DEMO-FW`, one inventoried device |
| Reason | Device failed during service. Confidentiality remains at the fictional owner's assigned category |
| Proposed disposition | Approved qualified destruction route. Method/technique selection still requires the real applicable policy and full technical requirements |
| Logical sanitization | Not attempted in this example because reliable device operation is unavailable |
| Verification | No successful sanitization evidence. Status is **not sanitized** |
| Validation | Release rejected. Insufficient assurance |
| Custody | 2026-11-04T16:00:00Z: fictional Operator A transfers sealed container `DEMO-SEAL-01` to fictional Custodian B in restricted holding |
| Next action | Security owner selects an approved processor and process. Media stays under documented control |
| Closure | **Open** pending verified treatment and a disposition decision |

This example intentionally remains open. A failed drive and a custody form do not prove sanitization or justify release.

## Example memory ticket with timestamps

```text
Asset: lab-host-01.example.invalid
Ticket: TRAINING-001
Symptom: Reported uncorrectable memory event and restart.
Scope: One verified host; approved memory diagnosis and maintenance.

Baseline (14:08 UTC):
- Inventory expects 256 GiB. The host detects 224 GiB after the restart.
- SEL and kernel logs correlate an uncorrectable event at 14:03 UTC.
- The event's slot label matches the platform map. Evidence was saved to the training ticket.

Approved action:
- Technician verifies the host is drained, recovery console works, and spare is compatible.
- Technician shuts down the host and replaces the DIMM under the service procedure.
- Old/new FRU identifiers: DEMO-OLD / DEMO-NEW.

Recovery criteria:
- POST completes, the host detects 256 GiB, and the application health check passes.
- No new ECC or machine-check events in the 30-minute observation window.
- If any check fails, keep the host drained and hand off to the hardware lead.

Fictional result (14:30–15:00 UTC):
- POST passed, 256 GiB detected, application health check passed, no new events recorded.
- Hardware lead accepted recovery for this window. Technician updated the FRU inventory
  and recorded the removed part's destination in the training ticket.
```
