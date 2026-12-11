/// Resposta de POST /api/v1/auth/login.
class AuthResponse {
  AuthResponse({
    required this.accessToken,
    required this.agentId,
    required this.expiresAt,
  });

  final String accessToken;

  /// E-mail da conta de atendimento.
  final String agentId;
  final DateTime expiresAt;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final token = json['accessToken'];
    final agent = json['agentId'];
    final expires = json['expiresAt'];
    if (token is! String || agent is! String || expires is! num) {
      throw const FormatException('Resposta de login inválida.');
    }
    return AuthResponse(
      accessToken: token,
      agentId: agent,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(expires.toInt()),
    );
  }
}
