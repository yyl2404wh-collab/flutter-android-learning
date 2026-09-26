// 课程 6 的测试：WebView 在测试环境跑不起来，验证提示页正常。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:example6/main.dart';

void main() {
  testWidgets('WebView 提示页可以正常显示', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WebViewOnlyPage()));

    expect(find.text('课程 6 · 状态同步'), findsOneWidget);
    expect(find.textContaining('Android 模拟器'), findsOneWidget);
    expect(find.textContaining('run-emulator.bat'), findsOneWidget);
  });
}
