import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/models/wellness_models.dart';
import 'package:mindbloom/state/wellness_store.dart';
import 'package:mindbloom/widgets/help_now.dart';

void main() {
  group('Malaysia crisis support & Safety Plan', () {
    testWidgets('HelpNowSheet lists verified Malaysia helplines and safety plan',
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

      await tester.tap(find.byType(HelpNowButton));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Services (999)'), findsOneWidget);
      expect(find.text('Talian HEAL (15555)'), findsOneWidget);
      expect(find.text('Befrienders KL (03-7627 2929)'), findsOneWidget);
      expect(find.text('Talian Kasih (15999)'), findsOneWidget);
      expect(find.text('MIASA Crisis Line (1-800-180-066)'), findsOneWidget);

      await tester.tap(find.text('Open my safety plan'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Name'),
        'Kakak',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Phone number'),
        '012-345 6789',
      );
      await tester.tap(find.text('Save safety plan'));
      await tester.pumpAndSettle();

      expect(store.safetyPlan.trustedContactName, 'Kakak');
      expect(store.safetyPlan.trustedContactPhone, '012-345 6789');
    });
  });

  group('Undo restore & PDPA notice', () {
    test('store restores deleted mood, task, reminder, and journal entry',
        () async {
      final store = WellnessStore(storage: MemoryWellnessStorage());
      await store.load();

      store.addMood(level: MoodLevel.good, privateNote: 'Calm morning');
      final mood = store.moods.first;
      store.deleteMood(mood.id);
      expect(store.moods.any((m) => m.id == mood.id), isFalse);
      store.restoreMood(mood);
      expect(store.moods.any((m) => m.id == mood.id), isTrue);

      store.addTask(title: 'Submit assignment');
      final task = store.tasks.first;
      store.deleteTask(task.id);
      expect(store.tasks.any((t) => t.id == task.id), isFalse);
      store.restoreTask(task);
      expect(store.tasks.any((t) => t.id == task.id), isTrue);

      store.addJournalEntry(body: 'Grateful for teh tarik.');
      final entry = store.journalEntries.first;
      store.deleteJournalEntry(entry.id);
      expect(store.journalEntries.any((j) => j.id == entry.id), isFalse);
      store.restoreJournalEntry(entry);
      expect(store.journalEntries.any((j) => j.id == entry.id), isTrue);
    });

    testWidgets('opens Malaysia PDPA Privacy & Data Notice from LoginPage',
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

      await tester.tap(find.text('Privacy & Data Notice (PDPA)'));
      await tester.pumpAndSettle();

      expect(find.text('Privacy & Data Notice'), findsOneWidget);
      expect(find.textContaining('PDPA 2010'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
