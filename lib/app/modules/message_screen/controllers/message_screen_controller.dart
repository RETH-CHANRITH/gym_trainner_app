import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/chat_service.dart';

class MessageScreenState {
  final List<Map<String, dynamic>> messages;
  final bool showExtras;

  MessageScreenState({
    required this.messages,
    this.showExtras = false,
  });

  MessageScreenState copyWith({
    List<Map<String, dynamic>>? messages,
    bool? showExtras,
  }) {
    return MessageScreenState(
      messages: messages ?? this.messages,
      showExtras: showExtras ?? this.showExtras,
    );
  }
}

class MessageScreenController extends Notifier<MessageScreenState> {
  final ChatService _chatService = ChatService();
  StreamSubscription<List<ChatMessage>>? _chatSub;
  String? _chatId;

  @override
  MessageScreenState build() {
    ref.onDispose(() {
      _chatSub?.cancel();
    });
    return MessageScreenState(messages: const []);
  }

  Future<void> initChat(String trainerId) async {
    if (trainerId.isEmpty) return;
    
    // Cancel any existing subscription
    await _chatSub?.cancel();
    
    try {
      _chatId = await _chatService.getOrCreateChat(trainerId);
      if (_chatId != null) {
        _chatSub = _chatService.getMessagesStream(_chatId!).listen((chatMsgs) {
          final mapped = chatMsgs.map((m) => {
            'text': m.text,
            'isMe': m.isMe,
            'time': m.time,
            'status': m.status,
          }).toList();
          state = state.copyWith(messages: mapped);
        });
      }
    } catch (_) {
      // Fail silently, maintaining previous or empty state
    }
  }

  final quickReplies = <String>[
    'Sounds good!',
    'What time?',
    'Ready!',
    'Let\'s go!',
  ];

  void toggleExtras() {
    state = state.copyWith(showExtras: !state.showExtras);
  }

  void hideExtras() {
    state = state.copyWith(showExtras: false);
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _chatId == null) return;
    
    try {
      await _chatService.sendMessage(_chatId!, trimmed);
      state = state.copyWith(showExtras: false);
    } catch (_) {
      // Handle send failure
    }
  }
}

final messageScreenControllerProvider =
    NotifierProvider<MessageScreenController, MessageScreenState>(
  MessageScreenController.new,
);
