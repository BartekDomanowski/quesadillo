import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/app_theme.dart';
import 'package:quesadillo/screens/course_overview.dart';

enum _NodeState() {
  done,
  active,
  locked,
}

class const PathScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final progress = CourseOverview.progressOf(context);
    const lessons = CourseOverview.firstPath;
    final done = lessons
        .where((lesson) => progress.completedLessonIds.contains(lesson.id))
        .length;
    final activeId = CourseOverview.nextLessonId(progress);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 12,
              20,
              16,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text(
                      '${progress.points}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => context.go('/profile'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person_outline, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          'PROFIL',
                          style: AppTheme.caption.copyWith(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              children: [
                Text(
                  'POZIOM 1',
                  textAlign: TextAlign.center,
                  style: AppTheme.caption.copyWith(color: AppColors.textMuted),
                ),
                const Row(
                  children: [
                    Expanded(child: Divider(color: AppColors.outline)),
                    Flexible(
                      flex: 3,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          CourseOverview.firstPathTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: AppColors.outline)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Postęp kursu',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: done / lessons.length,
                          minHeight: 10,
                          color: AppColors.accent,
                          backgroundColor: AppColors.surfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('${done * 100 ~/ lessons.length}%'),
                  ],
                ),
                const SizedBox(height: 24),
                for (final (index, lesson) in lessons.indexed) ...[
                  if (index > 0) const _Dots(),
                  _LessonNode(
                    key: ValueKey('node_${lesson.id}'),
                    title: lesson.title,
                    state: progress.completedLessonIds.contains(lesson.id)
                        ? _NodeState.done
                        : lesson.id == activeId
                        ? _NodeState.active
                        : _NodeState.locked,
                    onTap: () => context.push('/lesson/${lesson.id}'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class const _Dots() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var dot = 0; dot < 3; dot++)
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(vertical: 3),
            decoration: const BoxDecoration(
              color: AppColors.outline,
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }
}

class const _LessonNode({
  super.key,
  required final String title,
  required final _NodeState state,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (ring, fill, icon, iconColor) = switch (state) {
      _NodeState.done => (
        AppColors.accentShadow,
        AppColors.accent,
        Icons.check_rounded,
        AppColors.onAccent,
      ),
      _NodeState.active => (
        AppColors.primary,
        AppColors.primary,
        Icons.play_arrow_rounded,
        Colors.white,
      ),
      _NodeState.locked => (
        AppColors.lockedRing,
        AppColors.lockedSurface,
        Icons.lock_outline_rounded,
        AppColors.locked,
      ),
    };
    return GestureDetector(
      onTap: state == _NodeState.locked
          ? () => CourseOverview.showLocked(context)
          : onTap,
      child: Column(
        children: [
          Container(
            width: 132,
            height: 132,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ring, width: 6),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Icon(icon, size: 56, color: iconColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: state == _NodeState.locked
                  ? AppColors.locked
                  : AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
