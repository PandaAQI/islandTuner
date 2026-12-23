# islandTuner（灵动岛缩放）

给 dux-shell（DMS）灵动岛调字号和图标大小的插件：一个设置页 + 一个后台 daemon。

滑块 50%–200% 连续可调，另有 `80 / 100 / 120 / 140 / 160%` 快捷档位和「恢复 100%」。改动通过 `SettingsData.setIslandSettings()` 即时写进当前灵动岛栏配置的 `islandHomeFontScale`，不用重启 DMS。

## 依赖：自定义 shell 补丁

官方 DMS 的插件接口目前只有 `widget` / `desktop` / `daemon` / `launcher` / `dash` / `dashCard` / `composite` 这些面，没有「灵动岛」这一层，也没有可写的岛缩放倍率。所以真正让字和图标变大的是 shell 侧的补丁，本插件负责读写配置、给界面和 IPC。

补丁在 [`patches/island-fontscale.patch`](./patches/island-fontscale.patch)，基于 **dux-shell / DMS 2.2.1-2** 的 `Modules/DIsland/Activities/`：

- `HomeCompact.qml`：`textSize` 乘 `homeFontScale`
- `MediaCompact.qml`：`contentScale` 读 `homeFontScale`
- `NotificationCompact.qml`：图标和字号按 `homeFontScale` 放大（图标上限 32）
- 三处都通过 `barConfigs[].islandHomeFontScale` 读取，范围 0.5–2.0，默认 1.0，并监听 `SettingsData.barConfigs` 即时重算

```bash
patch -p1 -d /path/to/your/dms-shell < patches/island-fontscale.patch
```

DMS 升级后这三个文件可能变化，补丁对不上就按同样改法手动合入，别硬打。

## 安装

```bash
git clone https://github.com/PandaAQI/islandTuner.git \
  ~/.config/dms/plugins/islandTuner

# 让 DMS 发现新插件
systemctl --user restart dms.service
# 或者：dms kill && dms run -d

# 启用并打开设置页
dms ipc call plugins enable islandTuner
dms ipc call islandTuner open
```

也可以从「设置 → 插件 → 灵动岛缩放」打开页面，打开右上开关即可。`dms ipc call plugins status islandTuner` 会返回 `loaded`。

## 设置页

- 实时百分比和大号滑块（50–200%，步进 1%，滚轮 5%）
- 快捷档位：`80%` / `100%` / `120%` / `140%` / `160%`，当前值对应的档位高亮
- 「恢复 100%」
- 打开页面时若外部用 IPC 改了倍率，百分比、滑块和档位高亮会跟着更新

配置不单独放 `plugin_settings.json`（那里只存 `enabled`），倍率保存在 `~/.config/dms/settings.json` 里 `barConfigs[]` 的灵动岛栏上（本机是 `id: "default"`）：

```json
{
  "id": "default",
  "island": true,
  "islandHomeFontScale": 1.2
}
```

## IPC

```bash
dms ipc call islandTuner status      # default:120%
dms ipc call islandTuner set 130     # 设为 130%，自动夹在 50–200
dms ipc call islandTuner reset       # 恢复 100%
dms ipc call islandTuner open        # 打开「插件 → 灵动岛缩放」设置页
```

返回值：

| 调用 | 返回 |
| --- | --- |
| `status` | `<栏 id>:<百分比>%`，找不到栏时 `ISLAND_TUNER_NO_ISLAND_BAR` |
| `set <percent>` | `ISLAND_TUNER_SET:<实际值>%` |
| `reset` | `ISLAND_TUNER_RESET:100%` |
| `open` | `ISLAND_TUNER_SETTINGS_OPEN` |

## 说明

- 目标栏的查找顺序：`SettingsData.isIslandBarConfig(cfg)` 命中的栏 → 左/中/右段含 `island` 的栏 → 第一栏。
- 读写用 DMS 的 `SettingsData.islandSettings()` / `setIslandSettings()`，和系统设置共用同一条保存路径，不会绕过 DMS 自己改 JSON。
- daemon 只做配置读写和 IPC，不常驻定时器，也不轮询。
- 只对紧凑态灵动岛（Home / Media / Notification）生效；展开态和其它组件没动。
- 本机实测：已经带补丁的自定义 shell 下，IPC 从 120% 改到 150% 后顶栏灵动岛立即变大，`settings.json` 同步写入；恢复 120% 后一致，日志无 QML 报错。

## 致谢

- 补丁基于 dux-shell / DankMaterialShell 2.2.1-2 的灵动岛组件，MIT（Copyright (c) 2025 Avenge Media LLC）。
- 本仓库按 MIT 分发，见 [LICENSE](./LICENSE)。
