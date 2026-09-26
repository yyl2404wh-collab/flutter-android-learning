// 课程 2 的冒烟测试：验证计数器点一下会加一。

import 'package:flutter_test/flutter_test.dart';

import 'package:example2/main.dart';

void main() {
  testWidgets('点"加一"后数字从 0 变成 1', (WidgetTester tester) async {
    // 把整个应用跑起来
    await tester.pumpWidget(const MyApp());

    // 一开始应该是 0
    expect(find.text('0'), findsOneWidget);

    // 找到"加一"按钮并点它
    await tester.tap(find.text('加一'));
    await tester.pump();

    // 现在应该是 1
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('点"归零"后数字恢复 0', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // 先按两次"加一"
    await tester.tap(find.text('加一'));
    await tester.pump();
    await tester.tap(find.text('加一'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    // 再按"归零"
    await tester.tap(find.text('归零'));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
  });
}
