# 课程 2 ｜ UI 即对话

## 目标

学会**用一句自然语言改界面**，并且靠 **Hot Reload**（热重载）马上验证：

做一个"加强版计数器"：
- 点 `+` 加一、点 `-` 减一、点 `归零` 清零
- 点下方的彩色圆点可以换主题色

> 课程 1 里的计数器是 `flutter create` 自动生成的；
> 这次是我们自己描述出来的界面。

> **Linux 用户**：下文 `.bat` 命令换成同名 `.sh`，例如
> `common\setup-example.bat example2` → `bash common/setup-example.sh example2`，
> `example2\run-emulator.bat` → `bash example2/run-emulator.sh`。

## 在开始之前

确认你已经完成了[课程 1](../example1/README.md)（环境已跑通）。

## 一步一步做

### 第 1 步：初始化本案例工程

```cmd
common\setup-example.bat example2
```

### 第 2 步：运行

模拟器（需要先开机，见课程 1）：

```cmd
example2\run-emulator.bat
```

或者 Chrome（不需要模拟器）：

```cmd
example2\run-chrome.bat
```

看到"课程 2 · 我的计数器"、一个大数字 `0`、三个按钮和四个彩色圆点，
✅ **课程 2 启动成功**。

### 第 3 步：体验 Hot Reload

打开 `lib\main.dart`，随便改一个能看到的地方，比如把

```dart
fontSize: 72,
```

改成 `fontSize: 100,`，然后**保存**（Ctrl+S）。

不需要重启，界面上的数字立刻变大了——这就是 Hot Reload。

## 这个工程长什么样

```
example2\
├── lib\main.dart           ← 全部界面代码都在这一个文件里（带中文注释）
├── test\widget_test.dart   ← 自动化小测试（可选阅读）
└── pubspec.yaml            ← 项目配置
```

## 代码里最重要的三个词

| 词 | 意思 |
|----|------|
| `StatefulWidget` | "我的内容会变"的组件（计数器就是这种） |
| `setState` | "数据变了，请刷新界面"的开关 |
| `build` | 描述"界面长什么样"的地方，每次刷新都会重新执行 |

## Vibe Coding 练习

打开 `lib\main.dart`，把下面的需求逐条发给 AI，**每改一条就保存看效果**：

> "让数字不能小于 0，减一按钮在 0 的时候变灰"

> "把顶栏标题改成'我练习的第 2 课'，并在右上角加一个问号图标"

> "点一下数字本身也能加一"

> "数字每超过 10，就显示一行文字'厉害！'"

> "把四个圆点改成一行下拉框（下拉菜单）来选颜色"

最后一条有点难——做完你会发现：**Prompt 描述得越具体，AI 改得越准**。

## 常见问题

**Q：保存后界面没变化？**
A：确认运行的 cmd 窗口还开着，且保存的是正在运行的这个项目；控制台里应出现 `Performing hot reload...` 字样。

**Q：改坏了，界面一片红/白？**
A：这是学习的一部分。把报错信息整段复制给 AI："我改完后报这个错：……，帮我修复"。Hot Reload 改不动的结构改动会自动 Hot Restart。

**Q：接下来学什么？**
A：进入 [example3](../example3/README.md)——把一整个网页装进你的 App（WebView）。
