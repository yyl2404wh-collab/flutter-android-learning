# 课程 3 ｜ WebView 即封装

## 目标

把一个**本地网页**装进 App，并且让**网页和 Flutter 互相说话**：

```
网页按钮 ──(vibeBridge 通道)──> Flutter 弹 SnackBar
Flutter 按钮 ──(runJavaScript)──> 网页执行 JS 函数 flashFromFlutter()
```

> 这是后面所有游戏课的地基：课程 5~7 的游戏画面，
> 都是"WebView 里的网页 + WebGL 画的画面"。
> 先学会"两边怎么传话"，后面才能"把分数传回 Flutter"。

> **Linux 用户**：下文 `.bat` 命令换成同名 `.sh`，例如
> `common\setup-example.bat example3` → `bash common/setup-example.sh example3`，
> `example3\run-emulator.bat` → `bash example3/run-emulator.sh`。

## 在开始之前

- 完成课程 1（环境已跑通）、建议完成课程 2。
- 本案例**必须用模拟器/真机**运行：WebView 在 Chrome 里跑不了
  （用 Chrome 打开只会看到一页提示，这也是故意的教学点）。

## 一步一步做

### 第 1 步：初始化本案例工程

```cmd
common\setup-example.bat example3
```

> 第一次运行会自动下载 WebView 相关的依赖包，稍等片刻。

### 第 2 步：在模拟器上运行

```cmd
example3\run-emulator.bat
```

### 第 3 步：验证双向通信

1. 屏幕上出现网页："我是 WebView 里的网页" ✅
2. 点网页里的**绿色大按钮** → 底部弹出 SnackBar："网页按钮被点了 1 次！" ✅
   这是 **网页 → Flutter**。
3. 点右下角的**闪电按钮** → 网页背景闪一下绿色，并显示"Flutter 刚刚调用了我" ✅
   这是 **Flutter → 网页**。

✅ **三个都对了，课程 3 完成**。

## 工程结构

```
example3\
├── lib\main.dart              ← Flutter 侧：创建 WebView、收发消息
├── assets\
│   └── html\
│       └── index.html         ← 网页侧：按钮、动画、JS 通信代码
├── pubspec.yaml               ← 依赖 webview_flutter；登记 assets/html/
└── test\widget_test.dart
```

## 代码里最重要的四个概念

| 概念 | 在哪 | 作用 |
|------|------|------|
| `WebViewController` | `lib\main.dart` | 网页的"遥控器"：加载、刷新、执行 JS |
| `addJavaScriptChannel('vibeBridge', ...)` | `lib\main.dart` | 给网页架一个"传话筒"，网页用 `vibeBridge.postMessage(...)` 往回发 |
| `runJavaScript('flashFromFlutter()')` | `lib\main.dart` | 让网页立刻执行一段 JS |
| `assets:` | `pubspec.yaml` | 把 `assets/html/` 打进 App，离线也能加载 |

## Vibe Coding 练习

打开 `assets\html\index.html`（网页侧）或 `lib\main.dart`（Flutter 侧），试一试：

> "把网页里的按钮改成三个，分别给 Flutter 发送不同的消息"

> "网页加一个输入框，点按钮把输入框里的文字原样发给 Flutter"

> "Flutter 收到消息后不再弹 SnackBar，改为显示在顶栏标题上"

> "把网页按钮改成红色，背景改成纯黑色"

改完网页后记得点**右上角刷新按钮**（或重启 App）——
HTML 不像 Dart，它没有热重载。

## 常见问题

**Q：网页白屏 / 提示找不到 `assets/html/index.html`？**
A：确认 `pubspec.yaml` 里有 `assets: - assets/html/`，然后重新跑一遍 `common\setup-example.bat example3`（它会重新 `flutter pub get`）。

**Q：点网页按钮 Flutter 没反应？**
A：通道名字两边必须完全一致：Dart 里是 `'vibeBridge'`，网页里是 `vibeBridge.postMessage(...)`。大小写不同都会失败。

**Q：在 Chrome 里运行会怎样？**
A：会显示一页"请用模拟器"的提示——这是正常行为，不是坏了。

**Q：接下来学什么？**
A：进入 [example4](../example4/README.md)——让 AI"画"一张图，并把加载中/失败/成功三种状态都处理好。
