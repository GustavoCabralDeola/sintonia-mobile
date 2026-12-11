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
    this.apiStatus,
    this.agentId,
    this.triageSummary,
    this.sentiment,
    this.urgency,
  });

  final String sessionId;
  final String customerName;
  final String lastMessage;
  final DateTime updatedAt;
  final ConversationStatus status;
  final int unreadCount;
  final String? team;
  final String? protocol;

  /// Status do protocolo na API: AGUARDANDO_ATENDENTE, EM_ATENDIMENTO ou ENCERRADA.
  final String? apiStatus;

  /// Atendente responsável (e-mail), quando o protocolo foi assumido.
  final String? agentId;
  final String? triageSummary;
  final String? sentiment;
  final String? urgency;

  /// Mesma sessão com outro nome de exibição (ex.: nome do contato).
  ConversationSession withName(String name) => ConversationSession(
    sessionId: sessionId,
    customerName: name,
    lastMessage: lastMessage,
    updatedAt: updatedAt,
    status: status,
    unreadCount: unreadCount,
    team: team,
    protocol: protocol,
    apiStatus: apiStatus,
    agentId: agentId,
    triageSummary: triageSummary,
    sentiment: sentiment,
    urgency: urgency,
  );

  bool get isWaiting => apiStatus == 'AGUARDANDO_ATENDENTE';
  bool get isClosed => apiStatus == 'ENCERRADA';

  String get initials {
    final digits = customerName.replaceAll(RegExp(r'\D'), '');
    if (customerName.startsWith('+') && digits.length >= 2) {
      return digits.substring(digits.length - 2);
    }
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

  /// Converte um protocolo de GET /api/v1/conversations. [names] liga o
  /// WhatsApp (dígitos) ao nome de um contato cadastrado no app.
  factory ConversationSession.fromApi(
    Map<String, dynamic> json, {
    Map<String, String> names = const {},
  }) {
    final id = json['id'];
    final status = json['status'];
    final updated = json['updatedAt'];
    if (id is! String || status is! String || updated is! num) {
      throw const FormatException('Protocolo sem id, status ou updatedAt.');
    }
    final triage = json['triage'];
    final summary = triage is Map ? triage['summary'] : null;
    final sentiment = triage is Map ? triage['sentiment'] : null;
    final urgency = triage is Map ? triage['urgency'] : null;
    final queue = json['queue'];
    final contactId = _digits(json['contactId']);
    var customerName = names[contactId];
    if (customerName == null &&
        contactId.startsWith('55') &&
        contactId.length == 13) {
      customerName =
          names['55${contactId.substring(2, 4)}${contactId.substring(5)}'];
    } else if (customerName == null &&
        contactId.startsWith('55') &&
        contactId.length == 12) {
      customerName =
          names['55${contactId.substring(2, 4)}9${contactId.substring(4)}'];
    }
    return ConversationSession(
      sessionId: id,
      customerName: customerName ?? formatContact(json['contactId']),
      lastMessage: summary is String && summary.trim().isNotEmpty
          ? summary
          : 'Sem resumo da triagem.',
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updated.toInt()),
      status: _statusFromApi(status, json['closeReason']),
      unreadCount: 0,
      team: queue is String ? queueLabel(queue) : null,
      protocol: id.length > 8 ? '#${id.substring(0, 8)}' : '#$id',
      apiStatus: status,
      agentId: json['agentId'] as String?,
      triageSummary: summary is String && summary.trim().isNotEmpty
          ? summary.trim()
          : null,
      sentiment: sentiment is String && sentiment.trim().isNotEmpty
          ? sentiment.trim()
          : null,
      urgency: urgency is String && urgency.trim().isNotEmpty
          ? urgency.trim()
          : null,
    );
  }

  static ConversationStatus _statusFromApi(String status, Object? closeReason) {
    switch (status) {
      case 'AGUARDANDO_ATENDENTE':
        return ConversationStatus.queue;
      case 'EM_ATENDIMENTO':
        return ConversationStatus.transferred;
      case 'ENCERRADA':
        return closeReason == 'INATIVIDADE'
            ? ConversationStatus.expired
            : ConversationStatus.resolved;
      default:
        return ConversationStatus.unresolved;
    }
  }

  static String _digits(Object? contactId) => contactId is String
      ? contactId.split('@').first.replaceAll(RegExp(r'\D'), '')
      : '';

  /// "5547999990000@s.whatsapp.net" → "+55 47 99999-0000".
  static String formatContact(Object? contactId) {
    final raw = contactId is String ? contactId.split('@').first : '';
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 || digits.length == 13) {
      final local = digits.substring(4);
      final split = local.length - 4;
      return '+${digits.substring(0, 2)} ${digits.substring(2, 4)} '
          '${local.substring(0, split)}-${local.substring(split)}';
    }
    return digits.isEmpty ? 'Cliente' : '+$digits';
  }

  static String queueLabel(String queue) {
    const labels = {
      'ATENDIMENTO_HUMANO_IMEDIATO': 'Atendimento imediato',
      'FILA_SUPORTE_N1': 'Suporte N1',
      'FILA_SUPORTE_N2': 'Suporte N2',
      'FILA_TECNICA': 'Técnica',
      'FILA_FINANCEIRO': 'Financeiro',
      'FILA_COMERCIAL': 'Comercial',
      'FILA_RETENCAO': 'Retenção',
    };
    return labels[queue] ?? queue;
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
