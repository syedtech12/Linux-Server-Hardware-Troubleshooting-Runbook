# Blank media custody and sanitization record

[Home](../README.md) · [Sanitization guide](../docs/06-media-sanitization.md)

**Blank template.** Keep completed records in restricted storage. This form alone cannot establish sanitization.

## Identity and decision

| Field | Value |
| --- | --- |
| Record ID / linked incident, change and asset | |
| Information owner and approving authority | |
| Media technology / model / serial / asset tag | |
| Firmware / capacity / namespaces / subsystem scope | |
| Confidentiality category and target-data scope | |
| Other copies or storage locations and their record links | |
| Retention/hold clearance and required backup decision | |
| Reason for removal and intended recipient/disposition | |
| Selected method (Clear / Purge / Destroy) | |
| Technique, exact procedure, standard/version and rationale | |
| Device capabilities and manufacturer evidence | |
| CE encryption history, algorithm/assurance and key dependencies, if applicable | |
| CE escrow, recovery copies, external keys and shared-key scope, if applicable | |
| Operator qualification / required witness policy | |

## Custody log

Add one row per handoff. Reconcile quantities and identifiers. Protect personal contact details.

| UTC time | Media ID / quantity | From custodian | To custodian | Location / seal / transport reference | Purpose and acknowledgment |
| --- | --- | --- | --- | --- | --- |
| | | | | | |

## Execution and verification

| Field | Value |
| --- | --- |
| Identity and scope rechecked before operation | |
| Approved location / operator / equipment or software version | |
| Start/end UTC / actual operation and parameters (no secrets) | |
| Controller/device completion state and scope | |
| Anomalies, failures, device health and limitations | |
| Key sanitization evidence or destruction outcome, if applicable | |
| Verification procedure and evidence location | |
| Additional readback/sampling required by policy and results, if applicable | |
| Verifier identity / role / approval and UTC time | |

## Validation and disposition

| Field | Value |
| --- | --- |
| Reviewer identity / role / UTC decision time | |
| Accepted or rejected, with risk and coverage rationale | |
| If rejected, record the quarantine location, custodian and next approved action | |
| Authorized reuse / transfer / recycling / destruction disposition | |
| Processor authorization / handoff / certificate reference, if applicable | |
| Final serial/quantity reconciliation and receipt | |
| Asset database update / record retention location | |
| Required signatures or equivalent approvals | |

An operation-complete indicator supports verification. Validation must still decide whether the chosen method and evidence adequately protect the target data.
