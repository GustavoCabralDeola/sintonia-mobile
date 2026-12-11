import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/core/api/api_client.dart';
import 'package:sintonia_mobile/core/realtime/realtime_client.dart';
import 'package:sintonia_mobile/features/contacts/services/contacts_service.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/features/conversations/services/conversations_service.dart';

class ConversationsController extends ChangeNotifier {
  ConversationsController({required this.service});

  final ConversationsService service;

  List<ConversationSession> sessions = [];
  ConversationStatus? selectedStatus;
  String searchQuery = '';
  String? errorMessage;
  bool isLoading = false;
  bool isUsingDemoData = false;
  bool isHumanSupportSelected = false;

  int get transferredCount => countFor(ConversationStatus.transferred);
  int get allExceptResolvedCount =>
      countFor(null) - countFor(ConversationStatus.resolved);

  bool get canOpenHumanSupport => transferredCount > 0;

  int countFor(ConversationStatus? status) {
    if (status == null) return sessions.length;
    return sessions.where((session) => session.status == status).length;
  }

  List<ConversationSession> get visibleSessions {
    final query = searchQuery.trim().toLowerCase();
    final statusFilter = isHumanSupportSelected
        ? ConversationStatus.transferred
        : selectedStatus;
    final visible = sessions.where((session) {
      final matchesStatus = statusFilter == null
          ? session.status != ConversationStatus.resolved
          : session.status == statusFilter;
      final matchesQuery =
          query.isEmpty ||
          session.customerName.toLowerCase().contains(query) ||
          session.lastMessage.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
    visible.sort((a, b) {
      final newestFirst = b.updatedAt.compareTo(a.updatedAt);
      if (newestFirst != 0) return newestFirst;
      return a.customerName.toLowerCase().compareTo(
        b.customerName.toLowerCase(),
      );
    });
    return visible.toList(growable: false);
  }

  void selectStatus(ConversationStatus? status) {
    selectedStatus = status;
    if (status != ConversationStatus.transferred) {
      isHumanSupportSelected = false;
    }
    notifyListeners();
  }

  void selectHumanSupport(bool selected) {
    if (selected && !canOpenHumanSupport) return;
    isHumanSupportSelected = selected;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  Timer? _refresh;
  Timer? _debounce;
  StreamSubscription<PanelEvent>? _events;
  RealtimeClient? _realtime;
  bool _disposed = false;

  /// Nome dos contatos cadastrados, por WhatsApp (dígitos).
  Map<String, String> contactNames = const {};

  /// Liga a lista ao WebSocket: cada evento de protocolo ou mensagem recarrega
  /// a lista pela API; [PanelEvent.resync] (app voltou, socket reconectou)
  /// também. Sem socket, recarrega a cada [fallback].
  void listen(
    RealtimeClient realtime, {
    Duration fallback = const Duration(seconds: 30),
  }) {
    _realtime = realtime;
    _events?.cancel();
    _events = realtime.events.listen((event) {
      _debounce?.cancel();
      _debounce = Timer(
        const Duration(milliseconds: 400),
        () => loadSessions(silent: true),
      );
    });
    _refresh?.cancel();
    _refresh = Timer.periodic(fallback, (_) {
      if (!(_realtime?.isConnected ?? false)) loadSessions(silent: true);
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _refresh?.cancel();
    _debounce?.cancel();
    _events?.cancel();
    super.dispose();
  }

  Future<void> _loadContactNames() async {
    try {
      contactNames = ContactsService.namesByPhone(
        await ContactsService(dio: service.dio).fetch(),
      );
    } on DioException {
      // Sem a agenda, a lista mostra os números.
    }
  }

  Future<void> loadSessions({bool silent = false}) async {
    if (isLoading) return;
    isUsingDemoData = false;
    if (!silent) {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
    }

    try {
      await _loadContactNames();
      sessions = await service.fetchSessions(names: contactNames);
      errorMessage = null;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) return;
      errorMessage = describeApiError(
        error,
        'Não foi possível carregar as conversas.',
      );
    } on FormatException catch (error) {
      errorMessage = 'Resposta inválida da API: ${error.message}';
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }
}
