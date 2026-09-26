// 课程 2 ｜ UI 即对话
//
// 这是一个"加强版计数器"，比课程 1 的默认 Demo 多了三样东西：
//   1. 三个按钮：加一（+）、减一（-）、归零
//   2. 四个彩色圆点：点一下换主题色
//   3. 一个大数字：会跟着主题色变色
//
// 玩法：把你想改的地方用一句中文描述给 AI，
// 改完保存 → Hot Reload 自动刷新，马上看到效果。

import 'package:flutter/material.dart';

void main() {
  // runApp：把我们的界面"挂"到屏幕上，程序从这里开始
  runApp(const MyApp());
}

/// 应用的根组件：只负责主题和首页路由
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '课程 2 · UI 即对话',
      theme: ThemeData(
        // fromSeed：从一个"种子颜色"自动生成整套配色
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const CounterPage(),
    );
  }
}

/// 计数器页面：内容会变化，所以用 StatefulWidget（有状态的组件）
class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  // ====== 这里存放"会变的数据"（界面全靠它们刷新） ======

  int _count = 0;      // 当前数字
  int _colorIndex = 0; // 当前选中的主题色（对应下面 _themeColors 的下标）

  // 主题色备选列表：点圆点就换一个
  static const List<Color> _themeColors = [
    Colors.indigo,   // 靛蓝
    Colors.pink,     // 粉红
    Colors.green,    // 绿
    Colors.orange,   // 橙
  ];

  // ====== 三个"会变"的操作：改动数据后必须调用 setState ======

  void _add() {
    setState(() {
      // setState 的意思是："我改数据了，请重新刷新界面"
      _count = _count + 1;
    });
  }

  void _subtract() {
    setState(() {
      _count = _count - 1;
    });
  }

  void _reset() {
    setState(() {
      _count = 0;
    });
  }

  void _pickColor(int index) {
    setState(() {
      _colorIndex = index;
    });
  }

  // ====== 界面长什么样，全写在 build 里 ======

  @override
  Widget build(BuildContext context) {
    // 当前主题色
    final Color mainColor = _themeColors[_colorIndex];

    return Scaffold(
      // 顶栏
      appBar: AppBar(
        backgroundColor: mainColor,
        foregroundColor: Colors.white,
        title: const Text('课程 2 · 我的计数器'),
      ),

      // 主体：垂直排列
      body: Center(
        child: Column(
          // 让孩子们在垂直方向上居中分布
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 提示文字
            const Text('你已经按了这么多次按钮：'),

            const SizedBox(height: 16), // 纯粹空一点距离

            // 大数字
            Text(
              '$_count',
              style: TextStyle(
                fontSize: 72,        // 字号
                fontWeight: FontWeight.bold,
                color: mainColor,    // 跟着主题色变
              ),
            ),

            const SizedBox(height: 24),

            // 一排彩色圆点（换主题色用）
            Row(
              // 水平居中
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _themeColors.length; i++)
                  _colorDot(index: i, color: _themeColors[i]),
              ],
            ),
          ],
        ),
      ),

      // 底部一排操作按钮
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // 减一按钮
            OutlinedButton.icon(
              onPressed: _subtract,
              icon: const Icon(Icons.remove),
              label: const Text('减一'),
            ),

            // 归零按钮
            TextButton(
              onPressed: _reset,
              child: const Text('归零'),
            ),

            // 加一按钮
            FilledButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: const Text('加一'),
            ),
          ],
        ),
      ),
    );
  }

  /// 生成一个可点击的圆点；选中的那个会带一圈白边
  Widget _colorDot({required int index, required Color color}) {
    final bool selected = index == _colorIndex;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GestureDetector(
        onTap: () => _pickColor(index),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Colors.black : Colors.transparent,
              width: 3,
            ),
          ),
        ),
      ),
    );
  }
}
