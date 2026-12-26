import 'package:flutter/material.dart';
import '../models/wellness_models.dart';

class MoodVisuals {
  const MoodVisuals._();

  static String emoji(MoodLevel level) {
    switch (level) {
      case MoodLevel.veryLow:
        return '😢';
      case MoodLevel.low:
        return '😔';
      case MoodLevel.okay:
        return '😌';
      case MoodLevel.good:
        return '🙂';
      case MoodLevel.great:
        return '🌸';
    }
  }

  static IconData icon(MoodLevel level) {
    switch (level) {
      case MoodLevel.veryLow:
        return Icons.sentiment_very_dissatisfied_rounded;
      case MoodLevel.low:
        return Icons.sentiment_dissatisfied_rounded;
      case MoodLevel.okay:
        return Icons.sentiment_neutral_rounded;
      case MoodLevel.good:
        return Icons.sentiment_satisfied_rounded;
      case MoodLevel.great:
        return Icons.sentiment_very_satisfied_rounded;
    }
  }

  static String tagEmoji(String tag) {
    switch (tag) {
      case 'Exam stress':
        return '📚';
      case 'Sleep':
        return '😴';
      case 'Friends':
        return '🫶';
      case 'Family':
        return '🏡';
      case 'Classes':
        return '✏️';
      case 'Rest':
        return '🍵';
      case 'Movement':
        return '🚶';
      default:
        return '💭';
    }
  }

  static String priorityEmoji(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.gentle:
        return '🌱';
      case TaskPriority.focus:
        return '✨';
      case TaskPriority.important:
        return '📌';
    }
  }
}
