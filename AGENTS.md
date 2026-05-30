# AGENTS.md

## Project Context

This project is for building a local-only household smart management system that runs inside the home network.

Primary first-stage goal: create and run a Home Assistant service on the Synology NAS, then use it to connect and manage the smart device accessories in the home.

## Synology NAS Access

NAS model/context:

- Synology NAS: DS920+
- Host/IP: `192.168.8.218`
- SSH user: `tay`
- Hostname observed over SSH: `LandNAS`
- Architecture observed: `x86_64`, Synology `geminilake_920+`
- Hardware reference: `docs/nas-hardware.md`

Use SSH with:

```sh
ssh tay@192.168.8.218
```

For non-interactive checks, prefer bounded commands such as:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 uname -a
```

Confirmed working result included:

```text
Linux LandNAS ... x86_64 GNU/Linux synology_geminilake_920+
```

## NotebookLM Reference

Use the local NotebookLM CLI as the project reference source.

CLI paths found:

```text
/Users/tay/.local/bin/nlm
/Users/tay/.local/bin/notebooklm-mcp
```

The full CLI path that worked from this environment:

```sh
/Users/tay/.local/share/uv/tools/notebooklm-mcp-cli/bin/nlm
```

Reference notebook:

- Notebook name: `Household Smart Management`
- Notebook ID: `443f6eed-cfff-4f8f-8086-6978e2bbad2a`
- Source count observed: `61`

List notebooks:

```sh
/Users/tay/.local/share/uv/tools/notebooklm-mcp-cli/bin/nlm notebook list
```

Check NotebookLM CLI/auth status:

```sh
/Users/tay/.local/share/uv/tools/notebooklm-mcp-cli/bin/nlm doctor
```

Query the reference notebook:

```sh
/Users/tay/.local/share/uv/tools/notebooklm-mcp-cli/bin/nlm query notebook 443f6eed-cfff-4f8f-8086-6978e2bbad2a "Your question here"
```

Example query:

```sh
/Users/tay/.local/share/uv/tools/notebooklm-mcp-cli/bin/nlm query notebook 443f6eed-cfff-4f8f-8086-6978e2bbad2a "Summarize the recommended Home Assistant deployment plan for Synology NAS."
```

## Initial Technical Direction from NotebookLM

Important guidance already confirmed from the notebook:

- Deploy Home Assistant on Synology NAS using Docker / Synology Container Manager.
- Use `network_mode: host` for Home Assistant so discovery protocols like mDNS and UPnP work on the local network.
- Avoid running containers in broad high-privilege mode when possible; prefer explicit device mappings for USB coordinators.
- DSM 7.2 may require manual USB serial driver handling for Zigbee/Z-Wave coordinators.
- Zigbee devices should preferably be integrated locally through Zigbee2MQTT or ZHA.
- Xiaomi devices may require Xiaomi Miot Auto / HACS for stronger local/LAN operation.
- Consider MariaDB for Home Assistant recorder storage instead of default SQLite to improve performance and reduce NAS disk wear.
- Plan backups using Synology storage and Hyper Backup / off-site backup later.

## Operating Constraints

- This project is intended to work only inside the home network.
- Do not assume public internet exposure is desired.
- Do not hardcode secrets, tokens, passwords, or private keys into repository files.
- When changing NAS services, prefer reversible, documented steps.
