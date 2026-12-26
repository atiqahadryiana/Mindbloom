import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/models/wellness_models.dart';
import 'package:mindbloom/state/wellness_store.dart';
import 'package:mindbloom/theme/mood_visuals.dart';

void main() {
  test('MoodVisuals provides cute non-empty emojis for moods, tags, priorities',
      () {
    for (final level in MoodLevel.values) {
      expect(MoodVisuals.emoji(level).isNotEmpty, isTrue);
    }
    for (final priority in TaskPriority.values) {
      expect(MoodVisuals.priorityEmoji(priority).isNotEmpty, isTrue);
    }
    expect(MoodVisuals.tagEmoji('Sleep'), isNotEmpty);
    expect(MoodVisuals.tagEmoji('Friends'), isNotEmpty);
  });

  testWidgets('Home hub renders cleanly on narrow phone and wide tablet',
      (tester) async {
    final store = WellnessStore(storage: MemoryWellnessStorage());
    await store.load();

    // Narrow phone with enlarged text
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.4),
        ),
        child: MindBloomApp(
          authRepository: LocalAuthRepository(),
          wellnessStore: store,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue without an account'));
    await tester.pumpAndSettle();
    expect(find.text('🌸'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Tablet landscape
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
