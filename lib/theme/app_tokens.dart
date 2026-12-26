import 'package:flutter/widgets.dart';

class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(20, 20, 20, 32);
  static const EdgeInsets cardPadding = EdgeInsets.all(16);
}

class AppRadii {
  const AppRadii._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius hero = BorderRadius.circular(xl);
  static final BorderRadius input = BorderRadius.circular(md);
}

class AppBreakpoints {
  const AppBreakpoints._();

  static const double compactPhone = 360;
  static const double tablet = 760;
  static const double contentMaxWidth = 760;
  static const double authMaxWidth = 440;
}

class AppSizes {
  const AppSizes._();

  static const double minTouchTarget = 48;
}
