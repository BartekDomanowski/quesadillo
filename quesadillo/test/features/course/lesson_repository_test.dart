import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/features/course/data/lesson_repository.dart';
import 'package:quesadillo/features/course/domain/lesson.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('demo lesson loads with every step type', () async {
    final lesson = await LessonRepository(bundle: rootBundle)
        .loadLesson('sql_select_01');

    expect(lesson.title, 'Pierwsze SELECT');
    expect(lesson.steps.whereType<ChoiceStep>(), isNotEmpty);
    expect(lesson.steps.whereType<OrderingStep>(), isNotEmpty);
    expect(lesson.steps.whereType<GapStep>().single.options, hasLength(3));
  });

  test('unknown step type throws FormatException', () {
    expect(
      () => LessonStep.fromJson({'id': 'x', 'type': 'explanation'}),
      throwsFormatException,
    );
  });
}
