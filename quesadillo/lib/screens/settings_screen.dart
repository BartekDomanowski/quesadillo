import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/settings/app_settings.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const SettingsScreen({super.key}) extends StatelessWidget {
  static const _languages = {'pl': 'Polski', 'en': 'English'};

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
                  Row(
                    children: [
                      for (final section in const ['sql', 'python', 'excel'])
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: section == 'excel' ? 0 : 12,
                            ),
                            child: ChoicePill(
                              label: AppColors.sectionTitle(section),
                              outlined: true,
                              selected: settings.paths.any(
                                (path) => path.startsWith('${section}_'),
                              ),
                              onTap: () => cubit.setPaths(
                                _toggleSection(settings.paths, section),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Caption('DZIENNY CEL'),
                  _Dropdown<int>(
                    value: settings.dailyGoalMinutes,
                    hint: 'Wybierz',
                    items: {
                      for (final minutes in SettingsCubit.dailyGoalOptions)
                        minutes: '$minutes min',
                    },
                    onChanged: (minutes) {
                      if (minutes != null) {
                        cubit.setDailyGoal(minutes);
                      }
                    },
                  ),
                  const Caption('PRZYPOMNIENIE'),
                  _Dropdown<int?>(
                    value: settings.reminderHour,
                    hint: 'Wyłącz',
                    items: {
                      for (final hour in SettingsCubit.reminderHourOptions)
                        hour: '$hour:00',
                      null: 'Wyłącz',
                    },
                    onChanged: cubit.setReminderHour,
                  ),
                  const Caption('JĘZYK'),
                  _Dropdown<String>(
                    value: settings.languageCode,
                    hint: 'Wybierz',
                    items: _languages,
                    onChanged: (code) {
                      if (code != null) {
                        cubit.setLanguage(code);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _Dropdown<T>({
  required final T? value,
  required final String hint,
  required final Map<T, String> items,
  required final ValueChanged<T?> onChanged,
}) extends StatelessWidget {
  ButtonStyle _entryStyle(bool selected, TextStyle style) {
    return ButtonStyle(
      textStyle: WidgetStatePropertyAll(style),
      foregroundColor: const WidgetStatePropertyAll(AppColors.text),
      backgroundColor: WidgetStatePropertyAll(
        selected ? AppColors.tintYellow : Colors.white,
      ),
      overlayColor: const WidgetStatePropertyAll(AppColors.tintYellow),
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(52)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: selected
              ? const BorderSide(color: AppColors.accent, width: 2)
              : BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: AppColors.text,
    );
    return DropdownMenu<T>(
      initialSelection: value,
      hintText: hint,
      expandedInsets: EdgeInsets.zero,
      requestFocusOnTap: false,
      textStyle: style,
      trailingIcon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.textMuted,
      ),
      selectedTrailingIcon: const Icon(
        Icons.keyboard_arrow_up_rounded,
        color: AppColors.textMuted,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: Colors.white,
        hintStyle: style,
        constraints: const BoxConstraints.tightFor(height: 60),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
      ),
      menuStyle: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.outline),
          ),
        ),
      ),
      dropdownMenuEntries: [
        for (final entry in items.entries)
          DropdownMenuEntry<T>(
            value: entry.key,
            label: entry.value,
            style: _entryStyle(entry.key == value, style),
          ),
      ],
      onSelected: onChanged,
    );
  }
}
