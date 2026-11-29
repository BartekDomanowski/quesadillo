import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quesadillo/features/course/domain/lesson.dart';
import 'package:quesadillo/features/lesson/domain/answer_engine.dart';

class LessonCubit({
  required final Lesson lesson,
  final AnswerEngine engine = const AnswerEngine(),
}) extends Cubit<LessonState> {
  this : super(const LessonState());

  LessonStep get currentStep => lesson.steps[state.stepIndex];

  bool get isLastStep => state.stepIndex == lesson.steps.length - 1;

  void answer(List<String> answer) {
    if (state.lastAnswerCorrect != null) {
      return;
    }
    final correct = engine.check(currentStep, answer);
    final firstTry = !state.answeredStepIds.contains(currentStep.id);
    emit(
      LessonState(
        stepIndex: state.stepIndex,
        lastAnswerCorrect: correct,
        points: correct && firstTry ? state.points + 10 : state.points,
        streak: correct ? state.streak + 1 : 0,
        mistakeStepIds: correct || !firstTry
            ? state.mistakeStepIds
            : [...state.mistakeStepIds, currentStep.id],
        answeredStepIds: [...state.answeredStepIds, currentStep.id],
      ),
    );
  }

  void next() {
    if (isLastStep) {
      emit(
        LessonState(
          stepIndex: state.stepIndex,
          points: state.points,
          streak: state.streak,
          mistakeStepIds: state.mistakeStepIds,
          answeredStepIds: state.answeredStepIds,
          finished: true,
        ),
      );
      return;
    }
    emit(
      LessonState(
        stepIndex: state.stepIndex + 1,
        points: state.points,
        streak: state.streak,
        mistakeStepIds: state.mistakeStepIds,
        answeredStepIds: state.answeredStepIds,
      ),
    );
  }

  void previous() {
    if (state.stepIndex == 0) {
      return;
    }
    emit(
      LessonState(
        stepIndex: state.stepIndex - 1,
        points: state.points,
        streak: state.streak,
        mistakeStepIds: state.mistakeStepIds,
        answeredStepIds: state.answeredStepIds,
      ),
    );
  }
}

class const LessonState({
  final int stepIndex = 0,
  final bool? lastAnswerCorrect,
  final int points = 0,
  final int streak = 0,
  final List<String> mistakeStepIds = const [],
  final List<String> answeredStepIds = const [],
  final bool finished = false,
}) with Equatable {
  @override
  List<Object?> get props => [
    stepIndex,
    lastAnswerCorrect,
    points,
    streak,
    mistakeStepIds,
    answeredStepIds,
    finished,
  ];
}
