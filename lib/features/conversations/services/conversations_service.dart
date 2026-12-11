import 'package:dio/dio.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';

class ConversationsService {
  ConversationsService({required this.dio});

  final Dio dio;

  // Preencher quando o backend fornecer a URL do endpoint de conversas.
  static final String endpoint = '';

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
      throw FormatException(
        'A resposta deve ser uma lista ou conter uma lista em "data".',
      );
    }

    return sessionsData
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw FormatException('Cada sessão deve ser um objeto JSON.');
          }
          return ConversationSession.fromJson(item);
        })
        .toList(growable: false);
  }
}
