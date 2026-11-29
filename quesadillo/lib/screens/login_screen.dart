import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/auth/email_validator.dart';
import 'package:quesadillo/features/auth/password_reset.dart';
import 'package:quesadillo/widgets/app_button.dart';
import 'package:quesadillo/widgets/app_text_field.dart';
import 'package:quesadillo/widgets/auth_switch.dart';
import 'package:quesadillo/widgets/mascot.dart';

class const LoginScreen({super.key}) extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState() extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailField = GlobalKey<FormFieldState<String>>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final cubit = context.read<AuthCubit>();
    await cubit.signIn(_email.text.trim(), _password.text);
    if (cubit.state is AuthStateSignedIn) {
      TextInput.finishAutofillContext();
    }
  }

  void _resetPassword() {
    if (_emailField.currentState!.validate()) {
      PasswordReset.send(context, _email.text.trim());
    }
  }

  void _openRegister() {
    context.read<AuthCubit>().clearError();
    context.push('/register');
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
                      'Zaloguj się',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      fieldKey: _emailField,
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
                      autofillHints: const [AutofillHints.password],
                      validator: (value) =>
                          (value ?? '').isEmpty ? 'Podaj hasło.' : null,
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
                      label: 'Zaloguj',
                      onPressed: busy ? null : _signIn,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: busy ? null : _resetPassword,
                        child: const Text(
                          'Nie pamiętasz hasła?',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: AuthSwitch(
              question: 'Nie masz konta?',
              action: 'Zarejestruj się',
              onTap: busy ? null : _openRegister,
            ),
          ),
        );
      },
    );
  }
}
