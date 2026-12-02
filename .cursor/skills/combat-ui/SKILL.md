---
name: combat-ui
description: Layout and art rules for the 纸符志 playable combat screen. Use when changing the fight HUD, stage, fighters, hand, cards, 阳气, 煞气, or nianhua presentation in scenes/.
---

# 纸符志战斗界面

改战斗画面时先读 [docs/combat-ui.md](../../../docs/combat-ui.md)。规则以那份为准。下面是必须守住的约束。

## 别动规则层

不要改 `scripts/combat`、`scripts/effects` 或卡牌 JSON 的行为。出牌、阳气、煞气仍走现有 `CombatState`。

表现在 `ui/combat/`。Godot 用 JSON 快照驱动它，HTML 只回传 play / end / restart / choose / travel / buy / remove / leave / pick。不要在 JavaScript 里重写规则。`preview.json` 和 `?frame=map` / `?frame=shop` / `?frame=event` 的静帧不是第二套战斗。

禁止几何占位人：圆头、矩形袍、梯子状煞气、菱形意图都不要再做。用立绘、院子背景、纸符牌框和做好的图标。

## 布局

三区，参考杀戮尖塔的信息位置，不复制其素材：

- 顶栏很窄：只要「纸符志」和回合数。不要写「占位界面」。
- 战场要大。旅人在左，敌人在右。
- 气血、护体、状态贴在角色脚下。意图是敌人头顶的图标加数字，永远看得见。
- 阳气在手牌左下，珠子表示当前/上限。结束回合在右下。
- 煞气计量器在旅人身上或身旁，范围 `[0, 10]`，5、8、10 有刻度，跨回合保留。
- 手牌在底部扇开。悬停或焦点时抬起放大，牌面文字要可读，同时意图和气血仍留在画面上。能打的牌亮，阳气不够的牌暗。
- 牌库张数和弃牌张数始终可见。
- 战斗记录只留两三行，不要横贯中场的宽日志。

快捷键：地图 `1`–`9` 选路；战斗 `1`–`9` 出牌，`Space` / `Enter` 结束回合，奖励 `1`–`3` 择符；铺里 `1`–`3` 买符，`X` 后 `1`–`9` 抽牌，`Space` / `Enter` 离开；遇见 `1`–`3` 选一项；`R` 从头再来。

按 1920×1080、16:9 来排。牌和结束回合用大点击目标。

## 画风

上美影装饰年画加杨柳青设色：平涂、干净轮廓、白天、朱红、石青、藤黄、石绿、暖纸、漆木细边。不是粗黑线的米色圆角表单。

禁止：阴郁恐怖、月份牌美女主角、符咒店或纸人夜景、Q 版纸孩、写实油画、以工笔或丰子恺为主、乱码假汉字、抄别的游戏的角色或素材。

图案里不画汉字。界面字体只在 `ui/combat/combat.css`，约定见 [AGENTS.md](../../../AGENTS.md) 第 7 节：标题用霞鹜文楷 Medium（`ZhaiTan Title`），牌名与人名用霞鹜文楷 Regular（`ZhaiTan Name`），正文用思源黑体 Regular（`ZhaiTan Text`），气血、阳气、香火和伤害数字用思源黑体 Medium（`ZhaiTan Num`）。文件与 OFL 署名叫 `assets/fonts/NOTICE.txt`。缺字时只扩展对应子集。不要改成圆体、漫画体、系统默认字体，也不要用篆书或假印章。煞气二字不得写成别字。
