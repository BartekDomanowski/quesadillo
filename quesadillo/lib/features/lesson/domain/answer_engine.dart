import 'package:quesadillo/features/course/domain/lesson.dart';

class const AnswerEngine() {
  bool check(LessonStep step, List<String> answer) {
    return switch (step) {
      ChoiceStep() =>
        answer.length == 1 && answer.first == step.correctOptionId,
      GapStep() => answer.length == 1 && answer.first == step.correctOptionId,
      OrderingStep() => answer.join(',') == step.correctOrder.join(','),
    };
  }
}
