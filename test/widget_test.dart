import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/state/wellness_store.dart';

void main() {
  testWidgets('shows honest guest-first login screen when Firebase is unconfigured',
      (WidgetTester tester) async {
    final store = WellnessStore(storage: MemoryWellnessStorage());
    await store.load();

    await tester.pumpWidget(
      MindBloomApp(
        authRepository: LocalAuthRepository(),
        wellnessStore: store,
      ),
    );
    await tester.pump();

    expect(find.text('Welcome to MindBloom 🌸'), findsOneWidget);
    expect(find.text('Continue without an account'), findsOneWidget);
    expect(find.text('Privacy & Data Notice (PDPA)'), findsOneWidget);
    expect(find.text('Email'), findsNothing);
  });
}
