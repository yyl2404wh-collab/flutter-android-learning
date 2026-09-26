// 一个"假的" AI 画图服务。
//
// 真正的 AI 接口需要注册账号、拿 API Key、按次收费，
// 对课程来说太麻烦。这里用"随机等待 2~4 秒 + 按概率失败"来模拟：
//   - 等 2~4 秒        → 模拟网络请求很慢（异步）
//   - 25% 概率抛异常   → 模拟服务器出错（失败状态）
//   - 成功时返回图片   → 一张根据你的描述"算"出来的 SVG 画
//
// 学完本课后，把 generate() 里的模拟部分换成真正的 HTTP 请求，
// 界面代码一行都不用改——这就是"服务"和"界面"分开写的好处。

import 'dart:convert';
import 'dart:math';

/// AI 生成失败时抛出的异常
class AiGenerateException implements Exception {
  final String reason;

  AiGenerateException(this.reason);

  @override
  String toString() => 'AI 生成失败：$reason';
}

/// AI 画图服务（模拟版）
class AiImageService {
  static final Random _random = Random();

  /// 根据"文字描述"生成一张图片。
  ///
  /// 返回值是一个图片的 data URL（用 Base64 把图片内容直接写在字符串里），
  /// 网页里把它塞给 <img> 的 src 就能显示。
  ///
  /// [failureRate] 失败概率（0~1），课程里用它演示"失败状态"。
  static Future<String> generate(String prompt, {double failureRate = 0.25}) async {
    // 模拟网络延迟：随机等 2~4 秒
    await Future<void>.delayed(Duration(seconds: 2 + _random.nextInt(3)));

    // 输入检查
    if (prompt.trim().isEmpty) {
      throw AiGenerateException('描述不能为空，请先输入想画的内容');
    }

    // 模拟服务器出错
    if (_random.nextDouble() < failureRate) {
      throw AiGenerateException('服务器繁忙，请点按钮重试');
    }

    // 成功：按描述"画"一张图
    return _drawPicture(prompt);
  }

  /// 按描述的内容画一张 SVG 图（返回 data URL）。
  ///
  /// SVG 是一种"用文字描述图形"的图片格式，
  /// 我们用描述文字算出几个数字（颜色、位置），每次的结果都不太一样。
  static String _drawPicture(String prompt) {
    // 用描述算出一个"种子"数字：同样的描述 → 同样的风格底色
    final int seed = prompt.hashCode & 0x7fffffff;

    // 从种子推出一组颜色（保证是好看的颜色，这里写死了几组）
    const List<List<int>> palettes = [
      [30, 60, 114], [114, 30, 60], [30, 114, 66],
      [96, 55, 96], [7, 89, 92], [92, 64, 7],
    ];
    final List<int> base = palettes[seed % palettes.length];
    final Random rng = Random(seed);

    // 随机生成几个彩色圆圈（模拟"AI 生成的艺术构图"）
    final StringBuffer shapes = StringBuffer();
    for (var i = 0; i < 12; i++) {
      final int cx = rng.nextInt(400);
      final int cy = rng.nextInt(300);
      final int r = 15 + rng.nextInt(70);
      final int alpha = 30 + rng.nextInt(120);
      shapes.write('<circle cx="$cx" cy="$cy" r="$r" '
          'fill="rgba(255,255,255,$alpha)"/>');
    }

    // SVG 图片本体：渐变背景 + 一堆半透明圆
    final String svg = '<svg xmlns="http://www.w3.org/2000/svg" '
        'width="400" height="300" viewBox="0 0 400 300">'
        '<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1">'
        '<stop offset="0" stop-color="rgb(${base[0]},${base[1]},${base[2]})"/>'
        '<stop offset="1" stop-color="rgb(${255 - base[0]},${255 - base[1]},${255 - base[2]})"/>'
        '</linearGradient></defs>'
        '<rect width="400" height="300" fill="url(#g)"/>'
        '$shapes'
        '</svg>';

    // 转成 data URL：网页里的 <img> 直接就能用
    final String base64 = base64Encode(utf8.encode(svg));
    return 'data:image/svg+xml;base64,$base64';
  }
}
