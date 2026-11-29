import 'package:quesadillo/features/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository(final SharedPreferences _prefs) {
  AppSettings load(String uid) {
    return AppSettings(
      onboardingDone: _prefs.getBool('$uid.onboardingDone') ?? false,
      paths: _prefs.getStringList('$uid.paths') ?? const [],
      dailyGoalMinutes: _prefs.getInt('$uid.dailyGoalMinutes'),
      reminderHour: _prefs.getInt('$uid.reminderHour'),
      languageCode: _prefs.getString('$uid.languageCode') ?? 'pl',
    );
  }

  Future<void> save(String uid, AppSettings settings) async {
    await _prefs.setBool('$uid.onboardingDone', settings.onboardingDone);
    await _prefs.setStringList('$uid.paths', settings.paths);
    await _prefs.setString('$uid.languageCode', settings.languageCode);
    final goal = settings.dailyGoalMinutes;
    if (goal == null) {
      await _prefs.remove('$uid.dailyGoalMinutes');
    } else {
      await _prefs.setInt('$uid.dailyGoalMinutes', goal);
    }
    final hour = settings.reminderHour;
    if (hour == null) {
      await _prefs.remove('$uid.reminderHour');
    } else {
      await _prefs.setInt('$uid.reminderHour', hour);
    }
  }
}
