class CompanionReply {
  const CompanionReply({required this.text, this.isCrisis = false});

  final String text;
  final bool isCrisis;
}

class CompanionResponseEngine {
  const CompanionResponseEngine();

  CompanionReply replyTo(String input) {
    final message = input.trim().toLowerCase();

    if (_containsAny(message, const [
      'suicide',
      'kill myself',
      'end my life',
      'hurt myself',
      'self harm',
      'self-harm',
      'don\'t want to live',
      'do not want to live',
    ])) {
      return const CompanionReply(
        isCrisis: true,
        text:
            'I am really glad you told me. You deserve immediate, human support. '
            'Please contact your local emergency service or crisis line now, and if '
            'you can, move near someone you trust. You do not have to face this alone.',
      );
    }

    if (_containsAny(
        message, const ['anxious', 'anxiety', 'panic', 'overwhelmed'])) {
      return const CompanionReply(
        text:
            'That sounds like a lot to hold at once. Let us make the next minute '
            'smaller: loosen your shoulders, breathe out slowly, and name one thing '
            'you can see. What feels most urgent right now?',
      );
    }
    if (_containsAny(
        message, const ['sad', 'down', 'lonely', 'empty', 'crying'])) {
      return const CompanionReply(
        text:
            'I hear how heavy this feels. You do not need to solve everything right '
            'now. Would it help more to talk about what happened, or choose one gentle '
            'thing you can do for yourself today?',
      );
    }
    if (_containsAny(
        message, const ['stress', 'stressed', 'deadline', 'exam', 'study'])) {
      return const CompanionReply(
        text:
            'Stress can make every task feel equally urgent. Pick the smallest useful '
            'step you could finish in ten minutes. What task is taking up the most '
            'space in your mind?',
      );
    }
    if (_containsAny(message, const ['sleep', 'tired', 'exhausted', 'awake'])) {
      return const CompanionReply(
        text:
            'Being tired can make everything feel harder. If sleep is not coming, '
            'try lowering the lights and giving yourself ten quiet minutes without '
            'trying to force it. Has this been happening often?',
      );
    }
    if (_containsAny(
        message, const ['good', 'great', 'better', 'happy', 'proud'])) {
      return const CompanionReply(
        text:
            'I am glad there is something good here. Take a moment to notice what '
            'helped—you may want to remember it for a harder day. What went well?',
      );
    }
    if (RegExp(r'^(hi|hello|hey)\b').hasMatch(message)) {
      return const CompanionReply(
        text:
            'Hi, I am Bloom. I am here to listen without judgment and help you take '
            'one small step at a time. How are you feeling right now?',
      );
    }

    return const CompanionReply(
      text:
          'Thank you for sharing that with me. It sounds important. Tell me a little '
          'more about what feels hardest, or what kind of support would feel useful '
          'right now.',
    );
  }

  bool _containsAny(String message, List<String> phrases) {
    return phrases.any(message.contains);
  }
}
