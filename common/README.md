# common 目录

集中存放本工作区所有案例共用的脚本与说明。

## 文件

| 文件 | 用途 |
|------|------|
| `env.bat` | 把 Flutter / Android 工具加入当前 cmd 会话 PATH，并设置 `ANDROID_HOME` / `FLUTTER_HOME`；同时设置国内镜像 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` 与 `PUB_HOSTED_URL=https://pub.flutter-io.cn` |
| `gradle/init.gradle` | 全局 Gradle 初始化脚本（Aliyun 镜像前置），由 `bootstrap.bat` 拷贝到 `%USERPROFILE%\.gradle\init.gradle`；改镜像请改这里，不要改用户目录那份 |
| `setup-example.bat` | 用 `flutter create` 生成 `android/` 等平台目录，并恢复本目录预设的源码 |
| `start-emulator.bat` | 一键启动 Android 模拟器（支持 `--list` 查看） |
| `run-example.bat` | 在指定案例工程上执行 `flutter run` |
| `build-apk.bat` | 构建 Debug / Release APK，输出到 `build\app\outputs\flutter-apk\` |
| `list-devices.bat` | 同时列出 AVD、adb 设备、`flutter devices` |
| `clean-example.bat` | 删除 `android/`、`build/` 等生成的中间文件，把工程还原为初始（仅源码）状态；无参数清全部，或指定 `exampleN`（`--list` 仅预览） |

> 所有 `.bat` 文件相互独立，但都依赖 `env.bat` 设置工具路径。在同一 cmd 会话中执行：
>
> ```cmd
> call common\env.bat
> common\start-emulator.bat
> ```

## 调用约定

- 第一个参数是“工程目录”。缺省时默认为当前目录 `.`。
- 之后的参数会透传给 `flutter run` 或 `flutter build apk`。
- 路径可以是相对路径（相对当前 cmd 工作目录）或绝对路径。

## 路径约定（默认）

如实际安装位置不同，请修改 `common\env.bat` 顶部的：

```bat
set "_FLUTTER_HOME=D:\flutter"
set "_ANDROID_HOME=D:\Android\Sdk"
```