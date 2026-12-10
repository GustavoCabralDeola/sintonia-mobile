import 'package:dio/dio.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';

class ConversationsService {
  ConversationsService({required this.dio});

  final Dio dio;

  // Cole aqui a URL completa do endpoint GET que lista as sessões.
  static const String endpoint = '';

  bool get isConfigured => endpoint.trim().isNotEmpty;

  Future<List<ConversationSession>> fetchSessions() async {
    if (!isConfigured) {
      throw StateError('Configure o endpoint de conversas.');
    }

    final response = await dio.get<dynamic>(endpoint);
    final data = response.data;
    final sessionsData = data is List
        ? data
        : data is Map<String, dynamic>
        ? data['data'] ?? data['sessions']
        : null;

    if (sessionsData is! List) {
      throw const FormatException(
        'A resposta deve ser uma lista ou conter uma lista em "data".',
      );
    }

    return sessionsData
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Cada sessão deve ser um objeto JSON.');
          }
          return ConversationSession.fromJson(item);
        })
        .toList(growable: false);
  }
}
