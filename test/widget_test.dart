import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/auth/auth_repository.dart';
import 'package:mindbloom/main.dart';

void main() {
  testWidgets('shows unauthenticated login screen',
      (WidgetTester tester) async {
    await tester
        .pumpWidget(MindBloomApp(authRepository: LocalAuthRepository()));
    await tester.pump();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
  });
}
