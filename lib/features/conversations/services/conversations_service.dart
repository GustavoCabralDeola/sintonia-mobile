import 'dart:math';

import 'package:dio/dio.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_message.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';

/// Rotas do painel da atendente na API Java (/api/v1). O Bearer é incluído
/// pelo cliente HTTP criado em core/api/api_client.dart.
class ConversationsService {
  ConversationsService({required this.dio});

  final Dio dio;
  final _random = Random.secure();

  /// Protocolos visíveis: na fila, os assumidos por esta conta e os encerrados.
  Future<List<ConversationSession>> fetchSessions({
    Map<String, String> names = const {},
  }) async {
    final response = await dio.get<List<dynamic>>(
      'conversations',
      queryParameters: {'offset': 0, 'limit': 200},
    );
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((json) => ConversationSession.fromApi(json, names: names))
        .toList(growable: false);
  }

  /// Abre um protocolo pela API (status, fila e responsável atuais).
  Future<ConversationSession> fetchSession(
    String id, {
    Map<String, String> names = const {},
  }) async {
    final response = await dio.get<Map<String, dynamic>>('conversations/$id');
    return ConversationSession.fromApi(response.data ?? const {}, names: names);
  }

  /// Histórico em ordem cronológica (até 200 mensagens).
  Future<List<ConversationMessage>> fetchMessages(String id) async {
    final response = await dio.get<List<dynamic>>(
      'conversations/$id/messages',
      queryParameters: {'offset': 0, 'limit': 200},
    );
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ConversationMessage.fromApi)
        .toList(growable: false);
  }

  /// Assume um protocolo da fila. 409 indica que já foi assumido.
  Future<ConversationSession> claim(String id) async {
    final response = await dio.post<Map<String, dynamic>>('conversations/$id/claim');
    return ConversationSession.fromApi(response.data ?? const {});
  }

  /// Gera o ID estável de um rascunho. Reutilize-o ao repetir o mesmo envio.
  String newClientMessageId() =>
      'mobile-${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(1 << 32)}';

  /// Envia a resposta da atendente pelo WhatsApp do protocolo.
  Future<void> send(String id, String clientMessageId, String text) async {
    await dio.post<dynamic>(
      'conversations/$id/messages',
      data: {'clientMessageId': clientMessageId, 'text': text},
    );
  }

  /// Encerra o protocolo e inicia a pesquisa NPS com o cliente.
  Future<ConversationSession> close(String id) async {
    final response = await dio.post<Map<String, dynamic>>('conversations/$id/close');
    return ConversationSession.fromApi(response.data ?? const {});
  }
}
