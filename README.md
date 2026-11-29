# 和音修改（Pokemon Consonancia Mod）

《宝可梦 和音》（Pokemon Consonancia 1.2 CHS v3.1.0）的**原创玩法修改**，作者：**ypeng17-git**。

本仓库只包含修改所用的源码、补丁、说明和测试，**不包含游戏本体**（`Pokemon_Consonancia_1.2_orig/`、原版整合包、mkxp-z 运行时均已被 `.gitignore` 排除）。

## 已实现的两组修改（均已实机验证）

### 1. 羁绊变身（Battle Bond）改版

- 原版：打倒对手后才变身小智版甲贺忍蛙
- 现在：**一出场就变身**并提升攻击/特攻/速度各 1 级；**每次击倒对手**再各提升 1 级（可叠加）
- 相关文件：`scripts_src/0229_Battle_AbilityEffects.rb`、`patches/battle_bond.patch`、`tests/battlebond_test.rb`

### 2. 小智的皮卡丘「避雷针+」

| 项目 | 内容 |
|---|---|
| 特性 | **避雷针+**（`ASHPIKA`），仅 `PIKACHU_8`～`15` 八个帽子形态拥有 |
| 避雷针 | 吸引电属性招式，不受伤害并提高特攻 1 级 |
| 免疫穿透 | 自身伤害招式不会因属性免疫或对手特性免疫变成 0 伤害（电打地面、电打蓄电、一般打幽灵……） |
| 自带电气球 | 攻击与特攻 ×2，与真正携带的电气球不叠加，因此可以腾出道具位带智皮卡Ｚ |
| 种族值 | HP 110 / 攻击 90 / 防御 80 / 特攻 90 / 特防 80 / 速度 150 = **600** |
| 招式池 | 追加搭档皮卡丘的 4 个专属招式：闪闪雷光、电电加速、飘飘坠落、滔滔冲浪 |
| 不可复制 | 已进 `unstoppableAbility?` / `ungainableAbility?` 黑名单，特性交换／复制／角色扮演／胃酸都无效 |

相关文件：`scripts_src/0159`、`0166`、`0172`、`0173`、`0202`、`0205`、`0214`、`0229`，说明见 `避雷针加修改说明.md`，测试见 `tests/ashpika_test.rb`。

### 3. 努力值上限放开（6 项可以全部拉满）

- 单项上限保持 **252**（与 255 效果完全相同，都是 +63），总上限由 **510 → 1512**（= 6 × 252）
- 也就是一只宝可梦六项努力值可以全部打满
- 改动位置：`scripts_src/0273_Pokemon.rb` 的 `EV_LIMIT`、`Plugins/EVRedirector/EVRedirector.rb` 的 `MAX_EVS`，以及编译后的 `Data/PluginScripts.rxdata`
- 游戏内「EV 修改」界面会显示「EV总计: x/1512」

## 目录结构

```
scripts_src/     从 Data/Scripts.rxdata 反编译出的 453 段源码（改动用这里）
patches/         牵绊变身改动的 unified diff
tests/           桩对象 / 真实方法体测试
*.md             两组修改的详细说明、还原与调参方法
启动游戏.command  macOS 下用 mkxp-z 启动游戏的脚本
extract.py       解包原版整合包的脚本（处理了 CP437/GBK 混合文件名）
```

## 如何应用

1. 准备原版 `Pokemon Consonancia 1.2 CHS v3.1.0` 的解压目录
2. 把 `scripts_src` 里改过的段落重新写回 `Data/Scripts.rxdata`（Ruby，`Marshal.load` → 替换对应 index 的 `Zlib::Deflate.deflate` 内容 → `Marshal.dump`）
3. 替换 `Data/abilities.dat`、`Data/species.dat`，同步 `PBS/abilities.txt`、`PBS/pokemon_forms.txt`
4. macOS 上可直接用 `启动游戏.command` 以 mkxp-z 原生运行

具体写法见各说明文档的「调参位置」一节。

## 原创声明与版权

- 本仓库中**新增与改写的代码、数值设计、文档、测试**均为 **ypeng17-git** 的原创内容。
- 游戏本体《宝可梦 和音 / Pokemon Consonancia》版权归原作者 **DanzantSinMega** 所有；中文汉化由汉化组完成。本仓库不分发、也不主张这些内容的版权。
- 《宝可梦》相关名称与素材版权归 Nintendo / Creatures Inc. / GAME FREAK inc. 所有。
- 本仓库仅用于学习与个人游玩，请勿用于商业用途；使用时请保留原作者与汉化组信息。
