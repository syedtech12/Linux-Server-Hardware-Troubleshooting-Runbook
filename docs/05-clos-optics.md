# Host connectivity, Clos fabric, and optical hygiene

[Home](../README.md) · [MOP](01-mop.md) · [Sources](sources.md#network-and-optics)

## Clos topology

A small leaf-spine fabric connects each leaf switch to both spine switches. A top-of-rack (ToR) switch commonly serves as a leaf. The schematic below shows a two-tier Clos arrangement. It does not specify an operational routing configuration.

![Two spines each connected to both leaves, with two single-homed hosts and one explicitly dual-homed host](../assets/images/clos-topology.svg)

*Each leaf has a path to both spines. Host A and Host B each have one attachment. Host C illustrates an optional, separately engineered dual attachment.*

Multiple fabric paths can support redundancy with correct routing and failure detection. They do not protect a single host's only cable, NIC, or leaf attachment. The dual-attached host requires a supported bonding/multihoming design, compatible switch configuration, and tested failover. Two links do not automatically double one flow's bandwidth or provide end-to-end redundancy. Shared feed or chassis failures can defeat apparent path independence.

For background on Clos arrangements and routing tradeoffs, see [IETF RFC 7938](https://www.rfc-editor.org/rfc/rfc7938.html), an informational document, not a requirement to use its routing design.

## Host-to-leaf diagnostic workflow

**Symptoms**

No carrier, flapping, rising errors, unexpected neighbor, or poor connectivity.

**Before you begin**

Confirm host and interface, cabling map, peer switch/port, media and module part numbers, lane/breakout configuration, speed, forward error correction (FEC) requirements, and maintenance authority. Capture both endpoints' state and counters before resetting either. A switch administrator must use the platform's read-only equivalent commands.

Use `iproute2`, `ethtool`, and an already running, approved Link Layer Discovery Protocol (LLDP) daemon, `lldpd`. Names are examples. Cyclic redundancy check (CRC) counters are one possible signal of link errors. Driver names and meanings vary.

```bash
IFACE='enp1s0'
date -u +%FT%TZ
ip -br link show
ip -s link show dev "$IFACE"
ip -br address show dev "$IFACE"
ip route show
sudo ethtool "$IFACE"
sudo ethtool -i "$IFACE"
sudo ethtool -S "$IFACE"
sudo ethtool -m "$IFACE"
sudo lldpcli show neighbors ports "$IFACE" details
```

Use the [ethtool manual](https://man7.org/linux/man-pages/man8/ethtool.8.html) and [lldpd usage/manual](https://lldpd.github.io/usage.html) for the installed version. Do not enable LLDP or alter its advertisements merely to make a query work without authorization. Missing neighbors can reflect configuration, filtering, or unavailable daemon data rather than the wrong cable.

| Evidence | Interpretation | Next action |
| --- | --- | --- |
| Interface administratively down | Local configuration may explain the symptom | Identify the intended state and recent changes before enabling it |
| Administratively up, no carrier | Physical path, incompatible mode, remote state, or device fault is possible | Check both ends, module/media compatibility, cable map, speed and FEC |
| Carrier up, service unreachable | Link state alone does not prove connectivity | Check addressing, VLAN, route, neighbor resolution, policy and upstream service with network owner |
| Increasing CRC/symbol or uncorrected FEC errors | Signal integrity or mode issue is possible | Record rate and both-end evidence, then isolate path components |
| Drops without physical errors | Queue pressure, resource or policy conditions may contribute | Correlate workload, queues, driver counters, and upstream utilization |
| DOM unavailable or unsupported | Module, cable, driver or access may not expose it | Use the peer or approved optical test equipment. Do not declare an optic failed |

Read full interface counters, then compare timestamped deltas under a comparable workload. Counter names and meanings are driver-specific. Do not clear counters to create an apparently clean baseline.

## DOM and media limits

Digital Optical Monitoring (DOM), also called Digital Diagnostic Monitoring (DDM), can report module temperature, voltage, bias, and transmit/receive power. Compare each supported lane and wavelength with the exact transceiver's documented operating limits and alarm thresholds. Module alarms, measurement calibration, receiver overload, and the end-to-end optical budget all matter.

There is no universal acceptable dBm range or universal numerical reading for no light. An unavailable field or a device's low-end sentinel is not a calibrated power measurement. A direct attach copper cable (DAC) is not an optical path, and an active optical cable may not expose the same diagnostics as pluggable optics.

| What must be verified | Why the form factor alone is insufficient |
| --- | --- |
| Module standard, speed, reach, wavelength and fiber type | Similar-looking modules can use incompatible signaling or media |
| Duplex, parallel, or multiplexed optics. Physical and logical lanes | QSFP-family packaging does not imply a fixed connector or four exposed fiber lanes |
| LC, MPO/MTP or other connector. Polarity, keying and polish | Inspect/clean tools and mating compatibility depend on the exact connector |
| Lane mapping, breakout, speed and FEC on both endpoints | A supported physical module can still have an incompatible link configuration |
| Power budget, thresholds and monitoring support | Values must be evaluated for the actual optic and path |

## Optical hygiene workflow

![Optical inspection decisions covering safe isolation, inspect, clean if needed, re-inspect, connect, and quarantine failures](../assets/images/optical-hygiene.svg)

**Symptoms**

Intermittent link, contaminated end-face, high loss, or unexplained physical-layer errors.

**Prerequisites**

Approved outage/failover, exact connector adapters and cleaners, trained handling, laser-safe isolation, suitable video inspection equipment, and inspection criteria for the connector.

**Isolate both ends first.** Coordinate the outage and assign an owner to disable each optical source, including the far end, under the equipment procedure. Record the isolation and keep sources disabled until inspection and reconnection are complete. Use the approved test setup, such as a meter suited to the actual wavelength and path, to verify each fiber to be inspected is dark. Stop if any source or fiber cannot be verified. Never look into a fiber or transceiver port, including through an ordinary microscope. Use an appropriately rated video inspection probe and adapters under their safety instructions. Invisible light can be hazardous. Dark-looking fiber is not proof of no emission.

1. Inspect both mating end-faces with the correct video probe. For multifiber connectors inspect all relevant fibers and contact zones. An integrated inspection result is preferable to guessing magnification.
2. If clean and undamaged, keep protected and connect. Do not clean a passing end-face without a reason.
3. If contaminated, use the approved connector-specific cleaning process, then re-inspect. Never touch ferrules or improvise with unsuitable solvents, tissues, or air.
4. If contamination remains, repeat only as allowed by the cleaning procedure. Persistent contamination, scratches, damaged ferrules, or uncertain inspection results require a protected hold and escalation/replacement. Do not loop indefinitely.
5. Once both ends pass, connect, restore the approved operating state, and record post-service results.

See [Cisco's inspection and cleaning procedure](https://www.cisco.com/c/en/us/support/docs/optical/synchronous-digital-hierarchy-sdh/51834-cleanfiber2.html) and [Fluke's inspection guidance](https://www.flukenetworks.com/products/installation-and-test/fiber-inspection-and-cleaning). They inform safe handling. The actual module, connector, probe, and site procedures remain necessary.

## Testing, isolation, and recovery

An optical power meter measures received optical power at the selected wavelength. An optical loss test set measures loss with a suitable reference. An optical time-domain reflectometer (OTDR) helps locate optical events using an appropriate test setup. These are distinct from copper time-domain reflectometry (TDR), which examines supported electrical copper cable paths. A copper TDR request is not a fiber test. Do not attach a test instrument to an active path without its supported procedure.

**Approved change**

After preserving evidence, isolate one variable at a time under the approved plan. Test a documented connection, patch lead, transceiver or port using compatible known-good parts. Port bounces, renegotiation, copper cable tests, loopback tests, and swaps can disrupt traffic. Do not bundle them with diagnostic reads. Preserve the baseline configuration for safe rollback, and do not move the fault to an unrelated live port.

**Recovery**

Verify the correct peer, carrier, expected speed/mode/FEC, all supported optical lanes within their documented limits, acceptable new error deltas, service connectivity, and restored redundancy during the agreed window.

**When to escalate**

Unsafe emission isolation, damaged end-face, uncertain polarity, incompatible parts, persistent loss/errors, upstream route/policy faults, or inability to protect the remaining path. Attach both-end evidence and the exact changes made.
