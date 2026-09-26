import 'package:flutter/material.dart';

// 程序入口：电脑从这里开始执行你的应用
void main() {
  // runApp：把界面"挂"到屏幕上
  runApp(const MyApp());
}

/// 应用的根组件（组件 = 界面上的一块积木）
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // build：描述"这块积木长什么样"
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // fromSeed：从一个"种子颜色"自动生成整套配色。
        // 试着把 deepPurple 改成 green，保存（Ctrl+S）看看界面怎么变——
        // 这就是 Hot Reload（热重载），改代码不用重启应用。
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

/// 首页：会变的界面要用 StatefulWidget（有状态的组件）
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // 标题文字。final 表示"出生之后不再改"
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // 计数器当前的数字（这就是"状态"：会变的数据）
  int _counter = 0;

  void _incrementCounter() {
    // setState 的意思是："我改数据了，请重新刷新界面"。
    // 如果直接写 _counter++ 而不包 setState，界面不会变。
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 每次调用 setState 后，build 会重新执行一遍
    return Scaffold(
      appBar: AppBar(
        // 顶栏颜色跟主题走。试试直接改成 Colors.amber 再热重载？
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        // Center：把孩子放在正中间
        child: Column(
          // Column：把一排孩子从上到下排。
          // mainAxisAlignment 让它们在这条竖线上居中分布。
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      // 右下角悬浮的 + 按钮
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
