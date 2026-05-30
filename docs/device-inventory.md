# Household Smart Device Inventory

Use this file to track each device before integrating it into Home Assistant.

## Legend

- Protocol: `Zigbee`, `Wi-Fi`, `BLE`, `BLE Mesh`, `Matter`, `unknown`
- Preferred integration: `Zigbee2MQTT`, `Xiaomi Miot Auto`, `ESPHome BLE Proxy`, `native HA`, `unknown`
- Status: `planned`, `ready to pair`, `paired`, `blocked`, `retired`

## Inventory

| Room | Device | Brand / model | Protocol | Current app/hub | Preferred HA integration | Static IP needed | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Example: Living Room | Example: Air purifier | Xiaomi / model TBD | Wi-Fi | Xiaomi Home | Xiaomi Miot Auto | Yes | planned | Reserve IP before local mode. |
| Whole home | Simon Smart Gateway Air | Simon / `681808` | Zigbee gateway + Tuya/Simon LAN/cloud stack | Developer-preconfigured Simon gateway | Home Assistant built-in `Tuya` integration | Yes: `192.168.8.168` | paired | Official `Tuya` integration succeeded via Simon App user-code + QR authorization; all Simon gateway devices imported. MAC `74:f8:db:d4:14:a5`; ports `23`, `6668`. See `docs/simon-smart-gateway.md` and `docs/simon-tuya-home-assistant-test.md`. |
| Example: Living Room | Example: Main light switch | Simon / model TBD | Zigbee | Existing Simon Smart Gateway Air | Existing gateway via Home Assistant `Tuya` integration | No | paired | Imported through the Simon gateway after official `Tuya` authorization. Do not reset or migrate unless installer/developer supports it. Direct Zigbee2MQTT is only a future fallback. |

## Rooms / areas to create in Home Assistant

- Living Room
- Dining Room
- Kitchen
- Master Bedroom
- Bedroom 2
- Bathroom
- Balcony
- Entrance
- Hallway
- Study
- Storage

Adjust this list to match the real home layout.
