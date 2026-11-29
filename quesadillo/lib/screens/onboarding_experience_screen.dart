import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/onboarding/onboarding_cubit.dart';
import 'package:quesadillo/features/onboarding/onboarding_state.dart';
import 'package:quesadillo/widgets/onboarding_scaffold.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const OnboardingExperienceScreen({super.key}) extends StatelessWidget {
  static const _levels = {
    Level.weak: 'Słabo',
    Level.medium: 'Średnio',
    Level.good: 'Dobrze',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();
        final ready = state.canContinue(1);
        return OnboardingScaffold(
          step: 1,
          title: 'Jak się czujesz z poszczególnymi działami?',
          onNext: ready ? () => context.push('/onboarding/2') : null,
          children: [
            for (final section in Section.values)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.section(section.name),
                          child: Icon(
                            AppColors.sectionIcon(section.name),
                            size: 18,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppColors.sectionTitle(section.name),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final level in Level.values) ...[
                          if (level != Level.weak) const SizedBox(width: 8),
                          Expanded(
                            child: ChoicePill(
                              label: _levels[level]!,
                              selected: state.ratings[section] == level,
                              onTap: () => cubit.rate(section, level),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            if (!ready && state.ratings.isNotEmpty)
              const ValidationHint(
                'Oceń wszystkie działy, żeby przejść dalej.',
              ),
          ],
        );
      },
    );
  }
}
