# AGENTS.md ｜ 给 AI 编程助手的工作说明

> 本文件面向 **AI 编程助手（Agent）**：你被打开在这个仓库时，请先通读本文件，
> 再开始任何工作。人向学员的说明在 [`README.md`](./README.md)（课程路线图）和
> [`TASKS.md`](./TASKS.md)（任务卡）；本文件只需你（Agent）遵守。

## 这个仓库是什么

面向**零编程经验**学员的 Flutter + 安卓 Vibe Coding 教程，共 7 个独立 Flutter 工程：

```
vibe_flutter\
├── README.md / INSTALL.md / TASKS.md / AGENTS.md   ← 全局文档
├── common\          ← 所有案例共享的脚本（下文详解，学员也直接用它）
├── example1\        ← 课程 1：环境与空项目（默认计数器 Demo）
├── example2\        ← 课程 2：加强版计数器（纯 Flutter）
├── example3\        ← 课程 3：WebView 双向通信
├── example4\        ← 课程 4：模拟 AI 文生图（加载/失败/成功状态）
├── example5\        ← 课程 5：WebGL 打砖块（游戏循环）
├── example6\        ← 课程 6：WebGL 接水果（状态同步）
└── example7\        ← 课程 7：WebGL 五子棋（规则裁判，毕业课）
```

### 单个 exampleN 的固定结构（7 个案例必须保持一致）

| 文件 | 性质 | 说明 |
|------|------|------|
| `lib/main.dart`（example4 另有 `lib/ai_service.dart`） | **源码** | 课程 3~7 的 Flutter 侧只做"外壳" |
| `assets/html/index.html` | **源码**（仅 3~7） | 网页场景；5~7 的游戏画面/逻辑全在这里（WebGL + JS） |
| `test/widget_test.dart` | **源码** | WebView 案例只测 `WebViewOnlyPage` 提示页，不 pump 整个 App |
| `pubspec.yaml`、`analysis_options.yaml`、`.gitignore`、`README.md` | **源码** | 课程 3~7 需在 pubspec 登记 `assets/html/`，依赖 `webview_flutter: ^4.10.0` |
| `run-emulator.bat`、`run-chrome.bat` | **源码** | 每例一对，内容除头注释的 exampleN 外完全一致 |
| `android/`、`web/`、`.dart_tool/`、`build/`、`.idea/`、`*.iml` | **生成物** | 由 `common\setup-example.bat` 生成，`.gitignore` 已排除。**禁止手工编辑或提交**，除下文"本机构建问题"一处例外 |

## 环境与工具链（Agent 必须走 common\ 脚本）

本机（Windows）路径约定见 `common\env.bat` 顶部：

- Flutter SDK：`D:\Android\FlutterSDK`
- Android SDK：`D:\Android\Sdk`
- JDK 17：自动探测，或 `D:\Android\jdk-17`

学员手动下载的只有两项（其余由 `bootstrap.bat` 自动处理）：Android 命令行工具（`D:\Android\Sdk\cmdline-tools\`）、Flutter SDK（`D:\Android\FlutterSDK`）。Chrome 可选。完整步骤见 [`INSTALL.md`](./INSTALL.md)。

**关键规则：任何 flutter/adb/emulator 命令前，必须先让当前 cmd 会话加载环境。**
两种等价做法：

```cmd
:: 做法一：先加载，再干活（推荐，同一窗口内只需一次）
call common\env.bat
flutter analyze

