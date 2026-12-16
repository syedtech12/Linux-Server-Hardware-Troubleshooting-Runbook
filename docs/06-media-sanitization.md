# Media sanitization, assurance, and custody

[Home](../README.md) · [Media record](../templates/media-record.md) · [Sources](sources.md#sanitization)

This guide explains decisions and records. It does not certify a device, organization, or this repository as compliant. Actual sanitization requires the organization's authorized policy, the applicable standard's full requirements, trained personnel, and a procedure matched to the exact device and firmware.

## Standards baseline and limits

[NIST SP 800-88 Rev. 2](https://csrc.nist.gov/pubs/sp/800/88/r2/final), a Special Publication of the National Institute of Standards and Technology (NIST), is the final September 2025 publication, replacing Rev. 1. Its [full text](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-88r2.pdf) describes a sanitization program and assurance process, with detailed treatment of cryptographic erase. Its [FAQ dated July 16, 2026](https://csrc.nist.gov/files/pubs/sp/800/88/r2/final/docs/sp800-88r2-faq.pdf) adds clarifications. Both were consulted for this guide.

Technology-specific techniques should be selected from the applicable standard and device documentation. [IEEE 2883-2022](https://standards.ieee.org/ieee/2883/10277/) is listed as active. [IEEE 2883.1-2025](https://standards.ieee.org/ieee/2883.1/11015/) is the companion recommended practice for using sanitization methods. IEEE also lists ongoing related projects. Project listings are not replacement final standards. Only IEEE's public scope/status pages were accessible here. The full paid standards were not reviewed, so this guide makes no IEEE clause-level assertions or device-specific conformance determinations. Review authoritative updates again before a real operation.

## Clear, Purge, and Destroy

| Method | Intended protection | Reuse and selection considerations |
| --- | --- | --- |
| **Clear** | Defeats simple, non-invasive recovery through the media's ordinary interface by sanitizing user-addressable storage | Usually preserves usability. Use only where the approved risk decision permits it. It is not automatically suitable for every internal transfer. |
| **Purge** | Makes recovery of target data infeasible with state-of-the-art laboratory techniques while leaving media potentially reusable | Choose a qualified technology-specific technique and validate the outcome. NIST favors Purge over Clear where possible. |
| **Destroy** | Makes laboratory recovery of target data infeasible and prevents subsequent use of the media for storage | Use a qualified destruction process suited to the media and confidentiality category. A damaged case is not enough. |

These are method categories, not three interchangeable commands. Formatting, partition deletion, a filesystem discard, or deleting files does not by itself assure sanitization. Nor does every operation called “secure erase” qualify as Purge. ATA erase behavior depends on the command, media, implementation, and the approved standard. Do not assign a category from a product label.

Flash translation, wear leveling, remapped blocks, spare cells, and overprovisioning can leave earlier data outside normal host writes. Repeated overwrites do not solve that access problem. A controller's supported sanitize operation may address a wider scope, but capability, implementation assurance, coverage, and its completion must be established. See NIST Rev. 2 §§3.1–3.2 and the exact manufacturer's technical documentation.

## Decision workflow

![Media workflow selecting Clear, Purge, or Destroy, then verifying, validating, and documenting disposition, with failures held in custody](../assets/images/media-sanitization.svg)

**When to use this guide**

A drive is removed, a system is repurposed, ownership changes, media fails, or information is scheduled for authorized disposal.

**Prerequisites**

Asset identity, information owner, confidentiality classification, intended recipient/disposition, retention/hold clearance, required backups, and an approved procedure. Sanitization destroys data. Approval must identify both the target and what is outside scope.

1. Inventory the media and every relevant data location. Include caches and embedded storage in controllers or appliances, nonvolatile DIMMs, removable media, and logical copies as applicable. Ordinary volatile DIMMs and persistent-memory devices have different characteristics. Do not assume all FRUs store data in the same way.
2. Identify technology, capacity, model, firmware, namespaces, shared subsystem scope, and supported operations. Establish whether the device can function reliably enough for the proposed logical process.
3. Select a permitted method using confidentiality, reuse, destination/control, technology, capability, and policy. Record the rationale and the exact technical procedure/version. If no supported acceptable process is available, hold the media and escalate for an approved alternative or destruction.
4. Immediately before the operation, compare the ticket, physical label and device-reported serial. Check the approved scope again. For an inoperable drive, reconcile physical identifiers at handoff under the approved custody procedure. Stop on a mismatch or an unresolved hold. Maintain custody during the authorized operation. Capture start/end times, tool version, actual device status, anomalies, and scope. An asynchronous operation may continue after its initiating command returns.
5. Verify the outcome, then validate whether that outcome is sufficient. Keep rejected, failed, or uncertain media under control. Release only after acceptance and an authorized disposition decision.

## Diagnostic identification and status

These queries read status and identity information only. Use inventoried device paths, privileged device access, and a supported tool version. Reads may add I/O or wake a drive.

```bash
lsblk -o NAME,PATH,TYPE,SIZE,MODEL,SERIAL,MOUNTPOINTS
sudo smartctl -i /dev/sda
sudo nvme list
sudo nvme id-ctrl /dev/nvme0
sudo nvme sanitize-log /dev/nvme0 --human-readable
```

The [upstream NVMe sanitize-log manual](https://github.com/linux-nvme/nvme-cli/blob/v2.11/Documentation/nvme-sanitize-log.txt) describes a query for status, not an erase. “In progress,” “failed,” and “never sanitized” are not completion. A successful previous operation must be tied to this target, scope, and time. Later writes and unsanitized copies remain relevant. Check the [tool-version convention](prerequisites.md) before adapting these command names.

**Approved change**

Actual erase/destruction instructions belong in a reviewed device-specific MOP. Determine the full scope. An operation can affect more than one namespace, tenant or volume.

## Cryptographic erase prerequisites

Cryptographic erase (CE) relies on rendering the necessary decryption keys permanently unusable. Resetting a password or deleting a pointer to a key is not equivalent to demonstrating secure key sanitization.

Record the following evidence before accepting CE.

- Sensitive target data was encrypted from its first storage. Earlier plaintext was not left in remapped, cached, or other unaddressable areas.
- Encryption strength, random-number generation, implementation assurance, and key management satisfy the applicable policy. NIST's FAQ identifies current FIPS 140 validation requirements for federal agencies. Do not incorrectly generalize that as a certification claim for every private organization.
- The relevant data keys, wrapping/derivation dependencies, recovery copies, escrow, and backups are understood. Key copies outside the device must be addressed within the authorized scope. A device reset cannot erase an external escrow copy.
- Shared keys and subsystem scope have been assessed so other required data is not unintentionally lost.
- The manufacturer's actual CE mechanism and key sanitization evidence are sufficient, and the operation is traceable to the specific device and affected data.

If encryption history or key handling cannot be established, do not assume CE is adequate. Select an approved alternative. Sanitizing one device does not sanitize independent snapshots, backups, replicas, or previously exported data. Refer to NIST Rev. 2 §3.2 and FAQ Q9, with the full applicable technical standard and device documentation.

## Verification and validation are different

**Verification asks what happened.** Inspect actual completion state, errors, device health, operation scope and logs. For destruction, inspect the resulting material and process/equipment records as appropriate. Preserve device identity throughout so the evidence cannot be mistaken for another drive's result. A shell exit code alone is insufficient.

**Validation asks whether the result is acceptable.** The designated reviewer considers the selected technique, confidentiality, scope, vendor assurance, device anomalies, verification evidence, and policy. Record acceptance or rejection with rationale. A second person or witness may be required by the organization. Do not invent a universal independent-witness requirement.

NIST Rev. 2 §4.5 does **not** universally require elaborate readback sampling after Clear or Purge. Use any additional sampling that the selected procedure or organizational policy requires. A zeros scan is not proof of all-area flash sanitization, and ciphertext after CE is not inherently a failed operation. The evidence must fit the technique.

## Failed media and physical destruction

If a device cannot complete an acceptable process, quarantine it with its identifier, failure evidence, seal/container record, restricted location, and named custodian. Do not declare it sanitized or send it through an ordinary return/recycling stream. A security owner must choose an approved retry, stronger method, or qualified destruction route. Destructive sanitization has no data rollback. Unresolved assurance means hold, not release.

There is no universal 2 mm destruction rule in this guide. NIST Rev. 2 cautions against relying on shredding/pulverization above the lowest confidentiality categories. The July 2026 FAQ discusses residual fragments and stronger destruction approaches. Do not advertise a shredder, crushed enclosure, or drilled hole as assured destruction. Have qualified personnel select a validated process that reaches the actual recording material and meets the applicable policy and technical standard. Degaussing applies to suitable magnetic media, not SSD flash.

Destruction is not universally required to occur on site. Where an approved off-site processor is allowed, maintain controlled storage, sealed transport, documented handoffs, authorization, processor assurance, and reconciliation of serials through final disposition. Where policy requires on-site destruction, follow it. A certificate of destruction supports the record but does not replace process assurance or identity reconciliation.

## Closure and escalation

**Before closing the ticket**

Reconcile each inventoried item to its verification evidence, validation decision, accepted disposition, and asset-system update. Reuse may require separate configuration and service testing after sanitization. Review the record for completeness before releasing media.

**When to escalate**

Missing identity, custody gaps, active retention hold, unknown encryption history, unqualified vendor claims, unsupported operation, device failure, shared-data scope, verification anomalies, or rejected validation. Keep classification and protective custody in force until the responsible owner accepts an outcome.

Use the [blank media record](../templates/media-record.md). Keep completed operational records in restricted storage rather than this public repository.
