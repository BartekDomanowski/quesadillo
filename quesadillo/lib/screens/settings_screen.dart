import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/settings/app_settings.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/widgets/app_button.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const SettingsScreen({super.key}) extends StatelessWidget {
  static const _languages = {'pl': 'Polski', 'en': 'English'};

  Future<void> _signOut(BuildContext context) async {
    final router = GoRouter.of(context);
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<SettingsCubit>().clear();
    await context.read<AuthCubit>().signOut();
    router.go('/');
  }

  List<String> _toggleSection(List<String> paths, String section) {
    final has = paths.any((path) => path.startsWith('${section}_'));
    return has
        ? [
            for (final path in paths)
              if (!path.startsWith('${section}_')) path,
          ]
        : [...paths, '${section}_beginner'];
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SettingsCubit>().state;
    final cubit = context.read<SettingsCubit>();
    final settings = state is SettingsLoaded
        ? state.settings
        : const AppSettings();
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: context.pop,
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  Text(
                    'Ustawienia',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  const Caption('KURSY'),
                  _Chips(
                    children: [
                      for (final section in const ['sql', 'python', 'excel'])
                        ChoicePill(
                          label: AppColors.sectionTitle(section),
                          outlined: true,
                          selected: settings.paths.any(
                            (path) => path.startsWith('${section}_'),
                          ),
                          onTap: () => cubit.setPaths(
                            _toggleSection(settings.paths, section),
                          ),
                        ),
                    ],
                  ),
                  const Caption('DZIENNY CEL'),
                  _Chips(
                    children: [
                      for (final minutes in SettingsCubit.dailyGoalOptions)
                        ChoicePill(
                          label: '$minutes min',
                          outlined: true,
                          selected: settings.dailyGoalMinutes == minutes,
                          onTap: () => cubit.setDailyGoal(minutes),
                        ),
                    ],
                  ),
                  const Caption('PRZYPOMNIENIE'),
                  _Chips(
                    children: [
                      for (final hour in SettingsCubit.reminderHourOptions)
                        ChoicePill(
                          label: '$hour:00',
                          outlined: true,
                          selected: settings.reminderHour == hour,
                          onTap: () => cubit.setReminderHour(hour),
                        ),
                      ChoicePill(
                        label: 'Wyłącz',
                        outlined: true,
                        selected: settings.reminderHour == null,
                        onTap: () => cubit.setReminderHour(null),
                      ),
                    ],
                  ),
                  const Caption('JĘZYK'),
                  _Chips(
                    children: [
                      for (final entry in _languages.entries)
                        ChoicePill(
                          label: entry.value,
                          outlined: true,
                          selected: settings.languageCode == entry.key,
                          onTap: () => cubit.setLanguage(entry.key),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AppButton(
                label: 'Wyloguj się',
                type: AppButtonType.secondary,
                onPressed: () => _signOut(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _Chips({required final List<Widget> children})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 12, runSpacing: 12, children: children);
  }
}
