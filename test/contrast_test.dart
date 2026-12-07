import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palette_studio/contrast.dart';

void main() {
  test('black on white exceeds AA thresholds and is symmetric', () {
    const a = Color(0xFF000000);
    const b = Color(0xFFFFFFFF);
    final ratio = contrastRatio(a, b);

    expect(ratio, greaterThan(20));
    expect(contrastRatio(b, a), closeTo(ratio, 1e-9));
    expect(meetsAaBody(a, b), isTrue);
    expect(meetsAaLarge(a, b), isTrue);
    expect(formatContrastRatio(ratio), '21.00 : 1');
    expect(hexOf(a), '#000000');
    expect(hexOf(b), '#FFFFFF');
  });

  test('low-contrast pair fails AA body and large checks', () {
    const fg = Color(0xFF777777);
    const bg = Color(0xFF888888);
    final ratio = contrastRatio(fg, bg);

    expect(ratio, lessThan(aaLargeContrast));
    expect(meetsAaBody(fg, bg), isFalse);
    expect(meetsAaLarge(fg, bg), isFalse);
  });

  test('mid gray on white passes large text but fails body text', () {
    const fg = Color(0xFF949494);
    const bg = Color(0xFFFFFFFF);
    final ratio = contrastRatio(fg, bg);

    expect(ratio, greaterThanOrEqualTo(aaLargeContrast));
    expect(ratio, lessThan(aaBodyContrast));
    expect(meetsAaLarge(fg, bg), isTrue);
    expect(meetsAaBody(fg, bg), isFalse);
  });

  test('tryParseHex accepts RGB, RRGGBB, and AARRGGBB forms', () {
    expect(tryParseHex('#ABC'), const Color(0xFFAABBCC));
    expect(tryParseHex('112233'), const Color(0xFF112233));
    expect(tryParseHex('#FF0000FF'), const Color(0xFF0000FF));
    expect(tryParseHex('not-a-color'), isNull);
    expect(tryParseHex('#'), isNull);
  });

  test('formatContrastRatio clamps fraction digits', () {
    expect(formatContrastRatio(4.5, fractionDigits: 0), '5 : 1');
    expect(formatContrastRatio(4.5678, fractionDigits: 3), '4.568 : 1');
  });
}
