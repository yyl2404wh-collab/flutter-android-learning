// 课程 5 ｜ 游戏循环：WebGL 打砖块（雏形）
//
// 整个游戏画面是用 **WebGL** 画的，跑在 WebView 里（assets/html/index.html）：
//   - 网页里的 JS 每秒执行 60 次"更新 + 重画"，这就是【游戏循环】
//   - 挡板跟着手指移动，点一下屏幕把球打出去
//   - 左上角 HUD 显示 FPS，让你亲眼验证帧率
//
// Flutter 侧这次非常薄：只负责"把这块游戏屏幕装进 App"。
// 课程 6 才会把分数、生命值从游戏里"同步"回 Flutter 界面。

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}

/// 应用根组件
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '课程 5 · WebGL 打砖块',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
      ),
      home: const GamePage(),
      // 关掉右上角的 debug 角标，游戏画面更干净
      debugShowCheckedModeBanner: false,
    );
  }
}

/// 游戏页：WebView + 游戏网页
class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  WebViewController? _controller;

  // 游戏所在的本地网页
  static const String _pagePath = 'assets/html/index.html';

  @override
  void initState() {
    super.initState();

    // Chrome 里没有 WebView，显示提示页
    if (kIsWeb) return;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset(_pagePath);
  }

  /// 改完游戏网页后，点右上角"刷新"重新加载（HTML 没有热重载）
  void _reload() {
    _controller?.reload();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const WebViewOnlyPage();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF17202E),
        foregroundColor: Colors.white,
        title: const Text('课程 5 · WebGL 打砖块'),
        actions: [
          IconButton(
            tooltip: '重新加载游戏',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      // 让游戏占满整块屏幕
      body: WebViewWidget(controller: _controller!),
    );
  }
}

/// "需要 WebView"的提示页（Chrome / 测试环境显示）
class WebViewOnlyPage extends StatelessWidget {
  const WebViewOnlyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('课程 5 · WebGL 打砖块')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone_android, size: 72),
              const SizedBox(height: 16),
              const Text(
                '游戏画面是 WebGL + WebView，\n'
                '请在 Android 模拟器或真机上运行：',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              SelectableText(
                'example5\\run-emulator.bat',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
