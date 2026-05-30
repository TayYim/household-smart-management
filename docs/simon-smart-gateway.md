# Simon Smart Gateway Air

Last updated: 2026-05-30

## Home Assistant integration result

Confirmed successful on 2026-05-30:

- Integration used: Home Assistant built-in `Tuya` integration.
- Authorization path: enter the Home Assistant/Tuya user code in the Simon App, then complete the QR-code login / authorization flow.
- Result: all devices behind the Simon Smart Gateway Air were successfully imported into Home Assistant.
- No gateway reset, device reset, Zigbee migration, `local_key` extraction, or manual DP mapping was needed for the initial integration.

Current recommendation: keep using the official `Tuya` integration as the primary working path. Keep `tuya_local` / `localtuya` only as optional future experiments if local-only control or missing capabilities become important.

## Physical label information

Information read from the gateway label:

- Manufacturer: 西蒙电气（中国）有限公司 / Simon Electric (China) Co., Ltd.
- Product name: 智能独立式网关 Air
- Product model: `681808`
- Power input: `5V == 1000mA`
- CMIIT ID: `2022DP11295`

## Local network identification

Confirmed on the home LAN during discovery from the `192.168.8.0/24` network:

| Field | Value |
| --- | --- |
| Current IP | `192.168.8.168` |
| MAC address | `74:f8:db:d4:14:a5` |
| MAC vendor range | `74:F8:DB:D...` maps to Simon Electric (China) Co., Ltd. |
| Open TCP ports observed | `23`, `6668` |
| Likely platform | Simon Smart gateway using Tuya/涂鸦 LAN/cloud stack |

Notes:

- TCP `6668` is a known Tuya gateway LAN communication port.
- The gateway was not discovered as HomeKit, UPnP, generic HTTP, MQTT/mDNS, or a native Home Assistant local device during initial checks.
- This gateway should have a DHCP reservation/static lease on the router so it remains reachable at `192.168.8.168`.

## Integration constraint

Important household constraint:

- The installed Simon devices were pre-integrated into this developer-provided Simon gateway.
- Do **not** assume the Simon devices can be freely reset, unpaired, or migrated to a new Zigbee coordinator.
- Avoid recommendations that require replacing this gateway unless the homeowner confirms the installer/developer can support a migration.

This means the preferred local-first Zigbee2MQTT strategy is **not the first practical path** for the existing Simon installation.

## Home Assistant integration options

### Preferred practical path for this home: keep the existing gateway

Because all Simon devices are already bound to this gateway, the confirmed practical path is to keep the existing gateway and use the official Home Assistant `Tuya` integration.

Confirmed setup flow:

1. In Home Assistant, add `Settings → Devices & services → Add integration → Tuya`.
2. Use the user code shown during setup.
3. In the Simon App, enter that user code and complete the QR-code login / authorization flow.
4. After authorization, the Simon gateway devices are imported into Home Assistant.

If official Tuya later proves incomplete or too cloud-dependent, evaluate local Tuya options already installed in the NAS Home Assistant config:

- `tuya_local` / Tuya Local `2026.5.4`
- `localtuya` / Local Tuya `2025.11.0`
- `hacs` `2.0.5` for optional custom integration management

For local Tuya-style integrations, expect to need device IDs, `localKey`, gateway/sub-device DP mappings, and the stable gateway IP address.

Detailed HA test steps and outcome are tracked in `docs/simon-tuya-home-assistant-test.md`.

### Fallback / future path: direct Zigbee only if migration becomes possible

A direct Zigbee2MQTT/ZHA setup remains technically attractive for local-only control, but it would require unpairing/resetting Simon devices from the existing gateway and pairing them to a new Zigbee coordinator.

Given the current developer-preconfigured setup, treat direct Zigbee migration as a future option only, not the default plan.

## Operational cautions

- Do not factory reset the Simon gateway without an installer/developer recovery plan.
- Do not reset Simon wall switches/panels just to test Zigbee pairing unless the user explicitly approves the risk.
- Keep any account credentials, tokens, device IDs, or local keys out of committed documentation unless they are intentionally stored in an ignored secrets file.
- If the gateway IP changes, update this file and the device inventory.

## Discovery commands used

The following local checks identified the gateway:

```sh
ipconfig getifaddr en0
route -n get default
arp -an
python3 -c '... TCP scan of selected ports on 192.168.8.0/24 ...'
```

Observed result:

```text
192.168.8.168 [23, 6668]
MAC: 74:f8:db:d4:14:a5
```
