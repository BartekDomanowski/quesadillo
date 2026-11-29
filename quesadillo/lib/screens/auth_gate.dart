import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/screens/home_shell.dart';
import 'package:quesadillo/screens/login_screen.dart';
import 'package:quesadillo/screens/onboarding_experience_screen.dart';

class const AuthGate({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return switch (state) {
          AuthStateSignedIn(:final userId) => _SignedInGate(userId: userId),
          AuthStateSigningIn() || AuthStateSignedOut() => const LoginScreen(),
        };
      },
    );
  }
}

class const _SignedInGate({required final String userId})
    extends StatefulWidget {
  @override
  State<_SignedInGate> createState() => _SignedInGateState();
}

class _SignedInGateState() extends State<_SignedInGate> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsCubit>().load(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        return switch (state) {
          SettingsLoaded(:final settings) when !settings.onboardingDone =>
            const OnboardingExperienceScreen(),
          SettingsLoaded() => const HomeShell(),
          SettingsEmpty() => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        };
      },
    );
  }
}
