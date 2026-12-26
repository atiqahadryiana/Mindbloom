import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/state/wellness_store.dart';
import 'package:mindbloom/theme/app_theme.dart';
import 'package:mindbloom/theme/app_theme_controller.dart';
import 'package:mindbloom/widgets/help_now.dart';

Future<WellnessStore> _makeStore() async {
  final store = WellnessStore(storage: MemoryWellnessStorage());
  await store.load();
  return store;
}

double _relativeLuminance(Color color) {
  double channel(double value) =>
      value <= 0.03928 ? value / 12.92 : math.pow((value + 0.055) / 1.055, 2.4).toDouble();

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final brightest = math.max(l1, l2);
  final darkest = math.min(l1, l2);
  return (brightest + 0.05) / (darkest + 0.05);
}

void main() {
  group('Design system & themes', () {
    test('default theme keeps MindBloom pink identity', () {
      final controller = AppThemeController();
      expect(controller.value.name, 'MindBloom Pink');
      expect(controller.themeMode, ThemeMode.system);
      controller.dispose();
    });

    test('AppThemeController notifies on theme mode changes', () {
      final controller = AppThemeController();
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setThemeMode(ThemeMode.dark);
      expect(controller.themeMode, ThemeMode.dark);
      expect(notifications, 1);

      controller.setThemeMode(ThemeMode.dark);
      expect(notifications, 1);
      controller.dispose();
    });

    test('light and dark pink themes meet WCAG AA contrast', () {
      final pink = AppThemeController.themes.first;
      for (final theme in [buildLightTheme(pink), buildDarkTheme(pink)]) {
        final s = theme.colorScheme;
        expect(_contrastRatio(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(s.onSurface, s.surface), greaterThanOrEqualTo(4.5));
        expect(
          _contrastRatio(s.onSurfaceVariant, s.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(s.onPrimaryContainer, s.primaryContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(s.onErrorContainer, s.errorContainer),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });

  group('Global Get help now & responsiveness', () {
    testWidgets('LoginPage displays HelpNowButton and opens placeholder sheet',
        (tester) async {
      final store = await _makeStore();
      await tester.pumpWidget(
        MindBloomApp(
          authRepository: LocalAuthRepository(),
          wellnessStore: store,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HelpNowButton), findsOneWidget);
      await tester.tap(find.byType(HelpNowButton));
      await tester.pumpAndSettle();

      expect(find.textContaining('You deserve support'), findsOneWidget);
      expect(find.textContaining('Talian HEAL'), findsOneWidget);
    });

    testWidgets('HomePage and pushed More pages keep Get help now accessible',
        (tester) async {
      final store = await _makeStore();
      await tester.pumpWidget(
        MindBloomApp(
          authRepository: LocalAuthRepository(),
          wellnessStore: store,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue without an account'));
      await tester.pumpAndSettle();
      expect(find.byType(HelpNowButton), findsOneWidget);

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile & appearance'));
      await tester.pumpAndSettle();
      expect(find.byType(HelpNowButton), findsOneWidget);
      expect(find.text('Day streak'), findsNothing);
      expect(find.text('Display mode'), findsOneWidget);
    });

    testWidgets('renders without overflow on narrow phone with enlarged text',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = await _makeStore();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.6),
          ),
          child: MindBloomApp(
            authRepository: LocalAuthRepository(),
            wellnessStore: store,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders tablet landscape layout cleanly', (tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = await _makeStore();
      await tester.pumpWidget(
        MindBloomApp(
          authRepository: LocalAuthRepository(),
          wellnessStore: store,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue without an account'));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
