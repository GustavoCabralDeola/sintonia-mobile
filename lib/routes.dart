import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/core/realtime/realtime_client.dart';
import 'package:sintonia_mobile/features/account/pages/account_page.dart';
import 'package:sintonia_mobile/features/dashboard/pages/dashboard_page.dart';
import 'package:sintonia_mobile/features/conversations/controllers/conversations_controller.dart';
import 'package:sintonia_mobile/features/conversations/pages/conversations_page.dart';
import 'package:sintonia_mobile/features/conversations/services/conversations_service.dart';
import 'package:sintonia_mobile/features/contacts/pages/contacts_page.dart';
import 'package:sintonia_mobile/features/login/pages/login_page.dart';

class AppRoutes {
  static final Map<String, WidgetBuilder> routes = {
    ConversationsPage.route: (context) => ChangeNotifierProvider(
      create: (context) => ConversationsController(
        service: ConversationsService(dio: context.read<Dio>()),
      )..loadSessions()..listen(context.read<RealtimeClient>()),
      child: ConversationsPage(),
    ),
    ContactsPage.route: (context) => ContactsPage(),
    DashboardPage.route: (context) => ChangeNotifierProvider(
      create: (context) => ConversationsController(
        service: ConversationsService(dio: context.read<Dio>()),
      )..loadSessions()..listen(context.read<RealtimeClient>()),
      child: DashboardPage(),
    ),
    AccountPage.route: (context) => AccountPage(),
    LoginPage.route: (context) => LoginPage(),
  };
}
