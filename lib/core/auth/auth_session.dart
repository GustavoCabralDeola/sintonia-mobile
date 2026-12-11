import 'package:flutter/foundation.dart';

/// Sessão da atendente logada. O token vem de POST /api/v1/auth/login e dura
/// 8 horas; fica só em memória (fechar o app exige novo login).
class AuthSession extends ChangeNotifier {
  String? _token;
  String? _agentId;
  DateTime? _expiresAt;

  String? get token => isAuthenticated ? _token : null;

  /// E-mail da conta, cadastrado na Administração → Configurações.
  String? get agentId => _agentId;

  bool get isAuthenticated =>
      _token != null &&
      (_expiresAt == null || _expiresAt!.isAfter(DateTime.now()));

  void start({
    required String token,
    required String agentId,
    required DateTime expiresAt,
  }) {
    _token = token;
    _agentId = agentId;
    _expiresAt = expiresAt;
    notifyListeners();
  }

  void clear() {
    if (_token == null && _agentId == null) return;
    _token = null;
    _agentId = null;
    _expiresAt = null;
    notifyListeners();
  }
}
