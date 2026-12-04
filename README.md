# 纸符志（暂名）

民国志怪民俗 × 卡牌构筑 Roguelike（Godot 4.x）。TapTap 篝火测试 + Steam EA 双端计划。

> 工程约束见 [AGENTS.md](AGENTS.md) —— 修改代码前必读。现在能玩什么、还缺什么见 [ROADMAP.md](ROADMAP.md)。

## 快速开始

用浏览器打开 `ui/combat/index.html` 可看战斗画面的预览静帧（不跑规则）。

Godot 4.3 按 F5 从巷口开始。可以走纸巷，也可以拐去河埠。河街打完摆渡人后，可以绕去说书，或直接去茶棚再出巷。路上有开战、香烛铺和遇见。遇见用 `1`–`3` 选一条，然后回到地图。打赢后择一纸符。香火用来请符或抽走一张牌。装了 WebKitGTK 4.1 时，HTML 嵌在窗口里（插件 [Godot WRY](addons/godot_wry/NOTICE.txt)，MIT）。否则会在浏览器打开本机页面，规则仍由 Godot 计算。地图上 `1`–`9` 选路；战斗里 `1`–`9` 出牌，空格结束回合；奖励和遇见 `1`–`3`；铺里 `1`–`3` 买符，`X` 再 `1`–`9` 抽牌，空格离开；`R` 从头再来。界面约束见 [docs/combat-ui.md](docs/combat-ui.md)。

```bash
# 单元测试（需先安装 Godot 4.x 与 GUT 插件）
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

## 计划文档

- 仓库内进度：[ROADMAP.md](ROADMAP.md)
- 实施计划：`~/.openclaw/workspace/docs/plans/2026-12-01-taptap-roguelike-plan.md`
- 调研报告：`~/.openclaw/workspace/research/taptap_game_research_2026-12-01.md`
- 飞书文档：https://feishu.cn/docx/Ou8Kdbw44omYUOxnETtcybtZnlg
