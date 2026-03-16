import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message_model.dart';
import '../services/ai_service.dart';

final aiServiceProvider = Provider<AiService>((ref) => AiService());

final chatMessagesProvider = StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  return ChatNotifier(ref.read(aiServiceProvider), ref);
});

final isAiTypingProvider = StateProvider<bool>((ref) => false);

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final AiService _aiService;
  final Ref _ref;

  ChatNotifier(this._aiService, this._ref) : super([]);

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    state = [
      ...state,
      ChatMessage(text: text, sender: MessageSender.user),
    ];

    // Show typing
    _ref.read(isAiTypingProvider.notifier).state = true;

    // Get AI response
    final response = await _aiService.sendMessage(text);

    _ref.read(isAiTypingProvider.notifier).state = false;

    state = [
      ...state,
      ChatMessage(text: response, sender: MessageSender.ai),
    ];
  }

  void clearChat() {
    state = [];
  }
}
