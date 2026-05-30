# Synology NAS Hardware Reference

Last checked: 2026-05-30

This document records hardware and system details observed over SSH from the home Synology NAS. Use it as a reference when planning Home Assistant, Zigbee/Z-Wave coordinator passthrough, MariaDB sizing, backups, and possible local AI/media workloads.

## Identity

| Item | Value |
| --- | --- |
| Model | Synology DS920+ |
| Host/IP | `192.168.8.218` |
| SSH user | `tay` |
| Hostname | `LandNAS` |
| Synology platform | `synology_geminilake_920+` |
| OS | Synology DSM `7.3.2-86009 Update 3` |
| Kernel | Linux `4.4.302+` |
| Architecture | `x86_64` |

## CPU

Observed from `/proc/cpuinfo`:

| Item | Value |
| --- | --- |
| CPU | Intel Celeron J4125 |
| Base frequency shown | `2.00GHz` |
| Logical processors | 4 |
| Physical cores | 4 |
| Cache | 4096 KB |
| CPU family/model | family `6`, model `122` |
| Virtualization support | Present: `vmx`, `ept`, `vpid` CPU flags |
| Useful crypto/SIMD flags | `aes`, `sha_ni`, `sse4_1`, `sse4_2` |

Notes:

- This CPU/platform is compatible with normal `linux/amd64` container images.
- The notebook guidance about DSM `geminilake` USB serial drivers applies to this NAS platform.

## GPU / Hardware Acceleration

Observed GPU-related devices/modules:

```text
/dev/dri/card0
/dev/dri/renderD128
Kernel module: i915
renderD128 group: videodriver
```

Interpretation:

- The NAS exposes Intel integrated graphics through `/dev/dri`.
- The CPU model, Intel Celeron J4125, is associated with Intel UHD Graphics 600. The exact GPU marketing name was inferred from the CPU/platform because DSM did not directly print a GPU model name in the checked commands.
- Hardware acceleration should be possible for workloads that can use `/dev/dri/renderD128`, but any container needing it must be configured explicitly and may need permissions/group handling.

For the first Home Assistant stage, GPU access is not required.

## Memory

Observed from `/proc/meminfo` and `free -h`:

| Item | Value |
| --- | --- |
| Total RAM | `20328580 kB` / approximately `19 GiB` |
| Available RAM at check time | approximately `17 GiB` |
| Swap total | approximately `13 GiB` |
| Swap used at check time | `0B` |

This is enough headroom for Home Assistant plus supporting services such as MQTT, Zigbee2MQTT, and MariaDB, assuming normal household-scale usage.

## Storage / Volume

Observed from `/proc/partitions`, `/proc/mdstat`, `df -h /volume1`, and mounts:

| Item | Value |
| --- | --- |
| Main data volume | `/volume1` |
| Filesystem | Btrfs |
| Volume size | `11T` |
| Used at check time | `6.9T` |
| Available at check time | `3.6T` |
| Use at check time | `66%` |
| Main RAID device | `md2` |
| RAID level | RAID5 |
| RAID members | 4 disks/partitions: `sata1p5`, `sata2p5`, `sata3p5`, `sata4p5` |
| RAID status | `[UUUU]` healthy at check time |

`/proc/mdstat` showed:

```text
md2 : active raid5 sata3p5[0] sata2p5[3] sata1p5[2] sata4p5[1]
      11688874752 blocks super 1.2 level 5, 64k chunk, algorithm 2 [4/4] [UUUU]
```

Container Manager-related Btrfs mounts were observed under `/volume1/@docker` and `/volume1/@appdata/ContainerManager/...`.

## Network

Observed from `ip -brief addr`:

| Interface | State / Address |
| --- | --- |
| `ovs_bond0` | `UP`, `192.168.8.218/24` |
| `eth0` | `UP` |
| `eth1` | `UP` |
| `docker0` | `UP`, `172.17.0.1/16` |

Notes:

- The NAS appears to use an Open vSwitch bond interface, `ovs_bond0`, for the LAN IP.
- Home Assistant should use host networking for local discovery protocols as documented in `AGENTS.md` and the NotebookLM reference.

## USB / Serial Device State

At check time, no current USB serial coordinator device paths were visible from:

```sh
ls -la /dev/ttyUSB* /dev/ttyACM*
```

The command produced no matching devices.

Implication:

- No Zigbee/Z-Wave USB coordinator appeared to be attached or recognized at the time of the check.
- When a coordinator is connected, expect to verify `/dev/ttyUSB*` or `/dev/ttyACM*` again.
- On DSM 7.x/geminilake, USB serial drivers may need manual handling before a coordinator appears.

## Container Runtime Notes

The regular SSH check did not print a Docker CLI version from:

```sh
docker --version
docker compose version
```

However, Container Manager-related Btrfs mounts were present under `/volume1/@docker` and `/volume1/@appdata/ContainerManager/...`.

Before deploying Home Assistant, verify whether container management will be done through Synology Container Manager UI, an available Docker/Compose binary over SSH, or Synology-specific package paths/permissions.

## Commands Used

Representative commands used to collect this information:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'hostname; uname -a; cat /etc.defaults/VERSION; cat /proc/cpuinfo; cat /proc/meminfo; ls -la /dev/dri 2>/dev/null'
```

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'free -h; cat /proc/partitions; cat /proc/mdstat; df -h /volume1 2>/dev/null; ip -brief addr 2>/dev/null; ls -la /dev/ttyUSB* /dev/ttyACM* 2>/dev/null; lsmod | grep i915 2>/dev/null'
```
