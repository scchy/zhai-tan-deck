<p align="center">
  <img src="docs/images/badge-godot.png" alt="Godot 4.3" height="20">
</p>

# 纸符志

**黄纸符牌，走这条巷。**

民国志怪民俗 × 卡牌构筑 Roguelike。工作标题，正在公开开发。从巷口进纸巷，或拐去河街。阳气每回合回到满，煞气跨回合留着。TapTap 篝火测试和 Steam 抢先体验仍是计划：没有上架页，仓库里也没有商店包。

<p align="center">
  <img src="docs/images/paper-lane-loop.gif" width="880" alt="纸巷一轮：地图、纸马桥、香烛铺、井台">
</p>

<p align="center">
  <sub>八秒，无声。纸巷这一轮：地图、纸马桥、香烛铺、井台。录屏里的地图还只有纸巷，没有河街，也没有说书、戏台、晒网、柳荫、门槛、灯下、炉边、出巷这场收束。下面第一张是当前巷口。</sub>
</p>

## 画面

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/images/map.jpg" alt="巷口地图：纸巷与河街" width="100%">
      <p><b>巷口</b><br>上边纸巷，河埠进河街。过了门槛，可以绕去灯下或炉边，也可以直接出巷。<br><sub>Alley mouth. Paper lane on top, river street through the wharf. After the sill you can detour to the lantern or the hearth, or leave at once.</sub></p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/images/combat-horse.jpg" alt="纸马桥，旅人对纸马" width="100%">
      <p><b>纸马桥</b><br>旅人对纸马。<br><sub>Paper-horse bridge.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/images/shop.jpg" alt="香烛铺，三张符和抽牌" width="100%">
      <p><b>香烛铺</b><br>三张符里请一张，或花香火抽走一张。<br><sub>Incense shop. Buy one talisman, or pay to pull a card out.</sub></p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/images/event-well.jpg" alt="井台，三选一" width="100%">
      <p><b>井台</b><br>遇见是两三条路里选一条。<br><sub>The well. An event is two or three choices.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/images/combat-river.jpg" alt="河埠，旅人对河灯" width="100%">
      <p><b>河埠</b><br>河街的第一场，对河灯。<br><sub>The wharf. First fight on the river street, against the river lamp.</sub></p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/images/combat-ferry.jpg" alt="渡口，旅人对摆渡人" width="100%">
      <p><b>渡口</b><br>过河要打摆渡人。<br><sub>The crossing. The ferryman is the fight.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/images/event-stage.jpg" alt="戏台，三选一" width="100%">
      <p><b>戏台</b><br>井台之后可以绕去，也可以直接去纸马桥。<br><sub>Opera stage, after the well. You can skip it and go straight to the bridge.</sub></p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/images/event-nets.jpg" alt="晒网，三选一" width="100%">
      <p><b>晒网</b><br>芦席之后可以绕去，也可以直接去渡口。<br><sub>Drying nets, after the reed mats. You can skip them and go straight to the ferry.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/images/event-drums.jpg" alt="锣鼓，三选一" width="100%">
      <p><b>锣鼓</b><br>纸马桥之后可以绕去，也可以直接去纸铺。<br><sub>Gongs, after the paper-horse bridge. You can skip them and go straight to the paper shop.</sub></p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/images/event-fish.jpg" alt="鱼市，三选一" width="100%">
      <p><b>鱼市</b><br>芦席之后可以绕去，也可以直接去渡口。<br><sub>Fish market, after the reed mats. You can skip it and go straight to the ferry.</sub></p>
    </td>
  </tr>
</table>

<p align="center">
  <img src="docs/images/event-story.jpg" width="880" alt="说书：听一段、买一本，或掀他的筐">
</p>

<p align="center">
  <sub>说书。打完摆渡人之后和茶棚一起亮，可以跳过。茶棚先到门槛，再出巷。掀筐会打货郎；仓库里还没有货郎立绘。<br>Storytelling, after the ferryman, lit together with the tea stall. You can skip it. The tea stall leads to the stone sill, then the exit. Overturning the basket fights the peddler. That portrait is not in the repo yet.</sub>
</p>

<p align="center">
  <img src="docs/images/event-sill.jpg" width="880" alt="门槛：坐下歇脚、买一双布鞋，或跨过去">
</p>

<p align="center">
  <sub>门槛。纸巷和河街出巷前都要经过，不能跳过。选完，灯下、炉边和出巷一起亮。灯下和炉边可以跳过。<br>The stone sill. Both roads pass it before the exit. You cannot skip it. After you choose, the lantern, the hearth, and the exit all light. You can skip the lantern and the hearth.</sub>
</p>

<p align="center">
  <img src="docs/images/event-lantern.jpg" width="880" alt="灯下：帮他挂上、买一盏纸灯，或就着灯暖手">
