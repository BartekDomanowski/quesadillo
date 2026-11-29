import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/course/data/lesson_repository.dart';
import 'package:quesadillo/screens/course_overview.dart';
import 'package:quesadillo/widgets/mascot.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const ReviewScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final progress = CourseOverview.progressOf(context);
    final counts = <String, int>{};
    for (final mistake in progress.mistakes) {
      counts[mistake.lessonId] = (counts[mistake.lessonId] ?? 0) + 1;
    }
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Powtórka',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            const Text(
              'Wybierz kurs i lekcję do powtórki',
              style: TextStyle(fontSize: 16, color: AppColors.onPrimaryMuted),
            ),
            const Caption('DO POWTÓRKI'),
            if (counts.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Column(
                  children: [
                    Mascot(mood: MascotMood.happy, size: 140),
                    SizedBox(height: 16),
                    Text(
                      'Brak błędów do powtórki',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                  ],
                ),
              ),
            for (final entry in counts.entries)
              _ReviewCard(lessonId: entry.key, questions: entry.value),
          ],
        ),
      ),
    );
  }
}

class const _ReviewCard({
  required final String lessonId,
  required final int questions,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final section = lessonId.split('_').first;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: WhiteCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Pill(
              label: AppColors.sectionTitle(section),
              background: AppColors.section(section),
              foreground: AppColors.text,
            ),
            const SizedBox(height: 10),
            FutureBuilder(
              future: context.read<LessonRepository>().loadLesson(lessonId),
              builder: (context, snapshot) => Text(
                snapshot.data?.title ?? lessonId,
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    questions == 1 ? '1 pytanie' : '$questions pytania',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Pill(
                  label: 'Powtórz',
                  background: AppColors.accent,
                  foreground: AppColors.onAccent,
                  onTap:
                      CourseOverview.canOpen(
                        CourseOverview.progressOf(context),
                        lessonId,
                      )
                      ? () => context.push('/lesson/$lessonId')
                      : () => CourseOverview.showLocked(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
