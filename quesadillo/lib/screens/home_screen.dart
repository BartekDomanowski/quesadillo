import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/screens/course_overview.dart';
import 'package:quesadillo/widgets/app_button.dart';
import 'package:quesadillo/widgets/mascot.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const HomeScreen({super.key}) extends StatelessWidget {
  static const _days = ['Pn', 'Wt', 'Śr', 'Cz', 'Pt', 'So', 'Nd'];

  static const _weekDummy = [1.0, 0.7, 1.0, 0.6, 0.8, 0.3, 0.0];

  static const _sectionCaptions = {
    'sql': '2 ścieżki · Bazy',
    'python': '2 ścieżki · Kod',
    'excel': '2 ścieżki · Arkusze',
  };

  @override
  Widget build(BuildContext context) {
    final progress = CourseOverview.progressOf(context);
    final settings = context.watch<SettingsCubit>().state;
    final goal = settings is SettingsLoaded
        ? settings.settings.dailyGoalMinutes ?? 15
        : 15;
    final now = DateTime.now();
    final daysToMatura = DateTime(2027, 5, 4).difference(now).inDays;
    final percent =
        progress.completedLessonIds.length * 100 ~/ CourseOverview.allLessons;
    final nextId = CourseOverview.nextLessonId(progress);
    final nextTitle = nextId == null
        ? 'Ścieżka ukończona'
        : CourseOverview.firstPath
              .firstWhere((lesson) => lesson.id == nextId)
              .title;
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            const Caption('TWÓJ PLAN'),
            WhiteCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      const Mascot(size: 72),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kontynuuj naukę',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'SQL · $nextTitle',
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Stat(
                        '$daysToMatura',
                        'dni do matury',
                        AppColors.primary,
                      ),
                      _Stat('0/$goal', 'min dziś', AppColors.turquoise),
                      _Stat('$percent%', 'kursu', AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Kontynuuj',
                    onPressed: nextId == null
                        ? null
                        : () => context.push('/lesson/$nextId'),
                  ),
                ],
              ),
            ),
            const Caption('PLAN TYGODNIA'),
            WhiteCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: 0.65,
                              strokeWidth: 10,
                              color: AppColors.turquoise,
                              backgroundColor: AppColors.primaryContainer,
                            ),
                            Center(
                              child: Text(
                                '65%',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '45/${goal * 7} min',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Text(
                              'w tym tygodniu',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var day = 0; day < 7; day++)
                        _DayRing(
                          label: _days[day],
                          value: _weekDummy[day],
                          today: day == now.weekday - 1,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Caption('DZIAŁY'),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final section in _sectionCaptions.keys) ...[
                    if (section != 'sql') const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.go('/path'),
                        child: WhiteCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppColors.section(section),
                                child: Icon(
                                  AppColors.sectionIcon(section),
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                AppColors.sectionTitle(section),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                _sectionCaptions[section]!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _Stat(final String value, final String label, final Color color)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class const _DayRing({
  required final String label,
  required final double value,
  required final bool today,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: today ? AppColors.primaryContainer : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 4,
              color: value >= 1 ? AppColors.success : AppColors.accent,
              backgroundColor: AppColors.primaryContainer,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: today ? AppColors.primary : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
