// 课程 3 的冒烟测试。
// 注意：测试环境里没有真正的 WebView，所以只测"提示页"能正常显示。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:example3/main.dart';

void main() {
  testWidgets('WebView 提示页可以正常显示', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WebViewOnlyPage()));

    // 页面标题和引导文字应该在
    expect(find.text('课程 3 · WebView 即封装'), findsOneWidget);
    expect(find.textContaining('Android 模拟器'), findsOneWidget);
    expect(find.textContaining('run-emulator.bat'), findsOneWidget);
  });
}
