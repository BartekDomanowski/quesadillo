import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/features/progress/domain/progress_cubit.dart';
import 'package:quesadillo/screens/auth_gate.dart';
import 'package:quesadillo/screens/course_overview.dart';
import 'package:quesadillo/screens/home_shell.dart';
import 'package:quesadillo/screens/lesson_screen.dart';
import 'package:quesadillo/screens/onboarding_experience_screen.dart';
import 'package:quesadillo/screens/onboarding_goal_screen.dart';
import 'package:quesadillo/screens/onboarding_paths_screen.dart';
import 'package:quesadillo/screens/onboarding_reminder_screen.dart';
import 'package:quesadillo/screens/register_screen.dart';
import 'package:quesadillo/screens/settings_screen.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const AuthGate()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/onboarding/1',
        builder: (context, state) => const OnboardingExperienceScreen(),
      ),
      GoRoute(
        path: '/onboarding/2',
        builder: (context, state) => const OnboardingPathsScreen(),
      ),
      GoRoute(
        path: '/onboarding/3',
        builder: (context, state) => const OnboardingGoalScreen(),
      ),
      GoRoute(
        path: '/onboarding/4',
        builder: (context, state) => const OnboardingReminderScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeShell()),
      GoRoute(
        path: '/path',
        builder: (context, state) => const HomeShell(initialIndex: 1),
      ),
      GoRoute(
        path: '/review',
        builder: (context, state) => const HomeShell(initialIndex: 2),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const HomeShell(initialIndex: 3),
      ),
      GoRoute(
        path: '/lesson/:id',
        redirect: (context, state) =>
            CourseOverview.canOpen(
              context.read<ProgressCubit>().state,
              state.pathParameters['id']!,
            )
            ? null
            : '/path',
        builder: (context, state) =>
            LessonScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
