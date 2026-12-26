import 'package:flutter_test/flutter_test.dart';
import 'package:mindbloom/companion/companion_response_engine.dart';

void main() {
  const engine = CompanionResponseEngine();

  test('responds supportively to anxiety', () {
    final reply = engine.replyTo('I feel really anxious today');

    expect(reply.isCrisis, isFalse);
    expect(reply.text, contains('next minute'));
  });

  test('prioritizes crisis guidance over other intents', () {
    final reply = engine.replyTo('I am stressed and want to hurt myself');

    expect(reply.isCrisis, isTrue);
    expect(reply.text, contains('immediate, human support'));
  });

  test('uses a reflective fallback', () {
    final reply = engine.replyTo('Everything changed this afternoon');

    expect(reply.isCrisis, isFalse);
    expect(reply.text, contains('Tell me a little more'));
  });
}
