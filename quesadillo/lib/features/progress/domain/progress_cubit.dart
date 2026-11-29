import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quesadillo/features/progress/data/progress_repository.dart';
import 'package:quesadillo/features/progress/domain/progress.dart';

class ProgressCubit({required final ProgressRepository repository})
    extends Cubit<Progress> {
  this : super(const Progress());

  String? _uid;

  void load(String uid) {
    _uid = uid;
    emit(repository.load(uid));
  }

  Future<void> reset() async {
    final uid = _uid;
    if (uid == null) {
      return;
    }
    await repository.clear(uid);
    emit(const Progress());
  }

  Future<void> completeLesson({
    required String lessonId,
    required int earnedPoints,
    required List<String> mistakeStepIds,
  }) async {
    final uid = _uid;
    if (uid == null) {
      return;
    }
    final progress = state.withLessonCompleted(
      lessonId: lessonId,
      earnedPoints: earnedPoints,
      mistakeStepIds: mistakeStepIds,
    );
    await repository.save(uid, progress);
    emit(progress);
  }
}
