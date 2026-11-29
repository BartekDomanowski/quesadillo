import 'package:flutter_test/flutter_test.dart';
import 'package:quesadillo/features/onboarding/onboarding_cubit.dart';
import 'package:quesadillo/features/onboarding/onboarding_state.dart';

void main() {
  test('step 1 needs a rating for every section', () {
    final cubit = OnboardingCubit()
      ..rate(Section.sql, Level.weak)
      ..rate(Section.python, Level.good);
    expect(cubit.state.canContinue(1), isFalse);
    cubit.rate(Section.excel, Level.medium);
    expect(cubit.state.canContinue(1), isTrue);
  });

  test('step 2 needs at least one suggested path', () {
    final cubit = OnboardingCubit()..rate(Section.sql, Level.good);
    expect(cubit.state.canContinue(2), isFalse);
    cubit.togglePath('sql_beginner');
    expect(cubit.state.canContinue(2), isFalse);
    cubit.togglePath('sql_advanced');
    expect(cubit.state.canContinue(2), isTrue);
  });

  test('changing a rating drops paths that are no longer suggested', () {
    final cubit = OnboardingCubit()
      ..rate(Section.sql, Level.good)
      ..togglePath('sql_advanced')
      ..rate(Section.sql, Level.weak);
    expect(cubit.state.selectedPaths, isEmpty);
  });

  test('step 3 needs a goal from the options', () {
    final cubit = OnboardingCubit()..selectDailyGoal(7);
    expect(cubit.state.canContinue(3), isFalse);
    cubit.selectDailyGoal(15);
    expect(cubit.state.canContinue(3), isTrue);
  });

  test('step 4 allows reminder off', () {
    final cubit = OnboardingCubit()
      ..selectReminderHour(20)
      ..selectReminderHour(null);
    expect(cubit.state.reminderHour, isNull);
    expect(cubit.state.canContinue(4), isTrue);
  });
}
