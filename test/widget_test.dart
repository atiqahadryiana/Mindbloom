import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/data/wellness_storage.dart';
import 'package:mindbloom/main.dart';
import 'package:mindbloom/state/wellness_store.dart';

void main() {
  testWidgets('shows unauthenticated login screen',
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

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
  });
}
