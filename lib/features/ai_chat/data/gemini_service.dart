import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../bloc/ai_chat_state.dart';

class GeminiService {
  final Dio _dio;

  GeminiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'https://generativelanguage.googleapis.com/v1beta/models/',
            // Fix 1: Significantly increase timeouts so long AI answers don't break the connection
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 60),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  Future<String> sendMessage({
    required List<ChatMessage> history,
    required Map<String, String> coinContext,
  }) async {
    final key = dotenv.env['GEMINI_API_KEY'] ?? '';
    if (key.isEmpty) {
      throw Exception(
        'Gemini API key missing. Add GEMINI_API_KEY to your .env file.',
      );
    }

    final rawPrice = coinContext['price'] ?? '0.00';
    final cleanPrice = rawPrice.startsWith('\$') ? rawPrice : '\$$rawPrice';

    final systemInstruction =
        'You are a crypto market expert assistant. You help users understand cryptocurrencies and make informed decisions.\n\n'
        'Current coin context:\n'
        '- Name: ${coinContext['name']}\n'
        '- Symbol: ${coinContext['symbol']}\n'
        '- Current Price: $cleanPrice\n'
        '- 24h Change: ${coinContext['change24h']}%\n'
        '- Market Cap Rank: #${coinContext['rank']}\n\n'
        'Be highly concise, short, and helpful. Use the context above to answer questions about this specific coin. Do not mention that you are an AI.';

    final contents = history.map((msg) => msg.toJson()).toList();

    if (kDebugMode) {
      debugPrint("RAW GEMINI PAYLOAD: ${jsonEncode({'contents': contents})}");
    }

    // Fix 2: Wrap the network call in a robust try/catch block to catch transient backend drops gracefully
    try {
      final response = await _dio.post(
        'gemini-2.5-flash:generateContent',
        queryParameters: {'key': key},
        data: {
          'system_instruction': {
            'parts': [
              {'text': systemInstruction},
            ],
          },
          'contents': contents,
          'generationConfig': {
            'temperature': 0.7,
            // Fix 3: Dropped maxOutputTokens down to 256 so the server responds instantly 
            // and doesn't time out during long generation loops.
            'maxOutputTokens': 256, 
            'topP': 0.9,
          },
        },
      );

      final data = response.data as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        final blockReason =
            (data['promptFeedback'] as Map<String, dynamic>?)?['blockReason'];
        throw Exception(
          blockReason != null ? 'Request blocked: $blockReason' : 'No response from AI',
        );
      }

      final contentMap = candidates[0]['content'] as Map<String, dynamic>?;
      final partsList = contentMap?['parts'] as List<dynamic>?;
      final firstPart = partsList?.firstOrNull as Map<String, dynamic>?;

      final text = firstPart?['text'] as String?;
      if (text == null || text.isEmpty) {
        throw Exception('Empty response from AI');
      }

      return text;
    } on DioException catch (e) {
      if (e.response?.statusCode == 503) {
        throw Exception('Gemini servers are temporarily busy. Please try sending your message again.');
      }
      rethrow;
    }
  }
}