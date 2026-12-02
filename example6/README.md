# 课程 6 ｜ 状态同步：游戏和界面解耦

## 目标

课程 5 的游戏把分数"藏"在自己页面里；本课让**游戏逻辑与 UI 解耦**：

```
网页（WebGL 游戏，只管玩法）                Flutter（只管显示）
        │                                        │
        └── vibeBridge.postMessage(JSON) ───────> 顶栏显示分数、3 颗心
        │                                        弹出"游戏结束"对话框
        └──<── runJavaScript('restartGame()') ── "再来一局"按钮
```

学到的是一套**通用架构**：数据从哪来、显示在哪儿、按钮怎么发指令，
三件事各管各的——以后想把分数换成别的样子，不用碰游戏代码。

**游戏：接水果**。手指左右拖动屏幕底部的篮子：
- 苹果 / 橙子 / 葡萄掉进篮子 → **+10 分**（带果汁水花特效）
- 黑色炸弹掉进篮子 → **扣 1 条命**（共 3 条，爆炸特效）
- 分数越高，掉得越快、越密；命扣光 → Flutter 弹"游戏结束"

> **Linux 用户**：下文 `.bat` 命令换成同名 `.sh`，例如
> `common\setup-example.bat example6` → `bash common/setup-example.sh example6`，
> `example6\run-emulator.bat` → `bash example6/run-emulator.sh`。

## 在开始之前

完成课程 1~5（本课继续用 WebView + WebGL 主场景）。

## 一步一步做

### 第 1 步：初始化本案例工程

```cmd
common\setup-example.bat example6
```

### 第 2 步：在模拟器上运行

```cmd
example6\run-emulator.bat
```

### 第 3 步：验证"数据在 Flutter 上"

1. 顶栏显示"分数 0"和 3 颗红心（注意：这已经不是网页画的了）✅
2. 接住一个水果 → 顶栏分数**立刻跳动** ✅
3. 故意接到炸弹 → 红心变灰一颗、篮子处爆炸 ✅
4. 3 颗心扣光 → 游戏画面变暗，Flutter 弹出"游戏结束 · 本局得分"✅
5. 点"再来一局" → 游戏重置、顶栏分数和红心复原；再次耗尽生命时仍会弹出游戏结束对话框 ✅

✅ **全部通过，课程 6 完成**。

## 工程结构

```
example6\
├── lib\main.dart             ← Flutter 侧：接收 JSON 事件、顶栏显示、结束弹窗
├── assets\html\index.html    ← 游戏本体：WebGL 接水果 + 事件上报 + restartGame()
└── test\widget_test.dart
```

## 数据是怎么"流动"的（重点读这里）

1. **游戏里发生事情**（比如接住水果）→ 网页调 `send('score', {value: 30})`
2. `send()` 把它打包成 JSON 文本：`{"event":"score","value":30}`
3. 通过 `vibeBridge.postMessage(...)` 送进 Flutter（课程 3 的通道！）
4. Dart 里 `_onGameEvent` 收到 → `jsonDecode` 解析 → `setState` 更新顶栏
5. 玩家点"再来一局" → Dart 调 `runJavaScript('restartGame()')` → 游戏重置

> 为什么用 JSON 而不是直接发一句话？
> 因为 JSON 是"结构化"的：`event` 字段决定干什么，剩下的字段是参数。
> 游戏以后加"道具、连击、成就"，只需要加新事件，Flutter 侧加新 case。

## Vibe Coding 练习

> "漏接水果也扣一条命（提示：在'掉出屏幕底部'的分支里加代码）"

> "加一种金色星星：接到加 50 分，出现概率 5%（提示：往 FRUITS 旁边加新种类）"

> "生命值从 3 颗心改成 3 个小盾牌图标（Icons.shield）"

> "游戏结束时对话框加一个'不玩了'按钮，点了直接关闭弹窗并把顶栏清零"

> "篮子越接越小：每接 10 个水果篮子宽度减 5%（有上限）"

## 常见问题

**Q：分数跳动了，但顶栏红心没变？**
A：检查网页里接到炸弹的分支是否调了 `send('lives', ...)`，以及 Dart 里 `case 'lives'` 的拼写。

**Q：游戏结束后弹窗反复弹？**
A：`_showGameOverDialog` 前有 `if (_gameOver) break;` 防重入——如果你的 AI 重构了这段，注意别把它删了。

**Q：为什么 update 里 gameOver 直接 return？**
A：游戏结束后场景必须冻结，但 `draw()` 和循环还在跑（画面还亮着），只是不再更新逻辑——"循环"和"进行中"是两回事。

**Q：炸弹和水果的判定区别在哪？**
A：都在"掉进篮子"的同一个 if 里，靠 `it.kind === 'bomb'` 分流：水果加分、炸弹扣血——**同一个入口、两种事件**，这就是把规则写清楚的好处。

**Q：接下来学什么？**
A：进入 [example7](../example7/README.md)——一个能分胜负的完整游戏：WebGL 五子棋，让 AI 当你的"裁判"。
