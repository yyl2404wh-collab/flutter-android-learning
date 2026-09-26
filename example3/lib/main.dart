// 课程 3 ｜ WebView 即封装
//
// WebView = 装在 App 里的"迷你浏览器"。
// 本课把一个本地网页（assets/html/index.html）装进 App，并让两边能对话：
//
//   网页 → Flutter ：网页按钮调用 vibeBridge.postMessage(...)
//                   Flutter 在 addJavaScriptChannel 里收到，弹出 SnackBar
//   Flutter → 网页 ：Flutter 调用 runJavaScript('flashFromFlutter()')
//                   网页里的 JS 函数被立即执行
//
// 注意：WebView 只能在安卓（/iOS）设备上运行。
// 在 Chrome 里跑会看到一页友好的提示（见文件底部的 WebViewOnlyPage）。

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
      title: '课程 3 · WebView 即封装',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const WebViewPage(),
    );
  }
}

/// 主页面：一整块 WebView
class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  // 网页控制器：加载网页、执行 JS、接收消息都靠它
  // 为空表示"当前平台没有 WebView"（比如在 Chrome 里）
  WebViewController? _controller;

  // 要加载的本地网页（已在 pubspec.yaml 里登记）
  static const String _pagePath = 'assets/html/index.html';

  // 消息通道的名字。网页里必须用同一个名字：
  //   vibeBridge.postMessage('...')
  static const String _channelName = 'vibeBridge';

  @override
  void initState() {
    super.initState();

    // kIsWeb == true 说明跑在浏览器里，WebView 用不了
    if (kIsWeb) return;

    // 创建控制器并做三件事：放开 JS、架好"传话筒"、加载本地网页
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        _channelName,
        // 网页每调用一次 postMessage，这里就会收到一次
        onMessageReceived: (JavaScriptMessage message) {
          _onWebMessage(message.message);
        },
      )
      ..loadFlutterAsset(_pagePath);
  }

  /// 收到网页发来的消息 → 弹一个 SnackBar
  void _onWebMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  /// Flutter 主动调用网页里的 JS 函数 flashFromFlutter()
  void _callWeb() {
    _controller?.runJavaScript('flashFromFlutter()');
  }

  /// 重新加载网页（改完 index.html 后用它刷新）
  void _reload() {
    _controller?.reload();
  }

  @override
  Widget build(BuildContext context) {
    // 在 Chrome 里运行：显示提示页
    if (kIsWeb) return const WebViewOnlyPage();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('课程 3 · WebView 即封装'),
        actions: [
          // 右上角"刷新"按钮：重新加载本地网页
          IconButton(
            tooltip: '重新加载网页',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      // WebViewWidget：真正把网页显示出来的组件
      body: WebViewWidget(controller: _controller!),
      // 右下角悬浮按钮：Flutter → 网页 方向的调用
      floatingActionButton: FloatingActionButton(
        tooltip: '调用网页里的 JS 函数',
        onPressed: _callWeb,
        child: const Icon(Icons.bolt),
      ),
    );
  }
}

/// "这个案例需要 WebView"的提示页（Chrome / 测试环境会显示它）
class WebViewOnlyPage extends StatelessWidget {
  const WebViewOnlyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('课程 3 · WebView 即封装')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone_android, size: 72),
              const SizedBox(height: 16),
              const Text(
                '本案例的主界面是 WebView（内嵌浏览器），\n'
                '请在 Android 模拟器或真机上运行：',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              SelectableText(
                'example3\\run-emulator.bat',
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
