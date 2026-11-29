import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/features/onboarding/onboarding_cubit.dart';
import 'package:quesadillo/features/onboarding/onboarding_state.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/widgets/onboarding_scaffold.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const OnboardingGoalScreen({super.key}) extends StatelessWidget {
  static const _subtitles = {
    5: 'Lekki start',
    10: 'Spokojne tempo',
    15: 'Solidna porcja',
    20: 'Tryb maturalny',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();
        return OnboardingScaffold(
          step: 3,
          title: 'Ile minut dziennie chcesz się uczyć?',
          onNext: state.canContinue(3)
              ? () => context.push('/onboarding/4')
              : null,
          children: [
            for (final minutes in SettingsCubit.dailyGoalOptions)
              OptionCard(
                title: '$minutes min',
                subtitle: _subtitles[minutes] ?? '',
                selected: state.dailyGoalMinutes == minutes,
                onTap: () => cubit.selectDailyGoal(minutes),
              ),
          ],
        );
      },
    );
  }
}
