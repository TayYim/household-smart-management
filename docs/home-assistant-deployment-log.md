# Home Assistant Deployment Operation Log

This log records the preparation and deployment steps for Home Assistant on the Synology DS920+ NAS.

## 2026-05-30 — Simon gateway integrated through official Tuya

Successful Home Assistant integration path:

- Added the built-in Home Assistant `Tuya` integration.
- Used the Home Assistant/Tuya user code flow.
- In the Simon App, entered the user code and completed QR-code login / authorization.
- Result: all devices behind the Simon Smart Gateway Air were successfully integrated into Home Assistant.

Important notes:

- This confirmed path uses the official `Tuya` integration, not `tuya_local` or `localtuya`.
- No Simon gateway factory reset, Simon device reset, Zigbee migration, `local_key` extraction, or manual DP mapping was needed.
- Do not store the one-time user code, QR contents, account credentials, device IDs, or local keys in the repo.
- `tuya_local`, `localtuya`, and `hacs` remain installed as optional future experiments if local-only control or missing capabilities need investigation.

## 2026-05-30 — Planning and read-only checks

### Reviewed NAS hardware reference

Source: `docs/nas-hardware.md`

Relevant findings:

- NAS model: Synology DS920+
- Host/IP: `192.168.8.218`
- Hostname: `LandNAS`
- DSM: `7.3.2-86009 Update 3`
- Architecture: `x86_64`
- CPU: Intel Celeron J4125, 4 cores
- RAM: approximately 19 GiB total
- Main volume: `/volume1`, Btrfs, RAID5
- Container Manager-related storage exists under `/volume1/@docker` and `/volume1/@appdata/ContainerManager/...`
- No USB serial coordinator was visible under `/dev/ttyUSB*` or `/dev/ttyACM*` during the earlier hardware check.

### Queried NotebookLM for Synology Docker best practices

Notebook: `Household Smart Management`

Question summary:

- Best practices for deploying Home Assistant on Synology DSM using Docker / Container Manager.

Relevant guidance returned:

- Use the official stable Home Assistant image.
- Use `network_mode: host` for mDNS, UPnP, and local discovery.
- Persist `/config` to a NAS folder such as `/volume1/docker/homeassistant/config`.
- Set `TZ`.
- Enable restart policy.
- Avoid Synology High Privilege / broad privileged mode when possible.
- Map exact USB devices only when needed.
- DSM 7.x may require manual USB serial driver handling for Zigbee/Z-Wave coordinators.
- Consider MariaDB later for recorder/history storage.
- Plan backups for Home Assistant plus companion containers.

### Checked Docker and Container Manager availability over SSH

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'hostname; id; docker --version; docker compose version; synopkg status ContainerManager'
```

Result:

```text
LandNAS
uid=1026(tay) gid=100(users) groups=100(users),101(administrators)
sh: docker: command not found
sh: docker: command not found
sh: synopkg: command not found
```

Interpretation:

- SSH works.
- User `tay` is in the Synology `administrators` group.
- Default non-interactive PATH does not expose Docker or synopkg.

### Checked explicit Synology package paths

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'ls -l /usr/local/bin/docker /usr/bin/docker /var/packages/ContainerManager/target/usr/bin/docker /var/packages/ContainerManager/target/usr/lib/docker/cli-plugins/docker-compose /usr/syno/bin/synopkg; /usr/syno/bin/synopkg status ContainerManager'
```

Result summary:

```text
/usr/local/bin/docker -> /var/packages/ContainerManager/target/usr/bin/docker
/usr/syno/bin/synopkg exists
/var/packages/ContainerManager/target/usr/bin/docker exists
/usr/bin/docker does not exist
/var/packages/ContainerManager/target/usr/lib/docker/cli-plugins/docker-compose does not exist
ContainerManager status: stop
```

Interpretation:

- Docker CLI is installed at `/usr/local/bin/docker`.
- Container Manager package exists but reported stopped during this check.

### Checked sudo and Docker CLI

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'sudo -n true; /usr/local/bin/docker --version'
```

Result:

```text
sudo: a password is required
Docker version 24.0.2, build 610b8d0
```

Interpretation:

- Docker CLI works.
- Passwordless sudo is not available, so the assistant cannot run privileged start/deploy commands directly.

### Checked Docker Compose plugin and daemon access

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 '/usr/local/bin/docker info'
```

