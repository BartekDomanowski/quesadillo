import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/course/data/lesson_repository.dart';
import 'package:quesadillo/features/progress/data/progress_repository.dart';
import 'package:quesadillo/features/progress/domain/progress_cubit.dart';
import 'package:quesadillo/features/settings/settings_cubit.dart';
import 'package:quesadillo/features/settings/settings_repository.dart';
import 'package:quesadillo/router.dart';
import 'package:quesadillo/screens/course_overview.dart';
import 'package:quesadillo/screens/lesson_screen.dart';
import 'package:quesadillo/widgets/answer_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockAuthCubit() extends Mock implements AuthCubit;

class FileAssetBundle() extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

void main() {
  Future<void> openApp(
    WidgetTester tester,
    String location, {
    Map<String, Object> initialValues = const {},
  }) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(initialValues);
    final preferences = await SharedPreferences.getInstance();
    final AuthCubit authCubit = MockAuthCubit();
    when(() => authCubit.state)
        .thenReturn(AuthStateSignedIn(userId: 'u1', email: 'a@b.pl'));
    when(() => authCubit.stream).thenAnswer((_) => const Stream.empty());
    final router = createRouter()..go(location);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider(
            create: (context) => LessonRepository(bundle: FileAssetBundle()),
          ),
          RepositoryProvider(
            create: (context) => ProgressRepository(preferences: preferences),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => ProgressCubit(repository: context.read()),
            ),
            BlocProvider.value(value: authCubit),
            BlocProvider(
              create: (context) =>
                  SettingsCubit(repository: SettingsRepository(preferences)),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).hitTestable());
    await tester.pumpAndSettle();
  }

  void expectVisible(String text) {
    expect(find.text(text).hitTestable(), findsWidgets);
  }

  testWidgets('demo lesson plays through all step types to the path', (
    tester,
  ) async {
    await openApp(tester, '/home');
    expectVisible('Kontynuuj naukę');

    await tapVisible(tester, 'Kontynuuj');
    expectVisible('PYTANIE 1 Z 3');

    await tapVisible(tester, 'Dwa wiersze: ser i chleb');
    await tapVisible(tester, 'Sprawdź');
    expectVisible('Dobrze!');

    await tapVisible(tester, 'Dalej');
    expectVisible('PYTANIE 2 Z 3');
    await tapVisible(tester, 'Sprawdź');
    expectVisible('Prawie!');

    await tapVisible(tester, 'Zobacz wyjaśnienie');
    expectVisible('TWOJA ODPOWIEDŹ');

    await tapVisible(tester, 'Rozumiem, dalej');
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AnswerTile, 'cena'));
    await tester.pumpAndSettle();
    await tapVisible(tester, 'Sprawdź');
    expectVisible('Dobrze!');

    await tapVisible(tester, 'Dalej');
    expectVisible('Lekcja ukończona!');

    await tapVisible(tester, 'Dalej');
    expectVisible('SQL dla początkujących');
  });

  testWidgets('bottom navigation switches between tabs', (tester) async {
    await openApp(tester, '/home');

    final navigationBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Profil')),
    );
    await tester.pumpAndSettle();
    expectVisible('CEL NA TEN TYDZIEŃ');

    await tester.tap(
      find.descendant(of: navigationBar, matching: find.text('Powtórka')),
    );
    await tester.pumpAndSettle();
    expectVisible('Brak błędów do powtórki');
  });

  testWidgets('back arrow in a lesson goes to the previous step first', (
    tester,
  ) async {
    await openApp(tester, '/home');
    await tapVisible(tester, 'Kontynuuj');
    expectVisible('Co zwróci to zapytanie?');
    expectVisible('TABELA PRODUKTY');
    await tapVisible(tester, 'Dwa wiersze: ser i chleb');
    await tapVisible(tester, 'Sprawdź');
    await tapVisible(tester, 'Dalej');
    expectVisible('PYTANIE 2 Z 3');

    await tester.tap(find.byIcon(Icons.chevron_left_rounded).hitTestable());
    await tester.pumpAndSettle();
    expectVisible('PYTANIE 1 Z 3');

    await tester.tap(find.byIcon(Icons.chevron_left_rounded).hitTestable());
    await tester.pumpAndSettle();
    expectVisible('Kontynuuj naukę');
  });

  testWidgets('finished lesson started from the path is marked done', (
    tester,
  ) async {
    await openApp(tester, '/path');
    expectVisible('0%');

    await tapVisible(tester, 'SELECT');
    await tapVisible(tester, 'Dwa wiersze: ser i chleb');
    await tapVisible(tester, 'Sprawdź');
    await tapVisible(tester, 'Dalej');
    await tapVisible(tester, 'Sprawdź');
    await tapVisible(tester, 'Dalej');
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AnswerTile, 'cena'));
    await tester.pumpAndSettle();
    await tapVisible(tester, 'Sprawdź');
    await tapVisible(tester, 'Dalej');
    expectVisible('Lekcja ukończona!');

    await tapVisible(tester, 'Dalej');
    expectVisible('25%');
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0.25,
    );

    Finder nodeIcon(String id, IconData icon) => find.descendant(
      of: find.byKey(ValueKey('node_$id')),
      matching: find.byIcon(icon),
    );
    expect(nodeIcon('sql_select_01', Icons.check_rounded), findsOneWidget);
    expect(nodeIcon('sql_where_02', Icons.play_arrow_rounded), findsOneWidget);
    for (final id in ['sql_order_03', 'sql_count_04']) {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('node_$id')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(nodeIcon(id, Icons.lock_outline_rounded), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('node_$id')));
      await tester.pumpAndSettle();
      expect(find.text('Lekcja ukończona!'), findsNothing);
      expect(find.byType(LessonScreen), findsNothing);
      expectVisible('Najpierw ukończ poprzednie lekcje.');
    }

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Start'),
      ),
    );
    await tester.pumpAndSettle();
    expectVisible('SQL · WHERE');
  });

  testWidgets('locked lesson route redirects to the path', (tester) async {
    await openApp(tester, '/home');

    unawaited(
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .push<void>('/lesson/sql_count_04'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LessonScreen), findsNothing);
    expectVisible('SQL dla początkujących');

    unawaited(
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .push<void>('/lesson/python_lists_01'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LessonScreen), findsNothing);
  });

  testWidgets('locked lesson from Powtórka does not open', (tester) async {
    await openApp(
      tester,
      '/review',
      initialValues: {
        'progress_u1':
            '{"completedLessonIds":[],"points":0,'
            '"mistakes":[{"lessonId":"sql_order_03","stepId":"x"}]}',
      },
    );

    await tapVisible(tester, 'Powtórz');

    expect(find.byType(LessonScreen), findsNothing);
    expectVisible('Najpierw ukończ poprzednie lekcje.');
  });

  testWidgets('reset progress then finishing a lesson moves the current one', (
    tester,
  ) async {
    await openApp(
      tester,
      '/profile',
      initialValues: {
        'progress_u1':
            '{"completedLessonIds":["sql_select_01","sql_where_02",'
            '"sql_order_03","sql_count_04"],"points":120,"mistakes":[]}',
      },
    );
    await tester.scrollUntilVisible(
      find.text('Resetuj postęp'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapVisible(tester, 'Resetuj postęp');
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Ścieżka'),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> expectNodes(List<IconData> icons, String percent) async {
      final scrollable = find.byType(Scrollable).last;
      await tester.drag(scrollable, const Offset(0, 2000));
      await tester.pumpAndSettle();
      expectVisible(percent);
      final ids = [for (final lesson in CourseOverview.firstPath) lesson.id];
      for (final (index, id) in ids.indexed) {
        await tester.scrollUntilVisible(
          find.byKey(ValueKey('node_$id')),
          200,
          scrollable: scrollable,
        );
        expect(
          find.descendant(
            of: find.byKey(ValueKey('node_$id')),
            matching: find.byIcon(icons[index]),
          ),
          findsOneWidget,
        );
      }
      await tester.drag(scrollable, const Offset(0, 2000));
      await tester.pumpAndSettle();
    }

    await expectNodes([
      Icons.play_arrow_rounded,
      Icons.lock_outline_rounded,
      Icons.lock_outline_rounded,
      Icons.lock_outline_rounded,
    ], '0%');

    await tapVisible(tester, 'SELECT');
    await tapVisible(tester, 'Dwa wiersze: ser i chleb');
    await tapVisible(tester, 'Sprawdź');
    await tapVisible(tester, 'Dalej');
    await tapVisible(tester, 'Sprawdź');
    await tapVisible(tester, 'Dalej');
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AnswerTile, 'cena'));
    await tester.pumpAndSettle();
    await tapVisible(tester, 'Sprawdź');
    await tapVisible(tester, 'Dalej');
    await tapVisible(tester, 'Dalej');

    await expectNodes([
      Icons.check_rounded,
      Icons.play_arrow_rounded,
      Icons.lock_outline_rounded,
      Icons.lock_outline_rounded,
    ], '25%');
  });
}
