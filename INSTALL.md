# 安装与环境准备

> 零基础学员只需要做两件事：
> 1. 下载 3 个软件包
> 2. 跑一个脚本（JDK 17 会自动装）

---

## 一、下载这 3 个东西

| # | 名称 | 官方下载 | 推荐解压位置 |
|---|------|---------|-----------|
| 1 | Android SDK（命令行工具） | <https://developer.android.com/studio#command-line-tools-only> | 解压后整体放入 `D:\Android\Sdk\cmdline-tools\` 下 |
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

## 二、跑这一个脚本

打开 `cmd`：

```cmd
cd /d D:\Projects\Misc\AnyTest\flutter_vibe_examples
common\bootstrap.bat
```

它会自动完成：

1. ✅ **JDK 17 检测/装入**（已装就跳过，没有就下载 Temurin 17 到 `D:\Android\jdk-17`，约 190MB）
2. ✅ 修正 cmdline-tools 内部目录结构（要求 `latest/bin/sdkmanager.bat`）
3. ✅ 接受 Android SDK 许可协议（无需手动输入 y）
4. ✅ 安装 Android 平台 34、构建工具 34.0.0、模拟器系统镜像
5. ✅ 创建名为 `flutter_avd` 的模拟器
6. ✅ 启用 Flutter Web 支持
7. ✅ 跑 `flutter doctor` 验证

**首次运行约 5~15 分钟**（含 JDK 下载），取决于网速。

如果看到最后一行是 `Setup succeeded!`，就完成了。

## 三、验证

```cmd
call common\env.bat
flutter doctor
```

期望看到 `[✓]` 至少出现在：Flutter、Android toolchain、Chrome。

## 四、常见问题

**Q：解压 Flutter SDK 时提示"路径太长"？**
A：用 7-Zip。Windows 自带资源管理器对深层路径有限制。

**Q：`bootstrap.bat` 第 1 步下载卡住？**
A：通常是网络问题。可以手动下载 JDK 17：
1. 到 <https://adoptium.net/temurin/releases/?version=17> 下 Windows x64 `.zip`
2. 解压到 `D:\Android\jdk-17\`
3. 重新跑 `common\bootstrap.bat`

**Q：`flutter doctor` 报 `Unable to locate Android SDK`？**
A：检查 `common\env.bat` 中 `ANDROID_HOME` 是否指向正确的 SDK 目录；然后重新 `call common\env.bat`。

**Q：bootstrap.bat 中第 4 步下载组件特别慢？**
A：可以配置 Maven / Google 镜像。国内推荐把仓库地址改为阿里云。修改 `~/.gradle/init.gradle`（不存在就创建）：

```gradle
allprojects {
    repositories {
        maven { url 'https://maven.aliyun.com/repository/google' }
        maven { url 'https://maven.aliyun.com/repository/public' }
        google()
        mavenCentral()
    }
}
```

**Q：模拟器硬件加速不可用？**
A：进 BIOS 开启 `VT-x`（Intel）或 `SVM`（AMD）。Windows 上还可在"启用或关闭 Windows 功能"中打开 **Hyper-V** 或 **Windows Hypervisor Platform**。

**Q：不想用 Chrome，想用 Edge？**
A：编辑 `example1\run-chrome.bat`，把 `-d chrome` 改成 `-d edge` 即可。