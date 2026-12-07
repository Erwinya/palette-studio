# Palette Studio

Build color palettes, tune hue, check WCAG-ish contrast, and export HEX values.

Flutter desktop/mobile demo.

## Status

Complete: contrast helpers, accessible studio UI, lint config, unit tests, and CI. CI workflow included.

Contrast checks use WCAG-ish thresholds: `aaBodyContrast` (`4.5:1`) for AA body text and `aaLargeContrast` (`3.0:1`) for AA large text. Use `meetsAaBody` / `meetsAaLarge`, `formatContrastRatio`, and `tryParseHex` from `contrast.dart`.

## Setup

```powershell
flutter pub get
flutter run
```

## Test

```powershell
flutter analyze
flutter test
```

## Module

```dart
import 'package:palette_studio/contrast.dart';

final ratio = contrastRatio(Colors.black, Colors.white);
final passesBody = meetsAaBody(Colors.black, Colors.white);
final hex = hexOf(Colors.teal);
final parsed = tryParseHex('#245B4A');
```

## License

MIT
