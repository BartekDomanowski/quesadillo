import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/features/course/domain/lesson.dart';
import 'package:quesadillo/features/lesson/domain/lesson_cubit.dart';

void main() {
  const lesson = Lesson(
    id: 'demo',
    revision: 1,
    title: 'Demo',
    steps: [
      ChoiceStep(
        id: 'q1',
        prompt: 'P',
        options: [
          AnswerOption(id: 'a', text: 'A'),
          AnswerOption(id: 'b', text: 'B'),
        ],
        correctOptionId: 'a',
        explanation: 'E',
      ),
      ChoiceStep(
        id: 'q2',
        prompt: 'P2',
        options: [AnswerOption(id: 'a', text: 'A')],
        correctOptionId: 'a',
        explanation: 'E2',
      ),
    ],
  );

  test('correct answer gives 10 points and raises the streak', () {
    final cubit = LessonCubit(lesson: lesson)..answer(['a']);

    expect(cubit.state.lastAnswerCorrect, isTrue);
    expect(cubit.state.points, 10);
    expect(cubit.state.streak, 1);
  });

  test('wrong answer is saved as a mistake and allows one attempt', () {
    final cubit = LessonCubit(lesson: lesson)
      ..answer(['b'])
      ..answer(['a']);

    expect(cubit.state.lastAnswerCorrect, isFalse);
    expect(cubit.state.points, 0);
    expect(cubit.state.mistakeStepIds, ['q1']);
  });

  test('next goes to the next step and finishes after the last one', () {
    final cubit = LessonCubit(lesson: lesson)
      ..answer(['a'])
      ..next();

    expect(cubit.state.stepIndex, 1);
    expect(cubit.state.lastAnswerCorrect, isNull);

    cubit.next();

    expect(cubit.state.finished, isTrue);
    expect(cubit.state.points, 10);
  });

  test(
    'previous goes back one step and does not score the same step twice',
    () {
      final cubit = LessonCubit(lesson: lesson)
        ..answer(['a'])
        ..next()
        ..previous();

      expect(cubit.state.stepIndex, 0);
      expect(cubit.state.lastAnswerCorrect, isNull);

      cubit.answer(['a']);

      expect(cubit.state.points, 10);

      cubit
        ..previous()
        ..previous();

      expect(cubit.state.stepIndex, 0);
    },
  );
}
