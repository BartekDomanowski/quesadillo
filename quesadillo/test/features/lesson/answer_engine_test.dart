import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/features/course/domain/lesson.dart';
import 'package:quesadillo/features/lesson/domain/answer_engine.dart';

void main() {
  const engine = AnswerEngine();
  const options = [
    AnswerOption(id: 'a', text: 'A'),
    AnswerOption(id: 'b', text: 'B'),
    AnswerOption(id: 'c', text: 'C'),
  ];

  test('choice is correct only for the correct option', () {
    const step = ChoiceStep(
      id: 'choice',
      prompt: 'P',
      options: options,
      correctOptionId: 'a',
      explanation: 'E',
    );

    expect(engine.check(step, ['a']), isTrue);
    expect(engine.check(step, ['b']), isFalse);
    expect(engine.check(step, []), isFalse);
  });

  test('gap is correct only for the correct tile', () {
    const step = GapStep(
      id: 'gap',
      prompt: 'P',
      code: 'SELECT ___',
      options: options,
      correctOptionId: 'b',
      explanation: 'E',
    );

    expect(engine.check(step, ['b']), isTrue);
    expect(engine.check(step, ['c']), isFalse);
  });

  test('ordering is correct only in the exact order', () {
    const step = OrderingStep(
      id: 'order',
      prompt: 'P',
      fragments: options,
      correctOrder: ['a', 'b', 'c'],
      explanation: 'E',
    );

    expect(engine.check(step, ['a', 'b', 'c']), isTrue);
    expect(engine.check(step, ['b', 'a', 'c']), isFalse);
    expect(engine.check(step, ['a', 'b']), isFalse);
  });
}
