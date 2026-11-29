import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/onboarding/onboarding_cubit.dart';
import 'package:quesadillo/features/onboarding/onboarding_state.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/widgets/onboarding_scaffold.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const OnboardingReminderScreen({super.key}) extends StatelessWidget {
  Future<void> _finish(BuildContext context, OnboardingState state) async {
    final settings = context.read<SettingsCubit>();
    final router = GoRouter.of(context);
    await settings.completeOnboarding(
      paths: state.selectedPaths,
      dailyGoalMinutes: state.dailyGoalMinutes ?? 10,
      reminderHour: state.reminderHour,
    );
    router.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();
        return OnboardingScaffold(
          step: 4,
          title: 'O której mam Ci przypominać o nauce?',
          buttonLabel: 'Zaczynamy!',
          onNext: () => _finish(context, state),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final hour in SettingsCubit.reminderHourOptions)
                  ChoicePill(
                    label: '$hour:00',
                    outlined: true,
                    selected: state.reminderHour == hour,
                    onTap: () => cubit.selectReminderHour(hour),
                  ),
                ChoicePill(
                  label: 'Wyłącz',
                  outlined: true,
                  selected: state.reminderHour == null,
                  onTap: () => cubit.selectReminderHour(null),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Zmienisz to później w Ustawieniach.',
              style: TextStyle(fontSize: 16, color: AppColors.textMuted),
            ),
          ],
        );
      },
    );
  }
}
