# Linux boot, filesystem assessment, and performance

[Home](../README.md) · [MOP](01-mop.md) · [Storage triage](03-component-triage.md#storage-and-raid) · [Sources](sources.md#linux)

## Boot failure workflow

**Symptoms**

The host stops during power-on self-test (POST), firmware cannot find a boot device, the bootloader fails, the kernel panics, or an initramfs/emergency shell appears.

Unified Extensible Firmware Interface (UEFI) and legacy Basic Input/Output System (BIOS) boot modes have different recovery requirements. The initial RAM filesystem (initramfs) provides early boot support before the main root filesystem becomes available. GNU GRUB is a common bootloader.

**Before you begin**

Confirm the asset and console access, rescue-media compatibility, encryption/recovery-key availability through approved handling, backup/recovery status, and a maintenance window. Preserve the exact console message, firmware boot entries, disk inventory, controller state, and recent change history before modifying anything. The console can contain secrets. Store it privately.

| Stage where startup stops | Evidence to inspect | Next action |
| --- | --- | --- |
| Power/POST | BMC events, sensors, installed components, POST code | Investigate hardware and power. Filesystem commands cannot repair a failed POST |
| Firmware boot selection | UEFI/legacy mode, approved boot order, visible boot device | Compare to baseline and service history. Do not switch modes or initialize disks speculatively |
| Bootloader | Exact GRUB message, EFI partition and boot entry, known configuration | Use distribution recovery guidance after identifying the correct root and boot devices |
| Kernel/initramfs | Panic or missing-root message, UUIDs, controller driver, encryption/LVM/RAID availability | Distinguish missing device/driver or locked volume from filesystem damage |
| Userspace/emergency shell | Failed units, mounts, dependency errors, logs | Inspect failed dependency and configuration before repairing storage |

Run these checks on the target OS or appropriate rescue environment. Limited rescue shells may lack these tools.

```bash
cat /proc/cmdline
lsblk -o NAME,PATH,TYPE,SIZE,FSTYPE,UUID,MOUNTPOINTS
sudo blkid
findmnt
sudo journalctl --list-boots --no-pager
sudo journalctl -b --utc --no-pager
sudo journalctl -k -b --utc --no-pager
systemctl --failed
```

On a normal boot, `journalctl -b` selects the current boot. If earlier boots were retained, choose the correct ID from `--list-boots`. `-b -1` means the previous retained boot, not necessarily the event under investigation. In a live rescue OS, the default journal belongs to that rescue environment. Use the distribution's instructions to read the target system's retained journal with an explicit directory or root. Do not mistake absent persistent logs for no error. See the [journalctl manual](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html).

**Approved change**

Rebuilding initramfs, editing mounts, reinstalling GRUB, changing firmware entries, and opening encrypted volumes need distribution-specific recovery instructions and the correct mounted target. Preserve configurations first. Do not paste a universal bootloader reinstall command into a host with an unknown boot mode.

**Recovery**

Confirm normal boot into the expected target, correct root/boot mounts, expected devices, no new critical errors, and actual service checks. Restore maintenance changes and redundancy. **Escalate** for recurrent panic, unstable storage, missing encryption access, uncertain boot layout, or a repair beyond the approved scope.

## Filesystem assessment

**Symptoms**

Mount failure, filesystem errors, or a read-only remount. These may be consequences of underlying disk, cable, controller, or power faults.

Confirm the following points before running a checker or repair.

1. Stabilize storage and preserve logs. If reads are failing and recovery matters, involve storage/data-recovery specialists before adding a full metadata scan.
2. Confirm the device, filesystem type, and storage layers. An encrypted device, RAID member, or LVM physical volume is not the filesystem to check. Identify the mapped filesystem volume.
3. Verify a recoverable backup or approved recovery image and the recovery owner's decision. A snapshot on the same failing storage may not protect the data.
4. Boot approved rescue media when needed. Stop services and unmount the filesystem. The running root filesystem cannot be treated as an offline target. Check all relevant mount namespaces and cluster consumers.
5. Use the filesystem's own supported tooling and review its output. Do not automatically answer yes to repairs.

Match the filesystem device number (`MAJ:MIN`) to the kernel’s mount list. These inventory checks help trace the stack and identify mounts, including mounts recorded under a different device name. Use the last query for each relevant alternate namespace, substituting its representative PID from `lsns`.

```bash
lsblk -p -o NAME,TYPE,FSTYPE,UUID,MAJ:MIN,MOUNTPOINTS
findmnt --kernel --list --output MAJ:MIN,SOURCE,TARGET
sudo lsns --type mnt --output NS,PID,COMMAND
read -r -p 'Representative PID of the alternate mount namespace: ' NS_PID
sudo findmnt --kernel --task "$NS_PID" --list --output MAJ:MIN,SOURCE,TARGET
```

Use the following commands only for the matching filesystem on a verified, unmounted volume. Set `FS_DEVICE` in the shell to the filesystem-bearing device once you have confirmed its identity. Stop if the device, namespace or cluster state is ambiguous. Even a read-only scan may stress failing media.

| Filesystem | Offline no-modify assessment | Repair decision |
| --- | --- | --- |
| ext2/ext3/ext4 | `sudo e2fsck -f -n "$FS_DEVICE"` | Review proposed changes and use an approved offline e2fsprogs recovery procedure |
| XFS | `sudo xfs_repair -n "$FS_DEVICE"` | Review output and log state with an XFS-qualified recovery plan |
| Other/unknown | Use that filesystem's supported assessment procedure | Do not substitute ext4 or XFS tooling |

`e2fsck -n` can report inconsistencies when journal recovery is pending. Assessment is not completed repair. XFS no-modify mode also has limits. A dirty XFS log can need controlled mount/unmount replay when safe, which writes to the filesystem. Treat that as a recovery change. A nominally read-only mount can still trigger journal recovery, so use explicit filesystem-specific forensic/recovery instructions when writes must be prevented. Never use `xfs_repair -L` as a default. Log zeroing can lose metadata and files.

See the upstream-authored [e2fsck manual](https://man7.org/linux/man-pages/man8/e2fsck.8.html) and [xfs_repair manual](https://man7.org/linux/man-pages/man8/xfs_repair.8.html), including their mounted-filesystem restrictions, dirty-log handling, and exit statuses. Scan errors must be interpreted rather than discarded because a nonzero status was expected.

**Repair and recovery**

Make a repair only with the approved data-recovery decision. Recheck consistency, mount deliberately, validate expected data with its owner, confirm services and backups, and watch for new I/O errors. **Escalate** if the checker encounters read failures, proposes extensive damage recovery, lacks required filesystem features, or the storage remains unstable.

## Performance workflow

**Symptoms**

Slow response, queueing, high load, memory pressure, or latency. Establish service impact and a normal baseline before judging a metric. The [USE method](https://www.brendangregg.com/usemethod.html) asks about **utilization, saturation, and errors** for each resource.

**Before you begin**

You need an authorized host view, sampling interval, workload context, and [sysstat tools](https://sysstat.github.io/). Containers and virtual machines may show host counters, quotas, steal time, or device abstractions that need separate interpretation. Save timestamped samples before tuning.

Take a short sample under the existing workload.

```bash
date -u +%FT%TZ
uptime
vmstat 1 5
mpstat -P ALL 1 3
pidstat 1 3
iostat -y -xz 1 3
free -h
df -h
df -i
ss -s
ip -s link show
sudo journalctl -k -b --utc --no-pager
```

| Resource | Utilization evidence | Saturation/error evidence and interpretation |
| --- | --- | --- |
| CPU | Per-CPU activity from `mpstat` | Runnable work from `vmstat`, quota/steal context, service latency. Load average also includes uninterruptible tasks |
| Memory | Available memory and workload usage | Swap-in/out trends, pressure and out-of-memory events. Low free memory alone can reflect useful cache |
| Storage | I/O rate and device activity | Latency, queueing and kernel I/O errors. `%util` alone is not a reliable saturation test for parallel NVMe or RAID |
| Filesystems | Space and inode use | Full data or inode capacity, read-only remounts. Mount type affects which measures are meaningful |
| Network | Rates and link counters | Drops, errors and service/socket context. `ss -s` is a summary, not a TCP retransmission report |

The first `vmstat` row commonly summarizes time since boot. Use subsequent rows for the current interval. `iostat -y` skips its initial since-boot report. Tool and device counters can reset after reboots or driver reloads. Repeat comparable samples over a suitable window and compute deltas. Cumulative totals alone do not establish a current fault.

**Approved change**

After isolating the bottleneck, propose a bounded action with rollback and service-owner approval. Do not flush caches, kill processes, run stress tests, or tune queues as default diagnostics.

**Recovery**

Compare latency, errors, resource pressure, and the same workload to baseline. **Escalate** when the constraint crosses application, hypervisor, storage, or network ownership, or evidence remains inconclusive.
