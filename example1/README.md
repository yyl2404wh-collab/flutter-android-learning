# 课程 1 ｜ 环境即 Prompt

## 目标

跑通"零基础到第一个 Flutter 应用"的最短路径：
让一个**默认生成的 Flutter 工程**同时在 **Android 模拟器** 和 **Chrome 浏览器** 中跑起来。

> 这个课程的重点不是写代码，而是验证你的开发环境是好的。

> **Linux 用户**：下文所有 Windows 命令换成同名 `.sh` 即可，其余步骤完全相同：
> `common\bootstrap.bat` → `bash common/bootstrap.sh`；
> `common\setup-example.bat example1` → `bash common/setup-example.sh example1`；
> `common\start-emulator.bat` → `bash common/start-emulator.sh`；
> `example1\run-emulator.bat` → `bash example1/run-emulator.sh`；
> `example1\run-chrome.bat` → `bash example1/run-chrome.sh`。
> 环境变量用 `source common/env.sh` 加载。

## 在开始之前

请确认你电脑上已经下载并解压了**两类**东西（Chrome 可选，JDK 会自动装）：

| 软件 | Windows 默认路径 | Linux 默认路径 |
|------|-----------------|----------------|
| Android 命令行工具（command-line tools） | `D:\Android\Sdk\cmdline-tools\` | `~/Android/Sdk/cmdline-tools/` |
| Flutter SDK | `D:\Android\FlutterSDK` | `~/Android/FlutterSDK` |

如果你装在别的位置：
- Windows：编辑 [`common\env.bat`](../common/env.bat) 顶部那两个路径。
- Linux：运行前设置 `export VIBE_ANDROID_HOME=...` / `export VIBE_FLUTTER_HOME=...`（见 `INSTALL.md`）。

## 一步一步做

### 第 1 步：一键配置环境（剩下的事情都让脚本做）

打开 `cmd`，进入本工作区：

```cmd
cd /d D:\Projects\Misc\AnyTest\vibe_flutter
common\bootstrap.bat
```

这个脚本会自动：
1. 修正 cmdline-tools 目录结构
2. 接受 Android SDK 许可
3. 下载 Android 平台、构建工具、模拟器系统镜像（**首次约 3~10 分钟**）
4. 创建一个名为 `flutter_avd` 的模拟器
5. 启用 Flutter Web 支持（用于 Chrome 运行）
6. 执行 `flutter doctor` 验证

如果一切顺利，最后会看到类似这样的输出：
```
[✓] Flutter (Channel stable, 3.x.x)
[✓] Android toolchain - develop for Android devices
[✓] Chrome - develop for the web
[✓] Connected device (1 available)
```

### 第 2 步：初始化本案例工程

```cmd
common\setup-example.bat example1
```

脚本会调用 `flutter create` 生成 `android/`、`web/` 等平台目录，并装好依赖。

### 第 3 步：启动模拟器（首次开机比较慢）

```cmd
common\start-emulator.bat
```

> 模拟器第一次开机会比较慢（5~15 分钟）。建议打开后就放着别动，等它出现桌面再进行下一步。

### 第 4 步：运行 Flutter 应用

选一种方式运行（**两种都能看到同一个默认的计数器 Demo**）：

```cmd
:: A. 模拟器上跑
example1\run-emulator.bat

:: B. Chrome 上跑（不需要模拟器，更快）
example1\run-chrome.bat
```

当你看到：
- 模拟器 / Chrome 中出现 "Flutter Demo Home Page" 标题
- 中间一个数字，下面一个 `+` 按钮
- 点 `+` 数字会加 1

✅ **恭喜，你完成了课程 1**。

## 默认生成的项目结构

`flutter create` 会生成如下结构：

```
example1\
├── android/                ← Android 平台代码（构建 APK 用）
├── web/                    ← Web 平台代码（Chrome 运行用）
├── lib\main.dart           ← 入口源码（默认是计数器 Demo）
├── test\widget_test.dart   ← 单元测试
├── pubspec.yaml            ← 项目元数据 + 依赖声明
├── analysis_options.yaml   ← 静态检查规则
└── README.md
```

## Vibe Coding 练习

打开 `lib\main.dart`，**让 AI 帮你改点东西**试试，比如：

> "把计数器标题改成'我的第一个 Flutter App'"

> "把按钮颜色改成红色"

> "让数字字号变大到 48"

保存文件后**不需要重启**——Hot Reload 会自动刷新界面。

## 常见问题

**Q：bootstrap.bat 卡在 license 接受？**
A：本脚本已自动写入 license 哈希文件，正常情况无需手动操作。如仍失败，手动运行 `D:\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat --licenses`，全部输入 `y`。

**Q：模拟器一直黑屏？**
A：检查 BIOS 是否开启了 **VT-x / AMD-V**。若硬件虚拟化关闭，Android 模拟器无法启动。

**Q：Chrome 跑不起来？**
A：需要 Chrome 浏览器。如果只有 Edge，编辑 `example1\run-chrome.bat`，把 `-d chrome` 改为 `-d edge`。

**Q：接下来怎么继续学？**
A：见 [`README.md`](../README.md) 中的"课程路线图"，进入 `example2` 学习 UI 描述、热重载与结构化 Prompt。