enum ConversationMessageType { text, attachment }

class ConversationMessage {
  ConversationMessage({
    required this.content,
    required this.sentAt,
    required this.fromAgent,
    this.type = ConversationMessageType.text,
    this.attachmentName,
    this.attachmentDetails,
    this.author,
    this.delivery,
    this.id,
  });

  /// ID da mensagem na API (para não duplicar ao receber pelo WebSocket).
  final int? id;

  /// CLIENTE, IA, ATENDENTE ou SISTEMA.
  final String? author;

  /// PENDENTE, ENVIADA, RECEBIDA, CANCELADA ou FALHA.
  final String? delivery;

  final String content;
  final DateTime sentAt;
  final bool fromAgent;
  final ConversationMessageType type;
  final String? attachmentName;
  final String? attachmentDetails;

  /// Converte uma mensagem de GET /api/v1/conversations/{id}/messages.
  /// Autores: CLIENTE (cliente), IA, ATENDENTE e SISTEMA (lado da empresa).
  factory ConversationMessage.fromApi(Map<String, dynamic> json) {
    final text = json['text'];
    final created = json['createdAt'];
    if (text is! String || created is! num) {
      throw const FormatException('Mensagem sem texto ou createdAt.');
    }
    final author = json['author'];
    final delivery = json['delivery'];
    final id = json['id'];
    return ConversationMessage(
      id: id is num ? id.toInt() : null,
      content: text,
      sentAt: DateTime.fromMillisecondsSinceEpoch(created.toInt()),
      fromAgent: author != 'CLIENTE',
      author: author is String ? author : null,
      delivery: delivery is String ? delivery : null,
    );
  }

  String get timeLabel {
    final date = sentAt.toLocal();
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
