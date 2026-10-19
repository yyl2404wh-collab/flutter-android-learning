# 安装与环境准备

> 零基础学员只需要做两件事：
> 1. 下载软件包（Android 命令行工具 + Flutter SDK；Chrome 可选）
> 2. 跑一个脚本（JDK 17 会自动装）
>
> Windows 和 Linux / macOS 各有一套等价的脚本，课程内容完全相同。

| 系统 | 一键安装 | 加载环境变量 |
|------|----------|--------------|
| Windows | `common\bootstrap.bat` | `call common\env.bat` |
| Linux | `bash common/bootstrap.sh` | `source common/env.sh` |
| macOS | `bash common/bootstrap.sh` | `source common/env.sh` |

---

## 一、Windows

### 1. 下载软件包（下表 1、2 必装，3 可选）

| # | 名称 | 官方下载 | 推荐解压位置 |
|---|------|---------|-----------|
| 1 | Android SDK（命令行工具） | <https://developer.android.com/studio#command-line-tools-only> 或者 <https://developer.android.google.cn/studio#command-line-tools-only> | 解压后整体放入 `D:\Android\Sdk\cmdline-tools\` 下 |
| 2 | Flutter SDK | <https://docs.flutter.dev/release/archive> 或国内镜像 <https://storage.flutter-io.cn> | 解压到 `D:\Android\FlutterSDK` |
| 3 | （可选）Chrome 浏览器 | <https://www.google.com/chrome/> | 装到默认位置即可 |

> **JDK 17 不需要手动下载**——`bootstrap.bat` 找不到时会自动从 Eclipse Temurin 下载到 `D:\Android\jdk-17`。

