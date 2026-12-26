import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/models/wellness_models.dart';
import 'package:mindbloom/state/wellness_store.dart';

void main() {
  group('WellnessStore persistence', () {
    test('persists moods, tasks, profile, and appearance across reloads',
        () async {
      final storage = MemoryWellnessStorage();
      final fixedNow = DateTime(2026, 12, 27, 10, 30);

      final store1 = WellnessStore(
        storage: storage,
        nowProvider: () => fixedNow,
      );
      await store1.load();
      store1.addMood(
        level: MoodLevel.low,
        tags: const ['Sleep'],
        privateNote: 'Need a slow morning.',
      );
      store1.addTask(
        title: 'Write outline',
        priority: TaskPriority.focus,
        deadline: fixedNow,
      );
      store1.updateProfile(
        const UserProfileData(name: 'Atiqah Adryiana', age: '20'),
      );
      store1.updateAppearance(
        themeName: 'Soft Blush',
        themeMode: ThemeMode.dark,
      );
      await Future<void>.delayed(Duration.zero);

      final store2 = WellnessStore(
        storage: storage,
        nowProvider: () => fixedNow,
      );
      await store2.load();

      expect(store2.todayMood?.level, MoodLevel.low);
      expect(store2.todayMood?.tags, contains('Sleep'));
      expect(store2.todayMood?.privateNote, 'Need a slow morning.');
      expect(store2.tasks.any((t) => t.title == 'Write outline'), isTrue);
      expect(store2.profile.firstName, 'Atiqah');
      expect(store2.themeName, 'Soft Blush');
      expect(store2.themeMode, ThemeMode.dark);
    });

    test('adapts self-care suggestion based on today mood without diagnosing',
        () async {
      final store = WellnessStore(storage: MemoryWellnessStorage());
      await store.load();

      store.addMood(level: MoodLevel.veryLow);
      expect(store.selfCareSuggestion.title, 'Take one gentle breath');

      store.addMood(level: MoodLevel.great);
      expect(store.selfCareSuggestion.title, 'Notice what helped today');
    });
  });

  group('Home daily hub', () {
    testWidgets('shows quick mood check-in, live tasks, and one suggestion',
        (tester) async {
      final store = WellnessStore(storage: MemoryWellnessStorage());
      await store.load();

      await tester.pumpWidget(
        MindBloomApp(
          authRepository: LocalAuthRepository(),
          wellnessStore: store,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue without an account'));
      await tester.pumpAndSettle();

      expect(find.text('Your calm daily hub'), findsOneWidget);
      expect(find.text('Quick mood check-in'), findsOneWidget);
      expect(find.text("Today's tasks"), findsOneWidget);
      expect(find.text('One self-care suggestion'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Quick mood check-in: Good'));
      await tester.pumpAndSettle();

      expect(store.todayMood?.level, MoodLevel.good);
      expect(find.text('Today feels good'), findsOneWidget);
      expect(find.text('Notice what helped today'), findsOneWidget);
    });
  });
}
