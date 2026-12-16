# Component triage and FRU handling

[Home](../README.md) · [MOP](01-mop.md) · [OOB guide](02-oob-management.md) · [Sources](sources.md#hardware-and-storage)

These workflows use the [common prerequisites](prerequisites.md). Compare controller and operating system logs with inventory and physical labels before selecting a field-replaceable unit (FRU). A symptom can originate upstream of the component reporting it.

## Memory and ECC

**Symptoms**

Corrected-error alerts, uncorrectable errors, reduced usable memory, unexpected reset, or kernel panic. Error-correcting code (ECC) memory can correct some faults. A corrected event is not automatically a harmless event or an immediate replacement order. A dual inline memory module (DIMM) is a replaceable memory board.

**Before you begin**

Preserve full controller events and kernel logs. Record error timestamps, counters, slot designators, firmware versions, and memory population. Error Detection and Correction (EDAC) telemetry requires supported hardware and a loaded driver. Firmware-first reporting may use a different path. Machine-check events can concern CPU, cache, interconnect, or memory. Do not label every machine check a DIMM fault.

These queries require access to logs and inventory. `edac-util` is optional.

```bash
sudo journalctl -k -b --utc --no-pager
sudo journalctl -k -b --utc --no-pager | grep -iE 'edac|mce|machine check|hardware error|memory failure'
sudo dmidecode -t memory
sudo edac-util -v
lsmem
free -h
```

**How to interpret the results**

Compare corrected and uncorrected counter deltas to the platform's service policy. Map firmware slot labels to the actual motherboard diagram and FRU serial. SMBIOS tables can be incomplete, and channel numbering may not match a printed slot name. Rising errors, an uncorrectable event, or a capacity loss warrants prompt service-owner review. If the slot cannot be identified confidently, stop and escalate rather than moving multiple DIMMs.

**Approved change**

Drain the workload and follow the exact shutdown, standby-power isolation, ESD, and compatible-population procedure. Memory is normally serviced offline. Describe live replacement only when the platform explicitly supports it and an approved procedure exists. Do not repair a socket's pins or scrape debris as an improvised step.

**Recovery and escalation**

Verify POST, expected memory inventory and usable capacity, service checks, and new event/counter deltas over the approved window. Differences between installed and usable memory can have configuration causes. Escalate recurrent errors, multiple channels, unclear mapping, or unsupported telemetry to platform support. No EDAC output does not prove healthy memory.

See the [kernel EDAC documentation](https://www.kernel.org/doc/html/latest/driver-api/edac.html).

## CPU and PCIe devices

**Symptoms**

Central processing unit (CPU) machine checks, throttling, missing devices, bus errors, resets, or a network interface card (NIC) that disappears. Peripheral Component Interconnect Express (PCIe) Advanced Error Reporting (AER) can identify a reporting port or endpoint. That identifier alone does not locate the failed part.

**Before you begin**

Preserve controller events, kernel messages, topology, firmware, driver versions, workload pressure, and temperatures. Use the physical service map before planning a reseat.

Use `pciutils`, `util-linux`, `ethtool`. Detailed PCI reads and logs can require root. Replace `enp1s0` with the inventoried interface.

```bash
lscpu
sudo lspci -nnk
sudo lspci -tv
sudo journalctl -k -b --utc --no-pager | grep -iE 'aer|pcie|machine check|mce|thermal|throttl|watchdog'
ip -br link show
sudo ethtool -i enp1s0
sudo ethtool -S enp1s0
```

**How to interpret the results**

 `lscpu` shows topology, not proof of no thermal throttling. Match AER events to the device path, upstream slot/riser, and recent changes. Separate driver or firmware problems from endpoint, cable, power, and board faults. Missing AER messages can reflect platform control or capability. Use the [kernel AER guide](https://docs.kernel.org/PCI/pcieaer-howto.html) and the platform service manual.

**Approved change**

A device reseat, driver reload, firmware update, or bus reset can remove a live dependency. Take the host or affected service through its approved maintenance path. CPU/socket work requires qualified service and the correct mechanical procedure. Do not disable error reporting to hide symptoms.

**Recovery and escalation**

Confirm enumeration, driver binding, expected link capability, no unacceptable new error deltas, and service health. Escalate fatal/recurrent bus errors, board/riser suspicion, unexplained resets, or a change requiring engineering support.

## Storage and RAID

[Walk through a degraded RAID 5 array](raid-recovery.md) to see why file access alone cannot establish recovery.

**Symptoms**

Input/output (I/O) timeouts, read errors, latency, a read-only filesystem, missing devices, a degraded array, or a drive alarm. A hard disk drive (HDD) uses magnetic recording. A solid-state drive (SSD) commonly uses flash. Serial ATA (SATA), Serial Attached SCSI (SAS), and Non-Volatile Memory Express (NVMe) interfaces expose different telemetry. Redundant Array of Independent Disks (RAID) health must be checked separately from filesystem health. Self-Monitoring, Analysis and Reporting Technology (SMART) provides device health data where supported.

**Before you begin**

Map physical serial → enclosure/bay → device → array/volume → filesystem. Confirm backups, multipath/controller topology, current rebuilds, remaining fault tolerance, and hot-swap support. Stop further stress tests if a failing device contains the only recoverable copy. Coordinate recovery imaging with storage specialists.

`smartctl -x` can spin up a sleeping disk. If the disk must remain in standby, check whether the installed tool and controller support `-n standby` and whether they require an explicit `-d` device type to avoid probing. Defer the query if you cannot verify those conditions. On suspected failing media, use the preservation and escalation decision below before intensive reads or self-tests.

Use `smartmontools`, `nvme-cli`, `mdadm`, and block inventory. Example paths are illustrative. Never infer the removal target from a path alone.

```bash
lsblk -o NAME,PATH,TYPE,SIZE,FSTYPE,MOUNTPOINTS,MODEL,SERIAL
sudo smartctl -x /dev/sda
sudo nvme list
sudo nvme id-ctrl /dev/nvme0
sudo nvme smart-log /dev/nvme0
sudo nvme error-log /dev/nvme0
cat /proc/mdstat
sudo mdadm --detail /dev/md0
sudo journalctl -k -b --utc --no-pager | grep -iE 'I/O error|timeout|reset|nvme|ata|scsi'
```

Use `mdadm` only for an existing Linux MD array. Hardware RAID needs the correct controller's read-only inventory and health commands. A logical volume's SMART data may not identify member disks. Pass-through and `smartctl -d` arguments are controller-specific. USB bridges and virtual devices can hide telemetry. See the [upstream smartctl manual](https://github.com/smartmontools/smartmontools/blob/main/src/smartctl.8.in), [NVMe SMART manual](https://github.com/linux-nvme/nvme-cli/blob/v2.11/Documentation/nvme-smart-log.txt), and [NVMe version note](prerequisites.md).

Preserve the report and exit status together. `smartctl` uses a bitmask. On ATA drives, set bits can indicate a command, device-open, or query failure, an active drive health fault, or historical error and self-test records. Decode the status with the installed tool's manual for the device type and read it alongside the actual output.

**How to interpret the results**

Trend media errors, pending/reallocated sectors where meaningful, error logs, temperature, endurance indicators, and transport resets against model documentation. SMART `PASSED` is not proof of no fault. NVMe percentage-used is an endurance estimate, not a universal immediate-failure threshold. A degraded array can lose data during a rebuild if another member fails. Do not remove another disk on a guess. Old error entries are not necessarily new media failures.

**Approved change**

A locator LED helps confirm a bay only when the enclosure/controller supports it. Activation is a state change and must match the ticket. Absence of locator support is not a fault. Cross-check serial and bay independently before unlatching anything. Do not issue generic array fail/remove/add, initialization, foreign-configuration clearing, or disk-format commands. Follow the approved controller/array procedure for one identified device with a compatible spare.

**Recovery**

Verify the replacement serial and expected member state, rebuild/resilver progress and completion, restored redundancy, stable I/O and service checks, and new error deltas. A started rebuild is not completed recovery. Record removed media in the [custody workflow](06-media-sanitization.md). A warranty return does not waive sanitization policy.

**When to escalate**

Multiple suspect members, uncertain mapping, inaccessible SMART, failed rebuild, cache/battery/controller alarms, lost backup confidence, or signs of data loss. Filesystem errors lead to [offline assessment](04-linux-boot-performance.md#filesystem-assessment), after stabilizing storage.

## Thermal and power

**Symptoms**

Throttling, thermal shutdown, fan alarms, missing power supplies, or loss of power redundancy. A power supply unit (PSU) alarm may instead reflect its input cord, outlet, power distribution unit (PDU), feed, capacity, or configuration.

**Before you begin**

Obtain full BMC sensor readings, event times, fan state, inlet conditions, airflow configuration, PSU models/ratings, actual power load, and a verified feed map. `sensors` requires already configured support. Its absence or missing channels is a limitation.

These local IPMI reads need root and a supported host-side controller interface. Otherwise use [remote OOB queries](02-oob-management.md#ipmi-diagnostic-queries).

```bash
sudo ipmitool sdr elist
sudo ipmitool sensor list
sudo ipmitool sel elist
sensors
sudo journalctl -k -b --utc --no-pager | grep -iE 'thermal|throttl|fan|power'
```

**How to interpret the results**

Compare readings to that platform's documented thresholds, trend, and ambient conditions. Check for obstructed airflow, missing blanks, fan status, input feed state, and PSU health. Do not raise thresholds or force fans to conceal a condition.

Before approving a live PSU replacement, verify each condition below.

- The exact chassis and PSU support hot swap, with the required service procedure.
- The surviving supplies and their actual input ratings can support current and expected transient load.
- The surviving feed is healthy. A/B labels and two cords do not prove electrical independence.
- The approved spare, power type, firmware requirements, airflow, and any blanking or exposure constraints match the platform.
- The service owner accepts the temporary loss of redundancy. Shutdown is planned if these conditions cannot be met.

**Approved change**

Remove only the confirmed target according to the manual. Never open the PSU enclosure or disconnect both feeds. There is no universal replacement time. Thermal exposure limits and restore conditions come from the exact service manual. The [Dell R650 service manual](https://www.dell.com/support/manuals/en-us/oth-r650/per650_ism_pub/power-supply-units-psu?guid=guid-45301239-118f-49a2-a45a-2ceb3852d062) is one example of platform-specific compatibility and redundancy requirements, not a rule for every server.

**Recovery and escalation**

Verify PSU recognition, healthy independent inputs, restored redundancy, stable load sharing, fan/temperature behavior, service health, and new event deltas. Escalate rising temperatures, surviving-feed risk, inadequate capacity, incompatible spare, smoke/odor, or unsafe conditions. Use the site's emergency procedure where necessary.
