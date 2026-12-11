import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/core/auth/auth_session.dart';
import 'package:sintonia_mobile/core/routes/app_route_paths.dart';
import 'package:sintonia_mobile/features/account/widgets/account_profile_card.dart';
import 'package:sintonia_mobile/features/account/widgets/account_setting_tile.dart';
import 'package:sintonia_mobile/features/login/pages/login_page.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversations_navigation_bar.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversations_page_header.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AccountPage extends StatelessWidget {
  AccountPage({super.key});

  static final route = AppRoutePaths.account;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepViolet,
      body: SafeArea(
        bottom: false,
        child: DefaultTextStyle(
          style: TextStyle(fontFamily: 'Inter'),
          child: Column(
            children: [
              AppConversationsPageHeader(
                title: 'Conta',
                bottomPadding: 12,
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.whiteText,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(17, 18, 17, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Meu perfil',
                                style: TextStyle(
                                  color: AppColors.darkPurple,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Gerencie seus dados e preferências.',
                                style: TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 12,
                                ),
                              ),
                              SizedBox(height: 16),
                              AccountProfileCard(
                                name: _displayName(
                                  context.watch<AuthSession>().agentId,
                                ),
                                email:
                                    context.watch<AuthSession>().agentId ?? '—',
                                role: 'Atendente',
                              ),
                              SizedBox(height: 18),
                              Text(
                                'Configurações',
                                style: TextStyle(
                                  color: AppColors.darkPurple,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 9),
                              AccountSettingTile(
                                icon: Icons.person_outline,
                                title: 'Dados pessoais',
                                subtitle: 'Nome e e-mail',
                              ),
                              SizedBox(height: 12),
                              AccountSettingTile(
                                icon: Icons.notifications_none,
                                title: 'Notificações',
                                subtitle: 'Preferências de alertas',
                              ),
                              SizedBox(height: 12),
                              AccountSettingTile(
                                icon: Icons.lock_outline,
                                title: 'Senha e segurança',
                                subtitle: 'Configurações de acesso',
                              ),
                              SizedBox(height: 12),
                              AccountSettingTile(
                                icon: Icons.help_outline,
                                title: 'Ajuda e suporte',
                                subtitle: 'Canais de atendimento',
                              ),
                              SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    context.read<AuthSession>().clear();
                                    Navigator.of(context)
                                        .pushNamedAndRemoveUntil(
                                          LoginPage.route,
                                          (route) => false,
                                        );
                                  },
                                  icon: Icon(Icons.logout, size: 17),
                                  label: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text('Sair da conta'),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Color(0xFFB32D44),
                                    backgroundColor: Color(0xFFFFF2F4),
                                    side: BorderSide(
                                      color: Color(0xFFF6D8DE),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    alignment: Alignment.centerLeft,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      AppConversationsNavigationBar(
                        bottomInset: MediaQuery.viewPaddingOf(context).bottom,
                        selectedLabel: 'Conta',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "ana.ribeiro@empresa.com" → "Ana Ribeiro".
String _displayName(String? email) {
  if (email == null || email.isEmpty) return 'Atendente';
  return email
      .split('@')
      .first
      .split(RegExp(r'[._-]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}
