import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_controller.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/models/wellness_models.dart';
import 'package:mindbloom/security/app_lock_service.dart';
import 'package:mindbloom/state/wellness_store.dart';
import 'package:mindbloom/widgets/help_now.dart';

void main() {
  group('AppLockService & privacy', () {
    test('validates, hashes, and verifies PIN with salt', () {
      expect(AppLockService.isValidPin('123'), isFalse);
      expect(AppLockService.isValidPin('12ab'), isFalse);
      expect(AppLockService.isValidPin('1234'), isTrue);
      expect(AppLockService.isValidPin('123456'), isTrue);

      final salt = AppLockService.generateSalt();
      final hash = AppLockService.hashPin('2580', salt);

      expect(
        AppLockService.verifyPin(pin: '2580', salt: salt, expectedHash: hash),
        isTrue,
      );
      expect(
        AppLockService.verifyPin(pin: '9999', salt: salt, expectedHash: hash),
        isFalse,
      );
    });

    test('exportJson omits pinSalt and pinHash secrets', () async {
      final store = WellnessStore(storage: MemoryWellnessStorage());
      await store.load();
      store.addMood(level: MoodLevel.good);
      expect(store.enableAppLock('4321'), isTrue);

      final exported = jsonDecode(store.exportJson()) as Map<String, dynamic>;
      expect(exported.containsKey('pinHash'), isFalse);
      expect(exported.containsKey('pinSalt'), isFalse);
      expect((exported['moods'] as List).isNotEmpty, isTrue);
    });

    test('AuthController tracks explicit guest mode and signs out cleanly',
        () async {
      final controller = AuthController(LocalAuthRepository());
      await Future<void>.delayed(Duration.zero);

      controller.continueAsGuest();
      expect(controller.status, AuthStatus.authenticated);
      expect(controller.isGuest, isTrue);

      await controller.signOut();
      expect(controller.status, AuthStatus.unauthenticated);
      expect(controller.isGuest, isFalse);
      controller.dispose();
    });
  });

  group('Privacy & App Lock UI', () {
    testWidgets(
        'enables PIN lock, locks app, keeps HelpNow visible, and unlocks',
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

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile & appearance'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('App lock (PIN)'),
        200,
      );
      await tester.tap(find.text('Enable'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'New PIN'),
        '1357',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Confirm PIN'),
        '1357',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Enable'));
      await tester.pumpAndSettle();

      expect(store.isAppLockEnabled, isTrue);

      await tester.tap(find.text('Lock app now'));
      await tester.pumpAndSettle();

      expect(find.text('MindBloom is locked'), findsOneWidget);
      expect(find.byType(HelpNowButton), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'PIN'), '0000');
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(
        find.text('That PIN does not match. Please try again.'),
        findsOneWidget,
      );

      await tester.enterText(find.widgetWithText(TextField, 'PIN'), '1357');
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.text('MindBloom is locked'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('exports JSON and deletes all local data after confirmation',
        (tester) async {
      final store = WellnessStore(storage: MemoryWellnessStorage());
      await store.load();
      store.addJournalEntry(body: 'Private reflection test');

      await tester.pumpWidget(
        MindBloomApp(
          authRepository: LocalAuthRepository(),
          wellnessStore: store,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue without an account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile & appearance'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Export my data'), 200);
      await tester.tap(find.text('Export my data'));
      await tester.pumpAndSettle();
      expect(find.text('Export my data (JSON)'), findsOneWidget);
      expect(find.textContaining('Private reflection test'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Delete all local data'), 200);
      await tester.tap(find.text('Delete all local data'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete all data'));
      await tester.pumpAndSettle();

      expect(store.moods, isEmpty);
      expect(store.tasks, isEmpty);
      expect(store.journalEntries, isEmpty);
    });
  });
}
