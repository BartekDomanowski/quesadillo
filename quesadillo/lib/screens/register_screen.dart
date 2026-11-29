import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/auth/email_validator.dart';
import 'package:quesadillo/widgets/app_button.dart';
import 'package:quesadillo/widgets/app_text_field.dart';
import 'package:quesadillo/widgets/auth_switch.dart';
import 'package:quesadillo/widgets/mascot.dart';

class const RegisterScreen({super.key}) extends StatefulWidget {
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState() extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repeatPassword = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _repeatPassword.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final cubit = context.read<AuthCubit>();
    await cubit.signUp(_email.text.trim(), _password.text);
    if (mounted && cubit.state is AuthStateSignedIn) {
      TextInput.finishAutofillContext();
      context.pop();
    }
  }

  void _backToLogin() {
    context.read<AuthCubit>().clearError();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final busy = state is AuthStateSigningIn;
        final error = state is AuthStateSignedOut ? state.error : null;
        return Scaffold(
          backgroundColor: AppColors.primary,
          body: SafeArea(
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                  children: [
                    const Center(child: Mascot()),
                    const SizedBox(height: 8),
                    Text(
                      'Załóż konto',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: 'E-mail',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      validator: EmailValidator.validate,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Hasło',
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: (value) => (value ?? '').length < 6
                          ? 'Hasło musi mieć co najmniej 6 znaków.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Powtórz hasło',
                      controller: _repeatPassword,
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: (value) => value != _password.text
                          ? 'Hasła nie są takie same.'
                          : null,
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          error,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.tintChili,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Zarejestruj się',
                      onPressed: busy ? null : _signUp,
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: AuthSwitch(
              question: 'Masz już konto?',
              action: 'Zaloguj się',
              onTap: busy ? null : _backToLogin,
            ),
          ),
        );
      },
    );
  }
}
