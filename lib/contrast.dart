import 'dart:math' as math;

import 'package:flutter/material.dart';

/// WCAG 2.x AA contrast thresholds for normal and large text.
const double aaBodyContrast = 4.5;
const double aaLargeContrast = 3.0;

double relativeLuminance(Color color) {
  double channel(double c) {
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = channel(color.r);
  final g = channel(color.g);
  final b = channel(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double contrastRatio(Color a, Color b) {
  final l1 = relativeLuminance(a);
  final l2 = relativeLuminance(b);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

bool meetsAaBody(Color foreground, Color background) {
  return contrastRatio(foreground, background) >= aaBodyContrast;
}

bool meetsAaLarge(Color foreground, Color background) {
  return contrastRatio(foreground, background) >= aaLargeContrast;
}

String formatContrastRatio(double ratio, {int fractionDigits = 2}) {
  final clampedDigits = fractionDigits.clamp(0, 6);
  return '${ratio.toStringAsFixed(clampedDigits)} : 1';
}

String hexOf(Color color) {
  final hex = color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
  return '#${hex.toUpperCase()}';
}

/// Parses `#RGB`, `#RRGGBB`, or `#AARRGGBB` (optional leading `#`).
Color? tryParseHex(String input) {
  var value = input.trim();
  if (value.startsWith('#')) {
    value = value.substring(1);
  }
  if (value.length == 3) {
    value = value.split('').map((c) => '$c$c').join();
  }
  if (value.length == 6) {
    value = 'FF$value';
  }
  if (value.length != 8) {
    return null;
  }
  final parsed = int.tryParse(value, radix: 16);
  if (parsed == null) {
    return null;
  }
  return Color(parsed);
}
