# common 目录

集中存放本工作区所有案例共用的脚本与说明。Windows 使用 `.bat`，Linux / macOS 使用 `.sh`，两边功能一一对应。

## 文件

| 文件 | 用途 |
|------|------|
| `env.bat` / `env.sh` | 把 Flutter / Android 工具加入当前 shell 的 PATH，并设置 `ANDROID_HOME` / `FLUTTER_HOME`；同时设置国内镜像 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` 与 `PUB_HOSTED_URL=https://pub.flutter-io.cn` |
| `bootstrap.bat` / `bootstrap.sh` | 安装与检查 Flutter、Android SDK 和模拟器。Windows 版检测到 Android 34 平台、构建工具及现有 `flutter_avd` 时，会跳过未使用的 Android 34 系统镜像下载；首次创建该模拟器时仍会安装镜像。 |
| `find-java.sh` | Linux / macOS 辅助脚本：查找 JDK 17+，把 `JAVA_HOME` 输出到 stdout（优先较小的主版本，如 17 / 21） |
| `install-jdk.sh` | Linux / macOS 辅助脚本：找不到 JDK 17+ 时自动下载 Temurin 17 到 `~/Android/jdk-17` |
| `fix-cmdline-tools.sh` | Linux / macOS 辅助脚本：把 `cmdline-tools/*` 整理成 `cmdline-tools/latest/` 布局 |
| `prefetch-gradle.ps1` | Windows 辅助脚本：直连 `services.gradle.org` 不可用时，把 Flutter 模板所需的 Gradle 发行包从腾讯云/华为云镜像预取到用户 Gradle 缓存（不修改工程文件） |
| `fix-kotlin-cache.bat` | Windows 辅助脚本：向 `android\gradle.properties` 追加 `kotlin.incremental=false` 等规避项，解决 Pub 缓存在 C:、工程在 D: 时的 Kotlin 增量缓存错误（由 setup/run/build 自动调用） |
| `show-doctor.ps1` | Windows 辅助脚本：运行 `flutter doctor`，把 Chrome / Visual Studio / 桌面工具链等**可选**项显示为 `[!]` 而不是红色 `[X]` |
| `doctor.bat` / `show-doctor.sh` | 友好版 `flutter doctor`：可选检查显示为 `[!]`，只有 Android toolchain 必须通过 |
| `gradle/init.gradle` | 全局 Gradle 初始化脚本（Aliyun 镜像前置），由 bootstrap 拷贝到用户 Gradle 目录（Windows `%USERPROFILE%\.gradle\init.gradle`，Linux `~/.gradle/init.gradle`）；改镜像请改这里，不要改用户目录那份 |
| `setup-example.bat` / `.sh` | 用 `flutter create` 生成 `android/` 等平台目录，并恢复本目录预设的源码 |
| `start-emulator.bat` / `.sh` | 一键启动 Android 模拟器（支持 `--list` 查看） |
| `run-example.bat` / `.sh` | 在指定案例工程上执行 `flutter run` |
| `build-apk.bat` / `.sh` | 构建 Debug / Release APK，输出到 `build/app/outputs/flutter-apk/` |
| `list-devices.bat` / `.sh` | 同时列出 AVD、adb 设备、`flutter devices` |
| `clean-example.bat` / `.sh` | 删除 `android/`、`build/` 等生成的中间文件，把工程还原为初始（仅源码）状态；无参数清全部，或指定 `exampleN`（`--list` 仅预览） |

> Windows 下所有 `.bat` 文件相互独立，但都依赖 `env.bat` 设置工具路径。在同一 cmd 会话中执行：
>
> ```cmd
> call common\env.bat
> common\start-emulator.bat
> ```
>
> Linux 下同理，但必须用 `source` 才能让环境变量留在当前 shell：
>
> ```bash
> source common/env.sh
> bash common/start-emulator.sh
> ```

## 调用约定

- 第一个参数是“工程目录”。缺省时默认为当前目录 `.`。
- 之后的参数会透传给 `flutter run` 或 `flutter build apk`。
- 路径可以是相对路径（相对当前 shell 工作目录）或绝对路径。

## 路径约定（默认）

Windows 默认路径写在 `common\env.bat` 顶部：

```bat
set "_FLUTTER_HOME=D:\Android\FlutterSDK"
set "_ANDROID_HOME=D:\Android\Sdk"
```

Linux / macOS 默认路径为 `~/Android/FlutterSDK` 与 `~/Android/Sdk`。如实际位置不同，可在运行脚本前覆盖：

```bash
export VIBE_FLUTTER_HOME="$HOME/Android/FlutterSDK"
export VIBE_ANDROID_HOME="$HOME/Android/Sdk"
```

JDK 由 `find-java.sh` 自动探测；也可以用 `export VIBE_JDK_HOME=/path/to/jdk` 指定。
