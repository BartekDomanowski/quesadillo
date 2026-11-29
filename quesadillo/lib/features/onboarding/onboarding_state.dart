import 'package:equatable/equatable.dart';

enum Section() {
  sql,
  python,
  excel,
}

enum Level() {
  weak,
  medium,
  good,
}

class const OnboardingState({
  final Map<Section, Level> ratings = const {},
  final List<String> selectedPaths = const [],
  final int? dailyGoalMinutes,
  final int? reminderHour,
}) extends Equatable {
  List<String> get suggestedPaths => [
    for (final entry in ratings.entries)
      switch (entry.value) {
        Level.good => '${entry.key.name}_advanced',
        Level.weak || Level.medium => '${entry.key.name}_beginner',
      },
  ];

  bool canContinue(int step) {
    return switch (step) {
      1 => ratings.length == Section.values.length,
      2 => selectedPaths.isNotEmpty,
      3 => dailyGoalMinutes != null,
      _ => true,
    };
  }

  OnboardingState copyWith({
    Map<Section, Level>? ratings,
    List<String>? selectedPaths,
    int? dailyGoalMinutes,
    int? Function()? reminderHour,
  }) {
    return OnboardingState(
      ratings: ratings ?? this.ratings,
      selectedPaths: selectedPaths ?? this.selectedPaths,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      reminderHour: reminderHour != null ? reminderHour() : this.reminderHour,
    );
  }

  @override
  List<Object?> get props => [
    ratings,
    selectedPaths,
    dailyGoalMinutes,
    reminderHour,
  ];
}
