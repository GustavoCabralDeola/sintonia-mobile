import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/core/api/api_client.dart';
import 'package:sintonia_mobile/core/realtime/realtime_client.dart';
import 'package:sintonia_mobile/features/conversations/services/conversations_service.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_message.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_composer.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_detail_header.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_message_bubble.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_triage_summary.dart';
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
  late final ConversationsService _service;
  late ConversationSession _session;
  List<ConversationMessage> _messages = [];
  String _searchQuery = '';
  String? _error;
  bool _loading = true;
  bool _sending = false;
  // Mesmo ID ao repetir o envio do mesmo rascunho após falha de rede.
  String? _draftId;
  String? _draftText;
  Timer? _fallback;
  StreamSubscription<PanelEvent>? _events;
  late final RealtimeClient _realtime;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _service = ConversationsService(dio: context.read<Dio>());
    _realtime = context.read<RealtimeClient>();
    _open();
    _events = _realtime.events.listen(_onEvent);
    // Sem WebSocket (rede instável), recarrega pela API periodicamente.
    _fallback = Timer.periodic(Duration(seconds: 15), (_) {
      if (!_realtime.isConnected) _refreshAll();
    });
  }

  /// Abre o protocolo pela API: situação atual e histórico.
  Future<void> _open() async {
    await _refreshSession();
    await _load(scroll: true);
  }

  Future<void> _refreshAll() async {
    await _refreshSession();
    await _load();
  }

  Future<void> _refreshSession() async {
    try {
      final fresh = await _service.fetchSession(_session.sessionId);
      if (!mounted) return;
      // Preserva o nome do contato já resolvido pela lista.
      setState(() => _session = fresh.withName(_session.customerName));
    } on DioException {
      // A falha aparece ao carregar as mensagens.
    }
  }

  void _onEvent(PanelEvent event) {
    if (event.isResync) {
      _refreshAll();
      return;
    }
    if (event.conversationId != _session.sessionId) return;
    if (event.kind.startsWith('conversation.')) {
      _refreshSession();
      return;
    }
    final json = event.message;
    if (json == null) {
      _load();
      return;
    }
    try {
      final message = ConversationMessage.fromApi(json);
      setState(() {
        final index = _messages.indexWhere(
          (m) => m.id != null && m.id == message.id,
        );
        if (index >= 0) {
          _messages = [..._messages]..[index] = message;
        } else {
          _messages = [..._messages, message];
        }
      });
      _scrollToEnd();
    } on FormatException {
      _load();
    }
  }

  @override
  void dispose() {
    _fallback?.cancel();
    _events?.cancel();
    _messageController.dispose();
    _searchController.dispose();
    _messagesScrollController.dispose();
    super.dispose();
  }

  Future<void> _load({bool scroll = false}) async {
    try {
      final messages = await _service.fetchMessages(_session.sessionId);
      final grew = messages.length != _messages.length;
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _loading = false;
        _error = null;
      });
      if (scroll || grew) _scrollToEnd();
    } on DioException catch (error) {
      if (!mounted || error.response?.statusCode == 401) return;
      setState(() {
        _loading = false;
        _error = error.response?.statusCode == 403
            ? 'Este protocolo pertence a outra atendente.'
            : describeApiError(
                error,
                'Não foi possível carregar as mensagens.',
              );
      });
    }
  }

  void _scrollToEnd() {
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

  void _notify(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _sending) return;
    if (_session.isClosed) {
      _notify('Este protocolo já foi encerrado.');
      return;
    }
    if (content != _draftText) {
      _draftText = content;
      _draftId = _service.newClientMessageId();
    }
    setState(() => _sending = true);
    try {
      // Um protocolo da fila precisa ser assumido antes da primeira resposta.
      if (_session.isWaiting) {
        _session = (await _service.claim(_session.sessionId))
            .withName(_session.customerName);
      }
      await _service.send(_session.sessionId, _draftId!, content);
      _draftText = null;
      _draftId = null;
      _messageController.clear();
      await _load(scroll: true);
    } on DioException catch (error) {
      if (!mounted || error.response?.statusCode == 401) return;
      final status = error.response?.statusCode;
      _notify(
        status == 409
            ? 'O protocolo mudou de situação. Volte à lista e abra novamente.'
            : status == 403
            ? 'Este protocolo pertence a outra atendente.'
            : describeApiError(error, 'Mensagem não enviada. Tente novamente.'),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _confirmFinish() async {
    if (_session.isClosed) {
      _notify('Este protocolo já foi encerrado.');
      return;
    }
    final shouldFinish = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Finalizar conversa?'),
        content: Text(
          'O protocolo será encerrado e o cliente receberá a pesquisa de satisfação.',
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
    if (shouldFinish != true || !mounted) return;
    try {
      if (_session.isWaiting) {
        _session = (await _service.claim(_session.sessionId))
            .withName(_session.customerName);
      }
      _session = (await _service.close(_session.sessionId))
          .withName(_session.customerName);
      if (mounted) Navigator.of(context).pop();
    } on DioException catch (error) {
      if (!mounted || error.response?.statusCode == 401) return;
      _notify(
        describeApiError(error, 'Não foi possível finalizar o protocolo.'),
      );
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
                session: _session,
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
                            ? Column(
                                children: [
                                  ConversationTriageSummary(session: _session),
                                  Expanded(
                                    child: Center(
                                      child: Text(
                                        _loading
                                            ? 'Carregando mensagens…'
                                            : _error ??
                                                  'Nenhuma mensagem encontrada',
                                        style: TextStyle(
                                          color: AppColors.mutedText,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                controller: _messagesScrollController,
                                padding: EdgeInsets.only(bottom: 12),
                                itemCount:
                                    visibleMessages.length +
                                    1 +
                                    (showTodayDivider ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index == 0) {
                                    return ConversationTriageSummary(
                                      session: _session,
                                    );
                                  }
                                  if (showTodayDivider && index == 1) {
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 16),
                                      child: Center(
                                        child: AppConversationDateDivider(),
                                      ),
                                    );
                                  }
                                  final message =
                                      visibleMessages[index -
                                          1 -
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