</p>

<p align="center">
  <sub>灯下。过了门槛可以绕去，也可以直接出巷。买纸灯会添一张牌。<br>Under the lantern, after the sill. You can skip it and leave. Buying a paper lantern adds a card.</sub>
</p>

<p align="center">
  <img src="docs/images/event-hearth.jpg" width="880" alt="炉边：帮他添柴、买一块炊饼，或烤烤手">
</p>

<p align="center">
  <sub>炉边。过了门槛可以绕去，也可以直接出巷。买炊饼会添一张牌。<br>By the stove, after the sill. You can skip it and leave. Buying a rice cake adds a card.</sub>
</p>

<p align="center">
  <img src="docs/images/event-exit.jpg" width="880" alt="出巷：歇口气、折一张路引，或撒一把余香">
</p>

<p align="center">
  <sub>出巷。纸巷和河街都走到这里。三条路都会离开这一章，回不到地图。<br>The lane exit. Both roads end here. Each of the three choices leaves the chapter. You do not return to the map.</sub>
</p>

<p align="center">
  <img src="docs/images/event-willow.jpg" width="880" alt="柳荫：帮他递篾、买一顶斗笠，或折一根柳">
</p>

<p align="center">
  <sub>柳荫。芦席之后可以绕去，也可以直接去渡口。买斗笠或折柳都会添牌。<br>Willows, after the reed mats. You can skip them and go straight to the ferry. Buying a hat or breaking a wand adds a card.</sub>
</p>

静帧是浏览器里的画面。右上角那一行写着：出牌和煞气只在 Godot 里算。

## 现在能玩

一条跑局，写在 [`data/run/act_lane.json`](data/run/act_lane.json)。没有第二幕。

- **纸巷。** 纸扎巷或香烛铺，井台或土地龛。井台之后可以绕去戏台。纸马桥之后可以绕去锣鼓，或直接去纸铺，再经石坊到门槛。过了门槛可以绕去灯下或炉边，也可以直接出巷。
- **河街。** 河埠打河灯，芦席。芦席之后可以绕去晒网、鱼市或柳荫，或直接去渡口打摆渡人。然后说书和茶棚一起亮。说书可以听一段、买一本话本，或跟货郎打，也可以不听。茶棚先到门槛。过了门槛可以绕去灯下或炉边，也可以直接出巷。
- **五十张牌，十个敌人，十五处遇见。** 敌人是纸扎童子、纸马、石敢当、河灯、摆渡人、货郎、武生、渔人、锣手、鱼贩。遇见是井台、土地龛、纸铺、芦席、茶棚、说书、戏台、晒网、锣鼓、鱼市、柳荫、门槛、灯下、炉边、出巷。门槛不能跳过。灯下和炉边可以跳过。出巷要选一条离开，不能回到地图。炊饼、柴火、炉灰、热汤进奖励和香烛铺的牌池。开局那副牌没变。货郎的立绘还不在仓库里。
- **香烛铺。** 开局带一点香火，打赢再给。三张符里请一张，或花香火从牌组抽走一张。
- **气血带着走。** 治疗和磕伤进下一场。只有重开才回到满血。

还没做的不在这里展开。[ROADMAP.md](ROADMAP.md) 写了已经有的，和还缺的。

## 跑起来

**Godot 4.3。** 打开工程，按 F5，从巷口开一局。装了 WebKitGTK 4.1 时，画面嵌在窗口里（[Godot WRY](addons/godot_wry/NOTICE.txt)，MIT）。没装的话，浏览器打开本机页面，规则仍由 Godot 算。

**只看静帧。** 打开 [`ui/combat/index.html`](ui/combat/index.html)。不出牌，也不改煞气。

`?frame=map` 巷口 · `shop` 香烛铺 · `event` 井台 · `river` 河灯 · `ferry` 摆渡人 · `story` 说书 · `stage` 戏台 · `nets` 晒网 · `drums` 锣鼓 · `fish` 鱼市 · `willow` 柳荫 · `sill` 门槛 · `lantern` 灯下 · `hearth` 炉边 · `exit` 出巷

**键。**

| 哪里 | 按 |
| --- | --- |
| 地图 | `1`–`9` 选亮着的路，`R` 重开 |
| 战斗 | `1`–`9` 出牌，空格或回车结束回合 |
| 择符、遇见 | `1`–`3` |
| 香烛铺 | `1`–`3` 请符，`X` 再 `1`–`9` 抽走一张，空格或回车离开 |

**测试。** 本机需要 Godot 4.3。GUT 在 `addons/gut/`。

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

## 还在计划里

更多的牌、敌人和更长的章节，音效，无头平衡机器人，以及 TapTap、Steam 的包。都以 [ROADMAP.md](ROADMAP.md) 为准。

