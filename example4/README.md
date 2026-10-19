# 课程 4 ｜ AI 接入：文生图

## 目标

做出一个"**AI 文生图**"界面，并正确处理异步请求的四种状态：

```
idle（还没开始）
 └─ 点"生成" → loading（转圈，等 2~4 秒）
               ├─ 成功 → success：图片显示在下方 WebView 场景里
               └─ 失败 → failure：显示原因，可以重试
```

> 关于"AI"：本课内置的是**模拟服务**（`lib\ai_service.dart`），
> 不需要注册账号和 API Key：它随机等待 2~4 秒、按 25% 概率"失败"，
> 成功时按你的描述"算"出一张 SVG 画。**异步和状态处理是真的**——
> 学完把模拟部分换成真正的 API 调用，界面代码一行不用改。

> **Linux 用户**：下文 `.bat` 命令换成同名 `.sh`，例如
> `common\setup-example.bat example4` → `bash common/setup-example.sh example4`，
> `example4\run-emulator.bat` → `bash example4/run-emulator.sh`。

## 在开始之前

完成课程 1~3（本课会继续用到 WebView 和 JS 通信）。

## 一步一步做

### 第 1 步：初始化本案例工程

```cmd
common\setup-example.bat example4
```

### 第 2 步：在模拟器上运行

```cmd
example4\run-emulator.bat
```

### 第 3 步：把三种状态都看到

1. 输入 `星空下的蓝色小屋`，点**生成** →
   按钮转圈、网页里出现旋转动画（loading）✅
2. 等待结束 → 网页里出现一张彩色"AI 作品"（success）✅
3. 多点几次生成 → 总有一次会红字提示"服务器繁忙，请点按钮重试"（failure）✅
   这不是 bug，是故意留的，让你练"失败状态怎么写"。

✅ **三种状态都见过，课程 4 完成**。

## 工程结构

```
example4\
├── lib\
│   ├── main.dart            ← 界面：输入框 + 四种状态 + WebView 展示区
│   └── ai_service.dart      ← "AI"服务：模拟延迟/失败/画图（和界面完全分离）
├── assets\html\index.html   ← 网页展示区：转圈/失败图标/图片 三种表情
└── test\widget_test.dart    ← 只测"服务"的行为，不碰 WebView
```

## 代码里最重要的概念

| 概念 | 在哪 | 作用 |
|------|------|------|
| `async` / `await` | `_startGenerate()` | 等待一个"未来才有结果"的任务，期间界面不卡 |
| `try` / `catch` | `_startGenerate()` | 成功和失败走两条路，失败不会让程序崩溃 |
| `enum GenStatus` | `main.dart` | 用枚举把"四种状态"写成一眼能看懂的名字 |
| 服务与界面分离 | `ai_service.dart` | 换成真 AI 时，界面代码不用动 |

## Vibe Coding 练习

> "把失败概率从 25% 改成 80%，我想多看看失败状态长什么样"

> "loading 的时候把按钮文字改成'画图中…'，并在状态行加一个进度动画"

> "生成的图片不要显示在 WebView 里，改成用 Flutter 自带的 Image 组件显示（提示：把 data URL 给 Image.network 试试）"

> "把 ai_service.dart 里的 SVG 生成部分改成画三角形，而不是圆"

> "加一个历史记录：每生成成功一张，把描述存到一个列表里，用 ListView 显示在输入框下面"

## 常见问题

**Q：AI 生成会永久失败吗？**
A：不会。模拟服务 25% 概率失败，多点几次必成功。想稳定成功可以把 `_random.nextDouble() < 0.25` 改成 `< 0`。

**Q：怎么接真正的 AI？**
A：找一个"文生图"HTTP 接口（例如开源的 Stable Diffusion 服务或免费 API），把 `generate()` 里的模拟代码换成 `http` 包的真实请求，返回图片的 data URL 即可。让 AI 帮你写，提示词："参照 ai_service.dart 的接口，把 generate 换成调用真实 API"。

**Q：为什么测试文件不测界面？**
A：WebView 在电脑上的测试环境里跑不起来；而"AI 服务"是纯 Dart 逻辑，测试又快又稳。这也是"逻辑和界面分开写"的好处之一。

**Q：接下来学什么？**
A：进入 [example5](../example5/README.md)——第一个游戏：用 WebGL 画一个打砖块。
