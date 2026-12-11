import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_message.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_composer.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_detail_header.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_message_bubble.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversation_date_divider.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ConversationDetailPage extends StatefulWidget {
  ConversationDetailPage({required this.session, super.key});

  final ConversationSession session;

  @override
  State<ConversationDetailPage> createState() => _ConversationDetailPageState();
}

class _ConversationDetailPageState extends State<ConversationDetailPage> {
  final _messageController = TextEditingController();
  final _searchController = TextEditingController();
  final _messagesScrollController = ScrollController();
  late final List<ConversationMessage> _messages;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _messages = [
      ConversationMessage(
        content: 'Oi! Vi o anúncio de vocês no Instagram. O sistema funciona com vários atendentes no mesmo número?',
        sentAt: now.subtract(Duration(minutes: 12)),
        fromAgent: false,
      ),
      ConversationMessage(
        content:
            'Funciona sim, ${widget.session.customerName}! Todo o time atende no mesmo WhatsApp, cada um com seu login, e você acompanha tudo no painel. Te mandei a proposta aqui.',
        sentAt: now.subtract(Duration(minutes: 10)),
        fromAgent: true,
      ),
      ConversationMessage(
        content: '',
        sentAt: now.subtract(Duration(minutes: 10)),
        fromAgent: true,
        type: ConversationMessageType.attachment,
        attachmentName: 'Proposta SintonIA.pdf',
        attachmentDetails: '2 páginas · 312 KB',
      ),
      ConversationMessage(
        content: 'Adorei! Dá para fazer uma demonstração amanhã às 10h?',
        sentAt: now.subtract(Duration(minutes: 3)),
        fromAgent: false,
      ),
      ConversationMessage(
        content:
            'Combinado! Já deixei a demonstração agendada para amanhã às 10h.',
        sentAt: now.subtract(Duration(minutes: 1)),
        fromAgent: true,
      ),
    ];
  }

  @override
  void dispose() {
    _messageController.dispose();
    _searchController.dispose();
    _messagesScrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    setState(() {
      _messages.add(
        ConversationMessage(
          content: content,
          sentAt: DateTime.now(),
          fromAgent: true,
        ),
      );
      _messageController.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_messagesScrollController.hasClients) {
        _messagesScrollController.animateTo(
          _messagesScrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _confirmFinish() async {
    final shouldFinish = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Finalizar conversa?'),
        content: Text(
          'A conversa será marcada como encerrada nesta demonstração.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Finalizar'),
          ),
        ],
      ),
    );
    if (shouldFinish == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final visibleMessages = _messages.where((message) {
      return message.content.toLowerCase().contains(query) ||
          (message.attachmentName?.toLowerCase().contains(query) ?? false);
    }).toList();
    final showTodayDivider = query.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.deepViolet,
      body: SafeArea(
        bottom: false,
        child: DefaultTextStyle(
          style: TextStyle(fontFamily: 'Inter'),
          child: Column(
            children: [
              ConversationDetailHeader(
                session: widget.session,
                onBack: () => Navigator.of(context).maybePop(),
                onFinalize: _confirmFinish,
                searchController: _searchController,
                onSearchChanged: (value) =>
                    setState(() => _searchQuery = value),
              ),
              Expanded(
                child: Container(
                  color: Color(0xFFF7F5FA),
                  child: Column(
                    children: [
                      Expanded(
                        child: visibleMessages.isEmpty
                            ? Center(
                                child: Text(
                                  'Nenhuma mensagem encontrada',
                                  style: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                controller: _messagesScrollController,
                                padding: EdgeInsets.fromLTRB(14, 14, 14, 12),
                                itemCount:
                                    visibleMessages.length +
                                    (showTodayDivider ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (showTodayDivider && index == 0) {
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 16),
                                      child: Center(
                                        child: AppConversationDateDivider(),
                                      ),
                                    );
                                  }
                                  final message =
                                      visibleMessages[index -
                                          (showTodayDivider ? 1 : 0)];
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 12),
                                    child: ConversationMessageBubble(
                                      message: message,
                                    ),
                                  );
                                },
                              ),
                      ),
                      SafeArea(
                        top: false,
                        child: ConversationComposer(
                          controller: _messageController,
                          onSend: _sendMessage,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
