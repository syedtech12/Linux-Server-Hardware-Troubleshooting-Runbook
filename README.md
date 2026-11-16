# Linux Server & Hardware Troubleshooting Runbook

**Maintainer:** [syedtech12](https://github.com/syedtech12)  
**Purpose:** An educational, vendor-neutral reference for Linux and server hardware troubleshooting.

This portfolio documents diagnostic reasoning, example commands, and maintenance planning. Examples are educational; the incident record is fictional. Hardware-specific procedures and local policy govern actual maintenance.

## Start with your symptom

| What you observe | Where to start |
| --- | --- |
| No POST, boot-loader error, kernel panic, initramfs, or emergency mode | [Boot-stage and filesystem assessment](#boot-stage-and-filesystem-assessment) |
| OS is unreachable and you need a console or event logs | [Out-of-band management](#out-of-band-management) |
| ECC alert, unexpected restart, or missing RAM | [Memory and ECC](#memory-and-ecc) |
| Degraded RAID, drive alert, or storage I/O errors | [Storage and RAID](#storage-and-raid) |
| Fan or thermal alert, lost power redundancy, or missing PCIe device | [CPU, PCIe/NIC, thermal, and PSU](#cpu-pcienic-thermal-and-psu) |
| Link down, flapping, or increasing interface errors | [Host-to-leaf diagnosis](#host-to-leaf-diagnosis) |
| Intermittent slowness, high load, or resource pressure | [Performance triage](#performance-triage-with-the-use-method) |
| A removed drive needs controlled handling | [Media sanitization and custody](#media-sanitization-and-custody) |

## Navigation

- [Prerequisites and command boundaries](#prerequisites-and-command-boundaries)
- [Six-step method of procedure](#six-step-method-of-procedure)
- [Out-of-band management](#out-of-band-management)
- [Component triage](#component-triage)
- [Host networking and optical hygiene](#host-networking-and-optical-hygiene)
- [Linux boot and performance](#linux-boot-and-performance)
- [Media sanitization and custody](#media-sanitization-and-custody)
- [Fictional incident record](#fictional-incident-record)
- [Copyable maintenance and media records](docs/maintenance-records.md)
- [Sources](docs/sources.md) and [corrections and validation](docs/validation.md)

## Prerequisites and command boundaries

Use an authorized Linux host or disposable lab, Bash, an approved maintenance procedure, and the service manual for the exact hardware. Replace example hostnames, interfaces, and device paths after identifying the intended asset. `example.invalid` names are deliberately nonfunctional.

| Tools | Dependency or limitation |
| --- | --- |
| `ip`, `ss`, `lsblk`, `findmnt`, `lsns`, `journalctl` | Usually supplied by iproute2, util-linux, and systemd; availability and output vary by distribution. |
| `ipmitool`, `curl`, `jq` | Require a reachable management network, authorized account, and supported BMC interfaces. |
| `dmidecode`, `edac-util`, `lspci` | Firmware tables, kernel EDAC support, and hardware visibility vary. |
| `smartctl`, `nvme`, `mdadm` | Supplied by smartmontools, nvme-cli, and mdadm; controllers may hide drives or require documented pass-through options. |
| `ethtool`, `lldpctl` | Driver/module support varies; `lldpctl` requires a configured lldpd service. |
| `vmstat`, `mpstat`, `pidstat`, `iostat` | Usually procps/procps-ng and sysstat. |
| `e2fsck`, `xfs_repair` | Filesystem-specific rescue tools; offline assessment has separate prerequisites below. |

Install missing tools through the distribution's approved process. Commands marked `sudo` need appropriate privileges; other queries may also require elevated access on a hardened system. Missing tools, sensors, EDAC reports, digital optical monitoring (DOM), or locator support are visibility limitations, not proof that a component has failed or is healthy.

**Diagnostic queries** below inspect state; saving evidence writes local files. Console sessions also change session state. **Interventions** such as power operations, cable removal, component swaps, filesystem repair, firmware changes, and sanitization require an approved, asset-specific MOP. A diagnostic result alone does not authorize an intervention.

## Six-step method of procedure

A method of procedure (MOP) describes the scope, dependencies, approvals, exact asset, maintenance window, expected impact, stop conditions, rollback or escalation path, and closure criteria. Use the [copyable MOP checklist](docs/maintenance-records.md#maintenance-checklist) to assign owners and record the decision at each step.

| Step | Work and decision gate |
| --- | --- |
| 1. Verify asset and safety | Match ticket, hostname, rack/U location, serial, and service impact. Check electrostatic discharge (ESD) controls and applicable lockout/tagout boundaries. Confirm backups, workload drain, spare compatibility, redundancy, and recovery access. |
| 2. Isolate the fault | Establish the symptom and timeline. Choose the next diagnostic based on evidence; investigate physical links when link symptoms warrant it. Change one planned variable at a time. |
| 3. Preserve evidence | Save full relevant BMC and OS logs, inventories, sensor readings, and counters before rebooting, clearing logs, or replacing parts. Record UTC timestamps and time-source differences. |
| 4. Perform the approved intervention | Use the exact hardware procedure. Stop on an asset mismatch, unexpected loss of redundancy, new damage, uncertain device mapping, or an unexpected result. |
| 5. Verify recovery | Check boot, inventory, sensors, application health, and new error increments against the recorded baseline during a defined observation window. |
| 6. Document and close | Record actions, evidence, old/new field-replaceable unit (FRU) serials, inventory updates, and custody. Close only after the agreed recovery criteria pass. Otherwise follow rollback or escalation. |

Rollback must describe a feasible recovery action and its owner. If a swap or sanitization cannot be reversed, define the recovery or escalation path before starting.

For evidence capture, choose an existing, access-controlled persistent directory with adequate free space. For a suspected storage fault, use a destination outside the affected storage. Run the setup in Bash and confirm `mktemp` succeeds before collecting anything. The helper writes separate output, error, and exit-status files and returns the command's status. Use a new label when retrying a query so earlier evidence is preserved.

```bash
umask 077
EVIDENCE_BASE=/path/to/approved/persistent-evidence
EVIDENCE_DIR=$(mktemp -d -- "$EVIDENCE_BASE/runbook-evidence.XXXXXX")

capture_evidence() {
    local label=$1 status
    shift
    if [[ -z ${EVIDENCE_DIR:-} || ! -d $EVIDENCE_DIR || ! -w $EVIDENCE_DIR ]]; then
        printf '%s\n' 'Evidence directory is unavailable.' >&2
        return 1
    fi
    if "$@" 2> "$EVIDENCE_DIR/$label.stderr" > "$EVIDENCE_DIR/$label.stdout"; then
        status=0
    else
        status=$?
    fi
    printf '%s\n' "$status" > "$EVIDENCE_DIR/$label.status" || return 1
    return "$status"
}

# Run each query separately and review its result before continuing.
capture_evidence captured-at date -u +'%Y-%m-%dT%H:%M:%SZ'
capture_evidence kernel-current-boot sudo journalctl -k -b --utc --no-pager
capture_evidence journal-boots sudo journalctl --list-boots --utc --no-pager
# Run only if the boot list shows a retained previous boot.
capture_evidence previous-boot sudo journalctl -b -1 --utc --no-pager
```

Open the `.status`, `.stderr`, and `.stdout` files for each query. If the boot list succeeds and contains no previous boot, record that prior-boot evidence is unavailable. If a query fails, use its stderr and exit status to investigate access, collection, or write errors. Compare the output with what you expected to collect. Before rebooting or swapping hardware, open the expected files from the approved evidence store and confirm they are readable and usable from the recovery location. Record missing evidence and the decision to proceed or escalate in the ticket. Redact details such as addresses, serials, and sensitive log contents from copies intended for publication.

## Out-of-band management

A baseboard management controller (BMC) can provide out-of-band (OOB) access when the OS is unavailable. Reach it through the approved management network. Intelligent Platform Management Interface (IPMI), Redfish, serial-over-LAN (SOL), and sensor availability depend on the platform.

### IPMI evidence and console access

Set these non-secret values to the verified asset. Use an interactive terminal for the password prompts. Run `capture_evidence` from the Bash session set up above and inspect its output and status files before any intervention.

```bash
BMC_HOST=bmc.example.invalid
BMC_USER=operator

ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" chassis power status
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" sdr elist
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" fru print

# Preserve the complete SEL, errors, and exit status under the evidence directory.
capture_evidence bmc-sel ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" sel elist

# Authorized interactive console session; do not send input blindly.
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" sol activate
```

The system event log (SEL) can identify reported memory, power, and thermal events. Correlate its timestamps and component labels with OS evidence and the hardware slot map. A report can implicate a channel, socket, firmware, or power path rather than uniquely identify a failed FRU. FRU inventory can be incomplete.

Use the SOL escape sequence reported by the client, normally `~.` at the start of a new line. A surrounding SSH session can intercept escape characters.

**Power operations are interventions:**

| IPMI operation | Meaning and recovery condition |
| --- | --- |
| `chassis power soft` | Requests an ACPI soft shutdown where supported; OS cooperation is required. Confirm shutdown rather than assuming success. |
| `chassis power cycle` | Removes and restores chassis main power. It is a disruptive hard cycle, not a graceful reboot, and can lose pending writes. Use only as an approved fallback after evidence capture and recovery planning. |

Prefer a coordinated OS shutdown when available. Do not confuse a chassis power operation with a BMC reset or removal of AC input.

References: [upstream ipmitool manual](https://github.com/ipmitool/ipmitool/blob/master/doc/ipmitool.1.in).

### Redfish with TLS validation and resource discovery

Use a BMC hostname that matches its certificate and a CA certificate obtained through a trusted channel. The example uses `curl --user "$BMC_USER"` to prompt for a password. Resolve certificate failures through the approved trust process.

Run each step separately and stop if it fails. Use the exact HTTPS origin for the verified BMC, without a trailing slash. The helper accepts `/redfish/v1/` paths and absolute links on that exact origin. Use an approved client with equivalent origin and TLS checks if your BMC returns other URI forms.

```bash
BMC_ORIGIN=https://bmc.example.invalid
BMC_USER=operator
BMC_CA=/path/to/approved-management-ca.pem

rfget() {
    local uri=$1 path
    case "$uri" in
        /redfish/v1/*) path=$uri ;;
        "$BMC_ORIGIN"/redfish/v1/*) path=${uri#"$BMC_ORIGIN"} ;;
        *) printf '%s\n' 'Expected a Redfish path on the configured BMC.' >&2; return 2 ;;
    esac
    curl --disable --fail --silent --show-error --globoff --proto '=https' \
        --connect-timeout 10 --max-time 30 \
        --cacert "$BMC_CA" --user "$BMC_USER" --url "$BMC_ORIGIN$path"
}

rf_system_members() {
    local page_uri=$1 page members page_number
    for ((page_number = 1; page_number <= 100; page_number++)); do
        page=$(rfget "$page_uri") || return
        members=$(jq -ce '
            .Members |
            if type != "array" then error("Expected a Members array")
            else map(."@odata.id" |
                if type == "string" and length > 0 then .
                else error("Invalid Redfish member URI") end)
            end' <<< "$page") || return
        jq -r '.[]' <<< "$members" || return
        page_uri=$(jq -er '
            .["Members@odata.nextLink"] |
            if . == null then ""
            elif type == "string" and length > 0 then .
            else error("Invalid Redfish next page URI") end' <<< "$page") || return
        [[ -n $page_uri ]] || return 0
    done
    printf '%s\n' 'Redfish page limit reached. Review the collection.' >&2
    return 1
}

ROOT=$(rfget /redfish/v1/)
SYSTEMS_URI=$(jq -er '.Systems["@odata.id"] | select(type == "string" and length > 0)' <<< "$ROOT")
SYSTEM_MEMBERS=$(rf_system_members "$SYSTEMS_URI")
printf '%s\n' "$SYSTEM_MEMBERS"

# Continue only after a successful discovery with at least one member.
read -r -p 'System member URI from the list: ' SYSTEM_URI
grep -Fxq -- "$SYSTEM_URI" <<< "$SYSTEM_MEMBERS"
SYSTEM=$(rfget "$SYSTEM_URI")
jq -e '
    if (.SerialNumber | if type == "string" then test("\\S") else false end) then
        {Id, SerialNumber, Status, PowerState}
    else error("System serial unavailable. Verify asset identity separately.") end' <<< "$SYSTEM"
```

The example follows the returned next links as provided, up to 100 pages, and fails if a page lacks the expected member list or the next URI is outside the configured BMC. Compare the selected member's serial with the ticket. If the serial is missing or differs, stop and verify the asset using approved inventory or physical records before proceeding.

References: [DMTF Redfish specification](https://www.dmtf.org/sites/default/files/standards/documents/DSP0266_1.25.0.pdf), [resource and schema guide](https://www.dmtf.org/sites/default/files/standards/documents/DSP2046_2026.2.pdf), and [curl manual](https://curl.se/docs/manpage.html).

## Component triage

For each component, preserve the symptom, timestamp, full evidence, device/slot mapping, and the decision behind the next action.

### Memory and ECC

**Symptoms:** reduced memory capacity, unexpected reboot, or error-correcting code (ECC) events.

```bash
sudo journalctl -k -b --utc --no-pager
sudo dmesg | grep -iE 'edac|mce|memory|hardware error'
sudo edac-util -v
sudo dmidecode --type memory
free -h
lsmem
```

**Interpretation and action:** Correlate correctable/uncorrectable errors, recurrence, and physical location across the SEL, kernel, and service manual. A machine-check exception (MCE) is not automatically a DIMM fault; memory controllers, CPUs, and other hardware can be involved. Missing EDAC output is inconclusive. Confirm population rules and replacement compatibility. Drain the host and power it down as the manual requires before a reseat or swap.

**Recovery and escalation:** Compare expected versus detected capacity and new ECC/MCE events over the approved observation window. Escalate uncertain slot mapping, repeated errors after replacement, multi-component faults, or an unexpected capacity change. Absence of new errors during a short window does not prove long-term reliability.

### Storage and RAID

**Symptoms:** I/O errors, a degraded array, read-only filesystem, latency, or a drive alert.

`smartctl -x` can spin up a sleeping disk. If the disk must remain in standby, check whether the installed tool and controller support `-n standby` and whether they require an explicit `-d` device type to avoid probing. Defer the query if you cannot verify those conditions. On suspected failing media, use the preservation and escalation decision below before intensive reads or self-tests.

```bash
lsblk -o NAME,PATH,MODEL,SERIAL,SIZE,TYPE,FSTYPE,MOUNTPOINTS
sudo smartctl -x /dev/sdX
sudo nvme list
sudo nvme smart-log /dev/nvme0
cat /proc/mdstat
sudo mdadm --detail /dev/mdX
```

Replace `/dev/sdX`, `/dev/nvme0`, and `/dev/mdX` only after mapping the intended drive, controller, or array. The paths are examples, not a matching set. Use the appropriate query for the actual hardware. Remove unsupported optional `lsblk` columns if the installed version lacks them. The upstream nvme-cli 3.x documentation prefers `nvme log smart`; `nvme smart-log` is the older compatibility spelling shown here. Check the installed version's help.

**Interpretation and action:** Correlate health logs, error history, controller/array membership, serial, and bay. A SMART overall-health pass does not exclude a fault. Hardware RAID may need the controller's supported diagnostic tool; a Linux device name need not identify an individual physical drive. Confirm backup/recovery status, remaining members, replacement compatibility, and documented hot-swap support before removal. A locator is a state-changing identification aid, not sufficient proof of identity.

Preserve the report and exit status together. `smartctl` uses a bitmask. On ATA drives, set bits can indicate a command, device-open, or query failure, an active drive health fault, or historical error and self-test records. Decode the status with the installed tool's manual for the device type and read it alongside the actual output.

**Recovery and escalation:** Follow the array-specific replacement procedure; rebuilding can be automatic or require an explicit approved action. Verify membership, rebuild completion, application I/O, and error trends. Stop if multiple members are suspect, mapping is uncertain, or recovery reads fail. A failing device may need preservation or imaging by a recovery specialist before further scans. Keep removed media under the [custody process](#media-sanitization-and-custody).

References: [upstream smartctl manual](https://github.com/smartmontools/smartmontools/blob/main/src/smartctl.8.in), [nvme-cli migration notes](https://github.com/linux-nvme/nvme-cli/blob/master/NEWS.md), and [mdadm manual](https://man7.org/linux/man-pages/man8/mdadm.8.html).

### CPU, PCIe/NIC, thermal, and PSU

**Symptoms:** hardware errors, a missing device, throttling, fan/temperature alerts, or degraded power redundancy.

```bash
lscpu
lspci -nnk
sudo journalctl -k -b --utc --no-pager
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" sensor
```

**Interpretation and action:** Correlate kernel errors with sensors, firmware inventory, driver binding, load, and the exact platform's thresholds. Peripheral Component Interconnect Express (PCIe) errors can involve an endpoint, slot, riser, upstream link, or firmware. Inspect airflow obstructions and fan state before attributing a thermal alert to the CPU.

For a power supply unit (PSU) swap, verify actual hot-swap support, compatible spares, the surviving PSU's available capacity at the current load/input conditions, feed health, and thermal restrictions. Verify A/B feed independence at the upstream power path; two installed PSUs do not establish it. Use the service manual's vacancy/airflow limits, not a universal replacement time. Do not open a PSU or work inside an energized enclosure outside the approved procedure.

**Recovery and escalation:** Recheck inventory, sensor trends, new hardware errors, power redundancy, and workload health. Stop on insufficient surviving capacity, loss of the remaining feed, unsafe temperatures, or unclear replacement instructions. No generic sensor value or LED color alone authorizes removal.

## Host networking and optical hygiene

A leaf-spine Clos fabric commonly connects each leaf to each spine. Those uplinks can provide alternate fabric paths, but a host attached to only one leaf still depends on that access link and leaf. Host redundancy requires a supported host/access design; it is not implied by the fabric.

### Host-to-leaf diagnosis

**Symptoms:** link down, flapping, errors, loss, or poor throughput. Record the affected host port and expected top-of-rack (ToR)/leaf switch port.

```bash
ip -br link show
IFACE=enp1s0  # Replace with the verified interface from the listing.
ip -s link show dev "$IFACE"
sudo ethtool "$IFACE"
sudo ethtool -m "$IFACE"
sudo ethtool -S "$IFACE"
sudo lldpctl "$IFACE"
```

**Interpretation and action:** Separate administrative state from carrier state. Compare host and switch settings, supported speed, autonegotiation, forward error correction (FEC), transceiver/cable compatibility, and interface-counter increments across matching observation windows. Link Layer Discovery Protocol (LLDP) can help map a neighbor when the agent and peer support it; an absent neighbor does not prove a disconnected cable.

DOM values and per-lane alarms depend on the module, driver, and interface. Compare reported transmit/receive power to the specific optic's wavelength, lane, and vendor limits. There is no universal acceptable dBm range or universal number meaning "no light." Unsupported DOM is inconclusive. Counter names and meanings are driver-specific; inspect the full output before filtering.

### Inspect, clean if needed, re-inspect, connect

1. **Make the link safe.** Coordinate the outage and assign an owner to disable each optical source, including the far end, under the equipment procedure. Record the isolation and keep sources disabled until inspection and reconnection are complete. Use the approved test setup, such as a meter suited to the actual wavelength and path, to verify each fiber to be inspected is dark. Stop if any source or fiber cannot be verified. Never look into a connector or use a direct-view microscope on a potentially live fiber; use a suitable video inspection probe and the required laser controls.
2. **Inspect both mating end faces.** Use the correct adapter and inspection criteria for the actual connector, polish, and lane arrangement. A form factor alone does not establish LC/MPO connector type, fiber count, or lane mapping.
3. **Clean only when needed.** Use the connector manufacturer's approved tools and technique. Avoid touching ferrules. Cleaning a clean end face can introduce contamination.
4. **Re-inspect.** Connect only after both mating surfaces meet the applicable criteria. Stop for damage or persistent contamination; follow the approved replacement/escalation path.
5. **Verify recovery.** Reconnect the verified path, restore the approved settings, and check carrier, speed/FEC, optical readings, new errors, and end-to-end traffic over the observation window.

An optical power meter must suit the wavelength and test setup. Copper time-domain reflectometry (TDR) tests electrical cable pairs; optical time-domain reflectometry (OTDR) tests fiber and needs its own approved setup. Port bounces, reseats, swaps, and active cable tests can interrupt service and belong in the intervention plan.

Escalate persistent errors, incompatible optics, damaged connectors, readings outside the exact module limits, or a path that cannot be verified safely.

References: [ethtool manual](https://man7.org/linux/man-pages/man8/ethtool.8.html), [kernel ethtool interfaces](https://docs.kernel.org/networking/ethtool-netlink.html), and [manufacturer inspection guidance](https://www.cisco.com/c/en/us/support/docs/optical/synchronous-digital-hierarchy-sdh/51834-cleanfiber2.html). Manufacturer guidance is illustrative; use the actual equipment's instructions.

## Linux boot and performance

### Boot-stage and filesystem assessment

**Symptoms:** power-on self-test (POST) failure, boot-loader failure, kernel panic, initramfs prompt, or emergency mode.

1. Observe the console and identify the failing stage. A POST failure is not yet a Linux filesystem diagnosis.
2. Preserve the error, BMC events, and accessible journal. Check boot device visibility, firmware boot mode/order, storage health, and recent changes.
3. For an emergency shell, compare the failing mount with the installed system's boot or mount configuration. Trace the storage tree from the disk or array through any encryption and LVM layers. Identify the node with the expected filesystem UUID and type. If a required layer is missing or its identity is unclear, investigate that layer before treating the symptom as filesystem damage.
4. Confirm the backup or recovery plan and stable storage before scanning. Stop and escalate failing hardware before intensive reads. Record the filesystem-bearing node's `MAJ:MIN` value and compare it with the kernel mount list, including relevant mount namespaces. For a mounted root filesystem or unverified mount state, use an approved rescue environment and recheck the target there, including any mounts the rescue environment activated.

These inventory checks help trace the stack and identify mounts, including mounts recorded under a different device name. Use the last query for each relevant alternate namespace, substituting its representative PID from `lsns`.

```bash
lsblk -p -o NAME,TYPE,FSTYPE,UUID,MAJ:MIN,MOUNTPOINTS
findmnt --kernel --list --output MAJ:MIN,SOURCE,TARGET
sudo lsns --type mnt --output NS,PID,COMMAND
read -r -p 'Representative PID of the alternate mount namespace: ' NS_PID
sudo findmnt --kernel --task "$NS_PID" --list --output MAJ:MIN,SOURCE,TARGET
```

**Offline, non-modifying assessment examples.** Proceed only when the exact target is verified and unmounted in all relevant namespaces, storage is stable, and the recovery plan is in place. Replace the synthetic path and run only the command matching the detected filesystem.

```bash
FS_DEVICE=/dev/mapper/example-root
# ext2/ext3/ext4 only; force a scan and decline modifications.
sudo e2fsck -f -n "$FS_DEVICE"

# XFS only; scan without modifying the filesystem.
sudo xfs_repair -n "$FS_DEVICE"
```

Even a non-modifying scan reads the device and can stress failing media. If it reports an unreplayed journal or a dirty XFS log, preserve the output and escalate for a planned recovery decision before mounting or repairing the filesystem. Mounting for journal replay can write metadata.

Actual repair is a separate intervention after evidence and backups are protected. Do not automatically approve all repairs or zero an XFS log as a routine fix; log zeroing can lose data. After approved recovery, verify mounts, boot, application data, and new storage/kernel errors.

References: [findmnt manual](https://man7.org/linux/man-pages/man8/findmnt.8.html), [lsns manual](https://man7.org/linux/man-pages/man8/lsns.8.html), [e2fsck manual](https://man7.org/linux/man-pages/man8/e2fsck.8.html), and [xfs_repair manual](https://man7.org/linux/man-pages/man8/xfs_repair.8.html).

### Performance triage with the USE method

The utilization, saturation, and errors (USE) method checks each resource for busy time/capacity use, queued work, and errors. Start with the workload symptom and collect comparable time windows:

```bash
uptime
vmstat 1 5
mpstat -P ALL 1 3
pidstat 1 3
iostat -xz -y 1 3
free -h
df -h
df -i
ss -s
sudo journalctl -k -b --utc --no-pager
```

Load average is not CPU utilization; it can include tasks in uninterruptible sleep. Ignore initial since-boot summaries when comparing interval samples; `iostat -y` omits its first since-boot report. Check CPU queues, memory pressure/swap, latency, I/O queues, filesystem space/inodes, and contemporaneous errors. A device's `%util` alone does not establish saturation on parallel SSDs or arrays. `ss -s` is a socket summary, not a retransmission-counter report.

Change configuration only after forming a supported hypothesis. Verify application latency/error rates and the affected resource after intervention. Escalate sustained pressure, repeated I/O or hardware errors, or a performance regression without a clear cause.

References: [Brendan Gregg's USE method](https://www.brendangregg.com/usemethod.html) and [upstream iostat manual](https://github.com/sysstat/sysstat/blob/master/man/iostat.in).

## Media sanitization and custody

Use [NIST SP 800-88 Rev. 2](https://csrc.nist.gov/pubs/sp/800/88/r2/final) and its [July 2026 FAQ](https://csrc.nist.gov/files/pubs/sp/800/88/r2/final/docs/sp800-88r2-faq.pdf) for program and assurance guidance. Technology-specific techniques require applicable standards, device documentation, and policy. [IEEE 2883-2022](https://standards.ieee.org/ieee/2883/10277/) covers sanitizing storage; [IEEE 2883.1-2025](https://standards.ieee.org/ieee/2883.1/11015/) provides related recommended practice. The public IEEE descriptions were reviewed; the paid full texts were not available for clause-level verification.

### Method selection

| Method | Intended result and limitation |
| --- | --- |
| **Clear** | Addresses user-accessible data against recovery through the ordinary interface. Its suitability depends on media, data sensitivity, and disposition; it is not restricted to one universal reuse scenario. |
| **Purge** | Makes target-data recovery infeasible even with advanced laboratory techniques, using a suitable logical or physical technique. Qualification depends on the device, implementation, scope, and assurance. |
| **Destroy** | Makes recovery infeasible and leaves the media unusable for storage. The destruction process and acceptance criteria must suit the actual media and data sensitivity. |

Determine the media technology, identity, stored-data sensitivity, intended reuse/transfer/disposal, device capabilities, and organizational policy before selecting a method. Formatting, deleting files, or an unspecified factory reset does not establish sanitization. A command called "secure erase" is not automatically a qualifying Purge.

Flash overwrite can miss prior data in remapped or overprovisioned cells. Cryptographic erase requires that the target data was protected by suitable encryption before storage, that the implementation and key management are trustworthy, and that all relevant keys and recoverable copies are addressed. Prior plaintext or keys retained in escrow/backups can defeat its intended assurance.

### Controlled workflow

1. **Identify and retain custody.** Record the media serial, source asset, condition, classification, approved disposition, and authorization. Protect evidence/retention obligations before any erase. Log every handoff with UTC time, custodian, secure location/container, and receiving acknowledgment.
2. **Recheck identity and scope immediately before execution.** Match the physical media label and the tool- or controller-reported serial to the ticket. Record the exact target and the scope of the approved technique, such as a namespace or the entire drive. Confirm preservation holds are resolved and applicable backups and recovery obligations are satisfied. Stop and retain custody if identity, scope, or authorization is uncertain. For an inoperable device approved for physical destruction, reconcile its physical identifiers with the custody record at handoff and use the approved destruction procedure.
3. **Apply the approved technique.** Follow the device-specific procedure selected for the required method and recorded scope.
4. **Verify the outcome.** Inspect completion/status records, errors, anomalies, media condition, and technique-specific evidence. A successful exit status alone is insufficient; destructive techniques require appropriate inspection of the outcome.
5. **Validate acceptance.** An authorized reviewer evaluates the verification evidence and remaining confidentiality risk against policy. Release the media for the approved disposition only after acceptance. Document rejection and the next action, and keep unsanitized media in controlled custody through any approved transfer for treatment.
6. **Record disposition.** Complete a [per-device sanitization and disposition record](docs/maintenance-records.md#sanitization-and-disposition-record) linking the evidence, decision, custody log, and final destination.

On failure or an inoperable drive, maintain controlled custody and escalate for an effective alternative, potentially destruction. Off-site handling can be permitted through an approved provider and custody controls; on-site destruction is not a universal rule. There is no universal 2 mm particle-size requirement in this runbook. Follow the applicable media-specific standard and approved acceptance criteria. A destruction certificate supports the record but does not replace assurance.

## Fictional incident record

**Training example only.** The asset, times, and results below are fictional. Use the [maintenance checklist](docs/maintenance-records.md#maintenance-checklist) to record observed results in an actual lab or approved maintenance window.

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

See [sources and access limits](docs/sources.md) and [corrections and validation](docs/validation.md) for the review record.

