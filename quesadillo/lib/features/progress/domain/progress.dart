import 'package:equatable/equatable.dart';

class Progress with Equatable {
  const new({
    this.completedLessonIds = const [],
    this.points = 0,
    this.mistakes = const [],
  });

  new fromJson(Map<String, dynamic> json)
    : completedLessonIds = (json['completedLessonIds'] as List).cast<String>(),
      points = json['points'] as int,
      mistakes = (json['mistakes'] as List)
          .map((mistake) => Mistake.fromJson(mistake as Map<String, dynamic>))
          .toList();

  final List<String> completedLessonIds;
  final int points;
  final List<Mistake> mistakes;

  Map<String, dynamic> toJson() => {
    'completedLessonIds': completedLessonIds,
    'points': points,
    'mistakes': mistakes.map((mistake) => mistake.toJson()).toList(),
  };

  Progress withLessonCompleted({
    required String lessonId,
    required int earnedPoints,
    required List<String> mistakeStepIds,
  }) {
    return Progress(
      completedLessonIds: completedLessonIds.contains(lessonId)
          ? completedLessonIds
          : [...completedLessonIds, lessonId],
      points: points + earnedPoints,
      mistakes: [
        ...mistakes,
        for (final stepId in mistakeStepIds)
          Mistake(lessonId: lessonId, stepId: stepId),
      ],
    );
  }

  @override
  List<Object?> get props => [completedLessonIds, points, mistakes];
}

class Mistake with Equatable {
  const new({required this.lessonId, required this.stepId});

  new fromJson(Map<String, dynamic> json)
    : lessonId = json['lessonId'] as String,
      stepId = json['stepId'] as String;

  final String lessonId;
  final String stepId;

  Map<String, dynamic> toJson() => {'lessonId': lessonId, 'stepId': stepId};

  @override
  List<Object?> get props => [lessonId, stepId];
}
