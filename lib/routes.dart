import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/features/conversations/controllers/conversations_controller.dart';
import 'package:sintonia_mobile/features/conversations/pages/conversations_page.dart';
import 'package:sintonia_mobile/features/conversations/services/conversations_service.dart';
import 'package:sintonia_mobile/features/login/pages/login_page.dart';
import 'package:sintonia_mobile/features/login/pages/sign_page.dart';

class AppRoutes {
  static final Map<String, WidgetBuilder> routes = {
    ConversationsPage.route: (context) => ChangeNotifierProvider(
      create: (context) => ConversationsController(
        service: ConversationsService(dio: context.read<Dio>()),
      )..loadSessions(),
      child: ConversationsPage(),
    ),
    LoginPage.route: (context) => const LoginPage(),
    SignPage.route: (context) => const SignPage(),
  };
}
