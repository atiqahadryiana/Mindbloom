import 'package:flutter/material.dart';
import 'app_palette.dart';

class SoftAppTheme {
  const SoftAppTheme({
    required this.name,
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.primaryTint,
    required this.darkPrimaryContainer,
  });

  final String name;
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color primaryTint;
  final Color darkPrimaryContainer;
}

class AppThemeController extends ValueNotifier<SoftAppTheme> {
  AppThemeController({
    SoftAppTheme? initialTheme,
    ThemeMode initialThemeMode = ThemeMode.system,
  })  : _themeMode = initialThemeMode,
        super(initialTheme ?? themes.first);

  ThemeMode _themeMode;
  ThemeMode get themeMode => _themeMode;

  static const List<SoftAppTheme> themes = [
    SoftAppTheme(
      name: 'MindBloom Pink',
      primary: MindBloomPalette.primary,
      primaryDark: MindBloomPalette.primaryDark,
      primaryLight: MindBloomPalette.primaryLight,
      primaryTint: MindBloomPalette.primaryTint,
      darkPrimaryContainer: Color(0xFF4E2635),
    ),
    SoftAppTheme(
      name: 'Sage Soft',
      primary: Color(0xFF4F7B5C),
      primaryDark: Color(0xFF2D4B36),
      primaryLight: Color(0xFFAED1B6),
      primaryTint: Color(0xFFE5F3E8),
      darkPrimaryContainer: Color(0xFF263E2E),
    ),
    SoftAppTheme(
      name: 'Powder Blue',
      primary: Color(0xFF4B7194),
      primaryDark: Color(0xFF274259),
      primaryLight: Color(0xFFA9C4DE),
      primaryTint: Color(0xFFE6F0F8),
      darkPrimaryContainer: Color(0xFF22374A),
    ),
    SoftAppTheme(
      name: 'Soft Blush',
      primary: Color(0xFFA65774),
      primaryDark: Color(0xFF632B40),
      primaryLight: Color(0xFFE8B7C6),
      primaryTint: Color(0xFFF8E8EE),
      darkPrimaryContainer: Color(0xFF4B2734),
    ),
    SoftAppTheme(
      name: 'Dusty Amber',
      primary: Color(0xFF94612B),
      primaryDark: Color(0xFF563414),
      primaryLight: Color(0xFFD9A86C),
      primaryTint: Color(0xFFF6E9D8),
      darkPrimaryContainer: Color(0xFF46301A),
    ),
  ];

  void selectTheme(SoftAppTheme theme) {
    if (value.name == theme.name) {
      return;
    }
    value = theme;
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
  }
}

class AppThemeScope extends InheritedNotifier<AppThemeController> {
  const AppThemeScope({
    super.key,
    required AppThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppThemeScope>();
    assert(scope != null, 'AppThemeScope not found in context');
    return scope!.notifier!;
  }
}
