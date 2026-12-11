import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:sintonia_mobile/core/api/api_client.dart';
import 'package:sintonia_mobile/core/auth/auth_session.dart';

/// Evento do WebSocket /ws/v1/events.
///
/// Tipos: conversation.queued, conversation.claimed, conversation.closed,
/// message.received, message.created, message.sent, message.failed e
/// survey.updated. Para o protocolo da própria atendente, eventos de mensagem
/// trazem `payload.message` no mesmo formato do histórico.
class PanelEvent {
  PanelEvent({
    required this.id,
    required this.kind,
    required this.conversationId,
    required this.payload,
  });

  final int id;
  final String kind;
  final String? conversationId;
  final Map<String, dynamic> payload;

  /// Evento local: o app voltou ou o socket reconectou e as telas devem
  /// recarregar pela API o que pode ter sido perdido.
  static final resync = PanelEvent(
    id: 0,
    kind: 'resync',
    conversationId: null,
    payload: const {},
  );

  bool get isResync => kind == 'resync';

  Map<String, dynamic>? get message {
    final value = payload['message'];
    return value is Map<String, dynamic> ? value : null;
  }
}

/// Conexão de tempo real com a API.
///
/// - Conecta quando há sessão e desconecta ao sair.
/// - Reconecta com espera crescente (1 s até 30 s) após queda.
/// - Em segundo plano fecha o socket; ao voltar, reconecta a partir do último
///   evento recebido e emite [PanelEvent.resync] para as telas recarregarem
///   pela API (cobre eventos perdidos enquanto o app estava fechado).
class RealtimeClient extends ChangeNotifier with WidgetsBindingObserver {
  RealtimeClient({required this.dio, required this.session}) {
    WidgetsBinding.instance.addObserver(this);
    session.addListener(_sessionChanged);
    _sessionChanged();
  }

  final Dio dio;
  final AuthSession session;
  final _events = StreamController<PanelEvent>.broadcast();

  WebSocket? _socket;
  StreamSubscription<dynamic>? _subscription;
  Timer? _retry;
  int _attempt = 0;
  int _lastEventId = 0;
  bool _foreground = true;
  bool _connecting = false;
  bool _disposed = false;

  Stream<PanelEvent> get events => _events.stream;

  bool get isConnected => _socket != null;

  void _sessionChanged() {
    if (session.isAuthenticated) {
      unawaited(connect());
    } else {
      _lastEventId = 0;
      _close();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (foreground == _foreground) return;
    _foreground = foreground;
    if (foreground) {
      _attempt = 0;
      _events.add(PanelEvent.resync);
      unawaited(connect());
    } else {
      _close();
    }
  }

  Future<void> connect() async {
    if (_disposed || _connecting || _socket != null) return;
    if (!_foreground || !session.isAuthenticated) return;
    _connecting = true;
    _retry?.cancel();
    try {
      final response = await dio.post<Map<String, dynamic>>('auth/ws-ticket');
      final ticket = response.data?['ticket'];
      if (ticket is! String) throw const FormatException('Ticket ausente.');
      final base = Uri.parse(ApiConfig.baseUrl);
      final url = base.replace(
        scheme: base.scheme == 'https' ? 'wss' : 'ws',
        path: '/ws/v1/events',
        queryParameters: {'ticket': ticket, 'after': '$_lastEventId'},
      );
      final socket = await WebSocket.connect(url.toString());
      socket.pingInterval = const Duration(seconds: 25);
      if (_disposed || !_foreground || !session.isAuthenticated) {
        await socket.close();
        return;
      }
      _socket = socket;
      final reconnected = _attempt > 0;
      _attempt = 0;
      _subscription = socket.listen(
        _receive,
        onDone: _dropped,
        onError: (_) => _dropped(),
        cancelOnError: true,
      );
      notifyListeners();
      // Após uma queda, a API pode ter mudado sem eventos ainda entregues.
      if (reconnected) _events.add(PanelEvent.resync);
    } catch (_) {
      _scheduleRetry();
    } finally {
      _connecting = false;
    }
  }

  void _receive(dynamic frame) {
    if (frame is! String) return;
    try {
      final data = jsonDecode(frame);
      if (data is! Map<String, dynamic>) return;
      final id = data['id'];
      final kind = data['kind'];
      if (id is! int || kind is! String || id <= _lastEventId) return;
      _lastEventId = id;
      final payload = data['payload'];
      _events.add(
        PanelEvent(
          id: id,
          kind: kind,
          conversationId: data['conversationId'] as String?,
          payload: payload is Map<String, dynamic> ? payload : const {},
        ),
      );
    } on FormatException {
      // Quadro inválido: ignorar e seguir com a conexão.
    }
  }

  void _dropped() {
    _subscription = null;
    _socket = null;
    notifyListeners();
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (_disposed || !_foreground || !session.isAuthenticated) return;
    _retry?.cancel();
    final seconds = min(30, 1 << min(_attempt, 5));
    _attempt++;
    _retry = Timer(Duration(seconds: seconds), () => unawaited(connect()));
  }

  void _close() {
    _retry?.cancel();
    _subscription?.cancel();
    _subscription = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      unawaited(socket.close());
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    session.removeListener(_sessionChanged);
    _close();
    _events.close();
    super.dispose();
  }
}
