import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/core/api/api_client.dart';
import 'package:sintonia_mobile/core/auth/auth_session.dart';
import 'package:sintonia_mobile/core/realtime/realtime_client.dart';
import 'package:sintonia_mobile/features/login/controllers/login_controller.dart';
import 'package:sintonia_mobile/features/login/pages/login_page.dart';
import 'package:sintonia_mobile/features/login/services/login_service.dart';
import 'package:sintonia_mobile/routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final session = AuthSession();
  late final Dio dio = createApiClient(session);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthSession>.value(value: session),
        Provider<Dio>.value(value: dio),
        // WebSocket de eventos: conecta após o login e reconecta ao voltar.
        ChangeNotifierProvider(
          lazy: false,
          create: (context) =>
              RealtimeClient(dio: context.read<Dio>(), session: session),
        ),
        ChangeNotifierProvider(
          create: (context) => LoginController(
            loginService: LoginService(dio: context.read<Dio>()),
            session: context.read<AuthSession>(),
          ),
        ),
      ],
      builder: (context, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          routes: AppRoutes.routes,
          initialRoute: LoginPage.route,
        );
      },
    );
  }
}
