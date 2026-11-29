import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quesadillo/features/onboarding/onboarding_state.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';

class OnboardingCubit() extends Cubit<OnboardingState> {
  this : super(const OnboardingState());

  void rate(Section section, Level level) {
    final ratings = {...state.ratings, section: level};
    final suggested = OnboardingState(ratings: ratings).suggestedPaths;
    emit(
      state.copyWith(
        ratings: ratings,
        selectedPaths: [
          for (final path in state.selectedPaths)
            if (suggested.contains(path)) path,
        ],
      ),
    );
  }

  void togglePath(String path) {
    if (!state.suggestedPaths.contains(path)) {
      return;
    }
    final selected = state.selectedPaths.contains(path)
        ? [
            for (final p in state.selectedPaths)
              if (p != path) p,
          ]
        : [...state.selectedPaths, path];
    emit(state.copyWith(selectedPaths: selected));
  }

  void selectDailyGoal(int minutes) {
    if (!SettingsCubit.dailyGoalOptions.contains(minutes)) {
      return;
    }
    emit(state.copyWith(dailyGoalMinutes: minutes));
  }

  void selectReminderHour(int? hour) {
    if (hour != null && !SettingsCubit.reminderHourOptions.contains(hour)) {
      return;
    }
    emit(state.copyWith(reminderHour: () => hour));
  }
}
