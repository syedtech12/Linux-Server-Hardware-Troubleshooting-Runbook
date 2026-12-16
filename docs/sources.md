# Sources and access limits

[Runbook](../README.md) · [Validation](validation.md)

Initially reviewed on **2026-11-05**. The **2026-11-15** follow-up checked the references for the sanitization record, Redfish pagination, drive diagnostics, mount namespaces, and fiber inspection. These references support the [runbook](../README.md). They do not establish compliance or replace an asset-specific service procedure.

## Sanitization

| Source | Used for | Access and qualification |
| --- | --- | --- |
| [NIST SP 800-88 Rev. 2 publication page](https://csrc.nist.gov/pubs/sp/800/88/r2/final) and [final publication](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-88r2.pdf) | Program guidance, method selection, cryptographic erase prerequisites, assurance, and custody. Section 4.6 and Appendix C inform the per-device record. | Final September 2025 publication. Relevant sections reviewed. |
| [NIST SP 800-88r2 FAQ](https://csrc.nist.gov/files/pubs/sp/800/88/r2/final/docs/sp800-88r2-faq.pdf) | Clarifies the program focus, media-specific references, and verification versus validation. | July 16, 2026 FAQ linked by NIST's publication page. |
| [IEEE 2883-2022](https://standards.ieee.org/ieee/2883/10277/) | Identifies the standard for sanitizing storage. | Public IEEE scope and active-status listing reviewed. Paid full text not accessed. |
| [IEEE 2883.1-2025](https://standards.ieee.org/ieee/2883.1/11015/) | Identifies the related recommended practice for using storage sanitization methods. | Public IEEE scope and active-status listing reviewed. Paid full text not accessed. This is a related practice, not a claim that it replaces IEEE 2883-2022. |

No clause-level IEEE requirements, universal destruction particle size, blanket on-site destruction requirement, or universal qualification of an erase command is asserted. Use the applicable full standard, organizational policy, and device documentation to approve a real technique.

## Management interfaces

| Source | Used for |
| --- | --- |
| [Upstream ipmitool manual](https://github.com/ipmitool/ipmitool/blob/master/doc/ipmitool.1.in) | Password prompting, lanplus, evidence queries, SOL, and chassis power operations. |
| [DMTF Redfish specification, DSP0266 1.25.0](https://www.dmtf.org/sites/default/files/standards/documents/DSP0266_1.25.0.pdf) | Service root, linked resources, collections, and pagination. |
| [DMTF Redfish resource and schema guide, DSP2046 2026.2](https://www.dmtf.org/sites/default/files/standards/documents/DSP2046_2026.2.pdf) | Computer-system resources and schema-dependent properties. |
| [curl manual](https://curl.se/docs/manpage.html) | Username-only password prompting, CA trust, TLS validation, and failure handling. |

A platform can implement an older Redfish version or a subset of capabilities. The example requires a trusted CA and accepts service-relative paths or absolute links on the configured origin. It uses the next link supplied by the service for pagination.

## Linux and physical links

| Source | Used for |
| --- | --- |
| [Upstream smartctl manual](https://github.com/smartmontools/smartmontools/blob/main/src/smartctl.8.in) | Extended drive health and log queries, standby and device-probing behavior, and exit-status bitmask. |
| [Upstream nvme-cli migration notes](https://github.com/linux-nvme/nvme-cli/blob/master/NEWS.md) and [smart-log compatibility manual](https://github.com/linux-nvme/nvme-cli/blob/master/Documentation/nvme-smart-log.txt) | The older smart-log spelling and the 3.x log smart naming change. |
| [mdadm manual](https://man7.org/linux/man-pages/man8/mdadm.8.html) | Read-only array detail queries and array identity. |
| [edac-util manual](https://manpages.debian.org/unstable/edac-utils/edac-util.1.en.html) | Verbose EDAC reporting and dependence on kernel-exported information. |
| [findmnt manual](https://man7.org/linux/man-pages/man8/findmnt.8.html) and [lsns manual](https://man7.org/linux/man-pages/man8/lsns.8.html) | Kernel mount tables, mount namespace visibility, and per-namespace mount inspection. |
| [e2fsck manual](https://man7.org/linux/man-pages/man8/e2fsck.8.html) | ext2/ext3/ext4 assessment, non-modifying mode, and mounted-filesystem restrictions. |
| [xfs_repair manual](https://man7.org/linux/man-pages/man8/xfs_repair.8.html) | XFS non-modifying assessment, dirty-log handling, and log-zeroing risks. |
| [ethtool manual](https://man7.org/linux/man-pages/man8/ethtool.8.html) | Link, driver counters, module information, and cable-test capabilities. |
| [Linux kernel ethtool interfaces](https://docs.kernel.org/networking/ethtool-netlink.html) | Module/driver capability dependence and electrical cable-test behavior. |
| [Cisco fiber inspection and cleaning procedure](https://www.cisco.com/c/en/us/support/docs/optical/synchronous-digital-hierarchy-sdh/51834-cleanfiber2.html) | Laser precautions, video inspection, cleaning when needed, and re-inspection. |
| [Brendan Gregg's USE method](https://www.brendangregg.com/usemethod.html) | Resource utilization, saturation, and errors as diagnostic categories. |
| [Upstream sysstat iostat manual](https://github.com/sysstat/sysstat/blob/master/man/iostat.in) | Interval reports and the limits of device utilization on parallel storage. |

The man7 pages reproduce the respective projects' manuals. They are used for the tool authors' documentation rather than third-party tutorials. Manufacturer guidance is an example of an equipment procedure, not an endorsement or a universal prescription for different hardware.

All examples still require checking the installed tool's help/manual and the actual server, controller, filesystem, transceiver, and cable documentation. No real hardware or service recovery was validated for this documentation update.

The following sections retain the project's November 4 source notes. See [corrections and validation](validation.md) for the scope of testing.

## Hardware and storage

| Reference | What was checked | Access limit |
| --- | --- | --- |
| [Linux kernel EDAC guide](https://www.kernel.org/doc/html/latest/driver-api/edac.html) | Memory topology, error reporting and driver-dependent visibility | Public kernel documentation. No EDAC driver exercised |
| [Linux kernel PCIe AER guide](https://docs.kernel.org/PCI/pcieaer-howto.html) | AER capability, reporting and recovery context | Public kernel documentation. No PCIe fault injection |
| [smartmontools upstream smartctl manual](https://github.com/smartmontools/smartmontools/blob/main/src/smartctl.8.in) | Inventory/extended reads, device paths, controller pass-through and exit-status interpretation | Upstream manual |
| [NVMe SMART log manual, nvme-cli v2.11](https://github.com/linux-nvme/nvme-cli/blob/v2.11/Documentation/nvme-smart-log.txt) | Controller/namespace device acceptance and diagnostic output | Versioned upstream source read through GitHub. Not represented as the latest release |
| [NVMe Identify Controller](https://github.com/linux-nvme/nvme-cli/blob/v2.11/Documentation/nvme-id-ctrl.txt) and [Error Log](https://github.com/linux-nvme/nvme-cli/blob/v2.11/Documentation/nvme-error-log.txt), v2.11 | Controller identity and diagnostic log syntax | Versioned upstream sources read through GitHub |
| [NVMe sanitize-log manual, nvme-cli v2.11](https://github.com/linux-nvme/nvme-cli/blob/v2.11/Documentation/nvme-sanitize-log.txt) | Diagnostic status query, controller target, in-progress/failed/completed states | Versioned upstream source read through GitHub. No sanitize action performed |
| [Dell PowerEdge R650 PSU service manual](https://www.dell.com/support/manuals/en-us/oth-r650/per650_ism_pub/power-supply-units-psu?guid=guid-45301239-118f-49a2-a45a-2ceb3852d062) | Example of platform-specific PSU compatibility and service restrictions | Public manual page. Locale redirect occurred. Applies to that platform, not every server. |

Actual component thresholds, replacement procedure, part compatibility, and sanitization implementation require the exact manufacturer's service documentation. No universal ECC replacement count, thermal value, endurance threshold, or PSU swap time is asserted.

## Linux

| Reference | What was checked | Access limit |
| --- | --- | --- |
| [systemd journalctl manual](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html) | Boot selection, permissions, UTC output and alternate journal sources | Upstream manual reviewed. Target retention/configuration unknown |
| [e2fsck upstream-authored manual on man7](https://man7.org/linux/man-pages/man8/e2fsck.8.html) | ext-family type, no-modify/force flags, mounted-filesystem limits | Upstream manual hosted on man7 |
| [xfs_repair upstream-authored manual on man7](https://man7.org/linux/man-pages/man8/xfs_repair.8.html) | Unmounted requirement, `-n`, dirty logs and log-zeroing risk | Original manual text on man7. No scan or repair executed |
| [Brendan Gregg's USE method](https://www.brendangregg.com/usemethod.html) | Utilization, saturation, errors as a per-resource investigation method | Method creator's explanation. No benchmark or timed-diagnosis claim |
| [sysstat project](https://sysstat.github.io/) and [iostat upstream manual](https://github.com/sysstat/sysstat/blob/master/man/iostat.in) | Tool family, sampling and storage interpretation | Public project/manual reviewed. Host performance not measured |

## Network and optics

| Reference | What was checked | Access limit |
| --- | --- | --- |
| [IETF RFC 7938](https://www.rfc-editor.org/rfc/rfc7938.html) | Clos topology and large-scale data-center routing context | Informational RFC. No live routing configuration |
| [ethtool upstream-authored manual on man7](https://man7.org/linux/man-pages/man8/ethtool.8.html) | Link/driver/statistics/module queries, distinction from cable tests and changes | Original manual text. Driver and module support not tested |
| [lldpd upstream usage and manuals](https://lldpd.github.io/usage.html) and [client manual source](https://github.com/lldpd/lldpd/blob/master/src/client/lldpcli.8.in) | Neighbor client, daemon dependency and query syntax | Public project/manual reviewed. No daemon started |
| [Cisco optical inspection and cleaning procedure](https://www.cisco.com/c/en/us/support/docs/optical/synchronous-digital-hierarchy-sdh/51834-cleanfiber2.html) | Laser precautions, inspection, connector cleaning and re-inspection | Manufacturer procedure consulted. Exact probe/connector manual still required |
| [Fluke fiber inspection and cleaning guidance](https://www.flukenetworks.com/products/installation-and-test/fiber-inspection-and-cleaning) | Inspection before connection and use of appropriate tools | Manufacturer public guidance. No end-face inspection performed |

Manufacturer references identify legitimate tools and procedures and do not imply endorsement of this project. No authoritative universal optical power range, no-light sentinel, connector/lane mapping, or link-fault percentage was established or retained.

## Additional references for the December revision

- [Linux MD array documentation](https://docs.kernel.org/admin-guide/md.html) and the [mdadm manual](https://man7.org/linux/man-pages/man8/mdadm.8.html) provide background on the recovery and membership checks in the [RAID example](raid-recovery.md).
- [OSHA hazardous energy overview](https://www.osha.gov/control-hazardous-energy) explains why service work requires trained personnel and equipment-specific energy control procedures.
