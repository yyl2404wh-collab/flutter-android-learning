// 课程 6 ｜ 状态同步：游戏在网页里，数据在 Flutter 上
//
// 游戏是"接水果"（WebView 里的 WebGL 画面）：拖动篮子接水果加分、
// 躲开炸弹（接到扣一条命，共 3 条）。课程 5 的游戏只把分数写在
// 自己的 HUD 里；本课把游戏数据"搬出来"，让 **Flutter 界面**显示：
//
//   网页（WebGL 游戏） ──vibeBridge──> Flutter（分数 / 生命值 / 游戏结束弹窗）
//   Flutter（再来一局按钮） ──runJavaScript──> 网页（restartGame() 重置游戏）
//
// 消息统一用 JSON，例如网页发来的内容长这样：
//   {"event": "score",     "value": 30}
//   {"event": "lives",     "value": 2}
//   {"event": "gameover",  "score": 120}
//
// 这样"游戏逻辑"和"界面显示"就解耦了——
// 想把分数换成图片、加个商城界面，都不用动游戏代码。

import 'dart:convert';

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
      title: '课程 6 · 状态同步',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: const GameSyncPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// 游戏 + 同步界面
class GameSyncPage extends StatefulWidget {
  const GameSyncPage({super.key});

  @override
  State<GameSyncPage> createState() => _GameSyncPageState();
}

class _GameSyncPageState extends State<GameSyncPage> {
  // ====== 从游戏同步过来的数据（谁显示？Flutter 界面！） ======
  int _score = 0;        // 分数
  int _lives = 3;        // 生命值
  bool _gameOver = false; // 游戏是否已结束

  WebViewController? _controller;

  static const String _pagePath = 'assets/html/index.html';
  static const String _channelName = 'vibeBridge';

  @override
  void initState() {
    super.initState();
    if (kIsWeb) return;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        _channelName,
        // 游戏里每发生一件事，就有一条 JSON 消息送到这里
        onMessageReceived: (JavaScriptMessage message) {
          _onGameEvent(message.message);
        },
      )
      ..loadFlutterAsset(_pagePath);
  }

  /// 解析游戏发来的 JSON 事件，更新 Flutter 侧的数据
  void _onGameEvent(String raw) {
    try {
      // JSON 文本 → Dart 的 Map
      final Map<String, dynamic> event = jsonDecode(raw);
      final String type = event['event'] as String;

      switch (type) {
        case 'score':
          setState(() => _score = (event['value'] as num).toInt());
        case 'lives':
          setState(() => _lives = (event['value'] as num).toInt());
        case 'gameover':
          // 防止游戏连发多条 gameover，弹窗只弹一次
          if (_gameOver) break;
          setState(() {
            _gameOver = true;
            _score = (event['score'] as num).toInt();
          });
          _showGameOverDialog();
        default:
          break; // 不认识的事件，直接忽略
      }
    } catch (_) {
      // 消息不是合法 JSON 就跳过，保证界面不崩
    }
  }

  /// 游戏结束弹窗：分数 + "再来一局"
  void _showGameOverDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false, // 不许点外面关掉，只能点按钮
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('游戏结束'),
          content: Text('本局得分：$_score'),
          actions: [
            TextButton(
              onPressed: () {
                // Flutter 自己的状态也要归零，不然下一局结束时不会再弹窗。
                setState(() {
                  _score = 0;
                  _lives = 3;
                  _gameOver = false;
                });
                // 再通知网页重置游戏（Flutter → 网页方向）
                _controller?.runJavaScript('restartGame()');
                Navigator.of(dialogContext).pop(); // 关掉弹窗
              },
              child: const Text('再来一局'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const WebViewOnlyPage();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF17202E),
        foregroundColor: Colors.white,
        title: Text('分数 $_score', style: const TextStyle(fontSize: 18)),
        // 生命值画在顶栏：3 颗心
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    Icons.favorite,
                    size: 18,
                    // 第 i 颗心还活着就红，没了就灰
                    color: i < _lives ? Colors.pinkAccent : Colors.white24,
                  ),
              ],
            ),
          ),
        ],
      ),
      // 游戏画面（注意：分数和生命值已经不在游戏里，在顶栏上）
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
      appBar: AppBar(title: const Text('课程 6 · 状态同步')),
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
                'example6\\run-emulator.bat',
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
