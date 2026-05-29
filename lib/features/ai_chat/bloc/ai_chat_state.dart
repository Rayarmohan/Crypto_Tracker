class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'role': isUser ? 'user' : 'model',
    'parts': [{'text': text}],
  };
}

abstract class AiChatState {
  final List<ChatMessage> messages;
  const AiChatState(this.messages);
}

class AiChatInitial extends AiChatState {
  const AiChatInitial() : super(const []);
}

class AiChatLoading extends AiChatState {
  const AiChatLoading(super.messages);
}

class AiChatLoaded extends AiChatState {
  const AiChatLoaded(super.messages);
}

class AiChatError extends AiChatState {
  final String message;
  const AiChatError(this.message, super.messages);
}
