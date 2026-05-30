# Home Assistant Initial Setup Plan

Last updated: 2026-05-30

## Current verified state

- Home Assistant URL: `http://192.168.8.218:8123`
- Installation type: Home Assistant Container on Synology DS920+
- Container config path on NAS: `/volume1/docker/homeassistant/config`
- Home Assistant version observed by API: `2026.5.4`
- Time zone: `Asia/Shanghai`
- Language: `zh-Hans`
- Country/currency: `CN` / `CNY`
- API access: dedicated `agent` account with long-lived token stored locally in ignored file `token.hatoken.txt`
- Current entity state: default/new install only; no real household devices integrated yet
- Xiaomi Home custom integration installed at `/volume1/docker/homeassistant/config/custom_components/xiaomi_home` from `XiaoMi/ha_xiaomi_home` version `v0.4.7`; Home Assistant restart is required before it appears in the UI.

## Local-first integration strategy

The goal is to keep control inside the home LAN as much as possible and avoid unnecessary vendor-cloud dependency.

| Device family | Likely protocol | Preferred path | Notes |
| --- | --- | --- | --- |
| Simon smart switches/panels | Zigbee 3.0, often Tuya profile behind existing Simon Smart Gateway Air | Existing Simon/Tuya gateway first: try official Tuya, then evaluate LocalTuya/tuya-local | Important exception: household Simon devices are already pre-integrated into developer-provided gateway `192.168.8.168`; do not assume they can be reset or migrated. See `docs/simon-smart-gateway.md`. Direct Zigbee2MQTT is only a future fallback if migration becomes supported. |
| Xiaomi Wi-Fi appliances, e.g. fans, purifiers, humidifiers | Wi-Fi / MIoT | Xiaomi Miot Auto via HACS, then prefer LAN/local mode where supported | Usually needs Xiaomi account/token discovery once. Reserve static IPs on router. |
| Xiaomi Bluetooth sensors | BLE / BLE Mesh | ESPHome BLE Proxy using ESP32 nodes | Better than relying on NAS Bluetooth inside Docker. Fully local for passive BLE advertisements. |
| Xiaomi Zigbee sensors/switches | Zigbee | Zigbee2MQTT if pairing directly | Avoid Xiaomi hub if local-only control is preferred. |

## Recommended first sequence

### 1. Baseline Home Assistant health

- Verify API access works.
- Confirm `configuration.yaml` loads successfully.
- Keep `default_config:` enabled for onboarding/discovery.
- Do not expose Home Assistant publicly unless explicitly needed later.

### 2. Build the device inventory

Create a room-by-room list before pairing devices. Track each device with:

```text
Room:
Device name:
Brand/model:
Protocol: Zigbee / Wi-Fi / BLE / unknown
Currently paired to: Xiaomi app / Simon app / hub / none
Needs cloud account: yes/no/unknown
Notes:
```

### 3. Investigate Simon gateway integration

Current Simon constraint:

- The home has a developer-preconfigured Simon Smart Gateway Air.
- Gateway IP: `192.168.8.168`.
- Gateway MAC: `74:f8:db:d4:14:a5`.
- Observed ports: `23`, `6668`.
- All installed Simon devices are already integrated into this gateway.
- Do not factory reset the gateway or unpair wall switches/panels unless there is a confirmed installer/developer recovery path.

Practical next steps before considering any migration:

1. Identify the mobile app/account currently used for the Simon gateway.
2. Check whether the gateway/devices are visible in `Tuya Smart` or `Smart Life`.
3. Try Home Assistant official `Tuya` integration if the devices are visible through Tuya/Smart Life.
4. If official Tuya is insufficient, evaluate HACS `LocalTuya` or `tuya-local`; this will likely require device IDs, local keys, and DP mappings.
5. Reserve/static-lease the gateway IP at `192.168.8.168` on the router.

Direct Zigbee2MQTT/ZHA remains a future fallback only if the Simon devices can be safely migrated away from the existing gateway.

### 4. Prepare Xiaomi Wi-Fi integration

Chosen first path: official Xiaomi Home integration from `https://github.com/XiaoMi/ha_xiaomi_home`.

Installed path on NAS:

```text
/volume1/docker/homeassistant/config/custom_components/xiaomi_home
```

Next steps:

1. Restart Home Assistant.
2. Open Home Assistant UI.
3. Go to Settings → Devices & services → Add integration.
4. Search for `Xiaomi Home`.
5. Complete Xiaomi OAuth login.
6. Select the Xiaomi home/region/devices to import.
7. Prefer local/LAN mode only where supported and stable.
8. Assign static DHCP reservations for Xiaomi Wi-Fi devices.

Fallback/alternative path if specific devices are not supported well: install HACS and try Xiaomi Miot Auto.

### 5. Prepare Xiaomi BLE integration

Likely path:

1. Get one or more ESP32 boards.
2. Flash ESPHome BLE Proxy firmware.
3. Place proxies near Xiaomi BLE sensors.
4. Let Home Assistant discover BLE sensors via ESPHome/Bluetooth proxy.

### 6. Pair devices room-by-room

Suggested order:

1. One non-critical test device first.
2. Name entities clearly using room + function.
3. Assign each device/entity to an Area in Home Assistant.
4. Confirm local control works.
5. Continue with each room.

## Immediate blockers / questions

- Which app/account currently controls the developer-preconfigured Simon Smart Gateway Air?
- Can the Simon gateway/devices be linked to `Tuya Smart` or `Smart Life`?
- Can the router reserve `192.168.8.168` for MAC `74:f8:db:d4:14:a5`?
- Which Simon product families are installed: i7, M7, 52S, or other?
- Do we already have a Zigbee USB coordinator plugged into the NAS? This is lower priority for Simon now because existing Simon devices should not be migrated without installer/developer support.
- Which Xiaomi devices are present: Wi-Fi appliances, BLE sensors, Zigbee sensors, cameras, robot vacuum, locks, etc.?
- Are Xiaomi devices currently bound to Mainland China region in Mi Home/Xiaomi Home?

## Next actionable step

For Simon, first identify the controlling app/account and whether the existing gateway can be linked through Tuya/Smart Life for Home Assistant integration. Do not attempt direct Zigbee migration yet. For non-Simon devices, continue inventorying actual devices and protocols room by room.
