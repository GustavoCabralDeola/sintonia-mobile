import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/login/models/user.dart';
import 'package:sintonia_mobile/features/login/services/login_service.dart';

class LoginController extends ChangeNotifier {
  LoginController({required this.loginService});

  final LoginService loginService;
  AuthResponse? authResponse;

  String _email = '';
  String _password = '';

  final formKey = GlobalKey<FormState>();

  String get email => _email;
  String get password => _password;

  TextEditingController emailController = TextEditingController();
  TextEditingController senhaController = TextEditingController();

  bool isLoading = false;

  void setEmail(String value) {
    _email = value;
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    notifyListeners();
  }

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

  String? validatePassword(String? value) {
    final password = value?.trim() ?? '';
    if (password.isEmpty) return 'Informe sua senha';
    if (!RegExp(r'^(?=.*[A-Z])(?=.*[!@#$%^&*(),.?":{}|<>]).+$')
        .hasMatch(password)) {
      return 'Senha inválida';
    }
    return null;
  }

  Future<void> handleLogin() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    changeIsLoading(true);
    try {
      await login();
      emailController.clear();
      senhaController.clear();
    } finally {
      changeIsLoading(false);
    }
    return;
  }

  Future<void> login() async {
    if (validateEmail(emailController.text) == null &&
        validatePassword(senhaController.text) == null) {
      authResponse = await loginService.login(
        email: emailController.text,
        password: senhaController.text,
      );
    }
  }
}
