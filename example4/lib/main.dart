// 课程 4 ｜ AI 接入：文生图
//
// 你输入一句描述 → 点击按钮 → "AI"画一张图。
// 重点是学会处理【异步】界面的四种状态：
//
//   idle（还没开始） → loading（AI 正在画…）
//                     ├→ success（成功，图片显示在 WebView 里）
//                     └→ failure（失败，显示原因，可重试）
//
// 图片的展示区是一个 WebView（assets/html/index.html 里的网页场景），
// Flutter 通过 JS 把"状态"和"图片"推给网页，练习课程 3 学到的通信。

import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'ai_service.dart';

void main() {
  runApp(const MyApp());
}

/// 应用根组件
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '课程 4 · AI 文生图',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const AiImagePage(),
    );
  }
}

/// 页面当前处于哪种状态
enum GenStatus { idle, loading, success, failure }

class AiImagePage extends StatefulWidget {
  const AiImagePage({super.key});

  @override
  State<AiImagePage> createState() => _AiImagePageState();
}

class _AiImagePageState extends State<AiImagePage> {
  // ====== 状态数据 ======
  GenStatus _status = GenStatus.idle; // 当前状态
  String _prompt = '';                // 用户输入的描述
  String? _errorText;                 // 失败原因

  // WebView 控制器（Chrome 里为 null，用不了 WebView）
  WebViewController? _controller;

  static const String _pagePath = 'assets/html/index.html';

  @override
  void initState() {
    super.initState();
    if (kIsWeb) return;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset(_pagePath);
  }

  // ====== 核心动作：调用 AI，处理三种结果 ======

  Future<void> _startGenerate() async {
    // 收起键盘
    FocusScope.of(context).unfocus();

    // 1) 进入 loading 状态，界面转圈
    setState(() {
      _status = GenStatus.loading;
      _errorText = null;
    });
    _notifyWeb('loading', 'AI 正在画图，请稍等…');

    // 2) 发起异步请求，等它返回（成功或抛异常）
    try {
      final String imageUrl = await AiImageService.generate(_prompt);

      // 3a) 成功：把图片推给网页里的 <img>
      setState(() => _status = GenStatus.success);
      _controller?.runJavaScript('showImage(${jsonEncode(imageUrl)})');
    } on AiGenerateException catch (e) {
      // 3b) 失败：记下原因，界面给出重试机会
      setState(() {
        _status = GenStatus.failure;
        _errorText = e.reason;
      });
      _notifyWeb('error', e.reason);
    }
  }

  /// 把状态文字推给网页（练习课程 3 的 Flutter → 网页通信）
  void _notifyWeb(String state, String message) {
    _controller?.runJavaScript(
      'setStatus(${jsonEncode(state)}, ${jsonEncode(message)})',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const WebViewOnlyPage();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('课程 4 · AI 文生图'),
      ),
      body: Column(
        children: [
          // ====== 输入区 ======
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 输入框：想画什么就写什么
                Expanded(
                  child: TextField(
                    // 生成中禁用输入，防止状态混乱
                    enabled: _status != GenStatus.loading,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: '想画什么？例如：星空下的蓝色小屋',
                    ),
                    onChanged: (value) => _prompt = value,
                    onSubmitted: (_) => _startGenerate(),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  // loading 时禁止重复点击，按钮自己转圈
                  onPressed:
                      _status == GenStatus.loading ? null : _startGenerate,
                  child: _status == GenStatus.loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('生成'),
                ),
              ],
            ),
          ),

          // ====== 状态提示区：随状态变化，这是本课的重点 ======
          _buildStatusLine(),

          // ====== 展示区：WebView 里的网页场景 ======
          Expanded(child: WebViewWidget(controller: _controller!)),
        ],
      ),
    );
  }

  /// 根据当前状态返回一行提示（图标 + 文字）
  Widget _buildStatusLine() {
    switch (_status) {
      case GenStatus.idle:
        return const _StatusLine(
          icon: Icons.edit_note,
          text: '输入描述后点"生成"，AI 会画一张图给你。',
          color: Colors.grey,
        );
      case GenStatus.loading:
        return const _StatusLine(
          icon: Icons.hourglass_top,
          text: 'AI 正在画图，请稍等…（2~4 秒）',
          color: Colors.deepPurple,
        );
      case GenStatus.success:
        return const _StatusLine(
          icon: Icons.check_circle,
          text: '生成完成！下面是 AI 的"作品"。',
          color: Colors.green,
        );
      case GenStatus.failure:
        return _StatusLine(
          icon: Icons.error_outline,
          text: _errorText ?? '出错了',
          color: Colors.red,
        );
    }
  }
}

/// 一行状态提示（图标 + 文字），避免上面重复写四遍样式
class _StatusLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _StatusLine({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: color))),
        ],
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
      appBar: AppBar(title: const Text('课程 4 · AI 文生图')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone_android, size: 72),
              const SizedBox(height: 16),
              const Text(
                '本案例的图片展示区是 WebView（内嵌浏览器），\n'
                '请在 Android 模拟器或真机上运行：',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              SelectableText(
                'example4\\run-emulator.bat',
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