改规则或界面之前先读 [AGENTS.md](AGENTS.md) 和 [docs/combat-ui.md](docs/combat-ui.md)。字体锁在 AGENTS.md 第 7 节。

仓库根目录还没有选许可证。字体和两个插件各自带有声明，不能当成整份游戏的许可证。

---

## English

**Yellow-paper talismans. Walk the lane.**

纸符志 (working title) is a Republican-era Chinese folklore deckbuilder. It is in development, in the open. From the alley mouth you take the paper lane or turn onto the river street. Yang qi refills each turn and pays for cards. Sha qi stays with you, on a scale of 0 to 10. A TapTap campfire test and Steam Early Access are planned. There is no store page, and this repo has no store build.

The pictures above are the game on `main`. The silent gif is one pass down the paper lane: map, paper-horse bridge, incense shop, well. That recording’s map draws neither the river street nor 说书, 戏台, 晒网, 柳荫, 门槛, 灯下, 炉边, or the lane-exit scene. The first still is the current alley mouth, and the wide still under the grid is 说书.

### What you can play

One run, [`data/run/act_lane.json`](data/run/act_lane.json). No second act.

- **Paper lane.** Paper-doll alley or the incense shop, then the well or the earth-god niche. After the well you can detour to the opera stage. After the paper-horse bridge you can detour to the gongs (锣鼓), or go straight to the paper shop, the stone arch, and the stone sill (门槛). After the sill you can detour to the lantern (灯下) or the hearth (炉边), or leave at once.
- **River street.** The wharf (river lamp), then the reed mats. After the mats you can detour to the drying nets, the fish market (鱼市), or the willows (柳荫), or go straight to the ferry crossing. Storytelling and the tea stall then light together. At 说书 you can listen, buy a 话本, or fight the peddler, or you can skip it. The tea stall leads to the stone sill. After the sill you can detour to the lantern or the hearth, or leave at once.
- **50 cards, 10 enemies, 15 events.** Enemies: paper doll, paper horse, 石敢当 (Shigandang), river lamp, ferryman, peddler (货郎), opera warrior (武生), fisher (渔人), gong player (锣手), fish seller (鱼贩). Events: well, earth-god niche, paper shop, reed mats, tea stall, storytelling (说书), opera stage (戏台), drying nets (晒网), gongs (锣鼓), fish market (鱼市), willows (柳荫), the stone sill (门槛), under the lantern (灯下), by the stove (炉边), and the lane exit (出巷). You cannot skip the sill. You can skip the lantern and the hearth. At 出巷 you choose how to leave. You do not return to the map. 炊饼, 柴火, 炉灰, and 热汤 are in the reward and shop pools. The starter deck is unchanged. The peddler portrait is not in the repo yet.
- **Incense shop.** You start with a little incense and earn more for winning a fight. Buy one of three talismans, or pay incense to pull a card out of the deck.
- **Hit points carry.** Healing and damage follow you into the next fight. Only a restart refills them.

Anything not built yet is in [ROADMAP.md](ROADMAP.md), not copied here.

### Run it

**Godot 4.3.** Open the project and press F5. The run starts at the alley mouth. With WebKitGTK 4.1 the HTML UI is embedded ([Godot WRY](addons/godot_wry/NOTICE.txt), MIT). Without it, a browser opens the local page and Godot still runs the rules.

**Stills only.** Open [`ui/combat/index.html`](ui/combat/index.html). It does not play cards or change sha qi.

`?frame=map` alley · `shop` incense shop · `event` well · `river` river lamp · `ferry` ferryman · `story` storytelling · `stage` opera stage · `nets` drying nets · `drums` gongs · `fish` fish market · `willow` willows · `sill` stone sill · `lantern` under the lantern · `hearth` by the stove · `exit` lane exit

**Keys.**

| Where | Key |
| --- | --- |
| Map | `1`–`9` choose a lit road, `R` restart |
| Fight | `1`–`9` play a card, Space or Enter ends the turn |
| Reward, event | `1`–`3` |
| Incense shop | `1`–`3` buy, `X` then `1`–`9` pull a card, Space or Enter leaves |

**Tests.** Godot 4.3 on your machine. GUT is vendored in `addons/gut/`.

```bash
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

### Planned

More cards, more enemies, a longer chapter, audio, a headless balance bot, and the TapTap and Steam packages. [ROADMAP.md](ROADMAP.md) is the list.

Read [AGENTS.md](AGENTS.md) and [docs/combat-ui.md](docs/combat-ui.md) before changing rules or the UI. Type is locked in AGENTS.md section 7.

There is no license at the repo root yet. The fonts and the two plugins carry their own notices. Those notices are not a license for the game.
