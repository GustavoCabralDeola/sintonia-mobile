import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:sintonia_mobile/core/auth/auth_session.dart';

/// Endereço da API Java do SintonIA.
///
/// Padrão: servidor de demonstração na AWS (HTTP na porta 8080).
/// Para outro servidor: `flutter run --dart-define=SINTONIA_API_URL=http://IP:8080`.
/// API local no emulador Android: `--dart-define=SINTONIA_API_URL=http://10.0.2.2:8080`.
class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'SINTONIA_API_URL',
    defaultValue: 'http://52.44.172.134:8080',
  );

  static String get apiBase =>
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/v1/';
}

/// Navegador global, para voltar ao login quando a sessão expira.
final navigatorKey = GlobalKey<NavigatorState>();

const loginRoute = '/login';

/// Cliente HTTP com o Bearer da sessão. Uma resposta 401 encerra a sessão e
/// leva ao login (token expirado, conta substituída ou removida no painel).
Dio createApiClient(AuthSession session) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.apiBase,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = session.token;
        if (token != null && options.path != 'auth/login') {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        final isLogin = error.requestOptions.path == 'auth/login';
        if (error.response?.statusCode == 401 && !isLogin) {
          session.clear();
          navigatorKey.currentState?.pushNamedAndRemoveUntil(
            loginRoute,
            (_) => false,
          );
        }
        handler.next(error);
      },
    ),
  );
  return dio;
}

/// Mensagem legível para falhas de rede ou da API.
String describeApiError(Object error, String fallback) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.receiveTimeout:
        return 'Sem conexão com a API (${ApiConfig.baseUrl}).';
      default:
        break;
    }
  }
  return fallback;
}
