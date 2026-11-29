import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/features/progress/data/progress_repository.dart';
import 'package:quesadillo/features/progress/domain/progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('empty progress for a new user', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = ProgressRepository(
      preferences: await SharedPreferences.getInstance(),
    );

    expect(repository.load('uid1'), const Progress());
  });

  test('saved progress is read back only for the same user', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = ProgressRepository(
      preferences: await SharedPreferences.getInstance(),
    );
    final progress = const Progress().withLessonCompleted(
      lessonId: 'sql_select_01',
      earnedPoints: 20,
      mistakeStepIds: ['sql_select_gap'],
    );

    await repository.save('uid1', progress);

    expect(repository.load('uid1'), progress);
    expect(repository.load('uid1').mistakes.single.stepId, 'sql_select_gap');
    expect(repository.load('uid2'), const Progress());
  });
}
