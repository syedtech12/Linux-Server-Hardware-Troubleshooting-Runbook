# Prerequisites and command conventions

[Home](../README.md) · [MOP](01-mop.md) · [Sources](sources.md)

## Scope and access

The examples target a Linux server with Bash and, where stated, systemd. Containers, virtual machines, and cloud guests often cannot expose the physical host's sensors, storage, or management controller. Non-systemd distributions need their own log and service tools.

Use an authorized operator account and the least privilege needed. `sudo` marks commands commonly requiring administrator access. Local policy and kernel restrictions may differ. Remote management commands use a separate controller account. Never place passwords in a command, shell history, repository, or evidence bundle.

Hosts ending in `.example` or `.invalid` and serials beginning `DEMO-` are synthetic. Replace interface names and device paths after inventory checks. A name such as `/dev/sda` can change after a reboot. Persistent identifiers and physical serial checks are essential before intervention.

## Tool dependencies

| Capability | Common package or tool | Requirements and limits |
| --- | --- | --- |
| Inventory and mounts | `util-linux`: `lsblk`, `lscpu`, `lsmem`, `findmnt`, `blkid` | Some metadata needs root. Column availability varies |
| Logs | systemd `journalctl`. Kernel `dmesg` | System-journal permission or root. Retained boot history is not guaranteed |
| Processes and memory | `procps-ng`: `uptime`, `free`, `vmstat` | Namespace and control-group limits affect interpretation |
| Performance samples | `sysstat`: `mpstat`, `pidstat`, `iostat` | Sampling commands do not require a historical collection service. Full process visibility may need root |
| IP and sockets | `iproute2`: `ip`, `ss` | Namespace visibility. Configuration commands require elevated privileges |
| Hardware inventory | `pciutils`, `dmidecode` | Firmware tables may be incomplete or inaccurate. Privileged reads may be needed |
| Memory telemetry | `edac-utils`. Optionally an already configured `rasdaemon` | Hardware, firmware, kernel driver, and collection configuration must support it |
| Out-of-band management | `ipmitool`. `curl`, `jq` for Redfish | Supported BMC, approved management network, account privileges, trusted certificate |
| Storage | `smartmontools`, `nvme-cli`, `mdadm` | Device permissions, controller pass-through, firmware and version support |
| Filesystem assessment | `e2fsprogs` or `xfsprogs` | Correct filesystem type, healthy storage, offline rescue plan, backups |
| Network hardware | `ethtool`. `lldpd` client | Driver and module support. Running authorized LLDP daemon for neighbor queries |
| Sensors and locators | `lm-sensors`, `ledmon`/`ledctl`, platform utilities | Existing supported sensor drivers or enclosure interfaces. Support is not universal |

Package names vary by distribution. Install tools through the normal change process. Installation, daemon enablement, driver loading, and `sensors-detect` are not diagnostic prerequisites to improvise on a failing production host. Record unavailable visibility and use an approved alternative.

NVMe examples use the established `nvme-cli` 2.x spelling, checked against the upstream v2.11 manuals. For example, [nvme-cli 3.x](https://github.com/linux-nvme/nvme-cli/blob/master/NEWS.md) uses `nvme log smart` for the SMART log. Check `nvme --version`, `nvme help`, and the installed manual before adapting examples. Never guess a destructive command from a renamed diagnostic subcommand.

## Evidence handling

Preserve complete logs before filtering. Record the collection host, UTC time, boot ID, time-zone/clock differences, tool versions, and command status. A filtered match is a clue. A missing match is not proof of health. Hashes can detect later changes but do not prove that an observation is true.

Keep raw evidence in restricted incident storage. Review a separate redacted copy before public sharing. Logs and inventories can expose addresses, users, serials, secrets, or customer data. The templates in this repository contain no real operational records.

## Two command classes

**Diagnostic queries** make no intentional configuration change to the target. Reading hardware can wake a standby drive, add I/O, or create audit events. Local redirection creates evidence files.

**Changes** include power actions, repairs, link bounces, locator activation, tests, reseating, firmware updates, and sanitization. These require the platform-specific approved MOP and can be disruptive even when the command name sounds harmless.
