# Plan and verify a maintenance change

[Home](../README.md) · [Blank MOP](../templates/mop.md) · [Incident record](../templates/incident-fru-ticket.md)

Use a method of procedure (MOP) to record the proposed change, who can approve it and how the service owner will decide whether to close the ticket. Start with the [access requirements](prerequisites.md) and [blank plan](../templates/mop.md). Only an approved, asset-specific plan authorizes a change.

![MOP decisions from asset verification through recovery and documentation](../assets/images/mop-workflow.svg)

## The six steps

| Step | Required work | Exit condition |
| --- | --- | --- |
| 1. Asset and safety verification | Match ticket, rack position, serial, and target. Follow electrical, laser, electrostatic discharge (ESD), lifting, and isolation procedures appropriate to the task. | Identity and safe work boundary confirmed |
| 2. Fault isolation | Establish impact and recent changes. Separate controller, host, storage, link, and upstream symptoms. Form a testable hypothesis. | Narrowed fault domain and one planned variable |
| 3. Evidence collection | Export controller and operating-system logs, inventory, counters, topology, timestamps, and current service state. Preserve unfiltered originals. | Baseline exists in restricted storage |
| 4. Approved intervention | Recheck window, workload drain, redundancy, capacity, backups, spare compatibility, and approval. Make the documented change. | Change completed or stop condition reached |
| 5. Recovery verification | Check hardware, boot, redundancy, counters, and the actual service over an agreed observation window. | Closure criteria pass, or rollback/escalation begins |
| 6. Documentation | Record actions, deviations, before/after evidence, field-replaceable unit (FRU) identity, custody and owner acceptance. | Record and inventory updated. Explicit closure decision |

The order above is a planning aid. Preserve volatile evidence as early as possible, before any disruptive test or change.

## Maintenance prerequisites and redundancy

Two installed parts do not prove usable redundancy. Confirm the surviving power supply's capacity and feed, the array's remaining tolerance and rebuild state, the application's failover state, and the network's actual alternate path. Drain or fail over the workload with its owner before removing a dependency. Confirm a current recoverable backup where data changes are possible. A redundant array is not a backup.

Read the [OSHA overview of hazardous energy controls](https://www.osha.gov/control-hazardous-energy) for background. Use approved ESD equipment and the correct service manual. A powered-off host can still have standby power. A wrist strap does not make energized electrical work safe. Lockout/tagout boundaries and qualified-person requirements come from the actual equipment and site procedure. Do not open a power-supply enclosure.

## Stop, rollback, and escalation

Stop if identity is uncertain, approval is missing, redundancy or capacity is insufficient, evidence contradicts the hypothesis, a backup is unverified, the spare is incompatible, or conditions become unsafe. Record the state and escalate. Do not continue changing components to see what happens.

Choose a safe rollback in advance. For example, restore a previously approved configuration or reconnect a documented cable path. Reinstalling a failed FRU is not automatically a safe rollback. Repeated power cycling and repeatedly clearing alarms are not recovery plans. If rollback is unsafe or cannot restore service, preserve the current state and escalate to the service owner and appropriate hardware, storage, network, or security specialist.

## Evidence capture example

Replace `EVIDENCE_BASE` with the path of an existing, access-controlled directory on persistent storage with adequate free space. For a suspected storage fault, use a destination outside the affected storage. Use a private directory for a single collection session. Run the setup in Bash and confirm `mktemp` succeeds before collecting anything. The helper writes separate output, error, and exit-status files and returns the command's status. Use a new label when retrying a query so earlier evidence is preserved.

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
    if [[ ! $label =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]]; then
        printf '%s\n' 'Use a short filename as the evidence label.' >&2
        return 2
    fi
    local suffix
    for suffix in stdout stderr status; do
        if [[ -e $EVIDENCE_DIR/$label.$suffix || -L $EVIDENCE_DIR/$label.$suffix ]]; then
            printf '%s\n' 'Choose a new label to preserve the existing files.' >&2
            return 2
        fi
    done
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

For controller evidence, continue to [out-of-band management](02-oob-management.md). For boot selection, see the [journalctl manual](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html).

## Closure criteria

Before the intervention, agree on the expected inventory, power and thermal state, boot target, array health, link settings, application checks, accepted error deltas, observation duration, and required sign-offs. Compare new event timestamps and counter changes to the baseline. Old events do not disappear when hardware recovers. An observation window with no new alerts supports the closure decision but does not prove permanent fault elimination.
