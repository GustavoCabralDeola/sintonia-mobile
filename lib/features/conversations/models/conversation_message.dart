enum ConversationMessageType { text, attachment }

class ConversationMessage {
  ConversationMessage({
    required this.content,
    required this.sentAt,
    required this.fromAgent,
    this.type = ConversationMessageType.text,
    this.attachmentName,
    this.attachmentDetails,
  });

  final String content;
  final DateTime sentAt;
  final bool fromAgent;
  final ConversationMessageType type;
  final String? attachmentName;
  final String? attachmentDetails;

  String get timeLabel {
    final date = sentAt.toLocal();
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
