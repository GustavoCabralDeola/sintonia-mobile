class ConversationSession {
  ConversationSession({
    required this.sessionId,
    required this.customerName,
    required this.lastMessage,
    required this.updatedAt,
    required this.status,
    required this.unreadCount,
    this.team,
    this.protocol,
  });

  final String sessionId;
  final String customerName;
  final String lastMessage;
  final DateTime updatedAt;
  final ConversationStatus status;
  final int unreadCount;
  final String? team;
  final String? protocol;

  String get initials {
    final names = customerName.trim().split(RegExp(r'\s+'));
    if (names.length == 1) return names.first.substring(0, 1).toUpperCase();
    return '${names.first.substring(0, 1)}${names.last.substring(0, 1)}'
        .toUpperCase();
  }

  String get timeLabel {
    final date = updatedAt.toLocal();
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}';
  }

  factory ConversationSession.fromJson(Map<String, dynamic> json) {
    final id = json['sessionId'] ?? json['session_id'];
    final name = json['customerName'] ?? json['customer_name'];
    final message = json['lastMessage'] ?? json['last_message'];
    final timestamp = json['updatedAt'] ?? json['updated_at'];
    final statusValue = json['status'];
    final unread = json['unreadCount'] ?? json['unread_count'] ?? 0;
    final teamValue = json['team'] ?? json['department'];

    if (id == null || name is! String || name.isEmpty || message is! String) {
      throw FormatException(
        'Sessão deve incluir sessionId, customerName e lastMessage.',
      );
    }
    if (timestamp is! String) {
      throw FormatException('Sessão deve incluir updatedAt em ISO-8601.');
    }
    if (unread is! num) {
      throw FormatException('unreadCount deve ser um número.');
    }
    if (teamValue != null && teamValue is! String) {
      throw FormatException('team deve ser um texto.');
    }

    return ConversationSession(
      sessionId: id.toString(),
      customerName: name,
      lastMessage: message,
      updatedAt: DateTime.parse(timestamp),
      status: ConversationStatus.fromApiValue(statusValue),
      unreadCount: unread.toInt(),
      team: teamValue as String?,
    );
  }
}

enum ConversationStatus {
  queue,
  transferred,
  unresolved,
  resolved,
  expired;

  String get label {
    switch (this) {
      case ConversationStatus.queue:
        return 'Na fila';
      case ConversationStatus.transferred:
        return 'Transferido';
      case ConversationStatus.unresolved:
        return 'Não resolvida';
      case ConversationStatus.resolved:
        return 'Resolvida';
      case ConversationStatus.expired:
        return 'Expirada';
    }
  }

  static ConversationStatus fromApiValue(Object? value) {
    switch (value?.toString().trim().toLowerCase()) {
      case 'queue':
      case 'na fila':
      case 'na_fila':
        return ConversationStatus.queue;
      case 'transferred':
      case 'transferido':
      case 'transferida':
      case 'transferred_to_human':
        return ConversationStatus.transferred;
      case 'unresolved':
      case 'não resolvida':
      case 'nao_resolvida':
        return ConversationStatus.unresolved;
      case 'resolved':
      case 'resolvida':
      case 'resolvido':
        return ConversationStatus.resolved;
      case 'expired':
      case 'expirada':
        return ConversationStatus.expired;
      default:
        throw FormatException('Status de conversa inválido: $value');
    }
  }
}
