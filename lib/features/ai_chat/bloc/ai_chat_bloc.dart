import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/gemini_service.dart';
import 'ai_chat_event.dart';
import 'ai_chat_state.dart';

class AiChatBloc extends Bloc<AiChatEvent, AiChatState> {
  final GeminiService _geminiService;

  AiChatBloc(this._geminiService) : super(const AiChatInitial()) {
    on<SendMessage>(_onSendMessage);
    on<ClearChat>((_, emit) => emit(const AiChatInitial()));
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<AiChatState> emit,
  ) async {
    final userMsg = ChatMessage(text: event.text, isUser: true);
    final updated = [...state.messages, userMsg];
    emit(AiChatLoading(updated));

    try {
      final reply = await _geminiService.sendMessage(
        history: state.messages,
        coinContext: event.coinContext,
      );
      emit(AiChatLoaded([...updated, ChatMessage(text: reply, isUser: false)]));
    } catch (e) {
      debugPrint('AI Chat Error: $e');
      emit(AiChatError(e.toString(), updated));
    }
  }
}
