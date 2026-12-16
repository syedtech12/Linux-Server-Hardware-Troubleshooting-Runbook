# Investigate an unreachable server through its management controller

[Home](../README.md) · [MOP](01-mop.md) · [Prerequisites](prerequisites.md) · [Sources](sources.md#management-interfaces)

A baseboard management controller (BMC) operates separately from the host operating system. Out-of-band (OOB) access can expose power state, the System Event Log (SEL), sensors, field-replaceable unit (FRU) inventory, and a console. The Intelligent Platform Management Interface (IPMI) and Redfish are different management interfaces. A reachable BMC does not prove that the host is healthy. An unreachable BMC does not prove that the chassis has lost power.

## Symptoms and prerequisites

Use this workflow for an unreachable host, failed power-on self-test (POST), unexplained reset, or hardware alarm. Confirm asset identity, management-network access, an authorized controller account, and platform support. Use a restricted management network. IPMI over LAN is not HTTPS and does not use Redfish's certificate validation.

Export the complete SEL, sensor readings, inventory, controller time, console observations, and host logs before a reset. Record any controller/host clock mismatch. Do not clear the SEL or reset the BMC as an initial troubleshooting step.

## IPMI diagnostic queries

Use `ipmitool` with the IPMI v2.0 `lanplus` interface and an approved encrypted cipher suite. `-a` prompts for the password. Each invocation may prompt again. Account privileges and supported cipher suites depend on the controller. Do not weaken authentication to bypass an access failure.

```bash
BMC_HOST='bmc.example.invalid'
BMC_USER='operator'
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" -a chassis power status
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" -a sel time get
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" -a sel elist
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" -a sdr elist
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" -a sensor list
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" -a fru print
```

Use the [evidence collection method](01-mop.md#evidence-capture-example) to save full output before filtering. Confirm that interactive prompts work before redirecting stderr. Never save a password with the evidence. Local `ipmitool` without `-I lanplus` instead uses a host-side interface, usually needing root and a supported kernel device. That path may be unavailable when the OS is hung.

| Finding | Interpretation and next action |
| --- | --- |
| Repeated memory, thermal, or power event | Correlate timestamp and component identity with host logs and inventory. Follow [component triage](03-component-triage.md) |
| Old alarm but no new event | Preserve history and compare current state and deltas. Do not assume the fault is still active or resolved |
| `na`, unavailable sensor, blank FRU, unsupported command | Check platform documentation, permissions, and another interface. This alone does not establish a hardware fault |
| BMC answers but host power is off | Check authorized maintenance, feed state, and shutdown history before starting the host |
| BMC does not answer | Check management path, authorization, management interface, and power evidence before requesting onsite investigation |

## Redfish discovery with validated TLS

Redfish is a management API over HTTPS. Use a BMC hostname that matches its certificate and a certificate authority (CA) certificate obtained through a trusted channel. The example uses `curl --user "$BMC_USER"` to prompt for a password. Resolve certificate failures through the approved trust process.

Run the example in Bash, with curl and jq installed. Stop on any error. Use the exact HTTPS origin for the verified BMC, without a trailing slash. The helper accepts `/redfish/v1/` paths and absolute links on that exact origin. Use an approved client with equivalent origin and TLS checks if your BMC returns other URI forms.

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

# Run the checks together in a subshell. A failed step stops this example.
(
ROOT=$(rfget /redfish/v1/) || exit 1
SYSTEMS_URI=$(jq -er '.Systems["@odata.id"] | select(type == "string" and length > 0)' <<< "$ROOT") || exit 1
SYSTEM_MEMBERS=$(rf_system_members "$SYSTEMS_URI") || exit 1
[[ -n $SYSTEM_MEMBERS ]] || exit 1
printf '%s\n' "$SYSTEM_MEMBERS"

# Continue only after a successful discovery with at least one member.
read -r -p 'System member URI from the list: ' SYSTEM_URI || exit 1
[[ -n $SYSTEM_URI ]] || exit 1
grep -Fxq -- "$SYSTEM_URI" <<< "$SYSTEM_MEMBERS" || exit 1
SYSTEM=$(rfget "$SYSTEM_URI") || exit 1
jq -e '
    if (.SerialNumber | if type == "string" then test("\\S") else false end) then
        {Id, SerialNumber, Status, PowerState}
    else error("System serial unavailable. Verify asset identity separately.") end' <<< "$SYSTEM"
)
```

The example follows the returned next links as provided, up to 100 pages, and fails if a page lacks the expected member list or the next URI is outside the configured BMC. Compare the selected member's serial with the ticket. If the serial is missing or differs, stop and verify the asset using approved inventory or physical records before proceeding.

See the [DMTF Redfish specification](https://www.dmtf.org/sites/default/files/standards/documents/DSP0266_1.25.0.pdf), [resource and schema guide](https://www.dmtf.org/sites/default/files/standards/documents/DSP2046_2026.2.pdf), and [curl manual](https://curl.se/docs/manpage.html).

## Serial-over-LAN console

Serial-over-LAN (SOL) carries the host serial console through the BMC. Firmware redirection, host serial-console settings, BMC configuration, and account privileges must support it. A blank console may reflect configuration, not a failed CPU.

Opening SOL establishes a console session. Keystrokes can affect the host. Observe and record POST or boot failures before typing commands.

```bash
ipmitool -I lanplus -H "$BMC_HOST" -U "$BMC_USER" -a sol activate
```

With the default escape character, `~.` immediately after a newline terminates SOL. `~?` lists escape help. An outer SSH client can intercept escapes, so check nested-session settings. Do not send a break or deactivate another operator's session without coordination. See the [upstream IPMItool manual](https://github.com/ipmitool/ipmitool/blob/master/doc/ipmitool.1.in).

## Power intervention and recovery

**Power changes require separate approval.** Drain workloads and preserve evidence before any approved power action.

| IPMI operation | Meaning and recovery condition |
| --- | --- |
| `chassis power soft` | Requests an ACPI soft shutdown where supported. OS cooperation is required. Confirm shutdown rather than assuming success. |
| `chassis power cycle` | Removes and restores chassis main power. It is a disruptive hard cycle, not a graceful reboot, and can lose pending writes. Use only as an approved fallback after evidence capture and recovery planning. |

Prefer a coordinated OS shutdown when available. Do not confuse a chassis power operation with a BMC reset or removal of AC input.

After an approved intervention, verify POST, expected inventory, sensors, new event timestamps, OS access, and the actual service. Restore redundancy and observe for the MOP's agreed duration. Escalate unresolved POST faults, recurring events, uncertain identity, failed trust/authentication, or unavailable safe recovery. Preserve the incident instead of repeatedly cycling power.
