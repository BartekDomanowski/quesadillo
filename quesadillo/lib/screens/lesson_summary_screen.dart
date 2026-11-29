import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/app_theme.dart';
import 'package:quesadillo/features/course/domain/lesson.dart';
import 'package:quesadillo/features/lesson/domain/lesson_cubit.dart';
import 'package:quesadillo/features/progress/domain/progress_cubit.dart';
import 'package:quesadillo/widgets/app_button.dart';
import 'package:quesadillo/widgets/mascot.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const LessonSummaryScreen({
  super.key,
  required final Lesson lesson,
  required final LessonState state,
}) extends StatelessWidget {
  Future<void> _finish(BuildContext context) async {
    final router = GoRouter.of(context);
    await context.read<ProgressCubit>().completeLesson(
      lessonId: lesson.id,
      earnedPoints: state.points,
      mistakeStepIds: state.mistakeStepIds,
    );
    router.go('/path');
  }

  @override
  Widget build(BuildContext context) {
    final total = context.read<ProgressCubit>().state.points + state.points;
    return Scaffold(
      backgroundColor: AppColors.tint,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                children: [
                  Text(
                    'Lekcja ukończona!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Center(
                    child: MascotBadge(
                      mood: MascotMood.success,
                      size: 260,
                      background: Colors.white,
                      ring: Color(0xFFFFE9B0),
                    ),
                  ),
                  const SizedBox(height: 24),
                  WhiteCard(
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.accent,
                          child: Icon(
                            Icons.star_rounded,
                            color: AppColors.onAccent,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ZDOBYTE PUNKTY',
                                style: AppTheme.caption.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                              Text(
                                '$total',
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Pill(
                          label: '+${state.points}',
                          background: AppColors.success,
                          foreground: AppColors.onSuccess,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: AppButton(
                label: 'Dalej',
                onPressed: () => _finish(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
