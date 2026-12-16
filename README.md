# Linux Server & Hardware Troubleshooting Runbook

A technician's guide to Linux boot failures, server hardware and host connectivity. Pick a symptom, collect the first piece of evidence, then use the linked guide to decide when to continue or escalate.

[Ubuntu RAID 5 lab and terminal capture](docs/raid-recovery.md) · [Blank incident ticket](templates/incident-fru-ticket.md) · [Validation notes](docs/validation.md)

![Illustration of a server chassis and two switches](assets/images/hero.png)

## Start with your symptom

| What you see | First evidence to save | Guide |
| --- | --- | --- |
| <a name="out-of-band-management"></a><a name="ipmi-evidence-and-console-access"></a><a name="redfish-with-tls-validation-and-resource-discovery"></a>The host is unreachable or fails its power-on self-test | Console message, power state and controller events | [Out-of-band management](docs/02-oob-management.md) |
| <a name="memory-and-ecc"></a><a name="component-triage"></a>Memory is missing after a restart | Slot labels, timestamps and expected capacity | [Memory and ECC](docs/03-component-triage.md#memory-and-ecc) |
| <a name="storage-and-raid"></a>A disk reports errors or an array is degraded | Drive identities, array membership and rebuild state | [Storage and RAID](docs/03-component-triage.md#storage-and-raid) |
| <a name="cpu-pcienic-thermal-and-psu"></a>A fan alarm appears or a power supply drops out | Sensor history, load and feed map | [Thermal and power checks](docs/03-component-triage.md#thermal-and-power) |
| <a name="linux-boot-and-performance"></a><a name="boot-stage-and-filesystem-assessment"></a>Linux stops at the bootloader or an emergency shell | Last console message, boot ID and mount map | [Boot diagnosis](docs/04-linux-boot-performance.md#boot-failure-workflow) |
| <a name="performance-triage-with-the-use-method"></a>A service slows down | Service latency and resource samples from the same interval | [Performance checks](docs/04-linux-boot-performance.md#performance-workflow) |
| <a name="host-networking-and-optical-hygiene"></a><a name="host-to-leaf-diagnosis"></a><a name="inspect-clean-if-needed-re-inspect-connect"></a>A network link drops or errors increase | Host and switch ports, link state and counter changes | [Host connectivity](docs/05-clos-optics.md#host-to-leaf-diagnostic-workflow) |
| <a name="media-sanitization-and-custody"></a><a name="method-selection"></a><a name="controlled-workflow"></a>A drive has been removed for reuse or disposal | Device serial, custody record and approved destination | [Media sanitization](docs/06-media-sanitization.md) |

## Before you change anything

<a name="prerequisites-and-command-boundaries"></a><a name="six-step-method-of-procedure"></a>Confirm the [access and tool requirements](docs/prerequisites.md). Match the ticket to the asset, save the relevant logs, and check the service owner's recovery plan. Stop if the target, authorization or safe work conditions are uncertain. Follow the site's approved procedures and the service manual for the exact equipment.

<a name="navigation"></a>

## Guides and records

| Guide | Decision | Related resource |
| --- | --- | --- |
| [01 · Method of procedure](docs/01-mop.md) | Is the maintenance window ready? | [Plan a change](templates/mop.md) |
| [02 · Out-of-band management](docs/02-oob-management.md) | What can the controller tell you while Linux is unavailable? | [Capture evidence](docs/01-mop.md#evidence-capture-example) |
| [03 · Component triage](docs/03-component-triage.md) | Which part or dependency needs investigation? | [Record a part replacement](templates/incident-fru-ticket.md) |
| [04 · Linux boot and performance](docs/04-linux-boot-performance.md) | Where does startup fail, or which resource is under pressure? | [Check filesystem prerequisites](docs/04-linux-boot-performance.md#filesystem-assessment) |
| [05 · Networking and optics](docs/05-clos-optics.md) | Which links does the host actually depend on? | [Trace a host connection](docs/05-clos-optics.md#clos-topology) |
| [06 · Media sanitization](docs/06-media-sanitization.md) | Can the device leave controlled custody? | [Record a disposition decision](templates/media-record.md) |

<a name="fictional-incident-record"></a>[Compact checklists](docs/maintenance-records.md) · [Fictional tickets](templates/fictional-examples.md) · [Diagrams](assets/images/README.md)

## How to use these examples

This is an educational project maintained by [syedtech12](https://github.com/syedtech12). The RAID 5 lab includes output from an automated Ubuntu test. Sample tickets are fictional. Keep production logs, serial numbers, credentials and completed tickets in approved private storage.

[Sources and access limits](docs/sources.md) identify the technical references. [Validation notes](docs/validation.md) distinguish documentation and software checks from procedures that still require real hardware.
