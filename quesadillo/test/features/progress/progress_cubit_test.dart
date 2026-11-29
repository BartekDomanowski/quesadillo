import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/features/progress/data/progress_repository.dart';
import 'package:quesadillo/features/progress/domain/progress_cubit.dart';
import 'package:quesadillo/screens/course_overview.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'finishing a lesson saves it and moves the next lesson forward',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repository = ProgressRepository(
        preferences: await SharedPreferences.getInstance(),
      );
      final cubit = ProgressCubit(repository: repository)..load('u1');

      expect(CourseOverview.nextLessonId(cubit.state), 'sql_select_01');

      await cubit.completeLesson(
        lessonId: 'sql_select_01',
        earnedPoints: 30,
        mistakeStepIds: const [],
      );

      expect(cubit.state.completedLessonIds, ['sql_select_01']);
      expect(CourseOverview.nextLessonId(cubit.state), 'sql_where_02');
      expect(repository.load('u1').completedLessonIds, ['sql_select_01']);
    },
  );

  test('next lesson is null when the whole path is done', () async {
    SharedPreferences.setMockInitialValues({});
    final cubit = ProgressCubit(
      repository: ProgressRepository(
        preferences: await SharedPreferences.getInstance(),
      ),
    )..load('u1');

    for (final lesson in CourseOverview.firstPath) {
      await cubit.completeLesson(
        lessonId: lesson.id,
        earnedPoints: 10,
        mistakeStepIds: const [],
      );
    }

    expect(CourseOverview.nextLessonId(cubit.state), isNull);
  });
}
