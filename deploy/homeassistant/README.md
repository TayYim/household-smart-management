# Home Assistant on Synology NAS

This directory contains the Docker Compose project for running Home Assistant Container on the Synology DS920+ NAS.

## Location

NAS deployment path:

```text
/volume1/docker/homeassistant
```

Persistent Home Assistant configuration path:

```text
/volume1/docker/homeassistant/config
```

## Start

Run on the NAS over SSH:

```sh
cd /volume1/docker/homeassistant
sudo /usr/syno/bin/synopkg start ContainerManager
sudo /usr/local/bin/docker compose pull
sudo /usr/local/bin/docker compose up -d
```

If Container Manager is already running, the `synopkg start` command may report that it is already started; that is fine.

## Access

After startup, open:

```text
http://192.168.8.218:8123
```

## Check status

```sh
cd /volume1/docker/homeassistant
sudo /usr/local/bin/docker compose ps
sudo /usr/local/bin/docker logs --tail=100 homeassistant
```

## Stop

```sh
cd /volume1/docker/homeassistant
sudo /usr/local/bin/docker compose down
```

## Tuya / Simon gateway test components

The Simon Smart Gateway Air appears to expose a Tuya-style LAN service on TCP `6668`. To test that path, install optional Tuya-related custom integrations into the NAS-backed Home Assistant config:

```sh
cd /volume1/docker/homeassistant
sh install-tuya-components.sh
sudo /usr/local/bin/docker restart homeassistant
```

Current test components:

- Home Assistant built-in `Tuya` integration: cloud/API path; no custom files required.
- `tuya_local` `2026.5.4`: preferred first local test for Tuya LAN devices and limited hub support.
- `localtuya` `2025.11.0`: alternative local test path if `tuya_local` does not handle the gateway/sub-devices well.
- `hacs` `2.0.5`: optional UI-based management for custom integrations after GitHub device activation.

Do not store Tuya account credentials, device IDs, or local keys in this repository. Add the integration from Home Assistant UI after restart: **Settings → Devices & services → Add integration**.

## Update Home Assistant

```sh
cd /volume1/docker/homeassistant
sudo /usr/local/bin/docker compose pull
sudo /usr/local/bin/docker compose up -d
sudo /usr/local/bin/docker image prune
```

## Notes

- The container uses host networking so Home Assistant can discover local devices via mDNS, SSDP, and UPnP.
- The container intentionally does not use `privileged: true` or Synology High Privilege mode.
- USB Zigbee/Z-Wave coordinator mappings are not included yet because no `/dev/ttyUSB*` or `/dev/ttyACM*` device was visible during preparation.
- If a coordinator is added later, first verify DSM recognizes it, then add a specific `devices:` mapping to `compose.yaml`.
