// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';

/// Shared spacing and responsive page gutters for SkillBridge AI.
abstract final class SbSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double xxxxl = 40;

  static const double cardInset = 14;
  static const double fieldLabelGap = 6;
  static const double navInset = 6;
  static const double navItemVerticalInset = 6;
  static const double statusHorizontalInset = 9;
  static const double statusVerticalInset = 5;

  /// Keeps compact layouts readable without changing the regular 24 px gutter.
  static double pageHorizontalForWidth(double width) =>
      width < 360 ? lg : xxl;

  static double pageHorizontalOf(BuildContext context) =>
      pageHorizontalForWidth(MediaQuery.sizeOf(context).width);

  static EdgeInsets pagePadding(
    BuildContext context, {
    required double top,
    required double bottom,
  }) {
    final horizontal = pageHorizontalOf(context);
    return EdgeInsets.fromLTRB(horizontal, top, horizontal, bottom);
  }
}
