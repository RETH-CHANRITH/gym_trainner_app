import 'package:flutter/foundation.dart';

class MessageScreenController extends ChangeNotifier {
  final List<Map<String, dynamic>> messages = [
    {
      'text': "Hi! Ready for today's workout? Let me know if you have any questions!",
      'isMe': false,
      'time': '9:00 AM',
      'status': null,
    },
    {
      'text': 'Hi Coach! Should I eat before or after my morning workout?',
      'isMe': true,
      'time': '9:02 AM',
      'status': 'read',
    },
    {
      'text': "A light snack before can help with energy — depends on your goals. Let's discuss!",
      'isMe': false,
      'time': '9:04 AM',
      'status': null,
    },
    {
      'text': "That makes sense. What do you recommend for a 6am session?",
      'isMe': true,
      'time': '9:05 AM',
      'status': 'read',
    },
    {
      'text': 'Banana + peanut butter 30min before. Simple, effective 💪',
      'isMe': false,
      'time': '9:07 AM',
      'status': null,
    },
  ];

  final List<String> quickReplies = [
    'Sounds good!',
    'What time?',
    'Ready!',
    'Let\'s go!',
  ];

  bool showExtras = false;

  void toggleExtras() {
    showExtras = !showExtras;
    notifyListeners();
  }

  void hideExtras() {
    if (showExtras) {
      showExtras = false;
      notifyListeners();
    }
  }

  void sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    messages.add({
      'text': trimmed,
      'isMe': true,
      'time': 'Now',
      'status': 'sent',
    });
    hideExtras();
    notifyListeners();
  }
}
