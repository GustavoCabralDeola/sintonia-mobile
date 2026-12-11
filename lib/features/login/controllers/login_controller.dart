import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/core/api/api_client.dart';
import 'package:sintonia_mobile/core/auth/auth_session.dart';
import 'package:sintonia_mobile/features/login/models/user.dart';
import 'package:sintonia_mobile/features/login/services/login_service.dart';

class LoginController extends ChangeNotifier {
  LoginController({required this.loginService, required this.session});

  final LoginService loginService;
  final AuthSession session;
  AuthResponse? authResponse;
  String? errorMessage;

  final formKey = GlobalKey<FormState>();

  TextEditingController emailController = TextEditingController();
  TextEditingController senhaController = TextEditingController();

  bool isLoading = false;

  void changeIsLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Informe seu e-mail';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Informe um e-mail válido';
    }
    return null;
  }

  // A senha é definida na Administração → Configurações → Atendente do app.
  String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Informe sua senha';
    if (password.length < 12) return 'A senha tem pelo menos 12 caracteres';
    return null;
  }

  Future<void> handleLogin() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    authResponse = null;
    errorMessage = null;
    changeIsLoading(true);
    try {
      final response = await loginService.login(
        email: emailController.text.trim(),
        password: senhaController.text,
      );
      session.start(
        token: response.accessToken,
        agentId: response.agentId,
        expiresAt: response.expiresAt,
      );
      authResponse = response;
      senhaController.clear();
    } on DioException catch (error) {
      errorMessage = error.response?.statusCode == 401
          ? 'E-mail ou senha incorretos.'
          : describeApiError(error, 'Não foi possível entrar agora.');
    } on FormatException catch (error) {
      errorMessage = error.message;
    } finally {
      changeIsLoading(false);
    }
  }
}
