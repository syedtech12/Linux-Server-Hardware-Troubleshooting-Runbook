# The files are readable. Can you close the RAID 5 ticket?

[Runbook](../README.md) · [Storage guide](03-component-triage.md#storage-and-raid) · [Incident template](../templates/incident-fru-ticket.md)

**Keep the ticket open while the array is degraded or rebuilding.** A successful file read tells you that the file was accessible at that moment. You still need to check whether the array can tolerate another disk failure.

This training case uses four virtual disks in a Linux software RAID 5 array. All readings and ticket entries below are illustrative. No physical drive replacement is involved.

## Check the array before deciding

On an authorized Linux host, review the kernel's array status. Use the second query only after confirming that the array you need is `/dev/md0`. Hardware RAID requires the controller's own tools.

```bash
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```

Save the full reports and time of collection in the private incident record. Compare the member identities, active count and recovery activity with the expected configuration.

## Interpret the evidence

Each `U` below represents an active RAID position. An underscore marks a position without an active member. These are selected indicators from the scenario, not complete terminal output.

| Observation | What it means | Ticket decision |
| --- | --- | --- |
| Four active members, `[4/4] [UUUU]` before the exercise | All four expected positions were active. | Record this baseline. |
| Three active members, `[4/3] [U_UU]`. The test file opens. | One position is missing. The array can still serve the read, but its single-disk fault tolerance is exhausted. | Keep open. Preserve evidence and identify the affected member. |
| Recovery is in progress. The test file still opens. | The array is rebuilding. A second failure could still cause data loss. | Monitor recovery and new errors. Avoid unrelated changes. |
| Four expected members are active again, with no remaining recovery activity | Membership matches the baseline. The service still needs verification. | Confirm the checks below before closing. |

**Stop and escalate** if another disk reports errors, progress stalls, or a serial cannot be matched to the intended member. Never choose a physical drive for removal from the underscore position or a Linux device name alone. Check [drive mapping and recovery prerequisites](03-component-triage.md#storage-and-raid) before any intervention.

## Decide whether to close

- Compare the member identities and active count with the approved configuration. Confirm that recovery has finished.
- Check for new I/O errors during the agreed observation window. Verify the intended filesystem is mounted and repeat the service or file check against a known baseline.
- Record the evidence, any remaining concerns and the owner's decision in the [incident ticket](../templates/incident-fru-ticket.md). A file that opens may still contain incorrect data.

## Example shift handoff

> **Open — recovery in progress.** The test file on `/data` is readable. Three of four members are active and the array is rebuilding. The next technician should check recovery progress and new I/O errors. Escalate a second member fault immediately. Confirm all four members are active and repeat the file check before requesting closure.

See the [Linux MD documentation](https://docs.kernel.org/admin-guide/md.html) and [mdadm manual](https://man7.org/linux/man-pages/man8/mdadm.8.html) for array and member status.
