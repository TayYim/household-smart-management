# Home Assistant Docker Deployment on Synology DS920+

Last updated: 2026-05-30

## Goal

Deploy Home Assistant as a local-only service on the Synology DS920+ NAS at `192.168.8.218`, using Docker / Synology Container Manager, with a configuration that supports local LAN device discovery and avoids unnecessary host privileges.

## NAS context

Relevant NAS details from `docs/nas-hardware.md`:

| Item | Value |
| --- | --- |
| Model | Synology DS920+ |
| Host/IP | `192.168.8.218` |
| Hostname | `LandNAS` |
| DSM | `7.3.2-86009 Update 3` |
| Architecture | `x86_64` |
| CPU | Intel Celeron J4125, 4 cores |
| RAM | About 19 GiB total |
| Main volume | `/volume1`, Btrfs, RAID5 |
| LAN interface | `ovs_bond0`, `192.168.8.218/24` |
| Timezone | `Asia/Shanghai` |

This hardware is suitable for Home Assistant Container and supporting services such as MQTT, Zigbee2MQTT, and MariaDB.

## Decision

Use **Home Assistant Container via Docker Compose / Synology Container Manager**, not Home Assistant OS in a VM, for the first deployment stage.

Reasons:

1. It is lighter on the DS920+ than a full VM.
2. It aligns with the local-only NAS deployment goal.
3. It supports LAN discovery when using host networking.
4. It avoids dedicating fixed CPU/RAM to a VM.
5. DSM USB serial driver issues affect both Docker and VM approaches, so HAOS VM does not fully avoid that Synology-specific work.
6. The setup can later be expanded with separate containers for MariaDB, Mosquitto, Zigbee2MQTT, or other services.

## NotebookLM-aligned best practices applied

The NotebookLM guidance for Synology DSM / Container Manager recommended:

- Use the official stable Home Assistant image.
- Use `network_mode: host` for local discovery protocols such as mDNS and UPnP.
- Persist `/config` on a NAS volume.
- Set the timezone.
- Enable automatic restart.
- Avoid Synology High Privilege / broad privileged mode when possible.
- Map only specific USB devices when needed.
- Consider MariaDB later for Home Assistant recorder storage.
- Maintain a backup plan that covers Home Assistant and companion containers.

## Compose configuration

Deployment file:

```text
deploy/homeassistant/compose.yaml
```

NAS target file:

```text
/volume1/docker/homeassistant/compose.yaml
```

Current Compose configuration:

```yaml
services:
  homeassistant:
    container_name: homeassistant
    image: ghcr.io/home-assistant/home-assistant:stable
    restart: unless-stopped
    network_mode: host
    environment:
      TZ: Asia/Shanghai
    volumes:
      - /volume1/docker/homeassistant/config:/config
      - /etc/localtime:/etc/localtime:ro
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"
```

## Image choice

The configured image is:

```text
ghcr.io/home-assistant/home-assistant:stable
```

This is the current official Home Assistant Container image from the upstream Home Assistant documentation. It also satisfies the NotebookLM recommendation to use the official stable Home Assistant image rather than an arbitrary third-party image or development tag.

## Networking

The container uses:

```yaml
network_mode: host
```

This means Home Assistant binds directly on the NAS network stack. It should be available at:

```text
http://192.168.8.218:8123
```

No `ports:` mapping is used because port publishing is not applicable with host networking.

Host networking is important for Home Assistant integrations that rely on local broadcast/multicast discovery, including mDNS, SSDP, and UPnP.

## Persistence

Home Assistant configuration is stored outside the container at:

```text
/volume1/docker/homeassistant/config
```

This is mounted to:

```text
/config
```

This keeps the configuration persistent across container recreation and image updates.

## Privilege and security model

The Compose file intentionally does **not** include:

```yaml
privileged: true
```

It also does not require Synology's High Privilege container mode.

Reason: broad privileged access gives the container excessive access to NAS host devices and kernel interfaces. The safer pattern is to map only the explicit host devices needed.

## USB Zigbee/Z-Wave coordinator plan

No USB serial coordinator mapping is included yet.

Reason: during preparation, no devices were visible under:

```text
/dev/ttyUSB*
/dev/ttyACM*
```

On DSM 7.x, the NAS may need USB serial drivers for coordinator chipsets such as CP210x, CH340/CH341, or CDC ACM before such devices appear. Once DSM sees the coordinator, add an explicit mapping such as:

```yaml
devices:
  - /dev/ttyUSB0:/dev/ttyUSB0
```

If Synology exposes stable `/dev/serial/by-id` paths, prefer those over dynamic `/dev/ttyUSB0` names.

## MariaDB recorder follow-up

The initial deployment uses Home Assistant's default SQLite database.

For a larger or long-running setup, add MariaDB as a separate container and configure Home Assistant's `recorder:` integration to use it. This is recommended because Home Assistant history/state writes can be frequent, and MariaDB is usually more appropriate than SQLite for heavier recorder workloads on NAS storage.

This is intentionally deferred until after initial Home Assistant onboarding to avoid adding database credentials and migration complexity before the base service is verified.

## Backup follow-up

A complete backup plan should cover:

- `/volume1/docker/homeassistant/config`
- Future companion containers, such as MariaDB, Mosquitto, and Zigbee2MQTT
- Compose files and runbooks

Recommended later approach:

1. Stop or pause relevant containers.
2. Copy container data to a backup staging directory using `rsync`.
3. Restart containers.
4. Use Synology Hyper Backup or another off-site backup mechanism for the staged backup.

Home Assistant's own backups are useful but will not automatically cover separate companion containers.

## Start commands

Run on the NAS over SSH:

```sh
cd /volume1/docker/homeassistant
sudo /usr/syno/bin/synopkg start ContainerManager
sudo /usr/local/bin/docker compose pull
sudo /usr/local/bin/docker compose up -d
```

If Container Manager is already running, the start command may be unnecessary.

## Verification commands

```sh
cd /volume1/docker/homeassistant
sudo /usr/local/bin/docker compose ps
sudo /usr/local/bin/docker logs --tail=100 homeassistant
```

From another machine on the LAN:

```sh
curl -I http://192.168.8.218:8123
```

Or open:

```text
http://192.168.8.218:8123
```

## Stop commands

```sh
cd /volume1/docker/homeassistant
sudo /usr/local/bin/docker compose down
```

## Update commands

```sh
cd /volume1/docker/homeassistant
sudo /usr/local/bin/docker compose pull
sudo /usr/local/bin/docker compose up -d
sudo /usr/local/bin/docker image prune
```
