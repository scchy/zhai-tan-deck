# 纸符志（暂名）

民国志怪民俗 × 卡牌构筑 Roguelike（Godot 4.x）。TapTap 篝火测试 + Steam EA 双端计划。

> 工程约束见 [AGENTS.md](AGENTS.md) —— 修改代码前必读。

## 快速开始

用 Godot 4.3 打开工程后按 F5。主场景是 `scenes/combat/combat_screen.tscn`：打出手牌消耗阳气，空格结束回合，赢或输掉对纸扎童子的一局。当前界面是占位，配色按年画白天场。

```bash
# 单元测试（需先安装 Godot 4.x 与 GUT 插件）
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit

# Headless 平衡模拟
godot --headless -s res://tools/sim_bot.gd -- --runs=100
```

## 计划文档

- 实施计划：`~/.openclaw/workspace/docs/plans/2026-12-01-taptap-roguelike-plan.md`
- 调研报告：`~/.openclaw/workspace/research/taptap_game_research_2026-12-01.md`
- 飞书文档：https://feishu.cn/docx/Ou8Kdbw44omYUOxnETtcybtZnlg
