# Corrections and validation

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
