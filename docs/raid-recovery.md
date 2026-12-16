# The files are readable. Can you close the RAID 5 ticket?

[Runbook](../README.md) · [Storage guide](03-component-triage.md#storage-and-raid) · [Incident template](../templates/incident-fru-ticket.md)

**Keep the ticket open while the array is degraded or rebuilding.** In this Ubuntu lab, the test file matched its original SHA-256 even with one member down. The array could serve the file, but it could no longer tolerate another member failure.

[Jump to the terminal capture](#lab-evidence) · [View the GitHub Actions run](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/actions/runs/49707816109)

## Check the array before deciding

On an authorized Linux host, review the kernel's array status. Use the second query only after confirming that the array you need is `/dev/md0`. Hardware RAID requires the controller's own tools.

```bash
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```

Save the full reports and collection time in the private incident record. Compare the active members and recovery activity with the expected configuration.

## Interpret the evidence

Each `U` represents an active RAID position. An underscore marks a position without an active member.

| Stage | Recorded on the Ubuntu VM | Ticket decision |
| --- | --- | --- |
| Healthy | `[4/4] [UUUU]` · All four members active. The 32 MiB file matched its baseline. | Save the baseline outside the array. |
| Degraded | `[4/3] [U_UU]` · `mdadm` flagged `loop1` as faulty. The file still matched. | Keep open. Identify the failed member and check for other errors. |
| Rebuilding | `[4/3] [U_UU]` · `recovery = 3.3%` after the same test member was added back. | Monitor progress. Adding a member does not complete recovery. |
| Restored | `[4/4] [UUUU]` · `clean`, four active, zero failed, `sync_action=idle`. The file matched again. | The lab passed. Check the affected service before closing a live ticket. |

**Stop and escalate** if another disk reports errors, progress stalls, or a serial cannot be matched to the intended member. Never choose a physical drive for removal from the underscore position or a Linux device name alone. Check [drive mapping and recovery prerequisites](03-component-triage.md#storage-and-raid) before any intervention.

## Decide whether to close

- Compare the member identities and active count with the approved configuration. Confirm that recovery has finished.
- Check for new I/O errors during the agreed observation window. Verify the intended filesystem is mounted and repeat the service or file check against a known baseline.
- Record the evidence, any remaining concerns and the owner's decision in the [incident ticket](../templates/incident-fru-ticket.md). A matching checksum verifies the tested file only.

## Example shift handoff

> **Training ticket · Open at shift change.** Three of four members are active. The test file passed its checksum while degraded. Recovery reached 3.3% after the member rejoined. Check progress and new I/O errors on the next round. Escalate another member fault immediately. Confirm all four members are active, recovery is idle and the service works before requesting closure.

## Lab evidence

This is an automated repeat of an earlier Ubuntu Server exercise in VirtualBox. The capture comes from a fresh GitHub Actions VM on **December 16, 2026 UTC**. It records a simulated member failure on a working Linux software RAID array. The handoff above is a writing example.

The [lab script](../labs/raid5/run.sh) created four 256 MiB file-backed loop devices and mounted an ext4 filesystem on `/dev/md0`. It saved the SHA-256 of a random 32 MiB file outside the array. Before the fault, while degraded and after recovery, it remounted the filesystem read-only, checked the file with `sha256sum -c` and hashed a second read using direct I/O.

**Read the log in order.** The first `recover done` belongs to array setup. The recovery after `Disk failure on loop1` is the one to follow. The script samples `/proc/mdstat` and sysfs separately. The progress figure in the table comes from `/proc/mdstat`.

<details>
<summary><strong>Lab terminal capture (Ubuntu 24.04 LTS)</strong></summary>

[Original job](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/actions/runs/49707816109/job/153120685677) · [Script at the tested commit](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/blob/1100b99133a522a39afe8268a616f0a52aecb426/labs/raid5/run.sh)

The following block contains the script's output between the evidence markers. GitHub's per-line timestamps are omitted. The script timestamps each stage in UTC and filters the kernel log for array events.

```text
--- New guest run | 2026-12-16T03:11:08Z ---
PRETTY_NAME="Ubuntu 24.04.5 LTS"
Linux 7.0.0-1020-azure
mdadm - v4.3 - 2024-02-15 - Ubuntu 4.3-1ubuntu2.1
mdadm: array /dev/md0 started.

--- 1. Healthy baseline | 2026-12-16T03:11:10Z ---
$ lsblk -dn -o NAME,SIZE,TYPE "$md" "${members[@]}"
loop0  256M loop
loop1  256M loop
loop2  256M loop
loop3  256M loop
md0    765M raid5
$ cat /proc/mdstat
Personalities : [raid4] [raid5] [raid6] 
md0 : active raid5 loop3[4] loop2[2] loop1[1] loop0[0]
      783360 blocks super 1.2 level 5, 64k chunk, algorithm 2 [4/4] [UUUU]
      
unused devices: <none>
degraded=0 sync_action=idle
$ mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Wed Dec 16 03:11:08 2026
        Raid Level : raid5
        Array Size : 783360 (765.00 MiB 802.16 MB)
     Used Dev Size : 261120 (255.00 MiB 267.39 MB)
      Raid Devices : 4
     Total Devices : 4
       Persistence : Superblock is persistent

       Update Time : Wed Dec 16 03:11:10 2026
             State : active 
    Active Devices : 4
   Working Devices : 4
    Failed Devices : 0
     Spare Devices : 0

            Layout : left-symmetric
        Chunk Size : 64K

Consistency Policy : resync

              Name : raidlab:replay
              UUID : 02194530:5ddf2245:1efc7a2c:d0e043f3
            Events : 19

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       1       7        1        1      active sync   /dev/loop1
       2       7        2        2      active sync   /dev/loop2
       4       7        3        3      active sync   /dev/loop3
Baseline outside array: 405f6a259f5ad3e44eee0a7b8566d5e38903c6bcee8ca68e1018ffb471c0bf80  probe.bin
$ findmnt -n -o SOURCE,FSTYPE,TARGET -T "$data/probe.bin"
/dev/md0 ext4   /var/tmp/raid5-lab.EoruyJio/data
$ (cd "$data" && sha256sum -c "$work/baseline.sha256")
probe.bin: OK
Direct-read SHA-256: 405f6a259f5ad3e44eee0a7b8566d5e38903c6bcee8ca68e1018ffb471c0bf80

--- 2. Single member failure | 2026-12-16T03:11:10Z ---
mdadm: set /dev/loop1 faulty in /dev/md0
$ cat /proc/mdstat
Personalities : [raid4] [raid5] [raid6] 
md0 : active raid5 loop3[4] loop2[2] loop1[1](F) loop0[0]
      783360 blocks super 1.2 level 5, 64k chunk, algorithm 2 [4/3] [U_UU]
      
unused devices: <none>
degraded=1 sync_action=recover
$ mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Wed Dec 16 03:11:08 2026
        Raid Level : raid5
        Array Size : 783360 (765.00 MiB 802.16 MB)
     Used Dev Size : 261120 (255.00 MiB 267.39 MB)
      Raid Devices : 4
     Total Devices : 4
       Persistence : Superblock is persistent

       Update Time : Wed Dec 16 03:11:10 2026
             State : active, degraded 
    Active Devices : 3
   Working Devices : 3
    Failed Devices : 1
     Spare Devices : 0

            Layout : left-symmetric
        Chunk Size : 64K

Consistency Policy : resync

              Name : raidlab:replay
              UUID : 02194530:5ddf2245:1efc7a2c:d0e043f3
            Events : 21

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       -       0        0        1      removed
       2       7        2        2      active sync   /dev/loop2
       4       7        3        3      active sync   /dev/loop3

       1       7        1        -      faulty   /dev/loop1
$ findmnt -n -o SOURCE,FSTYPE,TARGET -T "$data/probe.bin"
/dev/md0 ext4   /var/tmp/raid5-lab.EoruyJio/data
$ (cd "$data" && sha256sum -c "$work/baseline.sha256")
probe.bin: OK
Direct-read SHA-256: 405f6a259f5ad3e44eee0a7b8566d5e38903c6bcee8ca68e1018ffb471c0bf80

--- 3. Recovery in progress | 2026-12-16T03:11:11Z ---
mdadm: hot removed /dev/loop1 from /dev/md0
mdadm: added /dev/loop1
$ cat /proc/mdstat
Personalities : [raid4] [raid5] [raid6] 
md0 : active raid5 loop1[5] loop3[4] loop2[2] loop0[0]
      783360 blocks super 1.2 level 5, 64k chunk, algorithm 2 [4/3] [U_UU]
      [>....................]  recovery =  3.3% (8960/261120) finish=0.4min speed=8960K/sec
      
unused devices: <none>
sync_action=recover sync_completed=0 / 522240

--- 4. Restored membership | 2026-12-16T03:11:43Z ---
$ cat /proc/mdstat
Personalities : [raid4] [raid5] [raid6] 
md0 : active raid5 loop1[5] loop3[4] loop2[2] loop0[0]
      783360 blocks super 1.2 level 5, 64k chunk, algorithm 2 [4/4] [UUUU]
      
unused devices: <none>
degraded=0 sync_action=idle
$ mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Wed Dec 16 03:11:08 2026
        Raid Level : raid5
        Array Size : 783360 (765.00 MiB 802.16 MB)
     Used Dev Size : 261120 (255.00 MiB 267.39 MB)
      Raid Devices : 4
     Total Devices : 4
       Persistence : Superblock is persistent

       Update Time : Wed Dec 16 03:11:42 2026
             State : clean 
    Active Devices : 4
   Working Devices : 4
    Failed Devices : 0
     Spare Devices : 0

            Layout : left-symmetric
        Chunk Size : 64K

Consistency Policy : resync

              Name : raidlab:replay
              UUID : 02194530:5ddf2245:1efc7a2c:d0e043f3
            Events : 42

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       5       7        1        1      active sync   /dev/loop1
       2       7        2        2      active sync   /dev/loop2
       4       7        3        3      active sync   /dev/loop3
$ findmnt -n -o SOURCE,FSTYPE,TARGET -T "$data/probe.bin"
/dev/md0 ext4   /var/tmp/raid5-lab.EoruyJio/data
$ (cd "$data" && sha256sum -c "$work/baseline.sha256")
probe.bin: OK
Direct-read SHA-256: 405f6a259f5ad3e44eee0a7b8566d5e38903c6bcee8ca68e1018ffb471c0bf80

--- Selected kernel events for md0 | 2026-12-16T03:11:43Z ---
[  773.978151] md/raid:md0: raid level 5 active with 3 out of 4 devices, algorithm 2
[  773.982957] md: recover of RAID array md0
[  775.240882] md: md0: recover done.
[  776.403427] md/raid:md0: Disk failure on loop1, disabling device.
[  776.568894] md: recover of RAID array md0
[  807.939443] md: md0: recover done.
PASS: 4 active, 3 active, rebuilding, 4 active. All three file checks passed.
mdadm: stopped /dev/md0
Cleanup complete. Temporary array stopped and four loop devices detached.
```

</details>

### Repeat the lab

From the [Ubuntu RAID 5 replay workflow](https://github.com/syedtech12/Linux-Server-Hardware-Troubleshooting-Runbook/actions/workflows/raid5-replay.yml), choose **Run workflow** on `main` with repository write access. Open the step **Capture the four RAID states and verify file integrity**. Compare the three digests within the same run. Each run creates a new random file, so its hash will change.

Use a disposable VM only. The script creates a filesystem, simulates a fault and removes its temporary array at the end. Never point it at existing disks or run it on a service host.

[Linux MD documentation](https://docs.kernel.org/admin-guide/md.html) · [mdadm manual](https://man7.org/linux/man-pages/man8/mdadm.8.html) · [Validation record](validation.md)