> **下载提示**：
> - Android cmdline-tools 解压后会有 `bin/`、`lib/`、`NOTICE.txt` 等内容。
>   - 解压时**直接把它们放进** `D:\Android\Sdk\cmdline-tools\` 下即可。
>   - **目录名务必叫** `cmdline-tools`（不是 `CommandLineTools`，也不要再多套一层）。
>   - 跑 `bootstrap.bat` 时它会自动调整内部布局（不需要你手动改）。
> - Flutter SDK 解压后会有 `bin/`、`packages/` 等内容。
>   - 解压到 `D:\Android\FlutterSDK`，最终应有 `D:\Android\FlutterSDK\bin\flutter.bat`。

如果你装到别的盘符或目录，请编辑 [`common\env.bat`](./common/env.bat) 顶部的两个路径：

```bat
set "_FLUTTER_HOME=D:\Android\FlutterSDK"
set "_ANDROID_HOME=D:\Android\Sdk"
```

### 2. 跑这一个脚本

打开 `cmd`：

```cmd
cd /d D:\Projects\Misc\AnyTest\vibe_flutter
common\bootstrap.bat
```

它会自动完成：

1. ✅ **JDK 17 检测/装入**（已装就跳过，没有就下载 Temurin 17 到 `D:\Android\jdk-17`，约 190MB）
2. ✅ 修正 cmdline-tools 内部目录结构（要求 `latest/bin/sdkmanager.bat`）
3. ✅ 接受 Android SDK 许可协议（无需手动输入 y）
4. ✅ 安装 `platform-tools`、`emulator`、Android 平台 34/36、构建工具、模拟器系统镜像
5. ✅ 创建名为 `flutter_avd` 的模拟器
6. ✅ 启用 Flutter Web 支持
7. ✅ 跑 `flutter doctor` 验证

此外，脚本还会配置 Gradle 阿里云镜像，并在 `services.gradle.org` 直连不通时
从国内镜像预取 Gradle 发行包（不修改工程文件）。

**首次运行约 5~15 分钟**（含 JDK 下载），取决于网速。

如果看到最后一行是 `Setup succeeded!`，就完成了。

### 3. 验证

```cmd
call common\env.bat
common\doctor.bat
```

期望看到 `[✓]` 至少出现在：Flutter、Android toolchain、Chrome。

> `common\doctor.bat` 会把 Chrome / Visual Studio / 桌面工具链这些**可选**项
> 显示成 `[!]`。手动运行 `flutter doctor` 时它们仍可能是红叉，只有
> **Android toolchain** 必须通过。Chrome 只在需要 `run-chrome` 时才装。

---

## 二、Linux / macOS

> Linux 命令以 Ubuntu / Debian 为例；macOS 用下面的 Homebrew 命令替代 `apt`。

### 1. 下载软件包

| # | 名称 | 官方下载 | 推荐解压位置 |
|---|------|---------|-----------|
| 1 | Android SDK（命令行工具） | <https://developer.android.com/studio#command-line-tools-only> 或者 <https://developer.android.google.cn/studio#command-line-tools-only> | 解压后整体放入 `~/Android/Sdk/cmdline-tools/` 下 |
| 2 | Flutter SDK | <https://docs.flutter.dev/release/archive> 或国内镜像 <https://storage.flutter-io.cn> | 解压到 `~/Android/FlutterSDK` |
| 3 | （可选）Chrome / Chromium | <https://www.google.com/chrome/> 或系统包管理器 | 装到默认位置即可 |

> **JDK 17 不需要手动下载**——`bootstrap.sh` 会先查找系统里的 JDK 17+；找不到时自动从 Eclipse Temurin 下载到 `~/Android/jdk-17`。

> **下载提示**：
> - Android cmdline-tools 解压后会有 `bin/`、`lib/`、`NOTICE.txt` 等内容，直接放进 `~/Android/Sdk/cmdline-tools/` 即可，脚本会自动整理成 `latest/bin/` 布局。
> - Flutter SDK 解压到 `~/Android/FlutterSDK`，最终应有 `~/Android/FlutterSDK/bin/flutter`。
> - 解压后如果 `flutter` 没有执行权限，运行一次 `chmod +x ~/Android/FlutterSDK/bin/flutter`。

如果你装在别的位置，**在运行脚本前**用环境变量覆盖默认路径（不用改脚本）：

```bash
export VIBE_FLUTTER_HOME="$HOME/Android/FlutterSDK"
export VIBE_ANDROID_HOME="$HOME/Android/Sdk"
```

### 2. 跑这一个脚本

```bash
cd ~/Public/Misc/vibe_flutter      # 换成你实际的仓库路径
bash common/bootstrap.sh
```

它会自动完成与 Windows 版相同的 7 个步骤：

1. ✅ **JDK 17+ 检测/装入**（已装就跳过；没有就下载 Temurin 17 到 `~/Android/jdk-17`）
2. ✅ 修正 cmdline-tools 内部目录结构（要求 `latest/bin/sdkmanager`）
3. ✅ 接受 Android SDK 许可协议（无需手动输入 y）
4. ✅ 安装 `platform-tools`、`emulator`、Android 平台 36、构建工具 36.0.0、对应架构的系统镜像
5. ✅ 创建名为 `flutter_avd` 的模拟器
6. ✅ 启用 Flutter Web 支持
7. ✅ 跑 `flutter doctor` 验证

此外，脚本还会配置 Gradle 阿里云镜像，并在 `services.gradle.org` 直连不通时
从国内镜像预取 Gradle 发行包（不修改工程文件）。

**首次运行约 5~15 分钟**（含 SDK 组件下载），取决于网速。

如果看到最后一行是 `Setup succeeded!`，就完成了。

> 脚本安装的 `android-36` / `build-tools;36.0.0` 对应当前仓库使用的 Flutter 3.47 模板。
> 如果你的 Flutter 版本不同，Gradle 会在构建时自动补装它需要的平台（许可证已接受）。

### 3. 验证

```bash
source common/env.sh
bash common/show-doctor.sh
```

期望看到 `[✓]` 至少出现在：Flutter、Android toolchain、Chrome。

> `common/show-doctor.sh` 会把 Chrome / Linux toolchain / Xcode 这些**可选**项
> 显示成 `[!]`。手动运行 `flutter doctor` 时它们仍可能是红叉，只有
> **Android toolchain** 必须通过。Chrome 只在需要 `run-chrome` 时才装。

> `source` 不能换成 `bash`：只有 `source` 才会把 PATH 和 `ANDROID_HOME`
> 等变量留在当前 shell 里。也可以把它加进 `~/.bashrc`：
>
> ```bash
> source ~/Public/Misc/vibe_flutter/common/env.sh
> ```

### 4. Linux / macOS 额外注意事项

- **模拟器硬件加速（仅 Linux，KVM）**：先确认 `/dev/kvm` 存在且当前用户可读：

  ```bash
  ls -l /dev/kvm
  sudo apt install cpu-checker && kvm-ok
  sudo usermod -aG kvm "$USER"      # 执行后需要注销重新登录
  ```

  没有 KVM 时模拟器会非常慢，但仍可启动。

- **macOS**：模拟器使用系统自带的 Hypervisor.framework，不需要 KVM；
  Apple Silicon 会自动使用 `arm64-v8a` 镜像，Intel Mac 使用 `x86_64`。
  JDK 可以 `brew install openjdk@17`，或让脚本自动下载 Temurin 到
  `~/Android/jdk-17`。缺少 `curl` / `python3` 时执行
  `brew install curl python3`（`python3` 只用于 Gradle 镜像预取，缺少时会跳过）。

- **模拟器缺少共享库（Linux）**：如果 `emulator` 启动时报缺少 `.so`，用下面的命令查看缺什么：

  ```bash
  ldd "$ANDROID_HOME/emulator/emulator" | grep "not found"
  ```

  常见的是 `libpulse0`、`libnss3`，用 `sudo apt install <包名>` 补齐即可。
  macOS 上对应的检查命令是 `otool -L "$ANDROID_HOME/emulator/emulator"`。

- **Chrome / Chromium**：`run-chrome.sh` 默认找 `google-chrome`。如果只装了 Chromium，
  先执行 `export CHROME_EXECUTABLE="$(command -v chromium)"`（或 `chromium-browser`）。

- **真机调试**：需要配置 udev 规则，否则 `adb devices` 看不到设备。可参考
  <https://developer.android.com/studio/run/device>。

---

## 三、需要 Visual Studio / gcc 吗？

**不需要。** 本课程只编译 Android 应用和在 Chrome 里运行 Web：

| 你要做的事 | Windows 需要 | Linux 需要 |
|-----------|-------------|-----------|
| 编译 / 运行 Android 应用 | JDK 17+、Android SDK；**不需要 Visual Studio** | JDK 17+、Android SDK；**不需要 gcc / g++** |
| 在 Chrome 里运行 | Chrome 浏览器 | Chrome / Chromium |
| 编译 Windows / Linux 桌面版（本课程不用） | Visual Studio + "使用 C++ 的桌面开发" | clang / g++、ninja、GTK 开发包 |

说明：

- `flutter doctor` 里的 **"Visual Studio - develop Windows apps"**（Windows）
  或 **"Linux toolchain"**（Linux）只检查**桌面端**工具链。它们显示红叉
  不影响 Android 编译、APK 构建和模拟器运行。
- Android 构建真正需要的是 **JDK + Android SDK**；C/C++ 部分由 Android NDK
  自带的 clang 编译，NDK 需要时由 Gradle 自动下载，与主机的 gcc / Visual Studio 无关。
- 课程 5~7 的 WebGL 跑在 **WebView** 里，由模拟器/手机的 WebView 渲染，
  同样不需要主机上的图形库或 C++ 编译器。

---

## 四、常见问题

**Q：解压 Flutter SDK 时提示"路径太长"？**
A（Windows）：用 7-Zip。Windows 自带资源管理器对深层路径有限制。

**Q：`bootstrap.bat` / `bootstrap.sh` 第 1 步下载卡住？**
A：通常是网络问题。可以手动装 JDK 17：
- Windows：到 <https://adoptium.net/temurin/releases/?version=17> 下 Windows x64 `.zip`，解压到 `D:\Android\jdk-17\`，重跑 `common\bootstrap.bat`。
- Linux：`sudo apt install openjdk-17-jdk`，然后重跑 `bash common/bootstrap.sh`。

**Q：`flutter doctor` 报 `Unable to locate Android SDK`？**
A：检查环境变量是否指向正确的 SDK 目录：
- Windows：看 `common\env.bat` 里的 `ANDROID_HOME`，然后重新 `call common\env.bat`。
- Linux：看 `echo $ANDROID_HOME`，或设置 `VIBE_ANDROID_HOME` 后重新 `source common/env.sh`。

**Q：`flutter doctor` 报 `Flutter requires Android SDK 36 and the Android BuildTools 28.0.3`？**
A：说明 Flutter 找到了 SDK，但里面没有 `platforms;android-36`，或者 Flutter 被配置到了另一个 SDK 目录。
按顺序排查：

1. 让 Flutter 显式使用本仓库的 SDK：

   ```cmd
   call common\env.bat
   flutter config --android-sdk "%ANDROID_HOME%"
   ```

   Linux：

   ```bash
   source common/env.sh
   flutter config --android-sdk "$ANDROID_HOME"
   ```

2. 手动补装平台 36：

   ```cmd
   call "%ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager.bat" --sdk_root="%ANDROID_HOME%" "platforms;android-36" "build-tools;36.0.0"
   ```

   如果报 `Failed to find package` 或连接超时：升级 cmdline-tools（重新下载最新版），
   或按下面网络问题里的方法配置代理。

3. 确认 `%ANDROID_HOME%\platforms\android-36\android.jar` 存在，再运行 `flutter doctor`。

> 同一份 `flutter doctor` 输出里，**Visual Studio** 和 **Chrome** 的红叉不影响本课程：
> 前者只用于 Windows 桌面版，后者只在你想用浏览器运行时才需要。

**Q：bootstrap 下载慢，或 `flutter build` 连不上 `googleapis.com` / `dl.google.com`？**
A：先看下表，仓库已经自动处理了大部分网络依赖：

| 用途 | 默认地址 | 仓库内的处理 |
|------|---------|-------------|
| Maven / Google 依赖、Gradle 插件 | `dl.google.com`、`repo1.maven.org`、`plugins.gradle.org` | `common/gradle/init.gradle` 前置阿里云镜像，官方源兜底 |
| Flutter 引擎产物 | `storage.googleapis.com` | `env.bat` / `env.sh` 设置 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` |
| pub 包 | `pub.dev` | `PUB_HOSTED_URL=https://pub.flutter-io.cn` |
| Gradle 发行包（wrapper） | `services.gradle.org` | bootstrap 先检测直连；不通时从腾讯云 / 华为云镜像预取到用户 Gradle 缓存（Windows 用 `prefetch-gradle.ps1`，Linux 内置于 `bootstrap.sh`） |
| Android SDK 组件（platform / build-tools / emulator / 系统镜像） | `dl.google.com` | **未自动镜像**：需要代理，或在能联网的机器上装好后拷贝整个 SDK 目录 |
| JDK 17 | `api.adoptium.net` | **未自动镜像**：失败时手动安装（见上一条 Q） |

