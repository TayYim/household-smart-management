# Simon / Tuya Home Assistant Test

Last updated: 2026-05-30

## Result: official Tuya integration succeeded

Successful path confirmed on 2026-05-30:

1. In Home Assistant, add the built-in `Tuya` integration.
2. During Tuya setup, use the user code shown by Home Assistant / Tuya.
3. In the Simon App, enter the user code and complete QR-code login / authorization.
4. After authorization, all Simon gateway devices were successfully integrated into Home Assistant.

Notes:

- This successful path uses the official Home Assistant `Tuya` integration, not `tuya_local` or `localtuya`.
- No Simon devices needed to be reset, unpaired, or migrated away from the existing Simon Smart Gateway Air.
- Do not record the one-time user code, QR contents, account credentials, device IDs, or keys in this repository.

## Goal

Test whether the existing Simon Smart Gateway Air (`192.168.8.168`) can be integrated into Home Assistant through Tuya-compatible paths without resetting the gateway or unpairing any installed Simon devices.

## NAS Home Assistant preparation status

Installed into the NAS Home Assistant config path `/volume1/docker/homeassistant/config/custom_components`:

| Integration | Version | Purpose |
| --- | --- | --- |
| `tuya_local` | `2026.5.4` | Preferred first local Tuya LAN test. Supports Tuya devices locally and has limited hub/gateway support. |
| `localtuya` | `2025.11.0` | Alternative local Tuya test path if `tuya_local` does not model the Simon gateway/sub-devices correctly. |
| `hacs` | `2.0.5` | Optional custom integration manager after GitHub device activation. |

Also available without custom files:

| Integration | Purpose |
| --- | --- |
| Built-in Home Assistant `Tuya` | Cloud/API test path if the Simon gateway/devices can be linked through Tuya Smart / Smart Life / Tuya IoT. |

A reusable installer is stored at:

```text
/volume1/docker/homeassistant/install-tuya-components.sh
```

and tracked in the repo as:

```text
deploy/homeassistant/install-tuya-components.sh
```

## Required restart

Home Assistant must be restarted once before the custom integrations appear in the UI.

From DSM Container Manager, restart the `homeassistant` container, or run over SSH:

```sh
ssh tay@192.168.8.218
cd /volume1/docker/homeassistant
sudo /usr/local/bin/docker restart homeassistant
```

The agent could not restart it automatically because `sudo` requires an interactive password on the NAS.

## Confirmed setup path

### Official `Tuya` integration

Open:

```text
http://192.168.8.218:8123
```

Then go to:

```text
Settings → Devices & services → Add integration → Tuya
```

Use the Home Assistant/Tuya user code flow, then authorize from the Simon App by entering the user code and scanning/logging in with the QR-code flow. This successfully imported all Simon gateway devices.

Pros:

- Confirmed working for this home.
- Does not require factory-resetting the Simon gateway or any installed Simon devices.
- Does not require extracting `local_key`, sub-device `node_id`, or manual DP mappings for initial integration.

Cons / follow-up to observe:

- This path is Tuya cloud/API-dependent.
- Local-only behavior is not yet confirmed.
- Some entities/features may still need naming, area assignment, or capability checks in Home Assistant.

## Optional local-only experiments

The following are no longer required for initial integration, but remain available if cloud dependency or missing capabilities become a problem.

### `Tuya Local` for LAN control

Use this if you can obtain the gateway's Tuya connection data:

- gateway IP/host: `192.168.8.168`
- gateway `device_id`
- gateway `local_key`
- protocol version: start with `auto`; if unstable, try `3.3`, `3.4`, or `3.5`
- for gateway sub-devices: the sub-device `node_id` or `uuid`

Important: For Zigbee devices behind a Tuya hub, local integrations often require using the **hub's** IP, `device_id`, and `local_key`, plus the sub-device `node_id`/`uuid`.

### 4. Try `Local Tuya` if `Tuya Local` cannot model the gateway

Use `localtuya` as the second local test path. It may behave differently for gateways and manually mapped data points.

Avoid configuring the same physical device in both local integrations at the same time; Tuya gateways often support only a very small number of concurrent LAN connections.

## Data needed from the Simon/Tuya side

Do not commit these values to git. Keep them in Home Assistant UI only or in an ignored local notes file if needed.

| Field | Notes |
| --- | --- |
| Tuya/Simon account path | Which app controls the gateway: Simon app, Tuya Smart, Smart Life, or developer app. |
| `device_id` | Gateway device ID from Tuya/Smart Life/Tuya IoT or extraction tooling. |
| `local_key` | Changes when the gateway is re-paired. Required for local Tuya LAN integrations. |
| sub-device `node_id` / `uuid` | Required to address individual Zigbee devices behind the gateway. |
| DP mappings | Needed when a device is not automatically recognized. |

## Cautions

- Do not factory reset the Simon gateway for this test.
- Do not reset installed Simon wall switches/panels unless the installer/developer confirms they can be restored.
- Keep the gateway on its reserved IP `192.168.8.168`.
- If local tests are unstable, disconnect/disable the other Tuya local integration and close mobile apps on the same LAN that may be holding Tuya local connections.
