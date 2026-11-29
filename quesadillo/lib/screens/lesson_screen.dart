import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quesadillo/app_colors.dart';
import 'package:quesadillo/features/course/data/lesson_repository.dart';
import 'package:quesadillo/features/course/domain/lesson.dart';
import 'package:quesadillo/features/lesson/domain/lesson_cubit.dart';
import 'package:quesadillo/screens/lesson_feedback.dart';
import 'package:quesadillo/screens/lesson_step_view.dart';
import 'package:quesadillo/screens/lesson_summary_screen.dart';
import 'package:quesadillo/widgets/ui_parts.dart';

class const LessonScreen({super.key, required final String id})
    extends StatefulWidget {
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState() extends State<LessonScreen> {
  late final Future<Lesson> _lesson = context
      .read<LessonRepository>()
      .loadLesson(widget.id);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Lesson>(
      future: _lesson,
      builder: (context, snapshot) {
        final lesson = snapshot.data;
        if (lesson == null) {
          return Scaffold(
            backgroundColor: AppColors.tint,
            body: Center(
              child: snapshot.hasError
                  ? const Text('Nie udało się wczytać lekcji.')
                  : const CircularProgressIndicator(),
            ),
          );
        }
        return BlocProvider(
          create: (context) => LessonCubit(lesson: lesson),
          child: _LessonView(lesson: lesson),
        );
      },
    );
  }
}

class const _LessonView({required final Lesson lesson}) extends StatefulWidget {
  @override
  State<_LessonView> createState() => _LessonViewState();
}

class _LessonViewState() extends State<_LessonView> {
  List<String> _answer = const [];
  bool _explaining = false;

  void _onAnswer(LessonCubit cubit, List<String> answer) {
    setState(() {
      _answer = answer;
      _explaining = false;
    });
    cubit.answer(answer);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonCubit, LessonState>(
      builder: (context, state) => PopScope(
        canPop: state.finished || (state.stepIndex == 0 && !_explaining),
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            return;
          }
          if (_explaining) {
            setState(() => _explaining = false);
            return;
          }
          context.read<LessonCubit>().previous();
        },
        child: _page(context, state),
      ),
    );
  }

  Widget _page(BuildContext context, LessonState state) {
    final lesson = widget.lesson;
    if (state.finished) {
      return LessonSummaryScreen(lesson: lesson, state: state);
    }
    final cubit = context.read<LessonCubit>();
    final step = lesson.steps[state.stepIndex];
    final correct = state.lastAnswerCorrect;
    if (correct ?? false) {
      return CorrectFeedback(
        explanation: StepTexts.explanation(step),
        streak: state.streak,
        onNext: cubit.next,
      );
    }
    if (correct == false && _explaining) {
      return ExplainView(
        yourAnswer: StepTexts.answer(step, _answer),
        correctAnswer: StepTexts.correct(step),
        explanation: StepTexts.explanation(step),
        onClose: () => setState(() => _explaining = false),
        onNext: cubit.next,
      );
    }
    final questions = lesson.steps.length;
    final number = state.stepIndex + 1;
    return Scaffold(
      backgroundColor: AppColors.tint,
      body: SafeArea(
        child: Column(
          children: [
            LessonTopBar(
              progress: state.stepIndex / lesson.steps.length,
              onBack: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: StepView(
                key: ValueKey(step.id),
                step: step,
                lessonTitle: lesson.title,
                caption: 'PYTANIE $number Z $questions',
                fileName: switch (lesson.id.split('_').first) {
                  'sql' => 'zapytanie.sql',
                  'python' => 'kod.py',
                  _ => 'formula.xlsx',
                },
                locked: correct != null,
                onAnswer: (answer) => _onAnswer(cubit, answer),
                onNext: cubit.next,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: correct == false
          ? WrongSheet(
              explanation: StepTexts.explanation(step),
              onNext: cubit.next,
              onExplain: () => setState(() => _explaining = true),
            )
          : null,
    );
  }
}
