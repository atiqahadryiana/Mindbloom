import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/models/wellness_models.dart';
import 'package:mindbloom/state/wellness_store.dart';

void main() {
  group('WellnessStore tasks v2', () {
    test('updateTask modifies priority, due date, and optional reminder',
        () async {
      final now = DateTime(2026, 12, 27, 10, 0);
      final tomorrow = DateTime(2026, 12, 28, 18, 30);
      final store = WellnessStore(
        storage: MemoryWellnessStorage(),
        nowProvider: () => now,
      );
      await store.load();

      store.addTask(title: 'Draft lab report', priority: TaskPriority.gentle);
      final id = store.tasks.first.id;

      store.updateTask(
        id: id,
        title: 'Finish lab report intro',
        priority: TaskPriority.important,
        deadline: tomorrow,
        reminderTime: tomorrow,
      );

      final updated = store.tasks.first;
      expect(updated.title, 'Finish lab report intro');
      expect(updated.priority, TaskPriority.important);
      expect(updated.deadline, tomorrow);
      expect(updated.reminderTime, tomorrow);
      expect(store.tasksForDay(tomorrow).length, 1);

      store.updateTask(
        id: id,
        title: 'Finish lab report intro',
        priority: TaskPriority.focus,
        clearReminder: true,
        clearDeadline: true,
      );
      expect(store.tasks.first.reminderTime, isNull);
      expect(store.tasks.first.deadline, isNull);
      expect(store.tasksForDay(tomorrow), isEmpty);
    });
  });

  group('TasksPage v2 UI', () {
    testWidgets('adds task with priority, due date and reminder, and filters',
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

      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byTooltip('Add with due date, priority or reminder'),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Task title'),
        'Submit ethics form',
      );
      await tester.tap(find.text('Important').last);
      await tester.tap(find.text('Tomorrow'));
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add task'));
      await tester.pumpAndSettle();

      expect(find.text('Submit ethics form'), findsOneWidget);
      expect(find.text('Tomorrow'), findsOneWidget);
      expect(find.text('18:00'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Submit ethics form'), findsNothing);
    });

    testWidgets('breaks down a task dynamically into a gentle step',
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

      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Too overwhelmed? Break down a task'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Task'),
        'Capstone slides',
      );
      await tester.tap(find.text('Add the first gentle step'));
      await tester.pumpAndSettle();

      expect(find.text('Open "Capstone slides" for 2 minutes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
