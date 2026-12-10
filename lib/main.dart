import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/features/conversations/pages/conversations_page.dart';
import 'package:sintonia_mobile/features/login/controllers/login_controller.dart';
import 'package:sintonia_mobile/features/login/controllers/sign_controller.dart';
import 'package:sintonia_mobile/features/login/services/login_service.dart';
import 'package:sintonia_mobile/features/login/services/sign_service.dart';
import 'package:sintonia_mobile/routes.dart';

void main() async {
  final dio = Dio(
    BaseOptions(
      //baseUrl: 'URL_BASE',
    ),
  );

  runApp(MyApp(dio: dio));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.dio});

  final Dio? dio;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (dio != null)
          Provider<Dio>.value(value: dio!)
        else
          Provider<Dio>(
            create: (_) => Dio(
              BaseOptions(
                //baseUrl: 'URL_BASE',
              ),
            ),
            dispose: (_, dio) => dio.close(),
          ),
        ChangeNotifierProvider(
          create: (context) {
            return LoginController(
              loginService: LoginService(dio: context.read<Dio>()),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            return SignController(
              signService: SignService(dio: context.read<Dio>()),
            );
          },
        ),
      ],
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          routes: AppRoutes.routes,
          initialRoute: ConversationsPage.route,
        );
      },
    );
  }
}
