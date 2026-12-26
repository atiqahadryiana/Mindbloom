import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/state/wellness_store.dart';
import 'package:mindbloom/widgets/help_now.dart';

void main() {
  group('Journal persistence', () {
    test('saves, searches, and deletes journal entries across reloads',
        () async {
      final storage = MemoryWellnessStorage();
      final store1 = WellnessStore(storage: storage);
      await store1.load();

      store1.addJournalEntry(
        body: 'Grateful for a quiet cup of tea after my exam.',
        prompt: 'What brought you calm today?',
      );
      await Future<void>.delayed(Duration.zero);

      final store2 = WellnessStore(storage: storage);
      await store2.load();
      expect(store2.journalEntries.length, 1);
      expect(
        store2.journalEntries.first.body,
        contains('quiet cup of tea'),
      );

      store2.deleteJournalEntry(store2.journalEntries.first.id);
      expect(store2.journalEntries, isEmpty);
    });
  });

  group('Guided breathing & Journal UI', () {
    testWidgets('opens guided breathing from Home and runs start/pause/reset',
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

      await tester.tap(find.text('Breathe'));
      await tester.pumpAndSettle();

      expect(find.byType(HelpNowButton), findsOneWidget);
      expect(find.text('Box 4-4-4-4'), findsOneWidget);
      expect(find.text('4-7-8 Rest'), findsOneWidget);
      expect(find.text('Gentle 4-6'), findsOneWidget);

      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(find.text('Breathe in'), findsOneWidget);

      await tester.tap(find.text('Pause'));
      await tester.pump();
      expect(find.text('Start'), findsOneWidget);

      await tester.tap(find.byTooltip('Reset breathing exercise'));
      await tester.pump();
      expect(find.textContaining('Ready'), findsOneWidget);
    });

    testWidgets('opens journal from Home, saves entry, and filters by search',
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

      await tester.tap(find.text('Journal'));
      await tester.pumpAndSettle();

      expect(find.byType(HelpNowButton), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Your reflection'),
        'Finished reading chapter two and took a walk.',
      );
      await tester.tap(find.text('Save reflection'));
      await tester.pumpAndSettle();

      expect(
        find.text('Finished reading chapter two and took a walk.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextField, 'Search reflections'),
        'unmatched',
      );
      await tester.pumpAndSettle();
      expect(find.text('No reflections match that search.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
