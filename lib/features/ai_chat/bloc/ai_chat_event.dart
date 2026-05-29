abstract class AiChatEvent {}

class SendMessage extends AiChatEvent {
  final String text;
  final Map<String, String> coinContext;
  SendMessage(this.text, this.coinContext);
}

class ClearChat extends AiChatEvent {}
