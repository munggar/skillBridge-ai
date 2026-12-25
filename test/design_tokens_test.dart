import 'package:flutter_test/flutter_test.dart';

import 'package:skillbridge_flutter/features/shared/design_tokens.dart';

void main() {
  group('SbSpacing', () {
    test('exposes the documented spacing scale', () {
      expect(SbSpacing.xs, 4);
      expect(SbSpacing.sm, 8);
      expect(SbSpacing.md, 12);
      expect(SbSpacing.lg, 16);
      expect(SbSpacing.xl, 20);
      expect(SbSpacing.xxl, 24);
      expect(SbSpacing.xxxl, 32);
      expect(SbSpacing.xxxxl, 40);
    });

    test('uses a compact page gutter only below 360 logical pixels', () {
      expect(SbSpacing.pageHorizontalForWidth(320), 16);
      expect(SbSpacing.pageHorizontalForWidth(359), 16);
      expect(SbSpacing.pageHorizontalForWidth(360), 24);
      expect(SbSpacing.pageHorizontalForWidth(390), 24);
      expect(SbSpacing.pageHorizontalForWidth(1440), 24);
    });
  });
}
