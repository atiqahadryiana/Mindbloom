import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/features/mood/mood_analytics.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/models/wellness_models.dart';
import 'package:mindbloom/state/wellness_store.dart';

void main() {
  group('MoodAnalytics', () {
    final today = DateTime(2026, 12, 27, 15, 0);

    test('weeklySeries aligns exactly 7 days ending today and averages scores',
        () {
      final entries = [
        MoodEntry(
          id: '1',
          createdAt: DateTime(2026, 12, 27, 9, 0),
          level: MoodLevel.great,
        ),
        MoodEntry(
          id: '2',
          createdAt: DateTime(2026, 12, 27, 14, 0),
          level: MoodLevel.okay,
        ),
        MoodEntry(
          id: '3',
          createdAt: DateTime(2026, 12, 25, 11, 0),
          level: MoodLevel.low,
        ),
      ];

      final series = MoodAnalytics.weeklySeries(entries, today);
      expect(series.length, 7);
      expect(series.first.date, DateTime(2026, 12, 21));
      expect(series.last.date, DateTime(2026, 12, 27));
      expect(series.last.count, 2);
      expect(series.last.averageScore, 4.0);
      expect(series[4].latestMood, MoodLevel.low);
      expect(series[0].hasEntries, isFalse);
    });

    test('monthlySeries returns 30 days ending today', () {
      final series = MoodAnalytics.monthlySeries(const [], today);
      expect(series.length, 30);
      expect(series.last.date, DateTime(2026, 12, 27));
      expect(series.first.date, DateTime(2026, 11, 28));
    });

    test('topTags and gentleSummary remain supportive and non-diagnostic', () {
      final entries = [
        MoodEntry(
          id: '1',
          createdAt: today,
          level: MoodLevel.good,
          tags: const ['Sleep', 'Friends'],
        ),
        MoodEntry(
          id: '2',
          createdAt: today.subtract(const Duration(days: 1)),
          level: MoodLevel.okay,
          tags: const ['Sleep'],
        ),
      ];

      final tags = MoodAnalytics.topTags(entries);
      expect(tags.first.key, 'Sleep');
      expect(tags.first.value, 2);

      final summary = MoodAnalytics.gentleSummary(entries, isMonthly: false);
      expect(summary, contains('2 check-ins'));
      expect(summary, contains('Sleep'));
      expect(summary, contains('not a diagnosis'));
    });

    test('updateMood edits existing entry level, tags, and private note',
        () async {
      final store = WellnessStore(storage: MemoryWellnessStorage());
      await store.load();

      store.addMood(level: MoodLevel.okay, privateNote: 'Original note');
      final id = store.moods.first.id;

      store.updateMood(
        id: id,
        level: MoodLevel.great,
        tags: const ['Friends'],
        privateNote: 'Updated note',
      );

      expect(store.moods.first.level, MoodLevel.great);
      expect(store.moods.first.tags, contains('Friends'));
      expect(store.moods.first.privateNote, 'Updated note');
    });
  });

  group('MoodTracker UI', () {
    testWidgets('saves note/tag, shows in history, and toggles week/month',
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

      await tester.tap(find.text('Mood'));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Mood: Good'));
      await tester.tap(find.text('Rest'));
      await tester.enterText(
        find.byType(TextField),
        'Took a quiet walk after class.',
      );
      await tester.tap(find.text('Save check-in'));
      await tester.pumpAndSettle();

      expect(find.text('Took a quiet walk after class.'), findsOneWidget);

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(find.text('Last 30 days'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
