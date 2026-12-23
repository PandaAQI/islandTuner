# 更新记录

## 1.0.0 — 2026-12-23

- 初版：灵动岛缩放设置页（50%–200% 滑块、五档快捷值、恢复 100%）
- daemon IPC：`status` / `set` / `reset` / `open`
- 配套 `patches/island-fontscale.patch`：让 Home / Media / Notification 紧凑态读取 `islandHomeFontScale` 并实时响应 `barConfigs` 变化
