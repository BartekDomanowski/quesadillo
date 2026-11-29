import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/app_theme.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/auth/auth_repository.dart';
import 'package:quesadillo/features/course/data/lesson_repository.dart';
import 'package:quesadillo/features/onboarding/onboarding_cubit.dart';
import 'package:quesadillo/features/progress/data/progress_repository.dart';
import 'package:quesadillo/features/progress/domain/progress_cubit.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/features/settings/settings_repository.dart';
import 'package:quesadillo/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class const QuesadilloApp({
  super.key,
  required final SharedPreferences preferences,
}) extends StatefulWidget {
  @override
  State<QuesadilloApp> createState() => _QuesadilloAppState();
}

class _QuesadilloAppState() extends State<QuesadilloApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (context) =>
              AuthRepository(firebaseAuth: FirebaseAuth.instance),
        ),
        RepositoryProvider(
          create: (context) => LessonRepository(bundle: rootBundle),
        ),
        RepositoryProvider(
          create: (context) =>
              ProgressRepository(preferences: widget.preferences),
        ),
        RepositoryProvider(
          create: (context) => SettingsRepository(widget.preferences),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthCubit(authRepository: context.read()),
          ),
          BlocProvider(
            create: (context) => SettingsCubit(repository: context.read()),
          ),
          BlocProvider(create: (context) => OnboardingCubit()),
          BlocProvider(
            create: (context) => ProgressCubit(repository: context.read()),
          ),
        ],
        child: MaterialApp.router(
          title: 'Quesadillo',
          theme: AppTheme.data(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
