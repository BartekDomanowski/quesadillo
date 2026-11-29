import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/features/settings/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SettingsRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = SettingsRepository(await SharedPreferences.getInstance());
  });

  test('new user has onboarding not done', () {
    final cubit = SettingsCubit(repository: repository)..load('uid1');
    final state = cubit.state as SettingsLoaded;
    expect(state.settings.onboardingDone, isFalse);
  });

  test('completing onboarding is saved under uid', () async {
    final cubit = SettingsCubit(repository: repository)..load('uid1');
    await cubit.completeOnboarding(
      paths: ['sql_beginner'],
      dailyGoalMinutes: 10,
      reminderHour: null,
    );
    expect((cubit.state as SettingsLoaded).settings.onboardingDone, isTrue);
    expect(repository.load('uid1').onboardingDone, isTrue);
    expect(repository.load('uid1').dailyGoalMinutes, 10);
    expect(repository.load('uid2').onboardingDone, isFalse);
  });

  test('daily goal outside options is ignored', () async {
    final cubit = SettingsCubit(repository: repository)..load('uid1');
    await cubit.setDailyGoal(7);
    expect((cubit.state as SettingsLoaded).settings.dailyGoalMinutes, isNull);
  });

  test('reminder can be turned off', () async {
    final cubit = SettingsCubit(repository: repository)..load('uid1');
    await cubit.setReminderHour(18);
    await cubit.setReminderHour(null);
    expect(repository.load('uid1').reminderHour, isNull);
  });
}
