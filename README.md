# 终末地大字（EndfieldTitles）

暗潮的过场动画里，压一行终末地风格的白色大字。

- **任务开场**：报当前任务名（`HL-17-36 冶炼厂大楼` 这种），下面一行英文任务名小字
- **首领登场**：报首领自己的名字，和它血条上那个名字一样

纯白粗黑体（游戏自带的 Noto Sans SC Black）、居中、淡入淡出。纯本地显示，不改游戏逻辑。

## 安装

需要 [Darktide Mod Loader](https://www.nexusmods.com/warhammer40kdarktide/mods/19) 和 [DMF](https://www.nexusmods.com/warhammer40kdarktide/mods/8)。

1. 从 [Releases](https://github.com/CiJhuiDi/darktide-endfield-titles/releases) 下载 `EndfieldTitles_0.1.0.zip`，解压到游戏 `mods/` 目录（解压后应为 `mods/EndfieldTitles/`）
2. 在 `mods/mod_load_order.txt` 末尾加一行 `EndfieldTitles`
3. 完全重启游戏

## 设置

**Mod Options → 终末地大字**：总开关、任务开场 / 首领登场开关、副标题、字号、高度、出场延迟、停留时间、淡出时长。

想给别的过场配字，改 `scripts/mods/EndfieldTitles/EndfieldTitles_cards.lua`（每场过场重新读取，保存后下一场生效）。字段说明写在该文件开头；默认只开了任务开场和两种首领登场。

## 说明

- 只覆盖引擎内的实时过场（`CutsceneView`）；预渲染的视频过场盖不到。
- 只测过中文客户端。任务开场已实测；首领登场还没有单独在游戏里确认过。
- [MIT](LICENSE) © 2026 CiJhuiDi
