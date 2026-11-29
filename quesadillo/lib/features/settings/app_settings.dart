import 'package:equatable/equatable.dart';

class const AppSettings({
  final bool onboardingDone = false,
  final List<String> paths = const [],
  final int? dailyGoalMinutes,
  final int? reminderHour,
  final String languageCode = 'pl',
}) extends Equatable {
  AppSettings copyWith({
    bool? onboardingDone,
    List<String>? paths,
    int? dailyGoalMinutes,
    int? Function()? reminderHour,
    String? languageCode,
  }) {
    return AppSettings(
      onboardingDone: onboardingDone ?? this.onboardingDone,
      paths: paths ?? this.paths,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      reminderHour: reminderHour != null ? reminderHour() : this.reminderHour,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  @override
  List<Object?> get props => [
    onboardingDone,
    paths,
    dailyGoalMinutes,
    reminderHour,
    languageCode,
  ];
}