Result summary:

```text
Client:
 Version:    24.0.2
 Plugins:
  compose: Docker Compose (Docker Inc.)
    Version:  v2.20.1-6047-g6817716
    Path:     /usr/local/lib/docker/cli-plugins/docker-compose
Server:
ERROR: permission denied while trying to connect to the Docker daemon socket at unix:///var/run/docker.sock
```

Interpretation:

- Docker Compose v2 is available.
- Current SSH session cannot access Docker daemon without elevated permission.

### Checked Docker socket permissions

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'ls -l /var/run/docker.sock /usr/local/lib/docker/cli-plugins/docker-compose'
```

Result:

```text
/usr/local/lib/docker/cli-plugins/docker-compose -> /usr/local/bin/docker-compose
/var/run/docker.sock root:root 660
```

Interpretation:

- Docker socket access requires root-equivalent privileges.

### Checked NAS timezone

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'date; readlink /etc/localtime; cat /etc/TZ 2>/dev/null; ls -l /etc/localtime'
```

Result:

```text
Sat May 30 14:18:51 CST 2026
/usr/share/zoneinfo/Asia/Shanghai
CST-8
/etc/localtime -> /usr/share/zoneinfo/Asia/Shanghai
```

Decision:

- Use `TZ: Asia/Shanghai` in Compose.

### Checked NAS deployment directory permissions

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'ls -ld /volume1 /volume1/docker /volume1/docker/homeassistant 2>/dev/null; test -w /volume1/docker && echo DOCKER_DIR_WRITABLE=yes || echo DOCKER_DIR_WRITABLE=no'
```

Result:

```text
/volume1 root root
/volume1/docker root root with ACL/world-writable bits shown
DOCKER_DIR_WRITABLE=yes
```

Interpretation:

- Assistant should be able to create `/volume1/docker/homeassistant` and write project files there without sudo.

### Checked port 8123 availability

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'if command -v ss >/dev/null 2>&1; then ss -ltn 2>/dev/null | grep :8123 || echo PORT_8123_FREE_OR_NOT_LISTENING; else netstat -ltn 2>/dev/null | grep :8123 || echo PORT_8123_FREE_OR_NOT_LISTENING; fi'
```

Result:

```text
PORT_8123_FREE_OR_NOT_LISTENING
```

Interpretation:

- Port `8123` appears available for Home Assistant.

## 2026-05-30 — Prepared deployment files

Planned files:

```text
deploy/homeassistant/compose.yaml
deploy/homeassistant/README.md
docs/home-assistant-docker-deployment.md
docs/home-assistant-deployment-log.md
```

The Compose file uses:

- `ghcr.io/home-assistant/home-assistant:stable`
- `network_mode: host`
- `TZ: Asia/Shanghai`
- `/volume1/docker/homeassistant/config:/config`
- `/etc/localtime:/etc/localtime:ro`
- `restart: unless-stopped`
- bounded Docker JSON log size
- no `privileged: true`
- no USB device mapping yet

## 2026-05-30 — Created NAS deployment directory

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'mkdir -p /volume1/docker/homeassistant/config; ls -ld /volume1/docker/homeassistant /volume1/docker/homeassistant/config'
```

Result:

```text
/volume1/docker/homeassistant created/confirmed
/volume1/docker/homeassistant/config created/confirmed
Owner shown as tay/users for the new directories
```

Interpretation:

- The NAS-side Home Assistant project directory exists.
- The persistent Home Assistant config directory exists.

## 2026-05-30 — Copied Compose project files to NAS

Initial command:

```sh
scp -q deploy/homeassistant/compose.yaml deploy/homeassistant/README.md tay@192.168.8.218:/volume1/docker/homeassistant/
```

Result:

```text
scp: Connection closed
```

Interpretation:

- The default local `scp` mode failed against the NAS connection, likely due to Synology/SFTP behavior.

Retry command:

```sh
scp -O -q deploy/homeassistant/compose.yaml deploy/homeassistant/README.md tay@192.168.8.218:/volume1/docker/homeassistant/
```

Result:

```text
Command executed successfully.
```

Interpretation:

- Legacy SCP mode worked and copied the deployment files to the NAS.

## 2026-05-30 — Verified NAS deployment files

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 'ls -la /volume1/docker/homeassistant; echo ---compose---; sed -n 1,80p /volume1/docker/homeassistant/compose.yaml; echo ---readme-head---; sed -n 1,40p /volume1/docker/homeassistant/README.md'
```

