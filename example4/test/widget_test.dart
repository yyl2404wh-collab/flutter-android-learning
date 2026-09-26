// 课程 4 的测试：验证"AI 服务"的三种行为（成功/空描述/必然失败）。
// 模拟的 AI 有随机性，所以测试里用 failureRate 把结果控制住。

import 'package:flutter_test/flutter_test.dart';

import 'package:example4/ai_service.dart';

void main() {
  test('描述不为空且不失败时，能拿到一张 data URL 图片', () async {
    final String url = await AiImageService.generate(
      '星空下的蓝色小屋',
      failureRate: 0, // 测试里让它必成功
    );

    // 返回值应该是网页 <img> 能直接用的 data URL
    expect(url.startsWith('data:image/svg+xml;base64,'), isTrue);
  });

  test('空描述会抛出异常，并且原因说得清楚', () async {
    expect(
      () => AiImageService.generate('   ', failureRate: 0),
      throwsA(isA<AiGenerateException>()),
    );
  });

  test('服务器出错时会抛出异常（failure 状态的来源）', () async {
    expect(
      () => AiImageService.generate('一只猫', failureRate: 1), // 必失败
      throwsA(isA<AiGenerateException>()),
    );
  });
}