:: 做法二：单条命令里串起来
cmd /c "cd exampleN && call ..\common\env.bat >nul && flutter analyze"
```

### common\ 脚本速查

| 脚本 | 用途 |
|------|------|
| `env.bat` | 把 Flutter/Android/JDK 加入当前会话 PATH（总是 `call`，总是 exit 0） |
| `setup-example.bat exampleN` | 在 `exampleN\` 内跑 `flutter create --platforms=android,web .` + `flutter pub get`；**已存在文件一律不动**，只补齐缺失的平台目录 |
| `start-emulator.bat` | 启动 `flutter_avd` 模拟器（已在运行则跳过） |
| `run-example.bat <目录>` | 在指定目录跑 `flutter run` |
| `build-apk.bat <目录>` | 构建 Debug/Release APK |
| `list-devices.bat` | 列出 AVD / adb / flutter devices |
| `clean-example.bat [exampleN]` | 删除 `android/` `build/` 等生成目录、把工程还原为初始源码状态；无参清全部，`--list` 仅预览 |

### 本机已知问题（重要）

1. **Kotlin 守护进程崩溃**：首次构建含 WebView 插件的工程时，`webview_flutter_android:compileDebugKotlin` 可能报
   `Could not close incremental caches ... PersistentMapImpl`。这是本机环境问题，不是代码问题。
   **解法**：在目标工程 `android\gradle.properties`（生成目录，允许作为例外修改）追加：

   ```properties
   kotlin.compiler.execution.strategy=in-process
   kotlin.incremental=false
   ```

   当前 example2~7 的 `android\gradle.properties` 已含此规避项；若 `android\` 被重新生成而构建再次报上述错误，按此重加即可。
   **现已自动化**：`common\fix-kotlin-cache.bat` 会在 `setup-example.bat`、`run-example.bat`、
   `build-apk.bat` 以及每个 `exampleN\run-emulator.bat` 中被调用，自动追加上述两行。
   典型触发条件是 Pub 缓存在 C:、工程在 D:（报错含 `this and base files have different roots`）。

> **还原工程到初始状态**：`common\clean-example.bat [exampleN]` 会删掉
> `android/` `build/` 等全部生成物（保留 `lib/ test/ assets/ pubspec.yaml`
> 等源码），需要时用 `common\setup-example.bat [exampleN]` 重新生成即可。
> 注意清理后 `android\gradle.properties` 的 Kotlin 规避项会一并消失，按上条重加。

2. **WebView API**：本机解析的 `webview_flutter` 版本要求命名参数 `WebViewWidget(controller: ...)`，不要写成位置参数。

### Agent 在本机启动/运行示例的要点（Windows，重要）

本机 shell 是 PowerShell；Agent 要"开一个独立窗口跑 `flutter run`"时，**必须用 PowerShell 的 `Start-Process`**，不要用 `cmd /c "start \"title\" cmd /k \"...\""` —— 后者在本机会报 `系统找不到指定的路径`（start 的标题/引号解析有坑，已实测失败）。

- **先生成平台目录**：example 目录只签入源码（`lib/ assets/ test/ pubspec.yaml`），不含 `android/`。首次运行前必须先：
  ```cmd
  call common\setup-example.bat example3
  ```
  否则 `flutter run` 会报 `AndroidManifest.xml could not be found`。
- **可靠的运行命令**（已实测可用，独立窗口 + 日志）：
  ```powershell
  powershell -NoProfile -Command "Start-Process cmd -ArgumentList '/k', 'cd /d D:\Projects\Misc\AnyTest\vibe_flutter\example3 && call ..\common\env.bat >nul && call ..\common\fix-kotlin-cache.bat \"%CD%\" >nul && flutter pub get && flutter run -d emulator-5554 > D:\Projects\Misc\AnyTest\vibe_flutter\example3_run.log 2>&1'"
  ```
  - `run-example.bat` 的**第一个位置参数是工程目录**。直接写 `run-example.bat -d emulator-5554` 会把 `-d` 当成工程目录而报错；传裸 `.` 还会触发 cmd 语法错误 `此时不应有 .`。要么 `run-example.bat example3 -d emulator-5554`（从仓库根），要么像上面那样直接调 `flutter` 命令绕过它。
  - 日志写文件后可用 `Get-Content <log> -Tail N` 轮询进度；前台 Activity 用 `adb -s emulator-5554 shell dumpsys window | findstr mCurrentFocus` 确认。
- **PowerShell 外层会先做变量展开**：在 `powershell -Command "..."` 的引号串里写 `$var`/`$_` 会被外层提前求值（变成空），导致脚本逻辑错乱。命令里尽量不写 PowerShell 变量，改用 cmd/adb 原生命令做检查。
- 模拟器用 `common\start-emulator.bat`（非阻塞，已运行则跳过）；首次启动慢，等 `adb devices` 出现 `emulator-5554 device` 再 `flutter run`。

## 验证命令（改完任何代码，按需跑这些）

在目标工程目录内：

```cmd
call ..\common\env.bat >nul
flutter analyze    :: 必须无 issue
flutter test       :: 必须全部通过
flutter build apk --debug    :: 涉及 android/ 依赖或首次生成后跑，验证完整链路
```

改动 `assets/html/index.html`（内联 JS）时，Dart 分析覆盖不到，需提取 `<script>` 块做语法校验：

```powershell
# 用 Node 检查内联 JS 语法（Node 已安装）
$html = Get-Content "<工程>\assets\html\index.html" -Raw -Encoding UTF8
$js = [regex]::Match($html, '(?s)<script>(.*?)</script>').Groups[1].Value
Set-Content "$env:TEMP\check.js" -Value $js -Encoding UTF8
node --check "$env:TEMP\check.js"
```

> WebView 游戏的**实际手感/渲染只能由人在模拟器上验收**；Agent 完成代码级验证后，
> 应在答复中明确告知用户"请在模拟器上运行 `exampleN\run-emulator.bat` 做最终验收"。

## 编辑红线（违反会直接破坏课程）

1. **所有 `.bat` / `.ps1` 保持纯 ASCII**：注释、echo 文案一律英文。
   中文注释会导致 cmd 控制台运行失败（代码页问题）。这是本仓库最硬的规则。
2. **源码注释用浅显中文**：`lib/*.dart`、`assets/html/*.html`（含 JS）、
   `test/*.dart` 面向零基础学员，注释要口语化、讲"为什么"，允许教学式冗长。
3. **不动 `common\` 脚本**，除非用户明确要求；动了必须同步更新 `common\README.md`。
4. **不动生成目录**（`android/ web/ .dart_tool/ build/ .idea/`），唯一例外是上文
   Kotlin 规避项所在的 `android\gradle.properties`。
5. **行为变更必须同步文档**：改了课程内容/玩法/流程，要检查并更新：
   - 主 `README.md`（路线图表、约定、目录结构）
   - 对应 `exampleN\README.md`（步骤、工程结构、常见问题）
   - `TASKS.md`（任务卡是否仍然成立）
6. **保持 7 个案例的架构一致**：课程 3~7 的模式是
   "WebView 加载 `assets/html/index.html` 主场景 + `vibeBridge` JS 通道 + Flutter 外壳"。
   `kIsWeb` 为 true 时显示 `WebViewOnlyPage` 提示页（Chrome 和测试环境都会走到它）。
7. **JS 事件协议**：网页 → Flutter 统一发 JSON 文本
   （`{"event":"score","value":30}` 这类），Dart 侧 `jsonDecode` 后按 `event` 分发；
   Flutter → 网页用 `runJavaScript('函数名()')`。新增数据就新增事件类型，不要发明第二种协议。

## 典型工作流示例

学员说"帮我在 example6 里加一个金色星星道具"，推荐步骤：

1. 读 `example6\README.md` 和 `lib/main.dart`、`assets/html/index.html` 相关段落；
2. 给出方案（改哪个文件、加哪些数据结构和事件）等用户确认；
3. 修改源码（中文注释、与现有风格一致）；
4. 按上文跑 `flutter analyze` + `flutter test`（必要时 `flutter build apk --debug`）+
   JS 语法校验；
5. 提示用户上模拟器做手感验收；
6. 若行为变化影响文档（新事件、新 UI），同步 `example6\README.md`，必要时更新 `TASKS.md` 的任务卡。
