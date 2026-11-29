import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quesadillo/features/settings/app_settings.dart';
import 'package:quesadillo/features/settings/settings_repository.dart';

class SettingsCubit({required final SettingsRepository repository})
    extends Cubit<SettingsState> {
  this : super(const SettingsEmpty());

  static const dailyGoalOptions = [5, 10, 15, 20];
  static const reminderHourOptions = [7, 16, 18, 20, 21];

  void load(String uid) {
    emit(SettingsLoaded(uid: uid, settings: repository.load(uid)));
  }

  void clear() {
    emit(const SettingsEmpty());
  }

  Future<void> completeOnboarding({
    required List<String> paths,
    required int dailyGoalMinutes,
    required int? reminderHour,
  }) async {
    await _update(
      (settings) => settings.copyWith(
        onboardingDone: true,
        paths: paths,
        dailyGoalMinutes: dailyGoalMinutes,
        reminderHour: () => reminderHour,
      ),
    );
  }

  Future<void> setPaths(List<String> paths) async {
    if (paths.isEmpty) {
      return;
    }
    await _update((settings) => settings.copyWith(paths: paths));
  }

  Future<void> setDailyGoal(int minutes) async {
    if (!dailyGoalOptions.contains(minutes)) {
      return;
    }
    await _update((settings) => settings.copyWith(dailyGoalMinutes: minutes));
  }

  Future<void> setReminderHour(int? hour) async {
    if (hour != null && !reminderHourOptions.contains(hour)) {
      return;
    }
    await _update((settings) => settings.copyWith(reminderHour: () => hour));
  }

  Future<void> setLanguage(String languageCode) async {
    await _update((settings) => settings.copyWith(languageCode: languageCode));
  }

  Future<void> _update(AppSettings Function(AppSettings) change) async {
    final current = state;
    if (current is! SettingsLoaded) {
      return;
    }
    final updated = change(current.settings);
    emit(SettingsLoaded(uid: current.uid, settings: updated));
    await repository.save(current.uid, updated);
  }
}

sealed class const SettingsState() extends Equatable {
  @override
  List<Object?> get props => [];
}

class const SettingsEmpty() extends SettingsState;

class const SettingsLoaded({
  required final String uid,
  required final AppSettings settings,
}) extends SettingsState {
  @override
  List<Object?> get props => [uid, settings];
}
