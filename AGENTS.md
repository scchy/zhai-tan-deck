# AGENTS.md

本文件为 Coding Agent 在本项目（Godot 4.x 中式怪谈卡牌构筑 Roguelike）中的强制工程约束。修改或新增代码前必须遵守以下规则。

## 1. 技术栈与运行环境
- **引擎**：Godot 4.x（GDScript，强制开启静态类型）
- **测试框架**：GUT (`res://addons/gut/`)
- **自动化模拟**：支持 `godot --headless` 无头模式运行战斗模拟，**严禁核心战斗逻辑依赖任何 UI 节点或渲染树**。

## 2. 目录结构（严格职责分离）
```text
res://
├── data/               # 纯数据配置 (JSON)，严禁放脚本
│   ├── cards/          # 卡牌配置
│   ├── enemies/        # 精怪与 Boss 配置
│   └── events/         # 民俗事件配置
├── scripts/
│   ├── data/           # 数据模型 (Resource) 与 JSON 加载器
│   ├── combat/         # 纯逻辑状态机 (CombatState, EnemyAI, DeckManager) — 无 UI 依赖
│   ├── effects/        # Tag 驱动的效果解析器 (EffectResolver)
│   └── autoload/       # 仅限全局只读配置 (CardDB) 与轻量 EventBus
├── scenes/             # 纯表现层 (.tscn + 视图脚本)，只负责渲染与转发玩家输入
├── tools/              # EditorScript 数据校验器 & Headless 自动平衡 Bot
└── tests/              # GUT 单元测试 (与 scripts/ 目录结构镜像)
```

## 3. 核心架构约束

### 3.1 逻辑与表现解耦（Headless 铁律）
- `scripts/combat/` 和 `scripts/effects/` 下的类**只能继承 `RefCounted` 或 `Resource`**，禁止继承 `Node`、`Control` 或引用 `SceneTree`、`Tween`、`AudioStreamPlayer`。
- 表现层 (`scenes/`) 持有逻辑层实例，调用逻辑层方法改变状态，并通过监听逻辑层发出的 Signal 更新画面与播放动画。
- **信号原则**：向下调用方法（Call Down），向上发出信号（Signal Up）。

### 3.2 纯数据驱动的卡牌效果系统
- 卡牌定义全部存放在 `data/cards/*.json`，通过 `effects` 数组描述行为。
- **严禁在代码中按 `card_id` 写 `if/match` 特判逻辑**。新增卡牌只能通过组合已有 `effect_type`（如 `damage`, `block`, `draw`, `modify_sha`, `summon_paper`, `sacrifice_paper`, `invoke_deity`）实现。
- 示例 JSON 结构：
```json
{
  "id": "card_fire_talisman",
  "name": "朱砂火符",
  "faction": "wulei",
  "yang_cost": 1,
  "sha_delta": 1,
  "effects": [
    { "type": "damage", "value": 6, "target": "selected_enemy" },
    { "type": "apply_status", "status": "burn", "value": 2, "target": "selected_enemy" }
  ]
}
```

### 3.3 双轨资源不变量（阳气 / 煞气）
- **阳气 (`yang_qi`)**：每回合开始重置为 `max_yang_qi`（默认 3），出牌前必须校验 `yang_qi >= card.yang_cost`。
- **煞气 (`sha_qi`)**：范围 `[0, 10]`，跨回合保留。每次变动必须经由 `CombatState.modify_sha(delta: int)`，自动触发阈值事件（5/8/10 档位）。

## 4. GDScript 编码规范
- **强制静态类型**：所有变量、函数参数、返回值必须显式标注类型（如 `var hp: int = 10`、`func draw(count: int) -> Array[CardData]:`），禁止使用无类型推断 `:=` 处理未知 Dictionary 返回值。
- **显式类名**：所有核心逻辑类必须声明 `class_name`。
- **禁止静默失败**：JSON 字段缺失或非法效果类型必须使用 `push_error()` 并提前返回，不得静默忽略。

## 5. 测试与验证门槛（Mandatory）
- 修改 `scripts/combat/`、`scripts/effects/` 或 `scripts/data/` 后，**必须**编写或更新对应的 GUT 单元测试。
- 提交前必须确保命令行单测全部通过：
```bash
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```
- 修改数值或核心机制后，需运行 Headless 模拟校验无崩溃：
```bash
godot --headless -s res://tools/sim_bot.gd -- --runs=100
```

## 6. Git 提交规范
- 采用 Conventional Commits：`feat:`、`fix:`、`refactor:`、`test:`、`chore:`、`data:`（仅改 JSON 数值/文本时使用 `data:`）。
- 每次提交只做一件事，保持小步快跑。

## 7. 表现层字体
字体只属于 HTML 表现层（`ui/combat/combat.css`）。`scripts/combat/` 与 `scripts/effects/` 不加载、不测量字体。换字不得改布局、快捷键或战斗规则。

字文件在 `assets/fonts/`，许可说明在 `assets/fonts/NOTICE.txt`，SIL OFL 1.1 全文在 `assets/fonts/OFL.txt`。四份都是子集，家族名改为 ZhaiTan，不得改回上游保留名（霞鹜 / LXGW / Source）。

| 场合 | `font-family` | 文件 |
| --- | --- | --- |
| 标题、结算句、大按钮（纸符志、择一纸符、香烛铺、井台、结束回合） | `ZhaiTan Title` | `ZhaiTanTitle-Medium.ttf`（霞鹜文楷 Medium） |
| 牌名、人名、路牌名 | `ZhaiTan Name` | `ZhaiTanName-Regular.ttf`（霞鹜文楷 Regular） |
| 正文、规则、战斗记录、小标签 | `ZhaiTan Text` | `ZhaiTanText-Regular.ttf`（思源黑体 / Noto Sans SC 400） |
| 气血、阳气、煞气、香火、费用、意图数字 | `ZhaiTan Num` | `ZhaiTanNum-Medium.ttf`（思源黑体 500，等宽数字） |

约定：
- 标题和牌名用楷书，取木版年画的书写感。正文和数字用黑体，保证规则与数值可读。
- 数字用 `font-variant-numeric: tabular-nums lining-nums`。不要把气血、阳气、香火、伤害数字改成楷书。
- 新增界面文案时，把用到的字补进上述子集，避免缺字落到系统字体。
- 不要用系统默认界面字体当正式方案，不要用圆体、漫画体、幼圆。不要用篆书、乱码假汉字或假印章当装饰。
- 只接受 OFL 或同等可再分发的许可，并写进 `NOTICE.txt`。
