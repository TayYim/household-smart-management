# 家庭智控仪表盘（Cool Dashboard）快速上手

这个目录里新增了一个可直接导入 Home Assistant 的“高颜值本地仪表盘”：

- `hsm-command-center-lovelace.yaml`：Lovelace 仪表盘完整配置（原始 YAML）
- `hsm-neon-pulse-theme.yaml`：配套主题（可选）

## 一、先做实体命名与归类（关键）

你现在几乎所有设备都已入网，建议先把设备实体统一到“区域+设备名”命名，减少后续维护成本，例如：

- `light.living_room_ceiling`
- `binary_sensor.front_door`
- `sensor.bedroom2_humidity`
- `switch.storage_dehumidifier`

当前页面已按你计划的房间顺序（客厅/餐厅/厨房/主卧/次卧/浴室/阳台/入户/走廊/书房/储藏间）预留了卡片区域。

## 二、在 NAS 上放置主题（可选）

1. SSH 到 NAS：
   `ssh tay@192.168.8.218`
2. 复制主题文件到 Home Assistant 配置目录（示例）：
   `cp hsm-neon-pulse-theme.yaml /volume1/docker/homeassistant/config/themes/hsm-neon-pulse.yaml`
3. 在 `/volume1/docker/homeassistant/config/configuration.yaml` 添加或合并：
   ```yaml
   frontend:
     themes: !include_dir_merge_named themes
   ```
4. 重启 Home Assistant。

> 如果你不想用主题，也可以跳过此步，直接导入仪表盘；所有卡片仍可正常显示，只是不那么“炫”。

## 三、导入仪表盘

1. 复制 `hsm-command-center-lovelace.yaml` 全文。
2. 在 HA 中进入：
   `设置 → 仪表盘 → 编辑仪表盘 → 新建 仪表盘 → 原始配置编辑`
3. 粘贴内容并保存。
4. 进入新仪表盘后逐项替换 `entity:`，换成你实际的实体 ID。

## 四、你需要替换的实体清单（按功能）

当前配置中包含了通用占位实体，建议你逐行替换为真实实体：

- Simon 网关与系统健康区：
  - `binary_sensor.simon_gateway_online`
  - `sensor.network_internet_ping`
  - `sensor.homeassistant_uptime`
  - `sensor.home_assistant_db_size`
  - `sensor.homeassistant_update_available`
- 逐房区域卡片：
  - 每个 `entities` 块里按房间对应的温湿度、门窗、开关、灯、传感器实体。
- 重点控制区：
  - `input_boolean.away_mode`
  - `input_boolean.scenes_relax`
  - `script.all_lights_off`
  - `script.all_lights_on`
  - `script.scene_movie_mode`
  - `script.scene_sleep_mode`
  - `script.scene_guest_mode`
  - `input_select.house_mode`

## 六、我已完成的本地部署（当前版本）

- 仪表盘文件已生成到仓库：
  - `/Users/tay/Workspace/household-smart-management/deploy/homeassistant/dashboard/hsm-command-center-lovelace.yaml`
- 已同步到 Home Assistant 配置目录：
  - `/volume1/docker/homeassistant/config/ui-lovelace.yaml`
- 主题文件已同步到 Home Assistant 主题目录并保持 key `HSM Neon Pulse`：
  - `/volume1/docker/homeassistant/config/themes/hsm-neon-pulse.yaml`
- 在 HA 中打开 `设置 → 仪表盘` 后，如果使用的是 Storage 模式，点击你需要的仪表盘/右上角编辑，选“原始配置”粘贴上述 yaml。
- 当前使用的是直接替换实体 ID 的真实设备清单（包含空调、电视、空气净化器、摄像头网关、各房间传感器与灯控实体）；后续新增/替换实体只需局部更新该文件。

## 五、推荐的“高级酷炫”补强（可选）

1. 安装 HACS 并接入 `button-card`/`mushroom`，可把卡片改成更强视觉版本。
2. 给每个房间加 `area:` 元数据，后续再逐步替换为自动化动态卡片（减少手工更新）。
3. 添加模板传感器：在线设备数、告警次数、离家状态（用于全屋总览区的卡片数值展示）。
4. 结合 `automation` 做场景联动（到家/离家/睡眠模式）并放在“重点控制”行。