- `sdkmanager` 支持显式代理，例如：

  ```cmd
  "%ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager.bat" --proxy=http --proxy_host=127.0.0.1 --proxy_port=7890 "platform-tools" "emulator" "platforms;android-36" "build-tools;36.0.0"
  ```

  Linux 下把 `.bat` 换成 `sdkmanager`（路径为 `"$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"`）。
- Gradle 也能走代理：在用户目录的 `gradle.properties`
  （Windows `C:\Users\<用户名>\.gradle\gradle.properties`，Linux `~/.gradle/gradle.properties`）里加：

  ```properties
  systemProp.https.proxyHost=127.0.0.1
  systemProp.https.proxyPort=7890
  ```

想临时关闭镜像（比如换到能直连 Google 的网络）：把 `env.bat` / `env.sh` 里那两行注释掉，
并删除或改名用户目录的 `.gradle/init.gradle` 即可。

**Q：Windows 构建时报 `Could not close incremental caches ... different roots`？**
A：这是 Kotlin 增量编译在 **Pub 缓存在 C:、工程在 D:** 时的已知问题，
不是课程代码错误。仓库里的 `setup-example.bat`、`run-example.bat`、`build-apk.bat`
以及每个 `exampleN\run-emulator.bat` 都会调用 `common\fix-kotlin-cache.bat`，
自动向 `android\gradle.properties` 追加：

```properties
kotlin.compiler.execution.strategy=in-process
kotlin.incremental=false
```

如果之前已经产生了损坏的缓存，先执行一次 `flutter clean`（或直接删除
`exampleN\build` 目录），再重新运行即可。

**Q：模拟器硬件加速不可用？**
A：
- Windows：进 BIOS 开启 `VT-x`（Intel）或 `SVM`（AMD）；还可在"启用或关闭 Windows 功能"中打开 **Hyper-V** 或 **Windows Hypervisor Platform**。
- Linux：确认 `/dev/kvm` 可用，并把当前用户加入 `kvm` 组（见上文）。

**Q：Chrome 跑不起来 / 想换浏览器？**
A：
- Windows：编辑 `example1\run-chrome.bat`，把 `-d chrome` 改成 `-d edge`。
- Linux：安装 Chrome/Chromium，必要时设置 `CHROME_EXECUTABLE`（见上文）。
