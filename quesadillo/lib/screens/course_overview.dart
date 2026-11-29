import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quesadillo/features/progress/domain/progress.dart';
import 'package:quesadillo/features/progress/domain/progress_cubit.dart';

class CourseOverview() {
  static const firstPathTitle = 'SQL dla początkujących';

  static const firstPath = [
    (id: 'sql_select_01', title: 'SELECT'),
    (id: 'sql_where_02', title: 'WHERE'),
    (id: 'sql_order_03', title: 'ORDER BY'),
    (id: 'sql_count_04', title: 'COUNT'),
  ];

  static const lessonsPerSection = 8;

  static const allLessons = 24;

  static Progress progressOf(BuildContext context) {
    return context.watch<ProgressCubit>().state;
  }

  static String? nextLessonId(Progress progress) {
    for (final lesson in firstPath) {
      if (!progress.completedLessonIds.contains(lesson.id)) {
        return lesson.id;
      }
    }
    return null;
  }

  static bool canOpen(Progress progress, String lessonId) {
    return progress.completedLessonIds.contains(lessonId) ||
        lessonId == nextLessonId(progress);
  }

  static void showLocked(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Najpierw ukończ poprzednie lekcje.')),
      );
  }

  static int completedIn(Progress progress, String section) {
    return progress.completedLessonIds
        .where((id) => id.startsWith('${section}_'))
        .length;
  }
}
