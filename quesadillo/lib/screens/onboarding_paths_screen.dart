import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/onboarding/onboarding_cubit.dart';
import 'package:quesadillo/features/onboarding/onboarding_state.dart';
import 'package:quesadillo/widgets/onboarding_scaffold.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const OnboardingPathsScreen({super.key}) extends StatelessWidget {
  static const _subtitles = {
    'sql_beginner': 'Od zera: SELECT, WHERE, JOIN',
    'sql_advanced': 'Zadania maturalne',
    'python_beginner': 'Zmienne, pętle, funkcje',
    'python_advanced': 'Algorytmy z matury',
    'excel_beginner': 'Formuły i funkcja JEŻELI',
    'excel_advanced': 'Wyszukiwanie i analiza danych',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();
        return OnboardingScaffold(
          step: 2,
          title: 'Na tej podstawie proponuję takie ścieżki.',
          onNext: state.canContinue(2)
              ? () => context.push('/onboarding/3')
              : null,
          children: [
            for (final path in state.suggestedPaths) ...[
              Caption(
                AppColors.sectionTitle(path.split('_').first).toUpperCase(),
                color: AppColors.accent,
              ),
              OptionCard(
                title: path.endsWith('_advanced')
                    ? 'Dla średnio zaawansowanych'
                    : 'Dla początkujących',
                subtitle: _subtitles[path] ?? '',
                selected: state.selectedPaths.contains(path),
                onTap: () => cubit.togglePath(path),
              ),
            ],
          ],
        );
      },
    );
  }
}
