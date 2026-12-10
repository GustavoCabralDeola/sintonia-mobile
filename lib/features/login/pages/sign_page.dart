import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/features/login/controllers/sign_controller.dart';
import 'package:sintonia_mobile/features/login/pages/login_page.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';
import 'package:sintonia_mobile/shared/widgets/app_elevated_button.dart';
import 'package:sintonia_mobile/shared/widgets/app_field_label.dart';
import 'package:sintonia_mobile/shared/widgets/app_text_form_field.dart';

class SignPage extends StatelessWidget {
  const SignPage({super.key});

  static const String route = '/signup';

  @override
  Widget build(BuildContext context) {
    return Consumer<SignController>(
      builder: (context, signController, child) {
        return Scaffold(
          backgroundColor: AppColors.deepViolet,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final panelHeight = (constraints.maxHeight - 100)
                        .clamp(514.0, double.infinity)
                        .toDouble();

                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Stack(
                                alignment: Alignment.topCenter,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 49,
                                      bottom: 28,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 13,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.darkPurple,
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child: const Text(
                                        'C A D A S T R O',
                                        style: TextStyle(
                                          color: AppColors.lightPurple,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    left: 12,
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () => Navigator.of(context)
                                            .popUntil(
                                              ModalRoute.withName(
                                                LoginPage.route,
                                              ),
                                            ),
                                        child: const SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: Icon(
                                            Icons.arrow_back,
                                            color: AppColors.whiteText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text.rich(
                              TextSpan(
                                text: 'Crie sua conta\nno ',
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
                            ),
                            const SizedBox(height: 50),
                            Transform.translate(
                              offset: const Offset(0, -20),
                              child: Container(
                                width: double.infinity,
                                constraints: BoxConstraints(
                                  minHeight: panelHeight,
                                ),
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
                                child: Form(
                                  key: signController.formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 18),
                                      const AppFieldLabel('Nome completo'),
                                      const SizedBox(height: 8),
                                      AppTextFormField(
                                        controller:
                                            signController.nameController,
                                        hintText: 'Digite seu nome',
                                        textCapitalization:
                                            TextCapitalization.words,
                                        validator: signController.validateName,
                                      ),
                                      const SizedBox(height: 16),
                                      const AppFieldLabel('E-mail'),
                                      const SizedBox(height: 8),
                                      AppTextFormField(
                                        controller:
                                            signController.emailController,
                                        hintText: 'Digite seu e-mail',
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        validator: signController.validateEmail,
                                      ),
                                      const SizedBox(height: 16),
                                      const AppFieldLabel('Senha'),
                                      const SizedBox(height: 8),
                                      AppTextFormField(
                                        controller:
                                            signController.passwordController,
                                        hintText: '••••••••',
                                        obscureText: true,
                                        validator:
                                            signController.validatePassword,
                                      ),
                                      const SizedBox(height: 16),
                                      const AppFieldLabel('Confirmar senha'),
                                      const SizedBox(height: 8),
                                      AppTextFormField(
                                        controller: signController
                                            .confirmPasswordController,
                                        hintText: 'Digite sua senha novamente',
                                        obscureText: true,
                                        validator: signController
                                            .validatePasswordConfirmation,
                                      ),
                                      const SizedBox(height: 30),
                                      AppElevatedButton(
                                        label: signController.isLoading
                                            ? 'Criando conta...'
                                            : 'Criar conta',
                                        onPressed: signController.isLoading
                                            ? null
                                            : () async {
                                                try {
                                                  final created =
                                                      await signController
                                                          .signUp();
                                                  if (!created ||
                                                      !context.mounted) {
                                                    return;
                                                  }

                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                        const SnackBar(
                                                          content: Text(
                                                            'Cadastro realizado. Faça login para continuar.',
                                                          ),
                                                        ),
                                                      );
                                                  Navigator.of(context)
                                                      .popUntil(
                                                        ModalRoute.withName(
                                                          LoginPage.route,
                                                        ),
                                                      );
                                                } on DioException {
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                        const SnackBar(
                                                          content: Text(
                                                            'Não foi possível realizar o cadastro. Confira a conexão e tente novamente.',
                                                          ),
                                                        ),
                                                      );
                                                }
                                              },
                                      ),
                                      const SizedBox(height: 32),
                                      SizedBox(
                                        width: double.infinity,
                                        child: TextButton(
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                          ),
                                          onPressed: () => Navigator.of(context)
                                              .popUntil(
                                                ModalRoute.withName(
                                                  LoginPage.route,
                                                ),
                                              ),
                                          child: RichText(
                                            textAlign: TextAlign.center,
                                            text: const TextSpan(
                                              text: 'Já possui uma conta? ',
                                              style: TextStyle(
                                                color: AppColors.mutedText,
                                                fontSize: 14,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: 'Entrar',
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
