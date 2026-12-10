import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/features/conversations/pages/conversations_page.dart';
import 'package:sintonia_mobile/features/login/controllers/login_controller.dart';
import 'package:sintonia_mobile/features/login/pages/sign_page.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';
import 'package:sintonia_mobile/shared/widgets/app_elevated_button.dart';
import 'package:sintonia_mobile/shared/widgets/app_field_label.dart';
import 'package:sintonia_mobile/shared/widgets/app_text_form_field.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static String route = '/login';

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginController>(
      builder: (context, loginController, child) {
        return Scaffold(
          backgroundColor: AppColors.deepViolet,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 430),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final panelHeight = (constraints.maxHeight - 100).clamp(
                      514.0,
                      double.infinity,
                    );
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: EdgeInsets.only(top: 49, bottom: 28),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.darkPurple,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: const Text(
                                  'A C E S S O',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    color: AppColors.lightPurple,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    fontVariations: [
                                      FontVariation('wght', 600),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                            Text.rich(
                              TextSpan(
                                text: 'Bem-vindo(a)\n ao ',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  color: AppColors.whiteText,
                                  fontSize: 34,
                                  height: 1.22,
                                  fontWeight: FontWeight.bold,
                                  fontVariations: [FontVariation('wght', 700)],
                                  letterSpacing: -0.7,
                                ),
                                children: const [
                                  TextSpan(
                                    text: 'Sinton',
                                    style: TextStyle(
                                      color: AppColors.sintoniaBlue,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'IA',
                                    style: TextStyle(
                                      color: AppColors.sintoniaGreen,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                color: AppColors.whiteText,
                                fontSize: 34,
                                height: 1.22,
                                fontWeight: FontWeight.bold,
                                fontVariations: [FontVariation('wght', 700)],
                                letterSpacing: -0.7,
                              ),
                            ),
                            SizedBox(height: 50),
                            Transform.translate(
                              offset: const Offset(0, -20),
                              child: Container(
                                height: panelHeight,
                                width: double.infinity,
                                padding: const EdgeInsets.fromLTRB(
                                  28,
                                  35,
                                  28,
                                  24,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.whiteText,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(27),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Form(
                                      key: loginController.formKey,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: 40),
                                          AppFieldLabel('E-mail'),
                                          SizedBox(height: 8),
                                          AppTextFormField(
                                            controller:
                                                loginController.emailController,
                                            hintText: 'Digite seu e-mail',
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            validator:
                                                loginController.validateEmail,
                                          ),

                                          SizedBox(height: 16),
                                          AppFieldLabel('Senha'),
                                          SizedBox(height: 8),
                                          AppTextFormField(
                                            controller:
                                                loginController.senhaController,
                                            hintText: '••••••••',
                                            obscureText: true,
                                            validator: loginController
                                                .validatePassword,
                                          ),

                                          SizedBox(height: 30),
                                          AppElevatedButton(
                                            label: 'Entrar',
                                            onPressed: loginController.isLoading
                                                ? null
                                                : () async {
                                                    await loginController
                                                        .handleLogin();
                                                    if (context.mounted &&
                                                        loginController
                                                                .authResponse !=
                                                            null) {
                                                      Navigator.of(
                                                        context,
                                                      ).pushReplacementNamed(
                                                        ConversationsPage.route,
                                                      );
                                                    }
                                                  },
                                          ),

                                          SizedBox(height: 50),
                                          SizedBox(
                                            width: double.infinity,
                                            child: InkWell(
                                              onTap: () => Navigator.of(context)
                                                  .pushNamed(SignPage.route),
                                              child: RichText(
                                                textAlign: TextAlign.center,
                                                text: TextSpan(
                                                  text: 'Ainda não possui uma conta? ',
                                                  style: TextStyle(
                                                    color: AppColors.mutedText,
                                                    fontSize: 14,
                                                  ),
                                                  children: [
                                                    TextSpan(
                                                      text: 'Clique aqui',
                                                      style: TextStyle(
                                                        color: AppColors.violet,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
