# Corrections and validation

[Runbook](../README.md) · [Source notes](sources.md) · [RAID 5 lab](raid-recovery.md)

## December 16, 2026 UTC · Ubuntu RAID 5 lab

[Terminal capture](raid-recovery.md#lab-evidence) · [Successful run](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/actions/runs/49707816109) · [Tested script](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/blob/1100b99133a522a39afe8268a616f0a52aecb426/labs/raid5/run.sh)

The automated test ran on Ubuntu 24.04.5 LTS with mdadm 4.3. It used four temporary loop devices, simulated a single member fault and added the same device back. The captured output comes from this run. The earlier VirtualBox exercise and the sample handoff are separate.

| Check | Result |
| --- | --- |
| Device identity | Four 256 MiB loop devices backed the same 765 MiB array. All three `mdadm --detail` snapshots reported the same array UUID. |
| Loss and recovery | The kernel logged a fault on `loop1`. The active count fell to three, recovery reached 3.3% in the sample, then the array returned to four active members with no failures and no recovery in progress. |
| File integrity | A 32 MiB file matched its external SHA-256 baseline before the fault, during degradation and after recovery. Direct reads returned the same digest at each check. |
| Cleanup | The script stopped the array and detached all four temporary devices. |
| Documentation | The rendered capture matched the job output after removing runner timestamps and the surrounding markers. All 122 local links and image references resolved across 17 Markdown files. The 35 tables had consistent column counts. The lab script and all 14 Bash examples passed `bash -n`. |

The test exercises software RAID and one file. Physical drive replacement, controller behavior, production service health and the integrity of other files remain outside its scope. The [workflow](../.github/workflows/raid5-replay.yml) can repeat the test on a new VM.

---

## December 15, 2026 · Runbook revision before the automated test

The six guides combine the original project material with the later [single-page revision](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/blob/57314441bfa46a5dd1b1b830dab5226f58c8db29/README.md). The symptom index now links directly to each relevant procedure. The examples and templates use fictional or blank records.

### What changed and why

| Reader's decision | Change |
| --- | --- |
| Can I close this ticket if the file opens? | The [RAID walkthrough](raid-recovery.md) separates availability from recovery and gives the next shift a specific check. |
| How can I preserve the first test? | The [evidence helper](01-mop.md#evidence-capture-example) rejects a reused label and records output, errors and status separately. |
| How do I identify the right server? | The [Redfish example](02-oob-management.md#redfish-discovery-with-validated-tls) stops on a failed lookup, an unexpected origin or a selection outside the returned list. The operator still checks the serial against the ticket. |
| What do I check before touching storage? | The [filesystem guide](04-linux-boot-performance.md#filesystem-assessment) includes mount namespaces. The [media record](../templates/media-record.md) separates verification from the release decision. |

### Checks for this revision

| Check | Result |
| --- | --- |
| Markdown and local navigation | Parsed 17 Markdown files. All 117 relative links, heading references and image paths resolved. The 34 tables had consistent column counts. |
| Figures | Inspected local renders of the four SVGs and the cover illustration. Verified a title and description in each SVG. |
| Command syntax | All 14 Bash blocks passed `bash -n`. This tests parsing only. |
| Evidence capture | In a temporary directory, a successful query and a simulated failure produced the expected output and status. A reused label, invalid label and missing directory were rejected. |
| Controller discovery | A local stand-in for curl supplied two pages of fictional JSON. The example followed relative and same-origin next links. It rejected a missing member list, an unexpected origin, an unlisted selection and a blank serial. |

### Limits of the checks

The [December 15 snapshot](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/tree/8b85862f2201f928d3b05d258b0d9ce56213443f) used illustrative readings for its RAID walkthrough. Its checks covered document structure and selected software behavior. Live controller sessions, hardware swaps, filesystem repair, fiber inspection and media sanitization remain untested. The earlier checks below apply to their respective snapshots.

---

## November 5, 2026 correction

### Scope

The [pre-update baseline at `88eeb04`](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/tree/88eeb04f75bbe5faafeaed7985bdb188a2318688) contained only `README.md`. The [checked snapshot at `dfa22f9`](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/tree/dfa22f9f9dfb1d2774dac5df423e5f2ce2a768c5) contains the corrected `README.md` and both source and validation records. The checks below refer to that three-file snapshot.

### Important corrections

| Draft issue | Correction |
| --- | --- |
| Unconfirmed credentials and completed-degree wording | Uses the GitHub maintainer identity and an educational project description. |
| Passwords in IPMI/curl arguments | Uses password prompts and non-secret configuration values. |
| Disabled TLS validation and fixed Redfish resource ID | Requires trusted CA/hostname validation, discovers resources, and checks asset identity. |
| Hard power cycle described as graceful | Separates OS-coordinated shutdown, ACPI soft request, and disruptive hard cycle. |
| Intervention before evidence preservation | Preserves full relevant logs, records limitations, and defines recovery gates. |
| Blanket filesystem repair | Uses offline, filesystem-specific non-modifying assessment with device, mount, backup, and failing-media prerequisites. |
| Universal optical claims and connector assumptions | Uses actual module/connector specifications, per-lane readings, and capability limits. |
| Unconditional cleaning and ambiguous scope safety | Uses laser controls and inspect, clean if needed, re-inspect, connect. |
| Copper TDR mixed with fiber tests | Distinguishes electrical TDR from optical OTDR. |
| Fixed PSU replacement time | Requires service-manual limits, surviving capacity, feed verification, and hot-swap support. |
| Overgeneralized sanitization/destruction rules | Explains method selection, cryptographic prerequisites, verification, validation, custody, and controlled failure handling. |
| Realistic ticket presented without a label | Replaces it with an explicitly fictional training record. |
| Tool-version differences in storage examples | Uses extended smartctl output and explains the nvme-cli 3.x command-name change. |
| Performance summaries treated as definitive diagnosis | Explains interval sampling, load-average limits, parallel-storage utilization, and socket-summary limits. |

### Checks

The following documentation checks passed locally:

- Parsed all **3 Markdown files** using a GitHub-flavored Markdown parser: **30 headings** and **8 tables**.
- Checked **56 link occurrences**, including **16 relative path or heading-anchor references**; all local targets resolved. External source pages were consulted individually, not checked by an exhaustive link crawler.
- Checked balanced code fences and consistent table columns.
- Parsed all **9 Bash blocks** with `bash -n`. The documented diagnostic and intervention examples were not executed.
- Scanned Bash examples for password arguments, disabled TLS verification, blanket automatic filesystem repairs, log zeroing, and erase commands; none were present.
- Generated local HTML for all 3 documents.

A browser visual preview was attempted but unavailable because the environment has no Chromium executable. GitHub light/dark appearance and visual layout were therefore not inspected. This update adds no images or image references.

### Limits

No server, BMC, switch, optical link, array rebuild, filesystem recovery, or sanitization was exercised. Shell parsing cannot prove that a command will work on a specific platform. Examples contain synthetic identifiers and require the installed tool's manual and hardware service procedure.

NIST's final publication and available FAQ were reviewed for relevant guidance. IEEE's public descriptions were reviewed; the paid full texts were unavailable for clause-level review. Source access details are in [sources.md](sources.md).

The wider project plan's separate workflow guides, reusable template files, and five visual assets are outside this README correction update.

## November 15, 2026 follow-up

The follow-up starts from the [November 5 snapshot at `dfa22f9`](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/tree/dfa22f9f9dfb1d2774dac5df423e5f2ce2a768c5). The checked files are the README, source and validation records, and maintenance and media record templates in this revision.

### Checks

| Environment | Scenario | Result |
| --- | --- | --- |
| Local Markdown and Bash checks | Four files, 30 relative links or heading references, and all ten Bash blocks | Links and anchors resolved. `bash -n` passed. |
| Debian 13, Bash 5.2.37 | Temporary evidence directory and simulated commands | Success, command failure, and output redirection failure produced the expected files and statuses. A missing directory was rejected, and the created evidence directory and files had private permissions. |
| Debian 13, Bash 5.2.37 and jq 1.7, with simulated curl responses | Redfish discovery with relative and same-origin absolute next links, malformed or failed pages, a cross-origin link, a paging cycle, and missing or invalid serials | Discovery returned the expected members across three pages. The documented checks rejected the failure cases. |
| Debian 13, util-linux 2.41.5 | Mount and namespace inventory queries | `findmnt` and `lsns` queries ran locally, including `findmnt --task` for the current shell. The requested `lsblk` columns were available. The environment lacked block-device sysfs for an inventory run. |

### Limits

The checks used local queries and simulated outputs. Live BMC access, block-device mapping, filesystem scans, optical work, component swaps, and media sanitization still need hardware-specific validation. For each future lab check, record the distro, utility and firmware versions where relevant, scenario, observed output, and result.
