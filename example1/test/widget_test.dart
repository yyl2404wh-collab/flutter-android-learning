// 一个最简单的 Flutter 界面测试：验证"点 + 数字会加一"。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:example1/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // 把整个应用跑起来
    await tester.pumpWidget(const MyApp());

    // 一开始数字应该是 0
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // 找到 + 按钮并点它
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // 现在数字应该是 1
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