Result summary:

```text
/volume1/docker/homeassistant/README.md exists
/volume1/docker/homeassistant/compose.yaml exists
/volume1/docker/homeassistant/config exists
compose.yaml contains image ghcr.io/home-assistant/home-assistant:stable
compose.yaml contains network_mode: host
compose.yaml contains TZ: Asia/Shanghai
compose.yaml contains restart: unless-stopped
```

Interpretation:

- The NAS-side Compose project is prepared.
- The assistant stopped before running Docker because Docker daemon access requires sudo/password on the NAS.

## 2026-05-30 — Validated Compose syntax on NAS

Command:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=8 tay@192.168.8.218 '/usr/local/bin/docker compose -f /volume1/docker/homeassistant/compose.yaml config'
```

Result summary:

```text
Compose rendered successfully.
Service name: homeassistant
Image: ghcr.io/home-assistant/home-assistant:stable
Network mode: host
Restart policy: unless-stopped
Config bind mount: /volume1/docker/homeassistant/config -> /config
Timezone: Asia/Shanghai
```

Interpretation:

- Docker Compose accepted the NAS-side `compose.yaml` syntax.
- This validation did not start the container and did not require Docker daemon access.

## 2026-05-30 — User started Home Assistant container

User ran on the NAS:

```sh
cd /volume1/docker/homeassistant
sudo /usr/local/bin/docker compose ps
sudo /usr/local/bin/docker logs --tail=100 homeassistant
```

User-provided `docker compose ps` output:

```text
NAME                IMAGE                                          COMMAND             SERVICE             CREATED              STATUS              PORTS
homeassistant       ghcr.io/home-assistant/home-assistant:stable   "/init"             homeassistant       About a minute ago   Up About a minute
```

User-provided log output:

```text
s6-rc: info: service s6rc-oneshot-runner: starting
s6-rc: info: service s6rc-oneshot-runner successfully started
s6-rc: info: service fix-attrs: starting
s6-rc: info: service fix-attrs successfully started
s6-rc: info: service legacy-cont-init: starting
s6-rc: info: service legacy-cont-init successfully started
s6-rc: info: service legacy-services: starting
services-up: info: copying legacy longrun home-assistant (no readiness notification)
s6-rc: info: service legacy-services successfully started
2026-05-30 15:01:23.231 WARNING (ImportExecutor_0) [py.warnings] /usr/local/lib/python3.14/site-packages/rich/segment.py:547: SyntaxWarning: 'return' in a 'finally' block
  return
```

Interpretation:

- The `homeassistant` container was created from `ghcr.io/home-assistant/home-assistant:stable`.
- The container status is `Up`.
- The startup log shows the s6 services started successfully.
- The Python `SyntaxWarning` from the `rich` package is a warning, not a deployment-blocking error.

## 2026-05-30 — HTTP reachability check

Command from local project environment:

```sh
curl -I --max-time 10 http://192.168.8.218:8123
```

Result:

```text
HTTP/1.1 405 Method Not Allowed
Content-Type: text/plain; charset=utf-8
Allow: GET
Referrer-Policy: no-referrer
X-Content-Type-Options: nosniff
Server:
X-Frame-Options: SAMEORIGIN
Content-Length: 23
Date: Sat, 30 May 2026 07:02:41 GMT
```

Interpretation:

- The Home Assistant HTTP service is reachable at `http://192.168.8.218:8123`.
- `405 Method Not Allowed` is acceptable for this check because `curl -I` sends a `HEAD` request and the response says `Allow: GET`.
- Next user-facing step is to open `http://192.168.8.218:8123` in a browser and complete Home Assistant onboarding.
