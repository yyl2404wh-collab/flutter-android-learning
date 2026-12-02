// 课程 7 ｜ 单机棋牌：WebGL 五子棋
//
// 一个可以完整游玩、能分胜负的游戏：
//   - 棋盘和棋子由网页里的 WebGL 绘制（主场景 = WebView）
//   - 规则裁判也在网页里：落子后自动检查"五连"，出现即判胜
//   - Flutter 负责外围界面：顶栏显示轮到谁/第几手、胜负弹窗、再来一局
//
// 双方通信（和课程 6 一样，JSON 事件）：
//   网页 → Flutter： {"event":"turn","player":2,"moves":5}   该白方落子了
//                   {"event":"win","player":1,"moves":23}     黑方五连胜出
//   Flutter → 网页： resetGame()  重开一局
//
// 这套"网页管玩法 + Flutter 管界面"的架构，
// 就是你完成 7 节课后手里的通用"游戏开发模板"。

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
      title: '课程 7 · WebGL 五子棋',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
      ),
      home: const GomokuPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// 五子棋页面
class GomokuPage extends StatefulWidget {
  const GomokuPage({super.key});

  @override
  State<GomokuPage> createState() => _GomokuPageState();
}

class _GomokuPageState extends State<GomokuPage> {
  // ====== 从棋局同步过来的数据 ======
  int _currentPlayer = 1;   // 该谁落子：1 = 黑方，2 = 白方
  int _moves = 0;           // 已经下了几手
  int _winner = 0;          // 胜者：0 = 还没分出，1 = 黑，2 = 白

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
        // 棋局每有变化（落子 / 分胜负），这里都会收到一条 JSON
        onMessageReceived: (JavaScriptMessage message) {
          _onGameEvent(message.message);
        },
      )
      ..loadFlutterAsset(_pagePath);
  }

  /// 处理棋局事件，更新顶栏和弹窗
  void _onGameEvent(String raw) {
    try {
      final Map<String, dynamic> event = jsonDecode(raw);
      final String type = event['event'] as String;

      switch (type) {
        case 'turn': // 一步棋落定，轮到下一个人
          setState(() {
            _currentPlayer = (event['player'] as num).toInt();
            _moves = (event['moves'] as num).toInt();
          });
        case 'win': // 有人五连了
          setState(() {
            _winner = (event['player'] as num).toInt();
            _moves = (event['moves'] as num).toInt();
          });
          _showWinDialog();
        default:
          break;
      }
    } catch (_) {
      // 消息格式不对就忽略，界面绝不崩
    }
  }

  /// 胜负弹窗：宣布赢家 + 再来一局
  void _showWinDialog() {
    final String who = _winner == 1 ? '黑方' : '白方';
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('$who获胜！'),
          content: Text('本局共 $_moves 手。'),
          actions: [
            TextButton(
              onPressed: () {
                _restartGame();
                Navigator.of(dialogContext).pop();
              },
              child: const Text('再来一局'),
            ),
          ],
        );
      },
    );
  }

  /// 两边都要重置：网页清棋盘，Flutter 清顶栏里的胜负和手数。
  void _restartGame() {
    setState(() {
      _currentPlayer = 1;
      _moves = 0;
      _winner = 0;
    });
    _controller?.runJavaScript('resetGame()');
  }

  /// 顶栏标题：随棋局状态变化
  String get _titleText {
    if (_winner != 0) return '${_winner == 1 ? "黑方" : "白方"}获胜 · 共 $_moves 手';
    if (_moves == 0) return '五子棋 · 黑方先行';
    return '第 ${_moves + 1} 手 · 轮到${_currentPlayer == 1 ? "黑方" : "白方"}';
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const WebViewOnlyPage();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2F23),
        foregroundColor: Colors.white,
        title: Text(_titleText, style: const TextStyle(fontSize: 17)),
        actions: [
          // 顶栏放两个"当前执子方"的圆点：黑先白后，一眼看出该谁下
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _stoneDot(Colors.black, _currentPlayer == 1 && _winner == 0),
                const SizedBox(width: 6),
                _stoneDot(Colors.white, _currentPlayer == 2 && _winner == 0),
              ],
            ),
          ),
          IconButton(
            tooltip: '重新加载棋盘',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _currentPlayer = 1;
                _moves = 0;
                _winner = 0;
              });
              _controller?.reload();
            },
          ),
        ],
      ),
      body: WebViewWidget(controller: _controller!),
      // 右下角：手动认输/重开按钮
      floatingActionButton: FloatingActionButton.extended(
        tooltip: '清空棋盘，重开一局',
        icon: const Icon(Icons.restart_alt),
        label: const Text('重开'),
        onPressed: _restartGame,
      ),
    );
  }

  /// 一颗棋子样式的圆点；[active] 为 true 时加一圈金边
  Widget _stoneDot(Color color, bool active) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: active ? Colors.amber : Colors.white24,
          width: active ? 3 : 1,
        ),
      ),
    );
  }
}

/// "需要 WebView"的提示页（Chrome / 测试环境显示）
class WebViewOnlyPage extends StatelessWidget {
  const WebViewOnlyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('课程 7 · WebGL 五子棋')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone_android, size: 72),
              const SizedBox(height: 16),
              const Text(
                '棋盘是 WebGL + WebView，\n'
                '请在 Android 模拟器或真机上运行：',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              SelectableText(
                'example7\\run-emulator.bat',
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
