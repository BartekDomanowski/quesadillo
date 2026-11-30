import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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

class MockAuthRepository() extends Mock implements AuthRepository;

class FileAssetBundle() extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

void main() {
  for (final (start, fromSettings) in [
    ('/', false),
    ('/', true),
    ('/path', false),
    ('/path', true),
  ]) {
    testWidgets(
      'after logout from $start${fromSettings ? ' via settings' : ''} the login fields accept text',
      (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({
          'u1.onboardingDone': true,
          'u1.paths': ['sql_beginner'],
        });
        final preferences = await SharedPreferences.getInstance();
        final signedIn = StreamController<bool>.broadcast();
        addTearDown(signedIn.close);
        var isSignedIn = true;
        final repository = MockAuthRepository();
        when(() => repository.isSignedIn).thenAnswer((_) => isSignedIn);
        when(() => repository.userId).thenReturn('u1');
        when(() => repository.userEmail).thenReturn('a@b.pl');
        when(() => repository.isSignedInStream)
            .thenAnswer((_) => signedIn.stream);
        when(repository.signOut).thenAnswer((_) async {
          isSignedIn = false;
          unawaited(
            Future<void>.delayed(
              const Duration(milliseconds: 50),
              () => signedIn.add(false),
            ),
          );
        });
        final router = createRouter()..go(start);
        addTearDown(router.dispose);
        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [
              RepositoryProvider(
                create: (context) =>
                    LessonRepository(bundle: FileAssetBundle()),
              ),
              RepositoryProvider(
                create: (context) =>
                    ProgressRepository(preferences: preferences),
              ),
            ],
            child: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) =>
                      ProgressCubit(repository: context.read()),
                ),
                BlocProvider(
                  create: (context) => AuthCubit(authRepository: repository),
                ),
                BlocProvider(
                  create: (context) => SettingsCubit(
                    repository: SettingsRepository(preferences),
                  ),
                ),
                BlocProvider(create: (context) => OnboardingCubit()),
              ],
              child: MaterialApp.router(routerConfig: router),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Profil'),
          ),
        );
        await tester.pumpAndSettle();
        if (fromSettings) {
          await tester.tap(find.text('Ustawienia'));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(Icons.chevron_left_rounded));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('Wyloguj się').hitTestable().last);
        await tester.pumpAndSettle();

        expect(find.text('Zaloguj się'), findsOneWidget);
        await tester.tap(find.byType(TextField).first.hitTestable());
        await tester.pump();
        expect(tester.testTextInput.hasAnyClients, isTrue);
        tester.testTextInput.enterText('ala@b.pl');
        await tester.pump();

        expect(find.text('ala@b.pl'), findsOneWidget);
      },
    );
  }
}
